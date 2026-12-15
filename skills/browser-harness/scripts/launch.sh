#!/bin/sh
# エージェント専用の Brave を、動いていなければ裏で起動する。何度流しても同じ状態になる。
set -eu
. "$(dirname "$0")/env.sh"
up() { curl -s -m 1 "$BU_CDP_URL/json/version" >/dev/null; }
up && exit 0

front=$(lsappinfo info -only name "$(lsappinfo front)" | cut -d'"' -f2)
mkdir -p "$BH_AGENT_PROFILE"
# 普段のデータの置き場では Chrome 136 以降 --remote-debugging-port が効かないので、専用の置き場で別の Brave として起動する
open -gna "Brave Browser" --args --user-data-dir="$BH_AGENT_PROFILE" \
  --remote-debugging-port="${BU_CDP_URL##*:}" --remote-debugging-address=127.0.0.1 \
  --no-first-run --no-default-browser-check
i=0
until up; do
  i=$((i + 1)); [ $i -gt 60 ] && { echo "launch.sh: エージェント専用の Brave が ${BU_CDP_URL} で応えない" >&2; exit 1; }
  sleep 0.25
done

# 新しい窓を開くので Brave が前に出る。元の前面のアプリに戻り切るまで待つ
if [ -n "$front" ] && [ "$front" != "Brave Browser" ]; then
  i=0
  while [ "$(lsappinfo info -only name "$(lsappinfo front)" | cut -d'"' -f2)" != "$front" ] && [ $i -lt 10 ]; do
    open -a "$front"; sleep 0.2; i=$((i + 1))
  done
fi
echo "launch.sh: エージェント専用の Brave を起動した（${BU_CDP_URL}）"
