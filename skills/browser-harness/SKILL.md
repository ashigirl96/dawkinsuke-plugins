---
name: browser-harness
description: 利用者が普段使う Brave（ログイン済みのプロファイル）を browser-harness で裏のタブから操作する。Web ページを開く・クリックする・入力する・読む・画面を写す、ログインが要るページを使う、Brave のプロファイルを選んで作業するときに使う。公開ページを読むだけなら curl か WebFetch で足りる。
---

# browser-harness

利用者の Brave に CDP で繋ぎ、利用者の窓・選択中のタブ・前面のアプリを動かさずに、自分のタブだけを操作する。script はこのスキルの `scripts/` に、browser-harness 本体と daemon の状態は `~/.browser-harness` にある。

Bash の呼び出しは毎回新しい shell なので、どの呼び出しも先頭で次を流す。

```sh
source <このスキルの置き場>/scripts/env.sh   # BH_SCRIPTS と BH_HOME を置き、BH_OWNER（自分のタブの持ち主）をセッションごとの名前にし、利用記録・感想の送信・更新の確認・録画を止める
```

サブエージェントは親とセッション ID が同じなので、`env.sh` のあとに `export BH_OWNER="$BH_OWNER-<役目>"` を足して親と分ける。

`browser-harness` が無いか `--version` が `scripts/install.sh` の `version` と違うときは、`sh <このスキルの置き場>/scripts/install.sh` を流す。版を上げるときは `version` を書き換え、新旧の `browser-harness skill` を比べて、運用の節と 1〜4 に食い違う変更が無いかを見る。

関数の使い方は `browser-harness skill`（入れた版と一致する公式の手順書）を読む。この手順書の運用がそれより優先する。

## 1. 繋ぐ

daemon が無いと、最初の呼び出しで Brave が「リモート デバッグを許可しますか？」を出して待つ。呼び出しを裏で走らせ、確認が出たら押す。

```sh
(browser-harness > "$BH_TMP_DIR/$BH_OWNER-wait.log" 2>&1 <<'PY'
print(list_tabs())   # current_tab() は自分のタブが無いと空のタブを作るので使わない
PY
) &
pid=$!
while kill -0 $pid 2>/dev/null && ! grep -q 'Allow remote debugging' "$BH_TMP_DIR/$BH_OWNER-wait.log"; do sleep 0.25; done
grep -q 'Allow remote debugging' "$BH_TMP_DIR/$BH_OWNER-wait.log" && osascript "$BH_SCRIPTS/approve.applescript"
wait $pid; cat "$BH_TMP_DIR/$BH_OWNER-wait.log"
```

- `approve.applescript` が `ready` を返せば繋がる。`browser-harness mac-approve` は英語の表記しか探さず、日本語表示の Brave では押せない。
- 確認が出る瞬間は Brave が前に出る。daemon が生きている間は出ないので、daemon は止めずに作業をまたいで使い回す。並ぶエージェントとは `BH_OWNER` でタブが分かれる。
- `accessibility-required` は、このシェルを起動したアプリ（Monica など）にアクセシビリティの権限が無いということ。利用者に、システム設定のプライバシーとセキュリティにあるアクセシビリティで許可するよう頼む。
- 完了: 裏の呼び出しが終わり、`list_tabs()` が出る。

## 2. タブを開く

`new_tab(url)` は、最後にフォーカスされたプロファイルに開く。利用者が窓を触るたびに行き先が変わるので、プロファイルが大事な作業（ログインの状態、仕事のアカウント）は `open_in_profile` で開く。

```sh
browser-harness <<'PY'
import os; exec(open(os.environ["BH_SCRIPTS"] + "/prelude.py").read())
tid = open_in_profile("Profile 3", "https://example.com")   # 返る id を片付けまで持つ
PY
```

- プロファイルのディレクトリ名は `python3 -c 'import json,os;[print(k,v["name"]) for k,v in json.load(open(os.path.expanduser("~/Library/Application Support/BraveSoftware/Brave-Browser/Local State")))["profile"]["info_cache"].items()]'` で引く。
- `open_in_profile` は Brave を `--profile-directory` で起動してタブを開くので、1〜2 秒、Brave が前に出て、その窓の選択中のタブが切り替わる。関数が両方を元に戻す。1 つの作業ではタブを 1 枚開いて使い回す。
- 開いたタブは自分の current になり、以後の呼び出しでもそのまま使える。
- 開いていないプロファイルを `open_in_profile` で開くと、そのプロファイルの前回のタブが新しい窓に戻る。どのアカウントでログインしているかを調べるときは、開いているプロファイルから先に見て、勤め先のプロファイルは開かない。

## 3. 動かす

毎回、heredoc（`<<'PY'`）の先頭で `prelude.py` を読む。`prelude.py` がフォーカスの擬装を入れ、`click(selector, text)`・`center_of`・`set_input(selector, value)`・`shot(name)`・`open_in_profile` を足す。パスワードなどは `set_input` で入れる（欄に焦点を当てないので、パスワード管理の拡張機能の候補が出ない）。値はその 1 回の `browser-harness` の環境変数で渡し、出力に出さない。

- 擬装（`Emulation.setFocusEmulationEnabled`）が無いと、裏のタブの SPA は URL とタイトルだけ変わって画面が古いまま残る。
- 要素は DOM の `data-qa`・`aria-label`・`role` で探し、位置を取って `click_at_xy` で押す。ダイアログのボタンは `[role=dialog] button` に絞る。
- 文字は `cdp("Input.insertText", text=...)`、キーは `press_key("Enter")`。
- 証拠は `shot("名前")` で `$BH_TMP_DIR/<BH_OWNER>-名前.png` に残し、表示されるパスを `Read` で見る。
- `activate_tab` は、利用者が見たいと言ったときだけ使う。

## 4. 片付ける

```sh
browser-harness <<'PY'
close_tab("<open_in_profile が返した id>")
release_tabs()
PY
```

- 閉じるのは、自分が受け取った id のタブだけにする。`open_in_profile` のタブは仕組みの上では「借りた」扱いなので、`release_tabs` では閉じられず、持ち主に返されるだけになる。
- daemon は止めない。`--reload` で止めると、次の呼び出しで確認がまた出て Brave が前に出る。止めるのは `browser-harness --doctor` が daemon の死を示したときだけにする。
- 片付けが抜けて残ったタブは、`env.sh` の `BH_CLOSE_IDLE_TABS=1` により、30 分命令の無い持ち主の分を daemon が閉じる。
- 完了: `list_tabs()` に `owner` が `you` のタブが無く、`sh "$BH_SCRIPTS/snapshot.sh"` の窓ごとのタブの数と選択中のタブが、作業の前と同じ。

## 運用

- 送信・購入・削除・設定の変更は、利用者が頼んだ操作に限る。それ以外は読むだけにする。
- Cookie・保存されたパスワード・ストレージの値は読まない。ログインは、ページに出た入力欄で行う。
- ボタンを一覧で探すときは、目当てのものを script の中で選び、位置だけを出す。文字や `aria-label` は表示しない。コピー用のボタンのラベルに秘密を丸ごと入れる画面がある（Google Cloud の OAuth Client の作成直後のダイアログ）。
- 公式の手順書にある感想の送信（`feedback`・`report_issue`・`report_run`）、クラウドのブラウザ、キャプチャの自動解決、サイトごとの手順は使わない。外へ何も送らない。
- 前面を奪っていないかは、`sh "$BH_SCRIPTS/snapshot.sh"` で操作の前後を比べる。
