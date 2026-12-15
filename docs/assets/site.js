(function () {
  var html = document.documentElement, doc = document;
  var reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  var motion = html.classList.contains('motion') && !reduce;
  var $ = function (s, r) { return (r || doc).querySelector(s); };
  var $$ = function (s, r) { return [].slice.call((r || doc).querySelectorAll(s)); };
  var data = $('#i18n') ? JSON.parse($('#i18n').textContent) : null;
  var lang = html.getAttribute('data-lang') || 'en';
  var LOC = { en: 'en-US', id: 'id-ID', th: 'en-US', vi: 'vi-VN' };
  var clamp = function (v) { return v < 0 ? 0 : v > 1 ? 1 : v; };

  // ---------- language switch: sliding pill ----------
  var placed = false;
  function pill(to) {
    var box = $('.lang'), on = to || (box && $('button[aria-pressed=true], a[aria-current=page]', box));
    if (!on) return;
    var i = $('i', box);
    i.classList.toggle('now', !placed);  // the first placement does not slide in from the left
    i.style.width = on.offsetWidth + 'px';
    i.style.transform = 'translateX(' + on.offsetLeft + 'px)';
    if (!placed) { void i.offsetWidth; placed = true; requestAnimationFrame(function () { i.classList.remove('now'); }); }
  }
  // home pages: each language has its own address; the pill moves at once, then the page changes
  $$('.lang a').forEach(function (a) {
    a.addEventListener('click', function () { if (a.getAttribute('aria-current') !== 'page') pill(a); });
  });
  // policy pages: "home" means the home page in the language being read
  var homes = $$('a.brand, a.backhome');
  homes.forEach(function (a) { a.dataset.home = a.getAttribute('href'); });
  function homeLinks() {
    if (data) return;
    var sub = lang === 'en' ? '' : lang + '/';
    homes.forEach(function (a) {
      var h = a.dataset.home, m = /index\.html$/.test(h);
      a.setAttribute('href', m ? h.slice(0, -10) + sub + 'index.html' : h + sub);
    });
  }
  function setLang(l, first) {
    lang = l; html.setAttribute('data-lang', l); html.lang = l;
    try { if (!first) localStorage.setItem('huhu-lang', l); } catch (e) {}
    $$('.lang button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.dataset.l === l)); });
    pill();
    homeLinks();
    if (data) applyCopy(first);
  }
  $$('.lang button').forEach(function (b) {
    b.addEventListener('click', function () { if (b.dataset.l !== lang) setLang(b.dataset.l); });
  });
  addEventListener('resize', function () { pill(); });
  if (doc.fonts && doc.fonts.ready) doc.fonts.ready.then(function () { pill(); measure(); });

  // ---------- home copy ----------
  function fmt(n) { return Number(n).toLocaleString(LOC[lang]); }
  function strip(s) { return s.replace(/<[^>]+>/g, ''); }
  function applyCopy(first) {
    var t = data.t[lang];
    var go = function () {
      $$('[data-t]').forEach(function (el) { var v = t[el.dataset.t]; if (v != null) el.innerHTML = v; });
      $$('img[data-shot]').forEach(function (im) {
        im.src = 'assets/shots/' + lang + '-' + im.dataset.shot + '.webp';
        im.alt = strip(t[im.dataset.alt]);
      });
      $$('[data-n]').forEach(function (b) { if (!b.dataset.run) b.textContent = fmt(b.dataset.n); });
      doc.title = t.title;
      var md = $('meta[name=description]'); if (md) md.setAttribute('content', t.desc);
      $('[data-say]') && $('[data-say]').setAttribute('aria-label', strip(t.listen));
      splitWords();
      showCard(true);
      html.classList.remove('swap');
      measure(); frame();
    };
    if (first || reduce) go();
    else { doc.body.style.opacity = 0; setTimeout(function () { go(); doc.body.style.opacity = ''; }, 220); }
  }

  // ---------- live word card ----------
  var deck = data && data.deck, k = 0, card = $('.card'), flipped = false;
  // tone contour on a five-level pitch box (Chao numbers): 1 = 55, 2 = 35, 3 = 214, 4 = 51, neutral = a dot
  var PATH = { 1: 'M4 4 H42', 2: 'M4 16 L42 4', 3: 'M4 22 L20 28 L42 10', 4: 'M4 4 L42 28', 5: '' };
  function tone(s) {
    var m = s.normalize('NFD');
    if (/̄/.test(m)) return 1; if (/́/.test(m)) return 2;
    if (/̌/.test(m)) return 3; if (/̀/.test(m)) return 4; return 5;
  }
  function svg(tn) {
    var g = '<path class="grid" d="M2 1H44M2 29H44"/>';
    return '<svg viewBox="0 0 46 30" aria-hidden="true">' + g +
      (tn === 5 ? '<circle class="tone" cx="23" cy="19" r="3.6"/>' : '<path class="tone" d="' + PATH[tn] + '"/>') + '</svg>';
  }
  function showCard(keepFlip) {
    if (!card || !deck) return;
    var w = deck[k], t = data.t[lang];
    $('.sy', card).innerHTML = w.s.map(function (s, i) {
      return '<span>' + svg(tone(s)) + '<span class="py">' + s + '</span><span class="hz" lang="zh">' + w.h[i] + '</span></span>';
    }).join('');
    $('.front .lv', card).textContent = 'HSK ' + w.l;
    $('.bh', card).textContent = w.h;
    $('.bm', card).textContent = w.m[lang];
    $('.bz', card).innerHTML = w.z.replace(w.h, '<b>' + w.h + '</b>');
    $('.bp', card).innerHTML = w.zp;
    $('.bt', card).textContent = w.t[lang];
    $('.count b').textContent = k + 1;
    card.setAttribute('aria-label', w.h + ' ' + w.p + (flipped ? ', ' + w.m[lang] : ''));
    if (!keepFlip) { flipped = false; card.classList.remove('flip'); }
    card.classList.remove('on'); void card.offsetWidth;
    requestAnimationFrame(function () { card.classList.add('on'); });
  }
  function flip() {
    flipped = !flipped; card.classList.toggle('flip', flipped);
    var w = deck[k]; card.setAttribute('aria-label', w.h + ' ' + w.p + (flipped ? ', ' + w.m[lang] : ''));
  }
  var busy = false;
  function commit(dir) {
    if (busy) return; busy = true;
    var out = dir > 0 ? 'out-r' : 'out-l';
    card.style.transform = ''; stamps(0);
    card.classList.remove('press');
    card.classList.add(out);
    if (!reduce && navigator.vibrate) try { navigator.vibrate(8); } catch (e) {}
    setTimeout(function () {
      k = (k + 1) % deck.length;
      card.classList.remove(out, 'flip'); flipped = false;
      card.classList.add('in');
      showCard();
      void card.offsetWidth;
      card.classList.remove('in');
      var cb = $('.count b'); cb.classList.remove('bump'); void cb.offsetWidth; if (!reduce) cb.classList.add('bump');
      busy = false;
    }, reduce ? 0 : 320);
  }
  function stamps(dx) {
    $('.stamp.yes', card).style.opacity = Math.max(0, Math.min(1, dx / 90));
    $('.stamp.no', card).style.opacity = Math.max(0, Math.min(1, -dx / 90));
  }
  if (card && deck) {
    var x0 = null, y0 = 0, dx = 0, t0 = 0, moved = false;
    card.addEventListener('pointerdown', function (e) {
      if (busy) return;
      x0 = e.clientX; y0 = e.clientY; dx = 0; t0 = Date.now(); moved = false;
      card.classList.add('press');
      card.setPointerCapture(e.pointerId);
    });
    card.addEventListener('pointermove', function (e) {
      if (x0 === null) return;
      dx = e.clientX - x0;
      if (!moved && Math.abs(dx) > 8 && Math.abs(dx) > Math.abs(e.clientY - y0)) { moved = true; card.classList.remove('press'); card.classList.add('drag'); }
      if (moved) {
        card.style.transform = 'translateX(' + dx + 'px) rotate(' + dx / 18 + 'deg)' + (flipped ? ' rotateY(180deg)' : '');
        stamps(dx);
      }
    });
    function end() {
      if (x0 === null) return;
      x0 = null; card.classList.remove('drag', 'press');
      if (moved && Math.abs(dx) > 90) commit(dx);
      else { card.style.transform = ''; stamps(0); if (!moved && Date.now() - t0 < 500) flip(); }
    }
    card.addEventListener('pointerup', end);
    card.addEventListener('pointercancel', function () { x0 = null; card.classList.remove('drag', 'press'); card.style.transform = ''; stamps(0); });
    card.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); flip(); }
      if (e.key === 'ArrowRight') commit(1);
      if (e.key === 'ArrowLeft') commit(-1);
    });
    $$('.ctl [data-a]').forEach(function (b) { b.addEventListener('click', function () { commit(+b.dataset.a); }); });

    // listen: the phone's own Chinese voice, if it has one
    var say = $('[data-say]'), synth = window.speechSynthesis;
    if (say && synth && window.SpeechSynthesisUtterance) {
      say.hidden = false;
      say.addEventListener('click', function () {
        synth.cancel();
        var w = deck[k], u = new SpeechSynthesisUtterance(flipped ? w.z : w.h);
        u.lang = 'zh-CN'; u.rate = .8;
        var v = synth.getVoices().filter(function (v) { return /^zh[-_](CN|Hans)/i.test(v.lang); })[0];
        if (v) u.voice = v;
        u.onstart = function () { say.classList.add('on'); };
        u.onend = u.onerror = function () { say.classList.remove('on'); };
        synth.speak(u);
      });
    }
  }

  // ---------- scroll scenes: one rAF per scroll, read every box first, then write ----------
  // Only transform and opacity change here, so a low-end phone only recomposites.
  var scenes = [], rq = 0;
  function scene(el, fn) { if (el) scenes.push({ el: el, fn: fn, on: true }); }
  function frame() {
    rq = 0;
    var vh = innerHeight, live = scenes.filter(function (s) { return s.on; });
    var boxes = live.map(function (s) { return s.el.getBoundingClientRect(); });
    live.forEach(function (s, i) { s.fn(boxes[i], vh); });
  }
  function tick() { if (!rq) rq = requestAnimationFrame(frame); }

  // hero: the headline steps back, the app screenshot rises until it stands whole in the middle
  var measurers = [];
  function measure() { measurers.forEach(function (f) { f(); }); tick(); }
  var hero = $('.hero'), htxt = $('.htxt'), hshot = $('.hshot'), start = 0;
  if (motion && hshot) measurers.push(function () {
    start = Math.max(0, htxt.offsetTop + htxt.offsetHeight + 28 - hshot.offsetTop);
  });
  if (motion && hero) scene(hero, function (r, vh) {
    var p = clamp(-r.top / (r.height - vh)), e = p * p * (3 - 2 * p);
    htxt.style.opacity = clamp(1 - p * 1.7);
    htxt.style.transform = 'translateY(' + (-p * 70) + 'px) scale(' + (1 - p * .08) + ')';
    hshot.style.transform = 'translate(-50%,' + (start * (1 - e)) + 'px) scale(' + (.9 + .1 * e) + ')';
  });

  // one sentence lights up word by word as it passes through the screen
  var words = $('.words'), wl = [], lit = -1;
  function splitWords() {
    if (!words) return;
    lit = -1;
    if (!motion || $('.w', words)) { wl = []; return; }
    var esc = function (t) { return t.replace(/&/g, '&amp;').replace(/</g, '&lt;'); };
    words.innerHTML = [].map.call(words.childNodes, function (n) {
      if (n.nodeType !== 3) return '<span class="w">' + n.outerHTML + '</span>';
      return n.textContent.split(/(\s+)/).map(function (w) {
        return /^\s+$/.test(w) || !w ? w : '<span class="w">' + esc(w) + '</span>';
      }).join('');
    }).join('');
    wl = $$('.w', words);
  }
  if (motion && words) scene(words, function (r, vh) {
    if (!wl.length) return;
    var p = clamp((vh * .86 - r.top) / (r.height + vh * .36));
    var n = Math.round(p * wl.length);
    if (n === lit) return;
    wl.forEach(function (w, i) { w.classList.toggle('on', i < n); w.classList.toggle('near', i >= n && i < n + 2); });
    lit = n;
  });

  // the stories: a sticky screen, one feature at a time; steps arrive from below and leave upward
  $$('.story').forEach(function (story) {
    var steps = $$('.st', story), ticksB = $$('.ticks button', story), now = -1;
    // load the screenshots well before the story arrives, so no step ever shows an empty frame
    if ('IntersectionObserver' in window) {
      var pio = new IntersectionObserver(function (es) {
        if (!es[0].isIntersecting) return;
        $$('img', story).forEach(function (im) { im.loading = 'eager'; });
        pio.disconnect();
      }, { rootMargin: '200% 0px 200% 0px' });
      pio.observe(story);
    }
    if (!motion) return;
    function stepTo(i) {
      if (i === now) return;
      now = i;
      steps.forEach(function (s, j) { s.classList.toggle('now', j === i); s.classList.toggle('past', j < i); });
      ticksB.forEach(function (b, j) { b.setAttribute('aria-current', String(j === i)); });
    }
    var figs = steps.map(function (s) { return $('figure', s); }), bars = ticksB.map(function (b) { return $('i', b); });
    stepTo(0);
    scene(story, function (r, vh) {
      var n = steps.length, p = clamp(-r.top / (r.height - vh)), f = p * n, i = Math.min(n - 1, Math.floor(f)), q = f - i;
      if (p >= 1) q = 1;
      stepTo(i);
      bars.forEach(function (b, j) { b.style.transform = 'scaleX(' + (j < i ? 1 : j === i ? q.toFixed(3) : 0) + ')'; });
      figs[i].style.transform = 'translateY(' + ((.5 - q) * 24).toFixed(1) + 'px)';
    });
    ticksB.forEach(function (b, j) {
      b.addEventListener('click', function () {
        var top = story.getBoundingClientRect().top + scrollY, total = story.offsetHeight - innerHeight;
        scrollTo({ top: top + total * (j + .35) / steps.length, behavior: 'smooth' });
      });
    });
  });

  // realm path: the line fills as you scroll, Huhu climbs it (positions are measured once, not per frame)
  var path = $('.path');
  if (path && motion) {
    var line = $('.line', path), fill = $('.fill', path), climber = $('.climber', path), rows = $$('li', path), lt = 0, lh = 1, ry = [];
    measurers.push(function () {
      lt = line.offsetTop; lh = line.offsetHeight;
      ry = rows.map(function (li) { return li.offsetTop + li.offsetHeight / 2; });
    });
    scene(path, function (r, vh) {
      var aim = vh * .62, p = clamp((aim - r.top - lt) / lh);
      fill.style.transform = 'scaleY(' + p + ')';
      climber.style.transform = 'translateY(' + (p * lh).toFixed(1) + 'px)';
      rows.forEach(function (li, i) { li.classList.toggle('lit', r.top + ry[i] < aim + 4); });
    });
  }

  // run a scene only while it is near the screen
  if (scenes.length) {
    if ('IntersectionObserver' in window) {
      var sio = new IntersectionObserver(function (es) {
        es.forEach(function (e) { scenes.forEach(function (s) { if (s.el === e.target) s.on = e.isIntersecting; }); });
        tick();
      }, { rootMargin: '25% 0px 25% 0px' });
      scenes.forEach(function (s) { sio.observe(s.el); });
    }
    addEventListener('scroll', tick, { passive: true });
    addEventListener('resize', measure);
    measure();
  }

  // ---------- questions ----------
  $$('.qs details, details.toc').forEach(function (d) {
    var sm = $('summary', d), a = $('.a', d), anim = null;
    sm.addEventListener('click', function (e) {
      if (!motion || !a.animate) return;
      e.preventDefault();
      if (anim) anim.cancel();
      var opening = !d.open, h0 = a.offsetHeight;
      if (opening) d.open = true;
      var h1 = opening ? a.scrollHeight : 0;
      anim = a.animate([{ height: (opening ? 0 : h0) + 'px', opacity: opening ? 0 : 1 }, { height: h1 + 'px', opacity: opening ? 1 : 0 }],
        { duration: opening ? 520 : 380, easing: 'cubic-bezier(.16,1,.3,1)' });
      if (!opening) $('i', sm).style.transform = 'rotate(0deg)';
      anim.onfinish = function () { anim = null; if (!opening) { d.open = false; $('i', sm).style.transform = ''; } };
    });
  });

  // ---------- reveal once, count up ----------
  function count(b) {
    var n = +b.dataset.n, t0 = performance.now(), dur = 1300; b.dataset.run = 1;
    (function step(t) {
      var p = Math.min(1, (t - t0) / dur), e = 1 - Math.pow(1 - p, 3);
      b.textContent = fmt(Math.round(n * e));
      if (p < 1) requestAnimationFrame(step); else delete b.dataset.run;
    })(t0);
  }
  if ('IntersectionObserver' in window && motion) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        e.target.classList.add('in'); io.unobserve(e.target);
        $$('[data-n]', e.target).forEach(count);
      });
    }, { rootMargin: '0px 0px -8% 0px', threshold: .15 });
    $$('[data-r]').forEach(function (el) { io.observe(el); });
  } else $$('[data-r]').forEach(function (el) { el.classList.add('in'); });

  // ---------- policy pages: contents chips, reading bar, back to top ----------
  // the summary's section links point at #en-3, #id-3 …; the legal text itself is left exactly as written
  $$('main section[lang]').forEach(function (sec) {
    $$('h3', sec).forEach(function (h, i) { if (!h.id) h.id = sec.id + '-' + (i + 1); });
  });
  if (!data && /^#(en|id)-\d+$/.test(location.hash)) { var tg = $(location.hash); if (tg) tg.scrollIntoView(); }
  var up = $('.up');
  if (up) {
    var bar = doc.createElement('div'); bar.className = 'readbar'; doc.body.appendChild(bar);
    up.addEventListener('click', function () { scrollTo({ top: 0, behavior: reduce ? 'auto' : 'smooth' }); });
    var pq = 0;
    addEventListener('scroll', function () {
      if (pq) return;
      pq = requestAnimationFrame(function () {
        pq = 0;
        var max = doc.documentElement.scrollHeight - innerHeight;
        bar.style.transform = 'scaleX(' + (max > 0 ? scrollY / max : 0) + ')';
        up.classList.toggle('on', scrollY > 600);
      });
    }, { passive: true });
  }

  // ---------- links that leave the site open in a new tab, so this page stays where it was ----------
  $$('a[href]').forEach(function (a) {
    if (a.host && a.host !== location.host && /^https?:$/.test(a.protocol)) { a.target = '_blank'; a.rel = 'noopener'; }
  });

  // ---------- moving between pages where the browser cannot animate it by itself ----------
  if (motion && !html.classList.contains('vt')) {
    doc.addEventListener('click', function (e) {
      var a = e.target.closest && e.target.closest('a[href]');
      if (!a || e.defaultPrevented || e.button || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      if ((a.target && a.target !== '_self') || a.hasAttribute('download')) return;
      if (a.host !== location.host || a.pathname === location.pathname) return;
      e.preventDefault();
      html.classList.add('leaving');
      setTimeout(function () { location.href = a.href; }, 190);
    });
    addEventListener('pageshow', function () { html.classList.remove('leaving'); });
  }

  // the back-to-top button speaks the page language
  var TOP = { en: 'Back to top', id: 'Kembali ke atas', th: 'กลับขึ้นด้านบน', vi: 'Lên đầu trang' };
  if (up) {
    var upLabel = function () { up.setAttribute('aria-label', TOP[lang] || TOP.en); };
    upLabel();
    $$('.lang button').forEach(function (b) { b.addEventListener('click', upLabel); });
  }

  setLang(lang, true);
})();
