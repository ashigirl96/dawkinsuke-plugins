import json, os, time

SHOTS = os.environ["BH_TMP_DIR"] + "/" + os.environ.get("BH_OWNER", "default") + "-"


def center_of(selector, text=None):
    return js("""(() => {
      const els = [...document.querySelectorAll(%s)].filter(e => e.getClientRects().length);
      const e = %s === null ? els[0] : els.find(e => e.innerText.trim() === %s || e.getAttribute('aria-label') === %s);
      if (!e) return null;
      const r = e.getBoundingClientRect();
      return [r.x + r.width / 2, r.y + r.height / 2];
    })()""" % (json.dumps(selector), json.dumps(text), json.dumps(text), json.dumps(text)))


def click(selector, text=None, wait=1.0):
    xy = center_of(selector, text)
    if not xy:
        raise RuntimeError(f"not found: {selector} {text}")
    click_at_xy(*xy)
    time.sleep(wait)


def set_input(selector, value):
    """欄に焦点を当てずに値を入れる。パスワード管理の拡張機能の候補を出さないため。"""
    js("""(() => {
      const e = document.querySelector(%s);
      Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(e, %s);
      e.dispatchEvent(new Event('input', { bubbles: true }));
    })()""" % (json.dumps(selector), json.dumps(value)))


def shot(name):
    path = SHOTS + name + ".png"
    capture_screenshot(path)
    print("shot:", path)
    return path


import fcntl, subprocess, uuid

BRAVE = "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"


def _osa(script):
    return subprocess.run(["osascript", "-e", script], capture_output=True, text=True).stdout.strip()


def _front_app():
    asn = subprocess.run(["lsappinfo", "front"], capture_output=True, text=True).stdout.strip()
    out = subprocess.run(["lsappinfo", "info", "-only", "name", asn], capture_output=True, text=True).stdout
    return out.split('"')[1] if '"' in out else ""


def _active_tabs():
    out = _osa('tell application "Brave Browser"\nset out to ""\nrepeat with w in windows\n'
               'set out to out & (id of w) & " " & (id of active tab of w) & linefeed\nend repeat\nreturn out\nend tell')
    return dict(line.split() for line in out.splitlines() if line.strip())


def _restore_active_tabs(before):
    for wid, tab in before.items():
        _osa(f'tell application "Brave Browser"\nset w to window id {wid}\nset ids to id of every tab of w\n'
             f'repeat with i from 1 to count of ids\nif (item i of ids) as text is "{tab}" then set active tab index of w to i\n'
             'end repeat\nend tell')


def _emulate_focus():
    """裏のタブは描画が止まり、SPA の画面が古いまま残るので、操作の間だけ見えていることにする。"""
    cdp("Emulation.setFocusEmulationEnabled", enabled=True)


def open_in_profile(profile_dir, url, timeout=10):
    """profile_dir（例: "Profile 3"）に自分のタブを開いて current にし、利用者の選択中のタブと前面のアプリを戻す。"""
    # CDP はフォーカスの無いプロファイルにタブを作れないので、起動中の Brave に --profile-directory で開かせる
    # 並ぶエージェントが同時に開くと、互いの切り替えを「利用者の元の状態」として覚えて戻してしまうので 1 つずつ開く
    with open(os.environ["BH_HOME"] + "/open_in_profile.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        app, tabs = _front_app(), _active_tabs()
        nonce = "bh-" + uuid.uuid4().hex[:12]
        subprocess.Popen([BRAVE, f"--profile-directory={profile_dir}", f"data:text/html,<title>{nonce}</title>"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        deadline = time.time() + timeout
        while not (tid := next((t["targetId"] for t in cdp("Target.getTargets")["targetInfos"] if nonce in t["url"]), None)):
            if time.time() > deadline:
                raise RuntimeError(f"no tab opened in {profile_dir}")
            time.sleep(0.2)
        switch_tab(tid)
        _emulate_focus()
        moved = {w for w, t in _active_tabs().items() if tabs.get(w) != t}
        _restore_active_tabs(tabs)
        front_after = _front_app()
        if app and app != "Brave Browser":
            # open -a は切り替えを待たずに戻り、ロックの次の持ち主が Brave を元の前面と覚えてしまうので、戻ったのを見届ける
            deadline = time.time() + 2
            while _front_app() != app and time.time() < deadline:
                subprocess.run(["open", "-a", app])
                time.sleep(0.2)
        front_end = _front_app()
    print(f"open_in_profile: tab switched in windows {sorted(moved)}, front app {app} -> {front_after} -> {front_end}")
    goto_url(url)
    return tid


# 自分のタブが無いうちに送ると daemon が使われない about:blank のタブを作るので、そのときは open_in_profile で送る
if any(t["owner"] == "you" for t in list_tabs()):
    _emulate_focus()
