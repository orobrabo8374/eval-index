#!/usr/bin/env bash
# shellcheck shell=bash

html_escape() {
  printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' -e "s/'/\&#39;/g"
}

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

config_value() {
  local file="$1"
  local key="$2"
  local line
  line="$(grep -E -m 1 "^[[:space:]]*${key}[[:space:]]*=" "$file" || true)"
  [ -n "$line" ] || return 0
  printf '%s\n' "$line" | cut -d= -f2- | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/^"//; s/"$//'
}

render_index() {
  local title="$1"
  local csv_path="$2"
  local output_path="$3"
  local limit="$4"
  local output_dir
  local tmp_file
  local count=0
  local name score date path
  local escaped_title escaped_name escaped_score escaped_date escaped_path

  output_dir="$(dirname "$output_path")"
  mkdir -p "$output_dir"
  tmp_file="$(mktemp "${TMPDIR:-/tmp}/eval-index.XXXXXX")"

  escaped_title="$(html_escape "$title")"

  {
    cat <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
HTML
    printf '<title>%s</title>\n' "$escaped_title"
    cat <<'HTML'
<style>
body{font-family:system-ui,sans-serif;margin:2rem;line-height:1.5}
table{border-collapse:collapse;width:100%}
th,td{border-bottom:1px solid #ddd;padding:.4rem .6rem;text-align:left}
.count{color:#555}
</style>
</head>
<body>
<main>
HTML
    printf '<h1>%s</h1>\n' "$escaped_title"
    cat <<'HTML'
<table>
<thead><tr><th>Report</th><th>Score</th><th>Date</th></tr></thead>
<tbody>
HTML

    while IFS=, read -r name score date path || [ -n "${name:-}" ]; do
      name="$(trim "$name")"
      [ -n "$name" ] || continue
      [ "$name" = "name" ] && continue
      if [ "$count" -ge "$limit" ]; then
        break
      fi
      count=$((count + 1))
      escaped_name="$(html_escape "$name")"
      escaped_score="$(html_escape "$score")"
      escaped_date="$(html_escape "$date")"
      escaped_path="$(html_escape "$path")"
      printf '<tr><td><a href="%s">%s</a></td><td>%s</td><td>%s</td></tr>\n' "$escaped_path" "$escaped_name" "$escaped_score" "$escaped_date"
    done < "$csv_path"

    cat <<'HTML'
</tbody>
</table>
HTML
    printf '<p class="count">%s entries</p>\n' "$count"
    cat <<'HTML'
</main>
</body>
</html>
HTML
  } > "$tmp_file"

  mv "$tmp_file" "$output_path"
}
