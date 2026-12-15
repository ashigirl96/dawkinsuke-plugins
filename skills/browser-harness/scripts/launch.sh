#!/bin/sh
# エージェント専用の Brave を、動いていなければ裏で起動する。何度流しても同じ状態になる。
set -eu
. "$(dirname "$0")/env.sh"
port=${BU_CDP_URL##*:}
mkdir -p "$BH_AGENT_PROFILE" && chmod 700 "$BH_AGENT_PROFILE"
up() { curl -sf -m 1 "$BU_CDP_URL/json/version" >/dev/null; }
# CDP に認証は無く、先にこの番号を取った process を専用の Brave と思うとパスワードまで渡すので、待ち受けの主を確かめる
ours() {
  pid=$(lsof -nP -t -iTCP:"$port" -sTCP:LISTEN 2>/dev/null | head -1)
  [ -n "$pid" ] && [ "$(ps -o uid= -p "$pid" | tr -d ' ')" = "$(id -u)" ] &&
    ps -o command= -p "$pid" | grep -qF -- "--user-data-dir=$BH_AGENT_PROFILE"
}
if up; then
  ours && exit 0
  echo "launch.sh: ${port} 番で応えているのは専用の Brave ではない。繋がずに止める" >&2
  exit 1
fi

front=$(lsappinfo info -only name "$(lsappinfo front)" | cut -d'"' -f2)
# 普段のデータの置き場では Chrome 136 以降 --remote-debugging-port が効かないので、専用の置き場で別の Brave として起動する
open -gna "Brave Browser" --args --user-data-dir="$BH_AGENT_PROFILE" \
  --remote-debugging-port="$port" --remote-debugging-address=127.0.0.1 \
  --no-first-run --no-default-browser-check
i=0
until up && ours; do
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
