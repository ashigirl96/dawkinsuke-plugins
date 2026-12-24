---
upstream: skills/engineering/to-spec
own: []
---

# to-spec の fork

## model からも起動できるようにする

matt は `disable-model-invocation: true` と `agents/openai.yaml` の `policy` で手動専用にし、`description` も人向けの 1 行にしている。この 2 つを消し、`description` に起動条件を足して、model からも起動できるように変えた。普段の言葉で頼んでも、作るものの設計が会話で固まったと agent が判断したときも、`/to-spec` と打たずに起票へ進めるため。mod の `skill-chain` が無い環境でも、他のスキルから確実に呼べるようにするためでもある。
