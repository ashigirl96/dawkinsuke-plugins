---
upstream: skills/engineering/setup-matt-pocock-skills
own: []
---

# setup-matt-pocock-skills の fork

## 設定を setup-dawkinsuke に任せる

matt は issue tracker・triage label・domain doc の設定を利用者に聞き、repo の `docs/agents/*.md` と `CLAUDE.md` の `## Agent skills` の節に書く。`SKILL.md` の本文を、自作の `setup-dawkinsuke` を呼ぶだけに変えた。pstack の設定と一緒に 1 回で聞き、repo で管理する `CLAUDE.md` を書き換えずに済ませるため。スキルを除外しないのは、`triage` や `to-spec` などが本文で `/setup-matt-pocock-skills` を案内しているため。雛形の `*.md` は使わないが、消すと違いが増えるだけなので upstream のまま置く。
