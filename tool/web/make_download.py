#!/usr/bin/env python3
"""Собрать страницу stowa.work/download на семи языках.

Английская — web/download/index.html (адрес /download), остальные —
web/download/<язык>/index.html (адреса /download/ru/ и т. д.): у каждого языка свой адрес
и свой текст прямо в HTML, поэтому поисковик видит русскую страницу со словом «стова»,
а не английскую, которую потом переводит скрипт.

Дизайн — направление А макета «Stowa — страница stowa.work/download» (артефакт), одобрен
08.12.2026: строка, в которой печатаются примеры и которую можно попробовать, доска
стикеров, как на главной приложения, телефон и компьютер, что умеет Stowa, где скачать.
Тема одна, тёмный графит приложения: стикеры в цвет папок нарисованы под него.

Тексты — tool/web/download_texts.py. Картинки — web/download/img/ (снимки iPhone из
ios-store-screenshots.yml и кадр компьютера из tool/preview/ipad_store_preview_test.dart
с STORE_DEVICE=tablet). Ссылки на сборки страница читает из /downloads.json.

Запуск: python3 tool/web/make_download.py
"""

import html
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from download_texts import LANGUAGES, LANGUAGE_NAMES, TEXTS  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'web' / 'download'
SITE = 'https://stowa.work'

# знак из design/logo/master/S_logo_master.svg: фигура и её копия, повёрнутая на 180°
HALF = ('M921,716 L913,694 L904,678 L897,668 L879,648 L866,637 L850,626 L823,612 L794,602 L790,602 L776,598 L764,597 L763,596 L739,595 L738,594 L721,594 L720,593 L721,591 L726,589 L728,587 L735,584 L760,569 L771,564 L773,562 L782,558 L784,556 L793,552 L808,543 L806,543 L801,546 L783,552 L780,554 L778,554 L775,556 L748,566 L736,572 L729,574 L708,584 L706,584 L558,654 L556,654 L533,665 L531,665 L491,683 L484,685 L465,694 L458,696 L439,705 L427,709 L413,716 L406,718 L371,735 L360,743 L344,759 L337,768 L327,787 L323,798 L321,810 L320,811 L320,816 L319,817 L319,841 L320,842 L320,848 L327,871 L336,888 L347,903 L363,918 L376,927 L395,936 L412,941 L424,942 L425,943 L729,943 L730,942 L740,942 L741,941 L746,941 L752,939 L757,939 L793,928 L815,918 L817,916 L834,907 L848,897 L867,881 L883,864 L893,851 L904,834 L913,816 L921,794 L921,790 L923,785 L924,774 L925,773 L925,766 L926,765 L926,744 L925,743 L925,735 L924,734 L924,729 L923,728Z')

# цвета папок приложения (lib/core/theme/folder_palette.dart) у групп «Что умеет Stowa»
GROUP_COLORS = ['#FFA098', '#FEC766', '#5FCDF5', '#BCB1FF', '#76D5A4', '#F89EC1', '#B5E285', '#F7A974', '#DFA5EC']


def url_of(language):
    return f'/download/{language}/' if language != 'en' else '/download'


def page(language):
    t = TEXTS[language]
    e = html.escape
    shot = 'ru' if language == 'ru' else 'en'
    alternates = '\n'.join(f'  <link rel="alternate" hreflang="{one}" href="{SITE}{url_of(one)}">' for one in LANGUAGES)
    groups = '\n'.join(
        f'''        <div class="group">
          <h3><span class="dot" style="background:{GROUP_COLORS[index]}" aria-hidden="true"></span>{e(title)}</h3>
          <ul>{''.join(f'<li>{e(item)}</li>' for item in items)}</ul>
        </div>'''
        for index, (title, items) in enumerate(t['groups'])
    )
    languages = ' '.join(
        f'<a href="{url_of(one)}" hreflang="{one}" data-lang="{one}"{" aria-current=\"page\"" if one == language else ""}>{LANGUAGE_NAMES[one]}</a>'
        for one in LANGUAGES
    )
    # для скрипта: только то, что он рисует сам (примеры, доска, строки скачивания)
    script_texts = {key: t[key] for key in ['placeholder', 'reply_typing', 'reply_focus', 'now', 'folders', 'start', 'examples', 'browser', 'browser_sub', 'open_short', 'mine', 'download', 'soon', 'soon_android', 'soon_iphone', 'linux_sub', 'iphone']}
    ld = {
        '@context': 'https://schema.org', '@type': 'SoftwareApplication', 'name': 'Stowa',
        'alternateName': ['Стова', 'Stowa Notes'], 'url': SITE + url_of(language),
        'applicationCategory': 'ProductivityApplication', 'operatingSystem': 'Web, Linux, Android, iOS',
        'description': t['description'], 'inLanguage': language,
        'offers': {'@type': 'Offer', 'price': '0', 'priceCurrency': 'USD'},
    }
    return TEMPLATE.format(
        lang=language,
        title=e(t['title']),
        description=e(t['description']),
        canonical=SITE + url_of(language),
        alternates=alternates,
        x_default=SITE + url_of('en'),
        ld=json.dumps(ld, ensure_ascii=False),
        half=HALF,
        nav_download=e(t['nav_download']),
        open=e(t['open']),
        open_short=e(t['open_short']),
        h1=t['h1'],
        lead=e(t['lead']),
        line_label=e(t['line_label']),
        placeholder=e(t['placeholder']),
        tag=e(t['tag']),
        folder=e(t['folder']),
        send=e(t['send']),
        devices_title=e(t['devices_title']),
        devices_text=e(t['devices_text']),
        desk=f'/download/img/desk-{shot}.webp',
        phone=f'/download/img/phone-{shot}.webp',
        desk_alt=e(t['desk_alt']),
        phone_alt=e(t['phone_alt']),
        features_title=e(t['features_title']),
        groups=groups,
        where_title=e(t['where_title']),
        reads_as=e(t['reads_as']),
        privacy=e(t['privacy']),
        terms=e(t['terms']),
        privacy_href=t['privacy_href'],
        terms_href=t['terms_href'],
        languages=languages,
        texts=json.dumps(script_texts, ensure_ascii=False).replace('</', '<\\/'),
    )


TEMPLATE = '''<!DOCTYPE html>
<html lang="{lang}">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="dark">
  <meta name="theme-color" content="#141517">
  <title>{title}</title>
  <meta name="description" content="{description}">
  <link rel="canonical" href="{canonical}">
{alternates}
  <link rel="alternate" hreflang="x-default" href="{x_default}">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="Stowa">
  <meta property="og:url" content="{canonical}">
  <meta property="og:title" content="{title}">
  <meta property="og:description" content="{description}">
  <meta property="og:image" content="https://stowa.work/download/img/og.png">
  <meta name="twitter:card" content="summary_large_image">
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
  <link rel="icon" type="image/png" href="/favicon.png">
  <!-- Страница собрана tool/web/make_download.py из tool/web/download_texts.py: правка — там,
       потом пересборка. Ссылки на сборки — в /downloads.json -->
  <script type="application/ld+json">{ld}</script>
  <link rel="preload" href="/download/fonts/Unbounded.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="/download/fonts/Onest.woff2" as="font" type="font/woff2" crossorigin>
  <style>
    @font-face {{ font-family: Unbounded; src: url('/download/fonts/Unbounded.woff2') format('woff2'); font-weight: 200 900; font-display: swap; }}
    @font-face {{ font-family: Onest; src: url('/download/fonts/Onest.woff2') format('woff2'); font-weight: 100 900; font-display: swap; }}
    /* токены тёмного графита приложения: lib/core/theme/palette.dart */
    :root {{
      --bg: #141517; --low: #1A1B1E; --box: #1F2023; --high: #26272B; --highest: #2E2F33; --outline: #3A3B40;
      --on: #F2F2F0; --soft: #B0B1B6; --muted: #96979D; --accent: #F4F4F2; --on-accent: #141517; --on-accent-soft: #56575C;
      --side: 20px;
    }}
    @media (min-width: 720px) {{ :root {{ --side: 28px; }} }}
    * {{ box-sizing: border-box; }}
    html {{ -webkit-text-size-adjust: 100%; }}
    body {{ margin: 0; background: var(--bg); color: var(--on); font: 16px/1.5 Onest, system-ui, sans-serif; }}
    @media (min-width: 720px) {{ body {{ font-size: 17px; }} }}
    a {{ color: inherit; text-decoration: none; }}
    .wrap {{ max-width: 1200px; margin: 0 auto; padding: 0 var(--side); }}
    h1, h2, h3 {{ font-family: Unbounded, sans-serif; font-weight: 700; margin: 0; }}
    h2 {{ font-size: clamp(26px, 4.2vw, 44px); line-height: 1.08; letter-spacing: -0.02em; text-wrap: balance; }}
    .pill {{ display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 0 20px; border-radius: 999px; font-weight: 600; font-size: 15px; white-space: nowrap; }}
    .pill.light {{ background: var(--accent); color: var(--on-accent); }}
    :focus-visible {{ outline: 2px solid var(--accent); outline-offset: 3px; }}

    header {{ display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-top: 18px; padding-bottom: 18px; }}
    .brand {{ display: flex; align-items: center; gap: 10px; font-family: Unbounded, sans-serif; font-weight: 700; font-size: 20px; }}
    .brand svg {{ width: 28px; height: 28px; }}
    header nav {{ display: flex; align-items: center; gap: 4px; }}
    header nav .ghost {{ color: var(--soft); }}
    header nav .short {{ display: none; }}
    @media (max-width: 480px) {{ header nav .ghost {{ display: none; }} }}
    /* самые узкие телефоны: «Открыть в браузере» не влезает рядом со знаком */
    @media (max-width: 380px) {{ header nav .long {{ display: none; }} header nav .short {{ display: inline; }} }}

    .hero {{ text-align: center; padding-top: clamp(40px, 8vw, 80px); padding-bottom: 32px; }}
    .hero h1 {{ font-size: clamp(38px, 8.4vw, 84px); line-height: 1.02; letter-spacing: -0.03em; text-wrap: balance; }}
    .hero p {{ margin: 22px auto 0; max-width: 640px; color: var(--soft); font-size: clamp(16px, 2.2vw, 19px); text-wrap: pretty; }}

    .try {{ max-width: 760px; margin: 0 auto; }}
    .line {{ background: var(--high); border-radius: 22px; padding: 18px 18px 12px; }}
    .line input {{ all: unset; box-sizing: border-box; width: 100%; font: inherit; font-size: clamp(19px, 3vw, 26px); line-height: 1.5; color: var(--on); caret-color: var(--on); }}
    .line input.demo::placeholder {{ color: var(--on); opacity: 1; }}
    .line input.idle::placeholder {{ color: var(--muted); opacity: 1; }}
    .line .row {{ display: flex; align-items: center; gap: 12px; margin-top: 14px; }}
    .line .plus {{ width: 40px; height: 40px; border-radius: 50%; background: var(--highest); display: grid; place-items: center; color: var(--soft); flex: none; }}
    .line .hint {{ color: var(--muted); font-size: 15px; }}
    @media (max-width: 400px) {{ .line .hint {{ display: none; }} }}
    .line button {{ all: unset; cursor: pointer; margin-left: auto; }}
    .reply {{ margin: 14px 0 0; min-height: 48px; line-height: 24px; text-align: center; color: var(--soft); transition: opacity .35s cubic-bezier(.2,0,0,1); }}
    .sr {{ position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap; }}

    /* доска как главная приложения: свои колонки, новая заметка встаёт в самую короткую */
    .wall {{ max-width: 1040px; margin: 0 auto; padding-top: 12px; padding-bottom: clamp(72px, 10vw, 120px); }}
    .board {{ height: clamp(440px, 56vw, 600px); overflow: hidden; display: flex; gap: 12px; align-items: flex-start;
      -webkit-mask-image: linear-gradient(#000 60%, transparent); mask-image: linear-gradient(#000 60%, transparent); }}
    .column {{ flex: 1 1 0; min-width: 0; display: flex; flex-direction: column; }}
    .slot {{ display: grid; grid-template-rows: 1fr; }}
    .slot > div {{ min-height: 0; overflow: hidden; }}
    .note {{ margin-bottom: 12px; padding: 16px 16px 12px; border-radius: 18px; }}
    .note b {{ display: block; font-weight: 600; font-size: 16px; line-height: 1.35; }}
    .note .body, .note .check {{ color: var(--soft); font-size: 14px; margin-top: 4px; }}
    .note .check {{ display: flex; align-items: center; gap: 8px; margin-top: 6px; }}
    .note .check::before {{ content: ""; width: 13px; height: 13px; border-radius: 4px; border: 1.5px solid var(--muted); flex: none; }}
    .note .tag {{ display: inline-flex; align-items: center; gap: 6px; max-width: 100%; margin-top: 10px; padding: 4px 11px; border-radius: 999px; background: var(--accent); color: var(--on-accent); font-size: 13px; font-weight: 600; white-space: nowrap; }}
    /* подпись папки и время — как в приложении: в узкой колонке время уходит строкой ниже */
    .note .foot {{ display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 6px 8px; margin-top: 12px; font-size: 13px; }}
    .note .folder {{ padding: 3px 11px; border-radius: 999px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }}
    .note .time {{ color: var(--muted); white-space: nowrap; }}
    .grow-a {{ animation: grow-a .9s cubic-bezier(.2,0,0,1) both; }} .grow-b {{ animation: grow-b .9s cubic-bezier(.2,0,0,1) both; }}
    .grow-a .note {{ animation: land-a .9s cubic-bezier(.05,.7,.1,1) both; }} .grow-b .note {{ animation: land-b .9s cubic-bezier(.05,.7,.1,1) both; }}
    @keyframes grow-a {{ from {{ grid-template-rows: 0fr; }} to {{ grid-template-rows: 1fr; }} }}
    @keyframes grow-b {{ from {{ grid-template-rows: 0fr; }} to {{ grid-template-rows: 1fr; }} }}
    @keyframes land-a {{ 0%, 25% {{ opacity: 0; transform: translateY(-10px) scale(.97); }} 100% {{ opacity: 1; transform: none; }} }}
    @keyframes land-b {{ 0%, 25% {{ opacity: 0; transform: translateY(-10px) scale(.97); }} 100% {{ opacity: 1; transform: none; }} }}

    /* телефон и компьютер: скругления рамок — от их же ширины, на узком экране только телефон */
    .devices {{ padding-bottom: clamp(72px, 10vw, 120px); }}
    .devices p {{ margin: 14px 0 36px; max-width: 640px; color: var(--soft); }}
    .scene {{ position: relative; padding: 0 0 6% 14%; }}
    .window {{ background: var(--high); border-radius: clamp(8px, 1vw, 14px); padding: .7% .7% 0; overflow: hidden; }}
    .window .dots {{ display: flex; gap: 6px; padding: .2% .4% .8%; }}
    .window .dots i {{ width: 9px; height: 9px; border-radius: 50%; background: var(--outline); }}
    .window img {{ display: block; width: 100%; height: auto; border-radius: 6px 6px 0 0; }}
    .phone {{ position: absolute; left: 0; bottom: 0; width: 25%; border: clamp(3px, .5vw, 7px) solid var(--highest); border-radius: 15% / 7%; overflow: hidden; background: #000; }}
    .phone img {{ display: block; width: 100%; height: auto; }}
    @media (max-width: 680px) {{
      .scene {{ padding: 0; }}
      .window {{ display: none; }}
      .phone {{ position: static; width: min(74%, 320px); margin: 0 auto; }}
    }}

    .features {{ border-top: 1px solid var(--high); padding-top: clamp(64px, 9vw, 96px); padding-bottom: clamp(64px, 9vw, 104px); }}
    .features h2 {{ margin-bottom: 40px; }}
    .groups {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 44px 56px; }}
    .group h3 {{ display: flex; align-items: center; gap: 12px; margin-bottom: 12px; font-size: 19px; }}
    .group .dot {{ width: 13px; height: 13px; border-radius: 50%; flex: none; }}
    .group ul {{ margin: 0; padding: 0; list-style: none; color: var(--soft); }}
    .group li {{ padding: 9px 0; border-top: 1px solid var(--high); }}

    .where {{ background: var(--low); }}
    .where .wrap {{ padding-top: clamp(64px, 9vw, 96px); padding-bottom: clamp(64px, 9vw, 96px); }}
    .where h2 {{ margin-bottom: 28px; }}
    .platforms {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 320px), 1fr)); gap: 10px; }}
    .platform {{ display: flex; justify-content: space-between; align-items: center; gap: 12px; min-height: 76px; padding: 16px 20px; border-radius: 16px; background: var(--box); color: var(--soft); }}
    .platform b {{ display: block; font-size: 18px; color: var(--on); }}
    .platform small {{ display: block; font-size: 14px; }}
    .platform .act {{ font-weight: 600; white-space: nowrap; }}
    .platform.link {{ background: var(--high); color: var(--on); }}
    .platform.first {{ background: var(--accent); color: var(--on-accent); }}
    .platform.first b {{ color: var(--on-accent); }}
    .platform.first small {{ color: var(--on-accent-soft); }}
    .platform .mine {{ display: block; font-size: 13px; color: inherit; opacity: .75; }}

    footer .wrap {{ display: flex; flex-wrap: wrap; gap: 14px 24px; padding-top: 28px; padding-bottom: 44px; color: var(--muted); font-size: 14px; }}
    footer .languages {{ display: flex; flex-wrap: wrap; gap: 6px 16px; width: 100%; }}
    footer .languages [aria-current] {{ color: var(--on); }}

    @media (prefers-reduced-motion: reduce) {{
      .grow-a, .grow-b, .grow-a .note, .grow-b .note {{ animation: none; }}
      .reply {{ transition: none; }}
    }}
  </style>
  <!-- посещения: Umami через свой адрес stowa.work/u, без куки и без личных данных -->
  <script defer src="/u/script.js" data-website-id="d73b8e78-4484-4b75-8b77-579a0ae78ba2" data-host-url="/u" data-domains="stowa.work"></script>
</head>
<body>
  <svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs><path id="half" d="{half}"/></defs></svg>
  <header class="wrap">
    <a class="brand" href="/"><svg viewBox="300 270 656 688" aria-hidden="true"><g fill="currentColor"><use href="#half"/><use href="#half" transform="rotate(180 634.5 614.0)"/></g></svg>Stowa</a>
    <nav>
      <a class="pill ghost" href="#where">{nav_download}</a>
      <a class="pill light" href="/"><span class="long">{open}</span><span class="short">{open_short}</span></a>
    </nav>
  </header>

  <main>
    <section class="wrap hero">
      <h1>{h1}</h1>
      <p>{lead}</p>
    </section>

    <section class="wrap try">
      <form class="line" id="line" action="/" method="get">
        <label class="sr" for="line-text">{line_label}</label>
        <input id="line-text" class="idle" type="text" autocomplete="off" enterkeyhint="send" maxlength="2000" placeholder="{placeholder}">
        <div class="row">
          <span class="plus" aria-hidden="true"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg></span>
          <span class="hint">{tag}</span><span class="hint">{folder}</span>
          <button type="submit"><span class="pill light">{send}<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 19V5M6 11l6-6 6 6"/></svg></span></button>
        </div>
      </form>
      <p class="reply" id="reply" aria-live="polite"></p>
    </section>

    <section class="wrap wall" aria-hidden="true">
      <div class="board" id="board"></div>
    </section>

    <section class="wrap devices">
      <h2>{devices_title}</h2>
      <p>{devices_text}</p>
      <div class="scene">
        <div class="window"><div class="dots" aria-hidden="true"><i></i><i></i><i></i></div><img src="{desk}" alt="{desk_alt}" width="1800" height="1125" loading="lazy" decoding="async"></div>
        <div class="phone"><img src="{phone}" alt="{phone_alt}" width="720" height="1564" loading="lazy" decoding="async"></div>
      </div>
    </section>

    <section class="features">
      <div class="wrap">
        <h2>{features_title}</h2>
        <div class="groups">
{groups}
        </div>
      </div>
    </section>

    <section class="where" id="where">
      <div class="wrap">
        <h2>{where_title}</h2>
        <div class="platforms" id="platforms"></div>
      </div>
    </section>
  </main>

  <footer>
    <div class="wrap">
      <span>{reads_as}</span>
      <a href="mailto:support@stowa.work">support@stowa.work</a>
      <a href="{privacy_href}">{privacy}</a>
      <a href="{terms_href}">{terms}</a>
      <nav class="languages" aria-label="Language">{languages}</nav>
    </div>
  </footer>

  <script id="texts" type="application/json">{texts}</script>
  <script>
    (function () {{
      var t = JSON.parse(document.getElementById('texts').textContent);
      var still = matchMedia('(prefers-reduced-motion: reduce)').matches;

      // английская страница — для всех; браузер на одном из наших языков ведём на его страницу,
      // пока человек сам не выбрал язык внизу
      var here = document.documentElement.lang;
      document.querySelectorAll('[data-lang]').forEach(function (link) {{
        link.addEventListener('click', function () {{ try {{ localStorage.setItem('stowa.download_lang', link.getAttribute('data-lang')); }} catch (error) {{}} }});
      }});
      if (here === 'en') {{
        var chosen = null;
        try {{ chosen = localStorage.getItem('stowa.download_lang'); }} catch (error) {{}}
        if (!chosen) {{
          var wanted = (navigator.languages || [navigator.language || 'en']).map(function (one) {{ return String(one).slice(0, 2).toLowerCase(); }});
          for (var i = 0; i < wanted.length; i++) {{
            if (wanted[i] === 'en') break;
            if (['ru', 'uk', 'ro', 'pl', 'de', 'es'].indexOf(wanted[i]) >= 0) {{ location.replace('/download/' + wanted[i] + '/' + location.hash); return; }}
          }}
        }}
      }}

      // цвета папок приложения (lib/core/theme/folder_palette.dart): подпись, её подложка и
      // стикер, тронутый цветом папки на графите
      var folders = {{
        recipes: ['#FFA098', 'rgba(255,160,152,.18)', '#3E3233'], work: ['#F89EC1', 'rgba(248,158,193,.18)', '#3D3239'],
        trips: ['#FEC766', 'rgba(254,199,102,.18)', '#3E372C'], reading: ['#76D5A4', 'rgba(118,213,164,.18)', '#2B3935'],
        ideas: ['#BCB1FF', 'rgba(188,177,255,.18)', '#353442'], shop: ['#B5E285', 'rgba(181,226,133,.18)', '#343B31'],
        none: ['#B0B1B6', 'rgba(176,177,182,.16)', '#26272B']
      }};
      var clock = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="13" r="7"/><path d="M12 10v3l2 2"/></svg>';
      var pin = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M12 21s7-6.2 7-11.5A7 7 0 0 0 5 9.5C5 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.3"/></svg>';

      function text(node, value) {{ node.textContent = value; return node; }}
      function make(tag, cls) {{ var node = document.createElement(tag); if (cls) node.className = cls; return node; }}

      function noteNode(note) {{
        var colors = folders[note.folder];
        var card = make('div', 'note');
        card.style.background = colors[2];
        card.appendChild(text(make('b'), note.title));
        if (note.body) card.appendChild(text(make('div', 'body'), note.body));
        (note.checks || []).forEach(function (one) {{ card.appendChild(text(make('div', 'check'), one)); }});
        if (note.pill) {{
          var tag = make('span', 'tag');
          tag.innerHTML = note.at === 'place' ? pin : clock;
          tag.appendChild(document.createTextNode(note.pill));
          card.appendChild(make('div')).appendChild(tag);
        }}
        var foot = card.appendChild(make('div', 'foot'));
        var folder = text(make('span', 'folder'), t.folders[note.folder]);
        folder.style.background = colors[1];
        folder.style.color = colors[0];
        foot.appendChild(folder);
        foot.appendChild(text(make('span', 'time'), note.time || t.now));
        var slot = make('div', 'slot');
        slot.appendChild(make('div')).appendChild(card);
        return slot;
      }}

      // высота стикера на глаз — по ней выбирается самая короткая колонка
      function height(note) {{ return 92 + (note.body ? 22 : 0) + (note.checks || []).length * 26 + (note.pill ? 38 : 0); }}

      var board = document.getElementById('board');
      var columns = [];
      var sums = [];
      function shortest() {{ return sums.indexOf(Math.min.apply(null, sums)); }}
      function layout() {{
        var count = board.clientWidth < 560 ? 2 : 3;
        if (count === columns.length) return;
        board.textContent = '';
        columns = [];
        sums = [];
        for (var i = 0; i < count; i++) {{ columns.push(board.appendChild(make('div', 'column'))); sums.push(0); }}
        t.start.forEach(function (note) {{
          var index = shortest();
          columns[index].appendChild(noteNode(note));
          sums[index] += height(note);
        }});
      }}
      layout();
      addEventListener('resize', layout);

      // новая заметка встаёт наверх колонки и раскрывается, отодвигая соседей вниз;
      // нижние уходят под растворение внизу доски
      var drops = 0;
      function drop(note) {{
        var index = shortest();
        var slot = noteNode(note);
        if (!still) slot.className = 'slot ' + (++drops % 2 ? 'grow-a' : 'grow-b');
        columns[index].insertBefore(slot, columns[index].firstChild);
        sums[index] += height(note);
        while (columns[index].children.length > 5) columns[index].removeChild(columns[index].lastChild);
      }}

      // строка: пока её не трогают, в ней печатаются примеры, и каждый падает на доску
      var form = document.getElementById('line');
      var input = document.getElementById('line-text');
      var reply = document.getElementById('reply');
      var step = 0, chars = 0, hold = 0, focused = false;
      function say(value) {{ reply.textContent = value; reply.style.opacity = value ? 1 : 0; }}
      function idle() {{ input.className = 'idle'; input.placeholder = t.placeholder; }}
      function tick() {{
        if (focused || input.value) return;
        var example = t.examples[step];
        input.className = 'demo';
        if (chars < example.text.length) {{ chars++; input.placeholder = example.text.slice(0, chars); return; }}
        if (hold === 0) say(example.reply);
        if (hold === 6) drop(example.note);
        if (hold++ < 34) return;
        step = (step + 1) % t.examples.length;
        chars = 0;
        hold = 0;
        say('');
      }}
      if (!still) setInterval(tick, 70);
      say('');
      input.addEventListener('focus', function () {{ focused = true; idle(); say(input.value ? t.reply_typing : t.reply_focus); }});
      input.addEventListener('blur', function () {{ focused = false; if (!input.value) {{ say(''); chars = 0; hold = 0; }} }});
      input.addEventListener('input', function () {{ say(input.value ? t.reply_typing : t.reply_focus); }});
      // набранное уходит на stowa.work после #: туда браузер серверу ничего не шлёт.
      // Строку заполняет сайт (web/index.html), сохраняет заметку сам человек
      form.addEventListener('submit', function (event) {{
        event.preventDefault();
        var value = input.value.trim();
        location.href = value ? '/#text=' + encodeURIComponent(value) : '/';
      }});

      // где скачать: своё устройство первым, ссылки — из /downloads.json, только https
      var platforms = [
        {{ id: 'linux', title: 'Linux', sub: t.linux_sub }},
        {{ id: 'android', title: 'Android', soon: t.soon_android, store: 'Google Play' }},
        {{ id: 'iphone', title: t.iphone, soon: t.soon_iphone, store: 'App Store' }},
        {{ id: 'windows', title: 'Windows' }},
        {{ id: 'macos', title: 'macOS' }}
      ];
      function guess() {{
        var agent = navigator.userAgent || '';
        var hint = (navigator.userAgentData && navigator.userAgentData.platform) || navigator.platform || '';
        if (/iPhone|iPad|iPod/i.test(agent) || (/Mac/i.test(hint) && navigator.maxTouchPoints > 1)) return 'iphone';
        if (/Android/i.test(agent)) return 'android';
        if (/Win/i.test(hint) || /Windows/i.test(agent)) return 'windows';
        if (/Mac/i.test(hint) || /Macintosh/i.test(agent)) return 'macos';
        if (/Linux|X11|CrOS/i.test(hint + agent)) return 'linux';
        return null;
      }}
      function linkOf(links, id) {{
        var value = links && typeof links[id] === 'string' ? links[id].trim() : '';
        return /^https:\\/\\/[^\\s/]+/.test(value) ? value : null;
      }}
      function card(title, sub, act, href, mine) {{
        var node = make(href ? 'a' : 'div', 'platform' + (href ? ' link' : ''));
        if (href) {{ node.href = href; node.rel = 'noopener'; }}
        var left = node.appendChild(make('span'));
        if (mine) left.appendChild(text(make('span', 'mine'), t.mine));
        left.appendChild(text(make('b'), title));
        if (sub) left.appendChild(text(make('small'), sub));
        node.appendChild(text(make('span', 'act'), act));
        return node;
      }}
      function render(links) {{
        var box = document.getElementById('platforms');
        box.textContent = '';
        var mineId = guess();
        var ordered = platforms.slice().sort(function (a, b) {{ return (b.id === mineId) - (a.id === mineId); }});
        var cards = [];
        ordered.forEach(function (one) {{
          var link = linkOf(links, one.id);
          var mine = one.id === mineId;
          // магазин — ссылкой на него, файл — «Скачать»
          var act = link ? (one.store ? one.store + ' ↗' : t.download + ' ↓') : (one.soon || t.soon);
          cards.push(card(one.title, link ? one.sub : null, act, link, mine));
        }});
        var browser = card(t.browser, t.browser_sub, t.open_short + ' ↗', '/', false);
        // светлая — та, что нажмут первой: своя система, если её можно скачать, иначе браузер
        var first = mineId && linkOf(links, mineId) ? cards[0] : browser;
        first.classList.add('first');
        if (first === cards[0]) {{ box.appendChild(cards[0]); box.appendChild(browser); cards.slice(1).forEach(function (one) {{ box.appendChild(one); }}); }}
        else {{ box.appendChild(browser); cards.forEach(function (one) {{ box.appendChild(one); }}); }}
      }}
      render(null);
      fetch('/downloads.json', {{ cache: 'no-cache' }})
        .then(function (response) {{ return response.ok ? response.json() : null; }})
        .then(render)
        .catch(function () {{}});
    }})();
  </script>
</body>
</html>
'''


def main():
    for language in LANGUAGES:
        target = OUT / 'index.html' if language == 'en' else OUT / language / 'index.html'
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(page(language), encoding='utf-8')
        print(target.relative_to(ROOT))


if __name__ == '__main__':
    main()
