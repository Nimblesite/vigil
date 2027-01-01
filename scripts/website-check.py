#!/usr/bin/env python3
"""[WEBSITE-GUIDANCE] Check built local links, fragments, headings and CSS budget."""
from html.parser import HTMLParser
from pathlib import Path
import re
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1] / 'website'


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.links, self.ids, self.headings = [], set(), 0
        self.feed(path.read_text())

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        self.headings += tag == 'h1'
        if 'id' in attrs:
            self.ids.add(attrs['id'])
        self.links.extend(attrs[key] for key in ('href', 'src', 'poster') if key in attrs)


def target_of(page, address):
    path = unquote(address.path)
    target = ROOT / '_site' / path.lstrip('/') if path.startswith('/') else page.parent / path
    if not path:
        return page
    return target / 'index.html' if target.is_dir() else target


def check_links(page, parsed, pages):
    for link in parsed.links:
        address = urlsplit(link)
        if address.scheme or address.netloc:
            continue
        target = target_of(page, address)
        assert target.exists(), f'{page}: missing {link}'
        if address.fragment and target in pages:
            assert unquote(address.fragment) in pages[target].ids, f'{page}: missing fragment {link}'


def check_app_guides():
    pattern = r'Guidebook::help \("[^"]+", "([^"]+)"\)'
    guides = set()
    for source in (ROOT.parent / 'src/osprey/src').glob('*.ospml'):
        guides.update(re.findall(pattern, source.read_text()))
    assert guides, 'No contextual application documentation links'
    for guide in guides:
        assert (ROOT / 'src/docs' / f'{guide}.md').exists(), f'Missing app guide: {guide}'


def main():
    pages = {path: Page(path) for path in (ROOT / '_site').rglob('*.html')}
    assert pages, 'Build the website before checking it'
    for path, parsed in pages.items():
        assert parsed.headings == 1, f'{path}: expected one H1'
        check_links(path, parsed, pages)
    assert (ROOT / 'src/assets/site.css').stat().st_size <= 2000, 'CSS exceeds existing budget'
    for guide in ('coverage', 'warnings', 'workflows'):
        assert ROOT / '_site/docs' / guide / 'index.html' in pages
    check_app_guides()
    print(f'{len(pages)} pages: links, fragments, headings, guides and CSS budget pass')


if __name__ == '__main__':
    main()
