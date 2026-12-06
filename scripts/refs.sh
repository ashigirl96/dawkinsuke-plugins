# repo のルートで `.` で読み込む。

# fence の中の path は使う側の repo の例なので見ない。
prose() {
	awk '/^[[:space:]]*(```|~~~)/ { fence = !fence; next } !fence' "$1"
}

file_refs() {
	# `<name>` を含む path と `url` は、本文の書式見本なので数えない。
	prose "$1" | grep -oE '\]\([^)]+\)' | sed 's/^](//; s/)$//; s/ .*//; s/#.*//' | grep -vE '^$|^[a-z]+:|^/|<|^url$' || true
	# `./` で始まる path は作業ディレクトリを指すので、隣のスキルへの `../` だけを見る。スキル名は `.` で始まらないので、`../.claude` は別の道具の設定の例。
	prose "$1" | grep -oE '`\.\./[^` ]+`' | tr -d '`' | grep -v '<' | grep -vE '^\.\./\.[^./]' || true
}

skill_refs() {
	# ユーザーに打たせる名前は `/dawkinsuke:<name>` と plugin 名が付く。
	prose "$1" | sed 's|/dawkinsuke:|/|g' | grep -oE '(^|[^A-Za-z0-9_./-])/[a-z0-9][a-z0-9-]*' | sed 's|.*/||' || true
	# ハイフンの無い 1 語の太字は強調（**how**）と区別できないので、後ろに skill があるときだけ数える。
	prose "$1" | grep -oE '(`[a-z0-9-]+`|\*\*[a-z0-9-]+\*\*)( skill)?' | grep -vE '^\*\*[a-z0-9]+\*\*$' | sed 's/[`*]//g; s/ skill$//' || true
}

# ADR.md は fork の経緯の記録で、スキルの実行中には読まれない。node_modules は script の依存で、スキルの文書ではない。
skill_docs() {
	find -L "$1" -name node_modules -prune -o -name '*.md' ! -name ADR.md -print | sort
}

# ファイル $1 からの参照 $2 が指す path。Claude は symlink 側の path を base directory として受け取るので、.. は cd で文字列として畳む。
resolve_ref() {
	ref_dir=$(cd "$(dirname "$1")" && cd "$(dirname "$2")" 2>/dev/null && pwd) && [ -e "$ref_dir/$(basename "$2")" ] && echo "$ref_dir/$(basename "$2")"
}
