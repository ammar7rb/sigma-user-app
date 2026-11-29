# Usage: python tool/gen_sigma_font.py <site>/resources/themes/theme_sigma_care/public/assets/care/fonts <tmp dir> assets/fonts/care
# Merges the website IBM Plex Sans Arabic woff2 subsets (arabic + latin) into one TTF per weight. Needs: pip install fonttools brotli
import sys, os
from fontTools.ttLib import TTFont
from fontTools.merge import Merger
src, tmp, out = sys.argv[1:4]
for w in (400, 500, 600, 700):
    parts = []
    for sub in ('arabic', 'latin'):
        f = TTFont(os.path.join(src, f'ibm-plex-sans-arabic-{sub}-{w}-normal.woff2'))
        f.flavor = None
        p = os.path.join(tmp, f'{sub}-{w}.ttf'); f.save(p); parts.append(p)
    merged = Merger().merge(parts)
    dst = os.path.join(out, f'IBMPlexSansArabic-{w}.ttf'); merged.save(dst)
    print(dst, os.path.getsize(dst), len(merged.getGlyphOrder()))
