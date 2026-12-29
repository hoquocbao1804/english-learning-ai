
'use strict';

(function initVocabularyPage() {
  const api = window.EnglishAIAPI;
  const grid = document.getElementById('vocabGrid');
  const search = document.getElementById('vocabSearch');
  if (!api || !grid) return;

  const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;'
  }[c]));
  let words = [];

  function unwrap(response) { return Array.isArray(response) ? response : (response?.data || []); }

  function render() {
    const q = String(search?.value || '').toLowerCase().trim();
    const active = document.querySelector('[data-vocab].active')?.dataset.vocab || 'all';
    const rows = words.filter(w => {
      const lessonTitle = w.lesson?.title || '';
      const text = `${w.word || ''} ${w.meaningVi || ''} ${w.meaningEn || ''} ${w.wordType || ''} ${w.level || ''} ${lessonTitle}`.toLowerCase();
      return (!q || text.includes(q)) && (active === 'all' || w.level === active || w.wordType === active || lessonTitle === active);
    });

    if (!rows.length) {
      grid.innerHTML = '<div class="empty">Chưa có từ vựng phù hợp trong dữ liệu backend.</div>';
      return;
    }

    grid.innerHTML = rows.map(w => `
      <article class="learn-card vocab-card">
        <div class="top-line"></div>
        <div class="card-head"><div><div class="word-title">${esc(w.word || '')}<button class="learn-btn ghost speak" type="button" data-word="${esc(w.word || '')}">🔊</button></div><div class="phonetic">${esc(w.phonetic || '')}</div></div></div>
        <div class="badge-row"><span class="chip">${esc(w.wordType || '—')}</span><span class="chip active">${esc(w.level || '—')}</span></div>
        <div class="meaning">${esc(w.meaningVi || w.meaningEn || 'Chưa có nghĩa')}</div>
        ${w.exampleSentence ? `<button class="learn-btn ghost toggle-example" type="button">Xem ví dụ ▼</button><div class="example"><em>“${esc(w.exampleSentence)}”</em></div>` : ''}
      </article>`).join('');
  }

  search?.addEventListener('input', render);
  document.querySelectorAll('[data-vocab]').forEach(button => button.addEventListener('click', () => {
    document.querySelectorAll('[data-vocab]').forEach(x => x.classList.remove('active'));
    button.classList.add('active');
    render();
  }));
  grid.addEventListener('click', event => {
    const toggle = event.target.closest('.toggle-example');
    if (toggle) toggle.closest('.learn-card')?.classList.toggle('open');
    const speak = event.target.closest('.speak');
    if (speak && window.speechSynthesis) window.speechSynthesis.speak(new SpeechSynthesisUtterance(speak.dataset.word));
  });

  grid.innerHTML = '<div class="empty">Đang tải từ vựng...</div>';
  api.vocabularies().then(response => { words = unwrap(response); render(); })
    .catch(error => { grid.innerHTML = `<div class="empty">${esc(error.message || 'Không tải được từ vựng từ backend.')}</div>`; });
})();
