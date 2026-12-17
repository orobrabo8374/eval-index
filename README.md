# eval-index

Small index generator for local evaluation reports. It reads a CSV export and writes a plain HTML page that links each report by path, so results can be opened from one place.

## What it does

- reads `reports_csv` from `eval-index.toml`
- skips the CSV header and blank lines
- writes a single HTML file to `output_html`
- keeps the newest-first order from the CSV as-is
- escapes names, scores, dates, and paths before rendering
- supports `--limit` and `--dry-run` for quick checks
- creates the output directory when it is missing

## Usage

Clone and run:

```sh
git clone https://github.com/orobrabo8374/eval-index.git
cd eval-index
bin/eval-index
```

Default config:

```toml
title = "Local eval reports"
reports_csv = "reports/index.csv"
output_html = "reports/index.html"
max_entries = 50
```

CSV columns are `name,score,date,path`. Paths are relative to the generated page or absolute URLs; the script does not copy report files.

## Caveats

- Simple comma-separated rows only; quoted commas are not parsed.
- Missing CSV files stop the run with a short error.
- The HTML is intentionally plain and has no JavaScript.
- `--dry-run` prints the resolved settings without writing a file.

## Tests

```sh
tests/run.sh
```
