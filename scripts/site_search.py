"""Search and navigation for the chapter pages and the full text."""
import json


SIDE_JS_TEMPLATE = """<script src="pagefind-@V@/pagefind-ui.js" onerror="void 0"></script>
<script>
(function () {
  var b = document.body;
  var btn = document.querySelector('.menu-btn');
  if (btn) btn.addEventListener('click', function () { b.classList.toggle('nav-open'); });
  var scrim = document.querySelector('.scrim');
  if (scrim) scrim.addEventListener('click', function () { b.classList.remove('nav-open'); });
  var cur = document.querySelector('#sidebar [aria-current="page"]');
  var side = document.getElementById('sidebar') || document.querySelector('.start');
  var sc = document.querySelector('.toc-scroll');
  if (sc && cur && cur.closest('.toc-list')) sc.scrollTop = Math.max(0, cur.offsetTop - sc.clientHeight / 3);
  if (window.PagefindUI) {
    new PagefindUI({ element: '#search', @PROCESS@ mergeIndex: [{ bundlePath: new URL('pagefind-@LANG@-@V@/', document.baseURI).pathname, language: '@LANG@' }], showImages: false, showSubResults: true, resetStyles: false,
      translations: { placeholder: 'Поиск', clear_search: 'Очистить', load_more: 'Ещё результаты',
        search_label: 'Поиск по книге', filters_label: 'Фильтры', zero_results: 'Ничего не найдено: [SEARCH_TERM]',
        many_results: '[COUNT] результатов: [SEARCH_TERM]', one_result: '[COUNT] результат: [SEARCH_TERM]',
        alt_search: 'Ничего не найдено по [SEARCH_TERM]. Показаны результаты по [DIFFERENT_TERM]',
        search_suggestion: 'Ничего не найдено по [SEARCH_TERM]. Попробуйте:', searching: 'Ищу [SEARCH_TERM]…' } });
    var inp = document.querySelector('#search input');
    if (inp && side) {
      var upd = function () { side.classList.toggle('searching', inp.value.trim() !== ''); };
      inp.addEventListener('input', upd);
      /* the clear button empties the field without an input event */
      document.getElementById('search').addEventListener('click', function () { setTimeout(upd, 0); });
    }
  } else {
    var s = document.getElementById('search'); if (s) s.remove();
  }
})();
</script>"""


def section_search(asset_version: str, language: str) -> str:
    return SIDE_JS_TEMPLATE.replace("@PROCESS@ ", "").replace("@V@", asset_version).replace("@LANG@", language)


def full_text_search(asset_version: str, language: str, page_ids: dict[str, str]) -> str:
    """Search on all.html: results jump inside this page instead of to section pages."""
    proc = ("processResult: function (r) { var m = %s; "
            "function fix(u) { var url = new URL(u, document.baseURI), p = url.pathname.split('/').pop(); "
            "return 'all.html#' + (url.hash.slice(1) || m[p] || ''); } "
            "r.url = fix(r.url); (r.sub_results || []).forEach(function (x) { x.url = fix(x.url); }); return r; }," % json.dumps(page_ids, ensure_ascii=False))
    collapse = """<script>
(function () {
  var box = document.querySelector('.all-search');
  if (!box || !window.PagefindUI) return;
  var pane = box.querySelector('#search'), saved = 0;
  /* a click on the page (or on a result) hides the results; the text stays, and a click in the field brings them back where they were scrolled to */
  function hide() { if (!box.classList.contains('collapsed')) { saved = pane.scrollTop; box.classList.add('collapsed'); } }
  function show(keep) {
    box.classList.remove('collapsed');
    pane.scrollTop = keep ? saved : 0;
  }
  document.addEventListener('click', function (e) {
    var link = e.target.closest && e.target.closest('.pagefind-ui__result-link');
    if (!box.contains(e.target) || link) hide();
    else if (e.target.closest('.pagefind-ui__search-clear')) {
      saved = 0;
      show(false);
      pane.scrollTop = 0;
    }
  });
  function reopen(e) {
    if (e.target.matches('input') && box.classList.contains('collapsed')) show(true);
  }
  box.addEventListener('focusin', reopen);
  box.addEventListener('click', reopen);
  box.addEventListener('input', function () { show(false); });
})();
</script>"""
    return SIDE_JS_TEMPLATE.replace("@PROCESS@", proc).replace("@V@", asset_version).replace("@LANG@", language) + "\n" + collapse
