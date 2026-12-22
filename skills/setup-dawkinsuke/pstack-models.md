# pstack model configuration

This project's sheet. In this repository it replaces the user's pstack-models.md; ignore that sheet's lines.

pstack のスキルが役割ごとに使う model。行を消すと、その役割はスキルの既定に戻る。`inherit-parent` と `auto` は親の session の model で走らせる（`Agent` の `model` を省く）。並びの値は 1 つにつき subagent が 1 つ走る。値の `@<level>`（low・medium・high・xhigh・max）はその subagent の effort になり、付いていない値は `default effort` に従う。`session` は親の session の effort のまま走らせる。

`ocx-` で始まる値は `model` ではなく agent の種類の名前。`subagent_type` にその値を渡し、`model` は省く。スキルが本来使う `subagent_type` の system prompt は付かないので、その指示（`dawkinsuke:poteto-agent` なら `poteto-mode` スキル）を先に全文読むよう prompt に書く。model family は GPT として数える。effort は届かないことがある。

feature, refactoring: sonnet
bug-fix: opus
perf-issue: opus
hillclimb: opus
judgment and prose: opus
strongest judgment: fable
arena runners: opus, fable, sonnet, haiku
arena cross-judge pool: opus, fable, sonnet, haiku
swarm workers: opus
interrogate reviewers: opus, fable, sonnet, haiku
thermos reviewers: opus
no-comments reviewer: opus

default effort: session
