---
upstream: skills/engineering/to-tickets
own: []
---

# to-tickets の fork

## model からも起動できるようにする

matt は `disable-model-invocation: true` と `agents/openai.yaml` の `policy` で手動専用にし、`description` も人向けの 1 行にしている。この 2 つを消し、`description` に起動条件を足して、model からも起動できるように変えた。普段の言葉で頼んでも、spec や計画が 1 つの context window に収まらないと agent が判断したときも、`/to-tickets` と打たずに分割へ進めるため。mod の `skill-chain` が無い環境でも、他のスキルから確実に呼べるようにするためでもある。
