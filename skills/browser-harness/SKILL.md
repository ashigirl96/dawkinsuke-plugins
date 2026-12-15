---
name: browser-harness
description: エージェント専用の Brave（利用者がログインしておいたもの）を browser-harness で裏のタブから操作する。Web ページを開く・クリックする・入力する・読む・画面を写す、ログインが要るページを使うときに使う。公開ページを読むだけなら curl か WebFetch で足りる。
---

# browser-harness

利用者が普段使う Brave とは別に、専用のデータの置き場（`~/.browser-harness/brave-agent`）で起動した Brave に CDP で繋ぎ、その中の自分のタブだけを操作する。利用者の Brave と前面のアプリには触れない。script はこのスキルの `scripts/` に、browser-harness 本体・daemon の状態・専用の Brave のデータは `~/.browser-harness` にある。

Bash の呼び出しは毎回新しい shell なので、どの呼び出しも先頭で次を流す。

```sh
source <このスキルの置き場>/scripts/env.sh   # BH_SCRIPTS と BH_HOME を置き、繋ぎ先を専用の Brave にし、BH_OWNER（自分のタブの持ち主）をセッションごとの名前にし、利用記録・感想の送信・更新の確認・録画を止める
```

サブエージェントは親とセッション ID が同じなので、`env.sh` のあとに `export BH_OWNER="$BH_OWNER-<役目>"` を足して親と分ける。

`browser-harness` が無いか `--version` が `scripts/install.sh` の `version` と違うときは、`sh <このスキルの置き場>/scripts/install.sh` を流す。版を上げるときは `version` を書き換え、新旧の `browser-harness skill` を比べて、運用の節と 1〜4 に食い違う変更が無いかを見る。

関数の使い方は `browser-harness skill`（入れた版と一致する公式の手順書）を読む。この手順書の運用がそれより優先する。

## 1. 起動して繋ぐ

```sh
sh "$BH_SCRIPTS/launch.sh"   # 専用の Brave が動いていなければ裏で起動する
```

- 専用の Brave は `127.0.0.1:9333` で CDP を受ける。普段の Brave に繋ぐときの「リモート デバッグを許可しますか？」は出ない。
- 起動したときだけ、新しい窓を開くので Brave が一瞬前に出る。`launch.sh` が元の前面のアプリに戻す。
- 専用の Brave と daemon は、止めずに作業をまたいで使い回す。並ぶエージェントとは `BH_OWNER` でタブが分かれる。
- 完了: `browser-harness <<< 'print(list_tabs())'` が一覧を出す。

## 2. タブを開く

```sh
browser-harness <<'PY'
import os; exec(open(os.environ["BH_SCRIPTS"] + "/prelude.py").read())
tid = new_tab("https://example.com")   # 返る id を片付けまで持つ
PY
```

- `new_tab` は裏のタブを開き、Brave を前に出さない。開いたタブは自分の current になり、以後の呼び出しでもそのまま使える。1 つの作業ではタブを 1 枚開いて使い回す。
- ログインの画面が出たら、利用者に、専用の Brave の窓でそのサービスにログインするよう頼む。ログインは専用の置き場に残る。利用者の普段の Brave のログインは、ここには無い。

## 3. 動かす

毎回、heredoc（`<<'PY'`）の先頭で `prelude.py` を読む。`prelude.py` がフォーカスの擬装を入れ、`click(selector, text)`・`center_of`・`set_input(selector, value)`・`shot(name)` を足し、`new_tab` が開いたタブにも擬装を入れる。パスワードなどは `set_input` で入れる（欄に焦点を当てないので、パスワード管理の拡張機能の候補が出ない）。値はその 1 回の `browser-harness` の環境変数で渡し、出力に出さない。

- 擬装（`Emulation.setFocusEmulationEnabled`）が無いと、裏のタブの SPA は URL とタイトルだけ変わって画面が古いまま残る。
- 要素は DOM の `data-qa`・`aria-label`・`role` で探し、位置を取って `click_at_xy` で押す。ダイアログのボタンは `[role=dialog] button` に絞る。
- 文字は `cdp("Input.insertText", text=...)`、キーは `press_key("Enter")`。
- 証拠は `shot("名前")` で `$BH_TMP_DIR/<BH_OWNER>-名前.png` に残し、表示されるパスを `Read` で見る。
- `activate_tab` は、利用者が見たいと言ったときだけ使う。

## 4. 片付ける

```sh
browser-harness <<'PY'
close_tab("<new_tab が返した id>")
release_tabs()
PY
```

- 閉じるのは、自分が受け取った id のタブだけにする。
- 専用の Brave と daemon は止めない。止めるのは `browser-harness --doctor` が daemon の死を示したときだけにする。
- 片付けが抜けて残ったタブは、`env.sh` の `BH_CLOSE_IDLE_TABS=1` により、30 分命令の無い持ち主の分を daemon が閉じる。
- 完了: `list_tabs()` に `owner` が `you` のタブが無い。

## 運用

- 送信・購入・削除・設定の変更は、利用者が頼んだ操作に限る。それ以外は読むだけにする。
- Cookie・保存されたパスワード・ストレージの値は読まない。ログインは、ページに出た入力欄で行う。
- ボタンを一覧で探すときは、目当てのものを script の中で選び、位置だけを出す。文字や `aria-label` は表示しない。コピー用のボタンのラベルに秘密を丸ごと入れる画面がある（Google Cloud の OAuth Client の作成直後のダイアログ）。
- 公式の手順書にある感想の送信（`feedback`・`report_issue`・`report_run`）、クラウドのブラウザ、キャプチャの自動解決、サイトごとの手順は使わない。外へ何も送らない。
- 利用者が普段使う Brave には繋がない。`BU_NAME` と `BU_CDP_URL` を外すと、既定の daemon が普段の Brave に繋ぎ、許可の確認と操作中の帯を出す。
