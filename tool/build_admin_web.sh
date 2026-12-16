#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

# Keep the mobile web build and its Maps scripts separate from the admin bundle.
"${FLUTTER_BIN:-flutter}" build web --target lib/main_admin.dart --output build/admin "$@"
python3 - <<'PY'
from html.parser import HTMLParser
from html import escape
from pathlib import Path

class BaseParser(HTMLParser):
    href = None
    def handle_starttag(self, tag, attrs):
        if tag == 'base':
            self.href = dict(attrs).get('href')

index = Path('build/admin/index.html')
parser = BaseParser()
parser.feed(index.read_text(encoding='utf-8'))
if parser.href is None:
    raise SystemExit('Flutter output is missing its base href')
template = Path('web/admin_index.html').read_text(encoding='utf-8')
index.write_text(template.replace('__APROP_ADMIN_BASE__', escape(parser.href, quote=True)), encoding='utf-8')
PY

# Local model and runtime belong only to the admin build (never the mobile app).
mkdir -p build/admin/admin_image_scan
cp tool/admin_image_scan/dist/* build/admin/admin_image_scan/
