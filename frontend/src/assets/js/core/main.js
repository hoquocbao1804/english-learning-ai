'use strict';
// Smooth scroll for anchor links within the same page.
document.addEventListener('click', event => {
  const link = event.target.closest('a[href^="#"]');
  if (!link) return;

  const id = link.getAttribute('href');
  if (!id || id === '#') return;

  const target = document.querySelector(id);
  if (!target) return;

  event.preventDefault();
  target.scrollIntoView({ behavior: 'smooth', block: 'start' });
});

// Toggle elevated header on scroll
(function() {
  const header = document.querySelector('.site-header');
  if (!header) return;

  let ticking = false;

  function update() {
    const scrolled = window.scrollY > 20;
    header.classList.toggle('scrolled', scrolled);
    ticking = false;
  }

  function onScroll() {
    if (!ticking) {
      window.requestAnimationFrame(update);
      ticking = true;
    }
  }

  document.addEventListener('scroll', onScroll, { passive: true });
  update();
})();

