/*
 * Sofra ses motoru (önizleme). Tüm sesler Web Audio ile koddan üretilir: dosya yok, telif yok.
 * Kural: her ses en çok 450 ms. Ses tek başına bilgi taşımaz; ekranda görsel karşılığı olur.
 */
(function () {
  'use strict';
  var ctx = null;
  var master = null;

  function open() {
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

  function tone(freq, start, dur, type, peak, glideTo) {
    var osc = ctx.createOscillator();
    var gain = ctx.createGain();
    osc.type = type || 'sine';
    osc.frequency.setValueAtTime(freq, start);
    if (glideTo) { osc.frequency.exponentialRampToValueAtTime(glideTo, start + dur); }
    gain.gain.setValueAtTime(0.0001, start);
    gain.gain.exponentialRampToValueAtTime(peak || 0.3, start + 0.008);
    gain.gain.exponentialRampToValueAtTime(0.0001, start + dur);
    osc.connect(gain);
    gain.connect(master);
    osc.start(start);
    osc.stop(start + dur + 0.02);
  }

  var SOUNDS = {
    tap: function (t) { tone(1800, t, 0.025, 'sine', 0.12); },
    add: function (t) { tone(660, t, 0.07, 'sine', 0.3); tone(990, t + 0.07, 0.12, 'sine', 0.3); },
    remove: function (t) { tone(440, t, 0.14, 'triangle', 0.25, 300); },
    step_next: function (t) { tone(720, t, 0.05, 'sine', 0.22); tone(1080, t + 0.05, 0.07, 'sine', 0.16); },
    order_done: function (t) {
      tone(523.25, t, 0.09, 'sine', 0.28);
      tone(659.25, t + 0.09, 0.09, 'sine', 0.28);
      tone(783.99, t + 0.18, 0.09, 'sine', 0.28);
      tone(1046.5, t + 0.27, 0.22, 'sine', 0.3);
    },
    error: function (t) { tone(240, t, 0.2, 'triangle', 0.28, 170); }
  };

  window.SofraSound = {
    play: function (name) {
      var c = open();
      if (!c || !SOUNDS[name]) { return; }
      SOUNDS[name](c.currentTime + 0.01);
      if (navigator.vibrate && (name === 'add' || name === 'order_done')) { navigator.vibrate(name === 'add' ? 12 : [18, 40, 18]); }
    }
  };

  document.addEventListener('click', function (e) {
    var el = e.target.closest('[data-sound]');
    if (el) { window.SofraSound.play(el.getAttribute('data-sound')); }
  });
})();
