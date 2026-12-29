'use strict';

const pickData = (res) => Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : (Array.isArray(res?.content) ? res.content : []));
const esc = (v) => String(v ?? '').replace(/[&<>'"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' }[c]));
const short = (v, n = 90) => {
  const s = String(v || '').trim();
  return s.length > n ? `${s.slice(0, n)}...` : s;
};

function renderMini(items, type) {
  if (!items.length) return '<p>Chưa có dữ liệu trong database.</p>';
  return items.slice(0, 5).map((x) => {
    if (type === 'lesson') return `<div class="mini-item"><b>${esc(x.title)}</b><small>${esc(short(x.description || x.content))}</small></div>`;
    if (type === 'vocabulary') return `<div class="mini-item"><b>${esc(x.word)} ${esc(x.phonetic || '')}</b><small>${esc(x.meaningVi || x.meaningEn || x.exampleSentence || '')}</small></div>`;
    return `<div class="mini-item"><b>${esc(short(x.question, 72))}</b><small>${esc(x.level || '')} ${x.lesson?.title ? '• ' + esc(x.lesson.title) : ''}</small></div>`;
  }).join('');
}

async function initLearningMenu() {
  const [lessonsRes, vocabularyRes, exercisesRes, grammarsRes] = await Promise.all([
    EnglishAIAPI.lessons(false),
    EnglishAIAPI.vocabularies(),
    EnglishAIAPI.exercises(),
    EnglishAIAPI.grammars(),
  ]);

  const lessons = pickData(lessonsRes);
  const vocabulary = pickData(vocabularyRes);
  const exercises = pickData(exercisesRes);
  const grammars = pickData(grammarsRes);

  document.getElementById('statLessons').textContent = lessons.length;
  document.getElementById('statVocabulary').textContent = vocabulary.length;
  document.getElementById('statExercises').textContent = exercises.length;
  document.getElementById('statGrammar').textContent = grammars.length;

  document.getElementById('latestLessons').innerHTML = renderMini(lessons, 'lesson');
  document.getElementById('latestVocabulary').innerHTML = renderMini(vocabulary, 'vocabulary');
  document.getElementById('latestExercises').innerHTML = renderMini(exercises, 'exercise');
}

initLearningMenu().catch((err) => {
  ['latestLessons', 'latestVocabulary', 'latestExercises'].forEach(id => {
    const el = document.getElementById(id);
    if (el) el.innerHTML = `<div class="error-box">${esc(err.message)}</div>`;
  });
});
