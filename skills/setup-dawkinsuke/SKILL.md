---
name: setup-dawkinsuke
description: この repo で dawkinsuke のスキルが使う設定（issue tracker・triage ラベル・ドメイン文書・pstack の model）を、repo の外の 1 つのフォルダーにまとめて作る。古い配置の移行と、設定の変更にも使う。
disable-model-invocation: true
---

設定は **設定フォルダー** `~/.claude/repo-local/<host>/<owner>/<repo>/` に置く。`<host>/<owner>/<repo>` は `git remote get-url origin` から読む（`git@github.com:acme/app.git` なら `github.com/acme/app`）。`origin` が無ければ、置き場が決まらないことを利用者に伝えて終える。

```
~/.claude/repo-local/<host>/<owner>/<repo>/
├── CLAUDE.md          private な指示、`## Agent skills` の節、`@pstack-models.md`
├── issue-tracker.md
├── triage-labels.md
├── domain.md
└── pstack-models.md
```

checkout に置くのは、commit しない `CLAUDE.local.md` と `.worktreeinclude` だけ。

## 1. 今の状態を調べる

- 設定フォルダーにあるファイル。
- 古い配置: `~/.claude/repo-local/<host>/<owner>/` の `<repo>.md` と、そこから `@` で読むモデル表（`<repo>.pstack-models.md` など）。repo の `docs/agents/*.md` と、`CLAUDE.md` か `AGENTS.md` の `## Agent skills` の節。
- `git worktree list` の全 checkout の `CLAUDE.local.md` と `.worktreeinclude`。
- repo の持ち主が利用者か。`<owner>` を `gh api user --jq .login` と比べる。
- `gh label list` と、`GLOSSARY.md`・`GLOSSARY-MAP.md`・`docs/adr/` の場所。
- 今の session で選べる model: `Agent` tool の `model` が受ける名前と、`ocx-` で始まる agent の種類。

**他人の repo**（持ち主が利用者でない repo）に commit 済みの `docs/agents/` と `## Agent skills` の節があれば、それを使い続ける。設定フォルダーには `CLAUDE.md` と `pstack-models.md` だけを作り、repo に commit されたファイルはそのまま残す。

## 2. まとめて 1 回で聞く

決まっていないことを 1 回の `AskUserQuestion` にまとめて聞く。各質問の先頭の選択肢は、今の設定があればその値、無ければ下の既定にする。調べて決まったものは聞かない。

- **issue tracker**: 既定は GitHub Issues。`origin` が GitHub で、変えたいと言われていなければ聞かない。ほかの tracker なら、操作の手順を利用者に書いてもらう。
- **triage ラベル**: 既定は役割と同じ名前の 5 つ。同じ意味の別名のラベルが repo にあるときだけ聞く。
- **ドメイン文書**: 既定は single-context。`GLOSSARY-MAP.md` か、複数の package を持つ monorepo の印があるときだけ聞く。
- **model**: 今の表のままか、[既定の表](pstack-models.md)か、役割ごとに変えるか。今の表に、選べない model や既定の表に無い役割の行があれば、それを質問の文に挙げ、直した案を先頭の選択肢にする。
- **default effort**: 既定は `session`。

## 3. 設定フォルダーに書く

古い配置のファイルは、中身を保って設定フォルダーへ移す。すでに設定フォルダーにあるファイルは、聞いて決まった所だけを直す。無いファイルは、次の雛形から作る。repo に commit 済みの設定を使い続ける他人の repo では、`pstack-models.md` だけを作る。

- `issue-tracker.md`: [issue-tracker-github.md](issue-tracker-github.md)。ほかの tracker なら、同じ見出しで利用者の手順を書く。
- `triage-labels.md`: [triage-labels.md](triage-labels.md)。issue tracker が GitHub なら、表のラベルのうち無いものを `gh label create` で作る。ほかの tracker なら、利用者の手順にあるやり方で作る。
- `domain.md`: [domain.md](domain.md)。
- `pstack-models.md`: [pstack-models.md](pstack-models.md)。書く model はどれも、手順 1 で選べると確かめたものにする。

`CLAUDE.md` は、`<repo>.md` の private な指示に次を足した形にする。モデル表の古い `@` の行は `@pstack-models.md` に置き換える。`<設定フォルダー>` は `~` から始まる path で書く。repo に commit 済みの設定を使い続ける他人の repo では、`## Agent skills` の節は repo の側にあるので、足すのは `@pstack-models.md` の行だけにする。

```markdown
## Agent skills

### Issue tracker

<issue の置き場を 1 行で>。See `<設定フォルダー>/issue-tracker.md`.

### Triage labels

<ラベルの決まりを 1 行で>。See `<設定フォルダー>/triage-labels.md`.

### Domain docs

<single-context か multi-context かと、文書の場所を 1 行で>。See `<設定フォルダー>/domain.md`.

@pstack-models.md
```

## 4. checkout からつなぐ

`git worktree list` の全 checkout に置く。古い path を指す worktree を残すと、そこで動く session の設定が切れる。

- `CLAUDE.local.md`: `@~/.claude/repo-local/<host>/<owner>/<repo>/CLAUDE.md` の 1 行だけ。指示の本文が書かれていたら、先に設定フォルダーの `CLAUDE.md` へ移す。
- `.worktreeinclude`: `CLAUDE.local.md` の行を持つ。

`git check-ignore CLAUDE.local.md .worktreeinclude` に出ないものは、`git rev-parse --git-path info/exclude` のファイルに足す。

## 5. 古い配置を消す

設定フォルダーに中身が移ったことを `diff` で確かめてから消す。

- `~/.claude/repo-local/` の `<repo>.md` と古いモデル表。
- 利用者の repo なら、`docs/agents/` の移したファイルと `## Agent skills` の節。ほかの文書に残る `docs/agents/` への参照も直す。commit するかは利用者に聞く。

## 6. 読み込まれることを確かめる

repo のルートで次を流し、答えに issue tracker の文書の path（設定フォルダーか、使い続ける `docs/agents/`）と `default effort` の値が出ることを見る。

```sh
claude -p 'ファイルを開かず、読み込み済みの指示だけから答えて。issue tracker の文書の path と、pstack の default effort の値は?' < /dev/null
```

出なければ、repo の外の `@` を読み込む許可がまだ無いことがある。利用者に、repo で `claude` を起動して許可を求める画面に答えるよう頼む。

完了条件: 上の 2 つが出て、`git status --short` に `CLAUDE.local.md` と `.worktreeinclude` が出ない。作ったもの、移したもの、消したものを利用者に伝える。
