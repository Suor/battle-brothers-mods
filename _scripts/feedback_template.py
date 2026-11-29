"""Rebuilds ~/.claude/skills/report-dialog/template.html from feedback_report.py: sample items, monolingual. Run after changing the page code."""
import re, sys
sys.path.insert(0, '/home/suor/projects/bbm/mods/_scripts')
import feedback_report as fr
src = lambda u: [{"url": u, "who": "someone", "date": "2026-11-17"}]
items = [
 {"id": "EX-S1", "mod": "Раздел", "kind": "suggestion", "status": "open", "title": "Открытый пункт",
  "details": "Что просят, в 2–4 предложениях.", "status_note": "Почему открыт.", "quote": "Слова пользователя.", "sources": src("https://example.com/1")},
 {"id": "EX-S2", "mod": "Раздел", "kind": "suggestion", "status": "fixed", "unreleased": True, "title": "Сделанный пункт",
  "details": "Снимки — в поле shots пункта, пути относительно отчёта.", "status_note": "Исправлено в рабочем дереве.", "sources": src("https://example.com/2")},
 {"id": "EX-S3", "mod": "Другой раздел", "kind": "suggestion", "status": "watching", "title": "Пункт под наблюдением",
  "details": "Ждём больше отзывов.", "status_note": "", "sources": src("https://example.com/3")},
]
s = fr.suggestions_page(items, open(fr.BUGS_REPORT).read())
def sub(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)
s = re.sub(r' data-en(-title)?="[^"]*"', '', s)
sub('<div class="seg lang" id="lang"><button data-lang="en">en</button><button data-lang="ru">ru</button></div>', '')
sub('<span>Моды hackflow · Nexus + Discord</span>', '<span>Проект · дата</span>')
s = s.replace('Предложения по модам', 'Отчёт с диалогами')
s = re.sub(r'<p class="lede">.*?</p>', '<p class="lede">О чём отчёт и откуда данные, одним-двумя предложениями.</p>', s, flags=re.S)
sub('<header style="display:grid;gap:12px">', '''<!-- TEMPLATE: copy this file; replace the header texts and the items in <section>, keep the styles and scripts.
     A bilingual report puts English in data-en (data-en-title for titles) and adds an en/ru #lang switch. -->
<header style="display:grid;gap:12px">''')
sub('<section id="suggestions">', '''<!-- Items: a card (article.mod, its h3 names it for the ↑/↓ order) holds li[id=<stable item id>] > details >
     summary > b (the id) + a div; the details' .more > .entry gets the note box appended.
     Every .entry gets a note box keyed by its own .eid, else by its details' summary > b.
     The bar under the h3 is .bar > i.p (done %) + i.f (open %). -->
<section id="suggestions">''')
open('/home/suor/.claude/skills/report-dialog/template.html', 'w').write(s)
