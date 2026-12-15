# fibonacci.typ を template.html に埋め込み，2 種類の index.html を作る
#   docs/index.html  … GitHub Pages 用（PDF などは同じフォルダから直接ダウンロード）
#   site/index.html  … claude.ai 公開用（GitHub Pages 上のファイルへリンク）
import shutil
from pathlib import Path
here = Path(__file__).parent
root = here.parent
docs = root / 'docs'
docs.mkdir(exist_ok=True)
src = (root / 'fibonacci.typ').read_text(encoding='utf-8')
assert '</script' not in src.lower()
tpl = (here / 'template.html').read_text(encoding='utf-8').replace('__SOURCE__', '\n' + src)
PAGES = 'https://shimizudan.github.io/typst-fibonacci/'
(docs / 'index.html').write_text(tpl.replace('__BASE__', '').replace('__DL__', ' download'), encoding='utf-8')
(here / 'index.html').write_text(tpl.replace('__BASE__', PAGES).replace('__DL__', ''), encoding='utf-8')
for f in ['fibonacci.pdf', 'fibonacci.typ']:
    shutil.copy(root / f, docs / f)
for img in here.glob('*.png'):
    shutil.copy(img, docs / img.name)
(docs / '.nojekyll').touch()
print('built docs/ and site/index.html from', len(src.splitlines()), 'lines')
