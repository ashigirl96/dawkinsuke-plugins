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


def _emulate_focus():
    """裏のタブは描画が止まり、SPA の画面が古いまま残るので、操作の間だけ見えていることにする。"""
    cdp("Emulation.setFocusEmulationEnabled", enabled=True)


_bh_new_tab = new_tab


def new_tab(url="about:blank"):
    tid = _bh_new_tab(url)
    _emulate_focus()
    return tid


# 自分のタブが無いうちに送ると daemon が使われない about:blank のタブを作るので、そのときは new_tab で送る
if any(t["owner"] == "you" for t in list_tabs()):
    _emulate_focus()
