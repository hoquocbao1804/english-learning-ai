
'use strict';

(function initPracticePage() {
  const api = window.EnglishAIAPI;
  const grid = document.getElementById('exercisesGrid');
  if (!api || !grid) return;

  const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;'
  }[c]));

  let exercises = [];

  function unwrap(response) {
    return Array.isArray(response) ? response : (response?.data || []);
  }

  function renderStats(results) {
    const rows = Array.isArray(results) ? results : [];
    const attemptedIds = new Set(rows.map(r => r.exercise?.id ?? r.exerciseId).filter(Boolean));
    const correct = rows.filter(r => r.isCorrect === true || r.correct === true).length;
    const score = rows.reduce((sum, r) => sum + Number(r.score || 0), 0);
    document.getElementById('practiceTotalExercises').textContent = String(exercises.length);
    document.getElementById('practiceCompletedExercises').textContent = String(attemptedIds.size);
    document.getElementById('practiceAccuracy').textContent = rows.length ? `${Math.round(correct * 100 / rows.length)}%` : '--';
    document.getElementById('practicePoints').textContent = rows.length ? String(Math.round(score)) : '--';
  }

  function render() {
    const q = String(document.querySelector('[data-search]')?.value || '').toLowerCase().trim();
    const active = document.querySelector('[data-filter].active')?.dataset.filter || 'all';
    const filtered = exercises.filter(x => {
      const haystack = `${x.question || ''} ${x.questionType || ''} ${x.category || ''} ${x.level || ''}`.toLowerCase();
      const type = x.category || x.questionType || '';
      return (!q || haystack.includes(q)) && (active === 'all' || type === active);
    });

    if (!filtered.length) {
      grid.innerHTML = '<div class="empty">Chưa có bài tập phù hợp trong dữ liệu backend.</div>';
      return;
    }

    grid.innerHTML = filtered.map(x => `
      <article class="learn-card">
        <div class="top-line"></div>
        <div class="card-head"><div class="card-icon">🧩</div><span class="chip active">${esc(x.level || '—')}</span></div>
        <h3 class="card-title">${esc(x.question || `Bài tập #${x.id}`)}</h3>
        <p class="card-desc">${esc(x.category || x.questionType || 'Bài tập')}</p>
        <div class="badge-row"><span class="chip">${esc(x.questionType || 'QUESTION')}</span></div>
        <div class="hero-actions"><a class="learn-btn gradient" href="exercise.html?lessonId=${encodeURIComponent(x.lessonId || x.lesson?.id || '')}">Bắt đầu</a></div>
      </article>`).join('');
  }

  async function load() {
    grid.innerHTML = '<div class="empty">Đang tải bài tập...</div>';
    try {
      exercises = unwrap(await api.exercises());
      let results = [];
      try { results = unwrap(await api.myExerciseResults()); } catch (_) { /* stats remain empty if unavailable */ }
      renderStats(results);
      render();
    } catch (error) {
      grid.innerHTML = `<div class="empty">${esc(error.message || 'Không tải được bài tập từ backend.')}</div>`;
      renderStats([]);
    }
  }

  document.querySelector('[data-search]')?.addEventListener('input', render);
  document.querySelectorAll('[data-filter]').forEach(button => button.addEventListener('click', () => {
    document.querySelectorAll('[data-filter]').forEach(x => x.classList.remove('active'));
    button.classList.add('active');
    render();
  }));

  load();
})();
