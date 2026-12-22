---
upstream: plugins/pstack/skills/setup-pstack
own: []
---

# setup-pstack の fork

## 設定を setup-dawkinsuke に任せる

upstream は役割ごとの model を利用者に聞き、Claude Code の repo ごとの表を `.claude/pstack-models.md` に置いて commit させる。`SKILL.md` の本文を、自作の `setup-dawkinsuke` を呼ぶだけに変えた。matt の設定と一緒に 1 回で聞き、表を repo の外に置くため。スキルを除外しないのは、`poteto-mode` や `arena` などが本文で `/setup-pstack` を案内し、`poteto-help` などが `references/runtimes.md` と `copilot.md` を読むため。

## 手動専用にする

upstream は model が自分で呼べるようにしている。`disable-model-invocation: true` を付けた。中身が `setup-dawkinsuke` への案内だけになり、description を毎 session 読み込む負荷に見合わないため。
