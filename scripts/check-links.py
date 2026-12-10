"""Check every internal link in the rendered book (_book/): the page must
exist and, where the link names an anchor, the page must have that id.

Usage, from the book's root folder, after `quarto render`:
    python scripts/check-links.py [page-pattern]

Prints each broken link with the page it is on, and exits 1 if there are
any. Links to other sites are not checked.
"""
import os
import re
import sys
from html.parser import HTMLParser
from urllib.parse import unquote, urlsplit

BOOK = "_book"


class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids, self.links = set(), []

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.add(a["id"])
        if tag == "a" and a.get("href"):
            self.links.append(a["href"])


pages = {}
for root, _, files in os.walk(BOOK):
    for f in files:
        if f.endswith(".html"):
            path = os.path.normpath(os.path.join(root, f))
            p = Page()
            with open(path, encoding="utf-8") as fh:
                p.feed(fh.read())
            pages[path] = p

only = sys.argv[1] if len(sys.argv) > 1 else ""
broken = 0
for path, page in sorted(pages.items()):
    if only and only not in path:
        continue
    for href in page.links:
        u = urlsplit(href)
        if u.scheme or u.netloc or href.startswith(("mailto:", "javascript:")):
            continue
        target = path if not u.path else os.path.normpath(
            os.path.join(os.path.dirname(path), unquote(u.path)))
        if os.path.isdir(target):
            target = os.path.join(target, "index.html")
        if not target.endswith(".html"):
            if not os.path.exists(target):
                print(f"{path}: missing file {href}")
                broken += 1
            continue
        if target not in pages:
            print(f"{path}: missing page {href}")
            broken += 1
        elif u.fragment and unquote(u.fragment) not in pages[target].ids:
            print(f"{path}: missing anchor {href}")
            broken += 1

print(f"{broken} broken internal links in {len(pages)} pages")
sys.exit(1 if broken else 0)
