                                                                                       
(function () {
  'use strict';
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  var fine = window.matchMedia('(hover: hover) and (pointer: fine)').matches;

                                       
  var hero = document.querySelector('.hero');
  if (hero) {
    var ticking = false;
    window.addEventListener('scroll', function () {
      if (ticking) return;
      ticking = true;
      requestAnimationFrame(function () {
        hero.style.setProperty('--py', Math.min(window.scrollY * 0.25, 80) + 'px');
        ticking = false;
      });
    }, { passive: true });
  }

                                    
  if (fine) {
    document.querySelectorAll('.car').forEach(function (card) {
      card.addEventListener('pointermove', function (e) {
        var r = card.getBoundingClientRect();
        var x = (e.clientX - r.left) / r.width - 0.5;
        var y = (e.clientY - r.top) / r.height - 0.5;
        card.style.setProperty('--ry', (x * 5).toFixed(2) + 'deg');
        card.style.setProperty('--rx', (-y * 4).toFixed(2) + 'deg');
      });
      card.addEventListener('pointerleave', function () {
        card.style.removeProperty('--ry');
        card.style.removeProperty('--rx');
      });
    });
  }

                                                                             
  var targets = document.querySelectorAll('.quote__total strong, .kpi__value');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (!en.isIntersecting) return;
        io.unobserve(en.target);
        countUp(en.target);
      });
    }, { threshold: 0.4 });
    targets.forEach(function (el) { io.observe(el); });
  }
  function countUp(el) {
    var text = el.textContent;
    var m = text.match(/\d[\d.,]*/);
    if (!m) return;
    var raw = m[0];
    var grouped = /^\d{1,3}([.,]\d{3})+$/.test(raw);
    var plain = /^\d{2,}$/.test(raw);
    if (!grouped && !plain) return;
    var digits = raw.replace(/[^\d]/g, '');
    var end = parseInt(digits, 10);
    var sep = raw.indexOf(',') >= 0 && raw.indexOf('.') < 0 ? ',' : '.';
    var start = performance.now(), dur = 900;
    function fmt(n) { return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, sep); }
    function tick(t) {
      var p = Math.min((t - start) / dur, 1);
      var eased = 1 - Math.pow(1 - p, 3);
      el.textContent = text.replace(raw, fmt(Math.round(end * eased)));
      if (p < 1) requestAnimationFrame(tick); else el.textContent = text;
    }
    requestAnimationFrame(tick);
  }
})();
