/*
 * Sofra istemci betiği. Sayfalar betik olmadan da çalışır; bu dosya yalnız dokunuş ekler:
 *  1. Ses: mutfak sesleri Web Audio ile koddan üretilir (dosya yok). Her ses 450 ms'den kısa.
 *     Ses bilgi taşımaz; her olayın ekranda karşılığı vardır. Üstteki düğme kapatır.
 *  2. Yemek kaydırma: ortadaki tabak büyük ve düz, yandakiler küçük ve dönük (tabağı çevirmek gibi).
 *  3. Yerinde güncelleme: kişi sayısı ve sepet işlemleri sayfayı baştan yüklemez; değişen bölge yenilenir.
 *  4. Adımlar: bitirilen adım işaretlenir; hepsi bitince "Afiyet olsun".
 *  5. Alışveriş satırı: açık satır, sayfa yenilenince de açık kalır.
 *  6. Tanıtım: ilk açılışta 3 ekran; seçim yapınca sonraki ekrana kendiliğinden geçer.
 * Hareketi azalt ayarı açıksa dönme ve geçişler kapanır.
 */
(function () {
  'use strict';

  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---------- 1. Ses ---------- */
  var KEY = 'sofra-ses';
  var enabled = true;
  try { enabled = localStorage.getItem(KEY) !== 'kapali'; } catch (e) { /* gizli pencere */ }
  var ctx = null;
  var master = null;

  function audio() {
    if (!ctx) {
      var AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) { return null; }
      ctx = new AC();
      master = ctx.createGain();
      master.gain.value = 0.6;
      master.connect(ctx.destination);
    }
    if (ctx.state === 'suspended') { ctx.resume(); }
    return ctx;
  }

  /** Zarflı ton: hızlı atak, üstel sönüm. */
  function tone(freq, t, dur, type, peak, glideTo) {
    var o = ctx.createOscillator();
    var g = ctx.createGain();
    o.type = type || 'sine';
    o.frequency.setValueAtTime(freq, t);
    if (glideTo) { o.frequency.exponentialRampToValueAtTime(glideTo, t + dur); }
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(peak, t + 0.008);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    o.connect(g);
    g.connect(master);
    o.start(t);
    o.stop(t + dur + 0.02);
  }

  /** Süzgeçli gürültü: tahta kaşık, kapak tıkı. */
  function knock(t, dur, peak, hz, q) {
    var n = Math.max(1, Math.floor(ctx.sampleRate * dur));
    var buf = ctx.createBuffer(1, n, ctx.sampleRate);
    var d = buf.getChannelData(0);
    for (var i = 0; i < n; i++) { d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / n, 3); }
    var src = ctx.createBufferSource();
    var f = ctx.createBiquadFilter();
    var g = ctx.createGain();
    src.buffer = buf;
    f.type = 'bandpass';
    f.frequency.value = hz;
    f.Q.value = q || 2;
    g.gain.value = peak;
    src.connect(f);
    f.connect(g);
    g.connect(master);
    src.start(t);
  }

  var sounds = {
    // Sepete ekleme: tencere kapağı tıkı ve yükselen iki nota (~320 ms)
    add: function (t) {
      knock(t, 0.05, 0.5, 2400, 3);
      tone(587.3, t + 0.03, 0.14, 'triangle', 0.35);
      tone(880, t + 0.11, 0.21, 'triangle', 0.3);
    },
    // Çıkarma: yumuşak, inen ton; ceza hissi yok (~240 ms)
    remove: function (t) {
      tone(523.3, t, 0.24, 'sine', 0.28, 349.2);
    },
    // Kişi artır/azalt: tahta kaşık vuruşu, yüksek ya da alçak (~80 ms)
    up: function (t) { knock(t, 0.06, 0.6, 1500, 4); tone(784, t, 0.07, 'sine', 0.12); },
    down: function (t) { knock(t, 0.06, 0.6, 900, 4); tone(523.3, t, 0.07, 'sine', 0.12); },
    // Adım bitti: küçük zil (~260 ms)
    step: function (t) {
      tone(1318.5, t, 0.26, 'sine', 0.22);
      tone(1975.5, t, 0.16, 'sine', 0.06);
    },
    // Tüm adımlar bitti: kısa kutlama arpeji (~440 ms)
    done: function (t) {
      [523.3, 659.3, 784, 1046.5].forEach(function (f, i) { tone(f, t + i * 0.08, 0.2, 'triangle', 0.26); });
    },
    // Kaydırmada tabak yerine oturdu: çok kısa tık (~25 ms)
    tick: function (t) { knock(t, 0.025, 0.25, 3200, 1.5); }
  };

  function play(name) {
    if (!enabled || !sounds[name] || !audio()) { return; }
    sounds[name](ctx.currentTime + 0.005);
    if (navigator.vibrate && name !== 'tick' && navigator.userActivation && navigator.userActivation.isActive) {
      try { navigator.vibrate(10); } catch (e) { /* yetkisiz titreşim */ }
    }
  }

  function syncToggle() {
    document.querySelectorAll('[data-sound-toggle]').forEach(function (b) {
      b.setAttribute('aria-pressed', String(enabled));
      // Etiket sayfanın dilinde gelir (data-label-on/off); Ayarlar'daki anahtar adını başlığından alır.
      var label = b.getAttribute(enabled ? 'data-label-on' : 'data-label-off');
      if (label && !b.hasAttribute('aria-labelledby')) { b.setAttribute('aria-label', label); }
    });
  }

  document.addEventListener('click', function (e) {
    var toggle = e.target.closest('[data-sound-toggle]');
    if (!toggle) { return; }
    enabled = !enabled;
    try { localStorage.setItem(KEY, enabled ? 'acik' : 'kapali'); } catch (err) { /* yok say */ }
    syncToggle();
    play('step');
  });

  /* ---------- 2. Yemek kaydırma ---------- */
  function initCarousel() {
    var track = document.querySelector('[data-carousel]');
    if (!track) { return; }
    var cards = Array.prototype.slice.call(track.children);
    var active = -1;
    var userScrolled = false;
    var frame = 0;

    function layout() {
      frame = 0;
      var mid = track.scrollLeft + track.clientWidth / 2;
      var nearest = 0;
      var best = Infinity;
      cards.forEach(function (card, i) {
        var center = card.offsetLeft + card.offsetWidth / 2;
        var d = (center - mid) / card.offsetWidth; // -1 sol komşu, 0 orta, 1 sağ komşu
        var a = Math.min(1, Math.abs(d));
        if (Math.abs(d) < best) { best = Math.abs(d); nearest = i; }
        card.style.setProperty('--rot', (reduceMotion ? 0 : d * 50).toFixed(1) + 'deg');
        card.style.setProperty('--s', (1 - a * 0.22).toFixed(3));
        card.style.setProperty('--o', (1 - a * 0.75).toFixed(3));
      });
      if (nearest !== active) {
        if (active !== -1 && userScrolled) { play('tick'); }
        active = nearest;
      }
    }

    track.addEventListener('scroll', function () {
      if (!frame) { frame = requestAnimationFrame(layout); }
    }, { passive: true });
    ['pointerdown', 'wheel', 'touchstart', 'keydown'].forEach(function (ev) {
      track.addEventListener(ev, function () { userScrolled = true; }, { passive: true });
    });
    window.addEventListener('resize', layout);

    function go(step) {
      userScrolled = true;
      var target = cards[Math.max(0, Math.min(cards.length - 1, active + step))];
      track.scrollTo({ left: target.offsetLeft + target.offsetWidth / 2 - track.clientWidth / 2,
        behavior: reduceMotion ? 'auto' : 'smooth' });
    }
    var prev = document.querySelector('[data-carousel-prev]');
    var next = document.querySelector('[data-carousel-next]');
    if (prev) { prev.addEventListener('click', function () { go(-1); }); }
    if (next) { next.addEventListener('click', function () { go(1); }); }

    // Son bakılan tabağa dön (geri gelince aynı yemek ortada olsun)
    var saved = null;
    try { saved = sessionStorage.getItem('sofra-tabak'); } catch (e) { /* yok say */ }
    var start = 0;
    cards.forEach(function (c, i) { if (c.querySelector('[data-vt="' + saved + '"]')) { start = i; } });
    track.scrollLeft = cards[start].offsetLeft + cards[start].offsetWidth / 2 - track.clientWidth / 2;
    track.addEventListener('click', function (e) {
      var plate = e.target.closest('.plate-card') && e.target.closest('.plate-card').querySelector('[data-vt]');
      if (plate) { try { sessionStorage.setItem('sofra-tabak', plate.getAttribute('data-vt')); } catch (err) { /* yok say */ } }
    });
    layout();
  }

  /* Sayfalar arası geçişte aynı tabak yer değiştirir (view transition adı tarif adresidir; CSS'te de aynı ad verilir). */
  function nameTransitions() {
    document.querySelectorAll('.plate--hero[data-vt]').forEach(function (el) {
      el.style.viewTransitionName = el.getAttribute('data-vt');
    });
  }

  /* Listedeki tabaklardan yalnız gidilen ya da gelinen tarifinkine geçiş adı verir. */
  function plateFor(url) {
    var m = url && /\/tarif\/([^\/?#]+)/.exec(url);
    return m ? document.querySelector('.plate:not(.plate--hero)[data-vt="' + CSS.escape(decodeURIComponent(m[1])) + '"]') : null;
  }

  window.addEventListener('pageswap', function (e) {
    var el = e.viewTransition && e.activation && plateFor(e.activation.entry.url);
    if (el) { el.style.viewTransitionName = el.getAttribute('data-vt'); }
  });

  /* ---------- 3. Yerinde güncelleme ---------- */
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }

  function pressedSteps() {
    return Array.prototype.map.call(document.querySelectorAll('[data-steps] .step'), function (b) {
      return b.getAttribute('aria-pressed') === 'true';
    });
  }

  var reopening = false;

  function applyRegions(doc) {
    var oldCount = (document.querySelector('[data-count]') || {}).textContent;
    var steps = pressedSteps();
    var open = Array.prototype.map.call(document.querySelectorAll('details[data-key][open]'), function (d) {
      return d.getAttribute('data-key');
    });
    document.querySelectorAll('[data-region]').forEach(function (el) {
      var fresh = doc.querySelector('[data-region="' + el.getAttribute('data-region') + '"]');
      if (fresh) { el.replaceWith(fresh); } else { el.remove(); }
    });
    doc.querySelectorAll('[data-region]').forEach(function (fresh) {
      if (!document.querySelector('[data-region="' + fresh.getAttribute('data-region') + '"]')) {
        document.body.appendChild(fresh);
      }
    });
    var count = doc.querySelector('[data-count]');
    if (count) {
      document.querySelectorAll('[data-count]').forEach(function (c) {
        c.textContent = count.textContent;
        c.hidden = count.textContent.trim() === '0';
        if (count.textContent !== oldCount && !reduceMotion) {
          c.classList.remove('is-bump');
          void c.offsetWidth;
          c.classList.add('is-bump');
        }
      });
    }
    document.querySelectorAll('[data-steps] .step').forEach(function (b, i) {
      if (steps[i]) { b.setAttribute('aria-pressed', 'true'); }
    });
    reopening = true;
    open.forEach(function (key) {
      var d = document.querySelector('details[data-key="' + key + '"]');
      if (d) { d.open = true; }
    });
    setTimeout(function () { reopening = false; }, 0);
    var tag = document.querySelector('[data-region="tag"]');
    if (tag && !reduceMotion) { tag.classList.add('is-fresh'); }
    nameTransitions();
  }

  function swap(url, init, leaving) {
    var request = fetch(url, init).then(function (res) {
      if (!res.ok) { throw new Error(res.status); }
      return res.text().then(function (html) { return { url: res.url, html: html }; });
    });
    var pause = leaving ? wait(200) : Promise.resolve();
    return Promise.all([request, pause]).then(function (all) {
      var doc = new DOMParser().parseFromString(all[0].html, 'text/html');
      var run = function () { applyRegions(doc); };
      if (document.startViewTransition && !reduceMotion) {
        document.startViewTransition(run);
      } else {
        run();
      }
      return all[0].url;
    });
  }

  document.addEventListener('click', function (e) {
    var link = e.target.closest('a[data-swap]');
    if (!link || e.ctrlKey || e.metaKey || e.shiftKey) { return; }
    e.preventDefault();
    play(link.getAttribute('data-sound'));
    swap(link.href, { headers: { 'X-Sofra': 'parca' } }).then(function (url) {
      history.replaceState(null, '', url);
    }).catch(function () { location.href = link.href; });
  });

  document.addEventListener('submit', function (e) {
    var form = e.target;
    var button = e.submitter || form.querySelector('[type="submit"]');
    var sound = button && button.getAttribute('data-sound');
    if (form.hasAttribute('data-swap')) {
      e.preventDefault();
      play(sound);
      var leaving = form.getAttribute('data-leave');
      var item = leaving && form.closest(leaving);
      if (item && !reduceMotion) { item.classList.add('is-leaving'); }
      swap(form.action, { method: 'POST', body: new URLSearchParams(new FormData(form)) }, !!item)
        .then(function (url) { history.replaceState(null, '', url); })
        .catch(function () { form.submit(); });
      return;
    }
    if (sound && enabled) {
      // Sesi duymak için gönderimi kısa bekletir; ses kapalıysa beklemez.
      e.preventDefault();
      play(sound);
      setTimeout(function () { form.submit(); }, 170);
    }
  });

  /* ---------- 4. Adımlar ---------- */
  document.addEventListener('click', function (e) {
    var step = e.target.closest('[data-steps] .step');
    if (!step) { return; }
    var on = step.getAttribute('aria-pressed') !== 'true';
    step.setAttribute('aria-pressed', String(on));
    var all = document.querySelectorAll('[data-steps] .step');
    var doneCount = document.querySelectorAll('[data-steps] .step[aria-pressed="true"]').length;
    var msg = document.querySelector('[data-steps-done]');
    var finished = doneCount === all.length;
    if (msg) { msg.hidden = !finished; }
    play(on ? (finished ? 'done' : 'step') : 'down');
  });

  /* ---------- 5. Satır aç-kapa, kutlama ---------- */
  document.addEventListener('toggle', function (e) {
    if (reopening || !e.target.matches || !e.target.matches('details[data-key]')) { return; }
    play(e.target.open ? 'up' : 'down');
  }, true);

  /* ---------- 6. Tanıtım: 3 ekran yan yana kayar; nokta ya da çubuk hangi ekranda olduğunu gösterir ---------- */
  function initIntro() {
    var track = document.querySelector('[data-intro-track]');
    if (!track) { return; }
    var slides = track.querySelectorAll('.slide');
    var dots = document.querySelectorAll('.intro__dots li');
    var current = 0;
    function mark() {
      var i = Math.round(track.scrollLeft / Math.max(1, track.clientWidth));
      if (i === current) { return; }
      current = i;
      dots.forEach(function (d, k) { d.classList.toggle('is-on', k <= i); d.classList.toggle('is-now', k === i); });
      slides.forEach(function (s, k) { s.classList.toggle('is-here', k === i); });
    }
    function go(i) {
      var target = slides[Math.max(0, Math.min(slides.length - 1, i))];
      track.scrollTo({ left: target.offsetLeft, behavior: reduceMotion ? 'auto' : 'smooth' });
    }
    slides[0].classList.add('is-here');
    track.closest('[data-intro]').classList.add('is-live');
    dots.forEach(function (d, k) { d.classList.toggle('is-now', k === 0); });
    track.addEventListener('scroll', mark, { passive: true });
    document.addEventListener('click', function (e) {
      var next = e.target.closest('[data-intro-next]');
      if (!next) { return; }
      e.preventDefault();
      play('up');
      go(current + 1);
    });
    track.addEventListener('change', function (e) {
      if (!e.target.matches('[data-intro-pick]')) { return; }
      play('step');
      setTimeout(function () { go(2); }, reduceMotion ? 0 : 380);
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowRight') { go(current + 1); }
      if (e.key === 'ArrowLeft') { go(current - 1); }
    });
  }

  /* ---------- Pişirme modu ---------- */
  /* Adımları büyük yazıyla tek tek gösterir. Adımda "10 dakika" gibi süre varsa sayaç çıkar. Ekran kapanmaz (Wake Lock). */
  (function () {
    var idx = 0, timer = null, left = 0, lock = null;
    function dlg() { return document.querySelector('[data-cook]'); }
    function q(sel) { return dlg().querySelector(sel); }
    function texts() {
      return Array.prototype.map.call(document.querySelectorAll('[data-steps] .step__t'), function (s) { return s.textContent.trim(); });
    }
    function minutes(text) {
      var m = /(\d+)(?:\s*[-–]\s*\d+)?\s*(dakika|dk|saat|minutes?|mins?|hours?)/i.exec(text);
      if (!m) { return 0; }
      var n = parseInt(m[1], 10);
      return /saat|hour/i.test(m[2]) ? n * 60 : n;
    }
    function fmt(s) { var r = s % 60; return Math.floor(s / 60) + ':' + (r < 10 ? '0' : '') + r; }
    function stop() {
      if (timer) { clearInterval(timer); timer = null; }
      var t = q('[data-cook-timer]');
      if (t) { t.classList.remove('is-running'); }
    }
    function show(i) {
      var all = texts();
      if (!all.length) { return; }
      idx = Math.max(0, Math.min(i, all.length - 1));
      stop();
      q('[data-cook-text]').textContent = all[idx];
      q('[data-cook-pos]').textContent = (idx + 1) + ' / ' + all.length;
      var min = minutes(all[idx]);
      left = min * 60;
      q('[data-cook-timer]').hidden = !min;
      q('[data-cook-clock]').textContent = fmt(left);
      q('[data-cook-prev]').disabled = idx === 0;
      var last = idx === all.length - 1;
      q('[data-cook-next]').hidden = last;
      q('[data-cook-end]').hidden = !last;
      document.querySelectorAll('[data-steps] .step').forEach(function (b, k) {
        if (k < idx || (last && k === idx)) { b.setAttribute('aria-pressed', 'true'); }
      });
    }
    function tick() {
      left -= 1;
      q('[data-cook-clock]').textContent = left > 0 ? fmt(left) : dlg().getAttribute('data-done-text');
      if (left <= 0) {
        stop();
        play('done');
        if (navigator.vibrate) { navigator.vibrate([200, 100, 200]); }
      }
    }
    document.addEventListener('click', function (e) {
      var d = dlg();
      if (!d) { return; }
      if (e.target.closest('[data-cook-open]')) {
        var first = Array.prototype.findIndex.call(document.querySelectorAll('[data-steps] .step'), function (b) {
          return b.getAttribute('aria-pressed') !== 'true';
        });
        d.showModal();
        show(first === -1 ? 0 : first);
        if (navigator.wakeLock) { navigator.wakeLock.request('screen').then(function (l) { lock = l; }).catch(function () {}); }
        return;
      }
      if (!d.open) { return; }
      if (e.target.closest('[data-cook-next]')) { play('step'); show(idx + 1); }
      else if (e.target.closest('[data-cook-prev]')) { play('down'); show(idx - 1); }
      else if (e.target.closest('[data-cook-start]')) {
        if (timer) { stop(); return; }
        if (left <= 0) { show(idx); }
        q('[data-cook-timer]').classList.add('is-running');
        timer = setInterval(tick, 1000);
      } else if (e.target.closest('[data-cook-close]')) { d.close(); }
    });
    document.addEventListener('keydown', function (e) {
      var d = dlg();
      if (!d || !d.open) { return; }
      if (e.key === 'ArrowRight') { show(idx + 1); }
      if (e.key === 'ArrowLeft') { show(idx - 1); }
    });
    document.addEventListener('close', function (e) {
      if (e.target.matches && e.target.matches('[data-cook]')) {
        stop();
        if (lock) { lock.release().catch(function () {}); lock = null; }
      }
    }, true);
  })();

  /* Tabakla gelindiyse servis dönüşü oynamaz: tabak zaten geçişle geldi. */
  window.addEventListener('pagereveal', function (e) {
    if (!e.viewTransition) { return; }
    document.documentElement.classList.add('vt-arrived');
    var from = window.navigation && navigation.activation && navigation.activation.from;
    var el = from && plateFor(from.url);
    if (el) {
      el.style.viewTransitionName = el.getAttribute('data-vt');
      e.viewTransition.finished.then(function () { el.style.viewTransitionName = ''; });
    }
  });

  document.addEventListener('DOMContentLoaded', function () {
    syncToggle();
    nameTransitions();
    initCarousel();
    initIntro();
    document.querySelectorAll('.tile').forEach(function (t, i) { t.style.setProperty('--i', String(Math.min(i, 12))); });
    if (document.querySelector('[data-celebrate]')) { play('done'); }
  });
})();

/* PWA: service worker yalnız kabuğu (css, js, ikon) önbelleğe alır; sayfalar ve fiyatlar hep sunucudan gelir. */
if ('serviceWorker' in navigator) {
  window.addEventListener('load', function () {
    navigator.serviceWorker.register('/sw.js').catch(function () { /* desteklenmiyorsa site yine çalışır */ });
  });
}
