#!/bin/sh
# browser-harness を版を固定して入れ、PATH の browser-harness をこのスキルの env.sh に繋ぐ。何度流しても同じ状態になる。
set -eu
version=0.1.15
scripts=$(cd "$(dirname "$0")" && pwd)
state="$HOME/.browser-harness"
bin="$HOME/.local/bin/browser-harness"

mkdir -p "$state/home" "$(dirname "$bin")"
[ -x "$state/.venv/bin/python" ] || uv venv --python 3.12 "$state/.venv"
# shortcut: 固定するのは browser-harness だけで、依存の版は解決のたびに変わりうる。壊れたら lockfile に移す
uv pip install --quiet --python "$state/.venv/bin/python" "browser-harness==$version"

cat > "$bin" <<WRAP
#!/bin/zsh
source "$scripts/env.sh"
exec "$state/.venv/bin/browser-harness" "\$@"
WRAP
chmod +x "$bin"
"$bin" --version
