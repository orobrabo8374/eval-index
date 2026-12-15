#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

mkdir -p "$tmp_dir/reports"
cat > "$tmp_dir/reports/index.csv" <<'CSV'
name,score,date,path
alpha run,0.91,2025-01-02,alpha/report.html
beta run,0.72,2025-01-03,beta/report.html
CSV

cat > "$tmp_dir/eval-index.toml" <<'TOML'
title = "Test reports"
reports_csv = "reports/index.csv"
output_html = "reports/index.html"
max_entries = 10
TOML

"$ROOT_DIR/bin/eval-index" --config "$tmp_dir/eval-index.toml" >/dev/null

grep -q '<title>Test reports</title>' "$tmp_dir/reports/index.html"
grep -q 'alpha run' "$tmp_dir/reports/index.html"
grep -q 'beta/report.html' "$tmp_dir/reports/index.html"
grep -q '2 entries' "$tmp_dir/reports/index.html"
