#!/usr/bin/env bash
# Builds the standalone index.html (full HTML document) from app.html
cd "$(dirname "$0")"
{ echo '<!doctype html>'; echo '<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">'; sed -n '1,/^<\/style>/p' app.html; echo '</head><body>'; sed '1,/^<\/style>/d' app.html; echo '</body></html>'; } > index.html
