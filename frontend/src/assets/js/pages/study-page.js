'use strict';

const root = document.getElementById('studyRoot');
const bc = document.getElementById('breadcrumb');

let units = [];
let lessons = [];
let currentLesson = null;
let lessonSections = [];
let vocabularies = [];
let exercises = [];
let lessonProgress = [];
let activeRecorder = null;
let activeRecordButton = null;
let recordedChunks = [];
let recordedAudioUrl = null;
let grammarOpen = new Set(['0']);
let vocabFilter = 'all';
let nav = { view: 'units', unitId: null, lessonId: null, tab: 'grammar' };

const API_BASE = (window.EnglishAIAPI?.baseUrl || 'http://localhost:8080').replace(/\/$/, '');

function getToken() { return localStorage.getItem('englishai_token'); }

async function apiFetch(path, options = {}) {
  if (!window.EnglishAIAPI?.request) {
    throw new Error('EnglishAIAPI chưa được khởi tạo.');
  }
  return window.EnglishAIAPI.request(path, options);
}

function apiData(res) { return Array.isArray(res) ? res : (res?.data || []); }
function esc(value) {
  return String(value ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' }[c]));
}
function normalize(value) { return String(value ?? '').trim().toLowerCase(); }
function lessonTypeVi(type) {
  const map = { VOCABULARY: 'Từ vựng', GRAMMAR: 'Ngữ pháp', READING: 'Đọc hiểu', LISTENING: 'Nghe', SPEAKING: 'Nói', WRITING: 'Viết', PRACTICE: 'Luyện tập' };
  return map[String(type || '').toUpperCase()] || 'Bài học';
}
function iconForType(type) {
  const map = { VOCABULARY: '🧩', GRAMMAR: '📖', READING: '📚', LISTENING: '🎧', SPEAKING: '💬', WRITING: '✍️', PRACTICE: '🏆' };
  return map[String(type || '').toUpperCase()] || '📘';
}
function progressForUnit(unit) {
  const related = lessonProgress.filter(item => Number(item?.lesson?.unitId) === Number(unit?.id));
  if (!related.length) return 0;
  const total = related.reduce((sum, item) => sum + Math.max(0, Math.min(100, Number(item.progressPercent || 0))), 0);
  return Math.round(total / related.length);
}
function currentLessonProgress() {
  return lessonProgress.find(item => Number(item?.lesson?.id) === Number(nav.lessonId)) || null;
}
async function refreshLessonProgress() {
  if (!getToken()) { lessonProgress = []; return; }
  try { lessonProgress = apiData(await apiFetch('/api/learning/progress')); }
  catch (error) { console.warn('Không tải được tiến độ học:', error); lessonProgress = []; }
}
async function saveLessonProgress(percent) {
  if (!getToken() || !nav.lessonId) return null;
  const existing = currentLessonProgress();
  const oldValue = Number(existing?.progressPercent || 0);
  const safe = Math.max(oldValue, Math.max(0, Math.min(100, Number(percent || 0))));
  if (safe === oldValue && existing) return existing;
  const response = await apiFetch(`/api/learning/lessons/${encodeURIComponent(nav.lessonId)}/progress`, {
    method: 'PUT',
    body: JSON.stringify({ progressPercent: safe })
  });
  const saved = response?.data || response;
  const index = lessonProgress.findIndex(item => Number(item?.lesson?.id) === Number(nav.lessonId));
  if (index >= 0) lessonProgress[index] = saved; else lessonProgress.push(saved);
  return saved;
}
function splitContent(content) {
  return String(content || '').split(/\n{2,}|\r?\n/).map(x => x.trim()).filter(Boolean);
}
function getUnit() { return units.find(u => Number(u.id) === Number(nav.unitId)); }
function getVocabType(vocab) { return String(vocab.wordType || vocab.pos || vocab.type || '').toLowerCase(); }
function typeLabel(type) {
  const map = { noun: 'Danh từ', verb: 'Động từ', adjective: 'Tính từ', adverb: 'Trạng từ', phrase: 'Cụm từ', conjunction: 'Liên từ', preposition: 'Giới từ' };
  return map[String(type || '').toLowerCase()] || (type || 'Từ vựng');
}

function renderBreadcrumb() {
  if (!bc) return;
  if (nav.view === 'units') { bc.hidden = true; return; }
  const unit = getUnit();
  const lesson = lessons.find(l => Number(l.id) === Number(nav.lessonId));
  bc.hidden = false;
  bc.innerHTML = `
    <button data-go="units">⌂ Học tập</button>
    ${unit ? `<span>›</span><button data-go="lessons">${esc(unit.title)}</button>` : ''}
    ${lesson ? `<span>›</span><span>${esc(lesson.title)}</span>` : ''}
  `;
}

function unitTheme(index) {
  const themes = [
    { icon: '📘', name: 'Grammar', gradient: 'linear-gradient(135deg,#2563eb,#06b6d4)' },
    { icon: '🧩', name: 'Vocabulary', gradient: 'linear-gradient(135deg,#06b6d4,#14b8a6)' },
    { icon: '🎧', name: 'Listening', gradient: 'linear-gradient(135deg,#14b8a6,#22c55e)' },
    { icon: '📚', name: 'Reading', gradient: 'linear-gradient(135deg,#6366f1,#8b5cf6)' },
    { icon: '✍️', name: 'Writing', gradient: 'linear-gradient(135deg,#8b5cf6,#ec4899)' },
    { icon: '💬', name: 'Speaking', gradient: 'linear-gradient(135deg,#f59e0b,#f97316)' },
    { icon: '🧠', name: 'Review', gradient: 'linear-gradient(135deg,#0ea5e9,#2563eb)' },
    { icon: '🏆', name: 'Practice', gradient: 'linear-gradient(135deg,#22c55e,#16a34a)' },
    { icon: '🔥', name: 'Challenge', gradient: 'linear-gradient(135deg,#f43f5e,#fb7185)' },
    { icon: '🚀', name: 'Final', gradient: 'linear-gradient(135deg,#0f172a,#475569)' }
  ];
  return themes[index % themes.length];
}

function renderUnits() {
  nav = { view: 'units', unitId: null, lessonId: null, tab: 'grammar' };
  renderBreadcrumb();
  if (!units.length) {
    root.innerHTML = `
      <section class="unit-page-shell">
        <div class="unit-topbar-card">
          <div class="unit-brand-block">
            <div class="unit-brand-icon">📘</div>
            <div>
              <p class="eyebrow">English AI</p>
              <h1>Chương trình học</h1>
            </div>
          </div>
          <span class="unit-level-pill">0 Unit</span>
        </div>
        <div class="empty">Chưa có Unit trong database.</div>
      </section>`;
    return;
  }

  const avg = Math.round(units.reduce((sum, unit, index) => sum + progressForUnit(unit), 0) / units.length);
  const completed = units.filter((unit, index) => progressForUnit(unit) >= 100).length;

  root.innerHTML = `
    <section class="unit-page-shell">
      <header class="unit-topbar-card">
        <div class="unit-brand-block">
          <div class="unit-brand-icon">📘</div>
          <div>
            <p class="eyebrow">English AI Learning</p>
            <h1>Chương trình học</h1>
          </div>
        </div>
        <span class="unit-level-pill">${units.length} Unit</span>
      </header>

      <section class="unit-hero-card">
        <div>
          <span class="unit-kicker">Lộ trình học tập</span>
          <h2>Chọn Unit để bắt đầu học</h2>
          <p>Học theo từng Unit. Mỗi Unit gồm ngữ pháp, từ vựng và bài tập luyện tập.</p>
        </div>
        <div class="unit-stat-wrap">
          <div class="unit-stat"><b>${avg}%</b><span>Tổng tiến độ</span></div>
          <div class="unit-stat"><b>${completed}/${units.length}</b><span>Hoàn thành</span></div>
        </div>
      </section>

      <section class="unit-path-grid">
        ${units.slice(0, 10).map((unit, index) => {
          const progress = progressForUnit(unit);
          const theme = unitTheme(index);
          const status = progress >= 100 ? 'Hoàn thành' : progress > 0 ? 'Đang học' : 'Sẵn sàng';
          return `
            <article class="unit-path-card" data-unit="${unit.id}">
              <div class="unit-path-top" style="background:${theme.gradient}">
                <div class="unit-path-icon">${theme.icon}</div>
                <div class="unit-path-number">Unit ${String(index + 1).padStart(2, '0')}</div>
              </div>
              <div class="unit-path-body">
                <div class="unit-path-meta">
                  <span class="unit-chip">${esc(unit.level || 'BEGINNER')}</span>
                  <span class="unit-chip soft">${status}</span>
                </div>
                <h3>${esc(unit.title)}</h3>
                <p>${esc(unit.description || 'Nội dung Unit đang được cập nhật.')}</p>
                <div class="unit-progress-head">
                  <span>Tiến độ</span>
                  <b>${progress}%</b>
                </div>
                <div class="unit-progress-track"><span style="width:${progress}%;background:${theme.gradient}"></span></div>
                <button class="unit-start-btn" data-unit="${unit.id}">
                  Vào Unit <span>›</span>
                </button>
              </div>
            </article>`;
        }).join('')}
      </section>
    </section>`;
}

async function renderLessons(unitId) {
  nav = { view: 'lessons', unitId, lessonId: null, tab: 'grammar' };
  renderBreadcrumb();
  const unit = getUnit();
  root.innerHTML = `<button class="btn ghost back-btn" data-go="units">← Quay lại</button><section class="study-hero"><div><h1>${esc(unit?.title || 'Unit')}</h1><p>Đang tải bài học...</p></div></section>`;
  try { lessons = apiData(await window.EnglishAIAPI.unitLessons(unitId)); }
  catch (error) { root.innerHTML = `<button class="btn ghost back-btn" data-go="units">← Quay lại</button><div class="empty">Không tải được bài học: ${esc(error.message)}</div>`; return; }
  renderBreadcrumb();
  root.innerHTML = `
    <button class="btn ghost back-btn" data-go="units">← Quay lại</button>
    <section class="study-hero lesson-hero">
      <div><h1>${esc(unit?.title || 'Unit')}</h1><p>${esc(unit?.description || 'Chọn một bài nhỏ để học nội dung, từ vựng và luyện tập.')}</p></div>
      <div class="hero-metrics"><div><b>${lessons.length}</b><span>Bài nhỏ</span></div></div>
    </section>
    <section class="lesson-list">
      ${lessons.length ? lessons.map((lesson, index) => `
        <article class="lesson-row modern-lesson" data-lesson="${lesson.id}">
          <div class="step">${String(index + 1).padStart(2, '0')}</div>
          <div class="lesson-content">
            <span class="badge active">${iconForType(lesson.lessonType)} ${esc(lessonTypeVi(lesson.lessonType))}</span>
            <h3>${esc(lesson.title)}</h3>
            <p>${esc(lesson.description || 'Bài học gồm ngữ pháp, từ vựng và bài tập luyện tập.')}</p>
            <div class="meta"><span>📖 Ngữ pháp</span><span>🧩 Từ vựng</span><span>✍️ Bài tập</span></div>
          </div>
          <button class="btn primary">Bắt đầu học ›</button>
        </article>`).join('') : '<div class="empty">Unit này chưa có bài học.</div>'}
    </section>`;
}

async function loadLessonExtraData(lessonId) {
  lessonSections = [];
  vocabularies = [];
  exercises = [];
  const [sectionRes, vocabularyRes, exerciseRes] = await Promise.allSettled([
    apiFetch(`/api/lessons/${encodeURIComponent(lessonId)}/sections`),
    apiFetch(`/api/vocabularies?lessonId=${encodeURIComponent(lessonId)}`),
    apiFetch(`/api/exercises?lessonId=${encodeURIComponent(lessonId)}`)
  ]);
  if (sectionRes.status === 'fulfilled') lessonSections = apiData(sectionRes.value);
  if (vocabularyRes.status === 'fulfilled') vocabularies = apiData(vocabularyRes.value).filter(v => !v.lesson?.id || Number(v.lesson.id) === Number(lessonId));
  if (exerciseRes.status === 'fulfilled') exercises = apiData(exerciseRes.value).filter(e => e.lessonId == null || Number(e.lessonId) === Number(lessonId));
}

function lessonTextSource() {
  if (lessonSections.length) {
    return lessonSections.map(section => [section.title, section.content].filter(Boolean).join('\n')).join('\n\n');
  }
  return currentLesson?.content || currentLesson?.description || '';
}

async function renderLessonDetail(lessonId, tab = 'grammar') {
  nav = { ...nav, view: 'lesson-detail', lessonId, tab };

  const lessonInList = lessons.find(l => Number(l.id) === Number(lessonId));
  currentLesson = lessonInList;

  renderBreadcrumb();

  if (!currentLesson) {
    root.innerHTML = '<div class="empty">Không tìm thấy bài học.</div>';
    return;
  }

  root.innerHTML = `<section class="plain-loading"><h2>${esc(currentLesson.title)}</h2><p>Đang tải nội dung bài học...</p></section>`;

  try {
    const lessonRes = await apiFetch(`/api/lessons/${encodeURIComponent(lessonId)}`);
    const fullLesson = lessonRes?.data || lessonRes;

    currentLesson = {
      ...lessonInList,
      ...fullLesson
    };
  } catch (error) {
    console.warn('Không tải được nội dung chi tiết bài học:', error);
  }

  await loadLessonExtraData(lessonId);

  try { await saveLessonProgress(10); }
  catch (error) { console.warn('Không lưu được tiến độ mở bài:', error); }

  grammarOpen = new Set(['0']);
  vocabFilter = 'all';

  drawLessonDetail();
}

function lessonGrammarItems() {
  const content = currentLesson.content || currentLesson.description || '';
  const parts = splitContent(content);
  if (!parts.length) return [{ title: currentLesson.title, formula: '', explanation: 'Nội dung bài học đang được cập nhật.', note: '', examples: [] }];
  return parts.map((text, index) => {
    const formulaMatch = text.match(/(?:công thức|formula|structure|cấu trúc)\s*[:：-]\s*(.+)$/i);
    const isExample = /(^|\b)(ví dụ|example|e\.g|vd[:：])/i.test(text);
    return {
      id: String(index),
      title: index === 0 ? currentLesson.title : `Mục ${index + 1}`,
      formula: formulaMatch ? formulaMatch[1] : '',
      explanation: text,
      note: index === 0 ? currentLesson.description : '',
      examples: isExample ? [{ en: text, vi: '' }] : []
    };
  });
}

function drawLessonDetail() {
  const unit = getUnit();
  root.innerHTML = `
    <div class="plain-lesson-app">
      <header class="app-header lesson-ui-header">
        <div class="lesson-wide-container">
          <div class="topbar">
            <div class="brand">
              <button class="mini-back" data-go="lessons" title="Quay lại">‹</button>
              <div class="brand-icon">${iconForType(currentLesson.lessonType)}</div>
              <div>
                <p class="eyebrow">${esc(unit?.title || 'Unit')}</p>
                <h1>${esc(currentLesson.title)}</h1>
              </div>
            </div>
            <div class="level-badge">${esc(currentLesson.level || unit?.level || 'BEGINNER')}</div>
          </div>
          <nav class="tabs plain-tabs" aria-label="Learning tabs">
            <button class="tab-btn ${nav.tab === 'grammar' ? 'active' : ''}" data-tab="grammar">📖 Ngữ pháp</button>
            <button class="tab-btn ${nav.tab === 'vocab' ? 'active' : ''}" data-tab="vocab">🧩 Từ vựng</button>
            <button class="tab-btn ${nav.tab === 'exercise' ? 'active' : ''}" data-tab="exercise">✍️ Bài tập</button>
          </nav>
        </div>
      </header>
      <main class="lesson-wide-container main-content lesson-workspace">
        ${renderUnitSidebar()}
        <section class="tab-panel active lesson-primary-content">
          ${nav.tab === 'grammar' ? renderGrammarTab() : ''}
          ${nav.tab === 'vocab' ? renderVocabTab() : ''}
          ${nav.tab === 'exercise' ? renderExerciseTab() : ''}
        </section>
        ${renderLessonSidebar()}
      </main>
    </div>`;
  bindLessonVideoErrors();
}

function renderUnitSidebar() {
  return `<aside class="lesson-sidebar unit-sidebar" aria-label="Danh sách Unit">
    <div class="sidebar-heading"><span>Lộ trình</span><b>${units.length} Unit</b></div>
    <div class="sidebar-scroll">
      ${units.map((item, index) => `<button class="sidebar-unit ${Number(item.id) === Number(nav.unitId) ? 'active' : ''}" data-unit="${item.id}">
        <span class="sidebar-number">${String(index + 1).padStart(2, '0')}</span>
        <span><strong>${esc(item.title)}</strong><small>${esc(item.level || 'BEGINNER')}</small></span>
      </button>`).join('')}
    </div>
  </aside>`;
}

function renderLessonSidebar() {
  return `<aside class="lesson-sidebar lesson-side-panel">
    <div class="sidebar-heading"><span>Bài trong Unit</span><b>${lessons.length} bài</b></div>
    <div class="lesson-mini-list">
      ${lessons.map((item, index) => `<button class="lesson-mini-item ${Number(item.id) === Number(nav.lessonId) ? 'active' : ''}" data-lesson="${item.id}">
        <span>${index + 1}</span><div><strong>${esc(item.title)}</strong><small>${iconForType(item.lessonType)} ${esc(lessonTypeVi(item.lessonType))}</small></div>
      </button>`).join('')}
    </div>
    <button class="check-btn complete-lesson" type="button" ${Number(currentLessonProgress()?.progressPercent || 0) >= 100 ? 'disabled' : ''}>
      ${Number(currentLessonProgress()?.progressPercent || 0) >= 100 ? 'Đã hoàn thành ✓' : '✓ Hoàn thành bài'}
    </button>
  </aside>`;
}

function safeVideoInfo(rawUrl) {
  const value = String(rawUrl || '').trim();
  if (!value) return null;
  if (!/^https?:\/\//i.test(value)) return { type: 'invalid' };
  try {
    const url = new URL(value);
    let youtubeId = '';
    const host = url.hostname.toLowerCase().replace(/^www\./, '');
    if (host === 'youtu.be') youtubeId = url.pathname.split('/').filter(Boolean)[0] || '';
    if (['youtube.com', 'm.youtube.com', 'youtube-nocookie.com'].includes(host)) {
      youtubeId = url.searchParams.get('v') || (url.pathname.match(/\/(?:embed|shorts)\/([^/?]+)/)?.[1] || '');
    }
    if (/^[\w-]{6,20}$/.test(youtubeId)) return { type: 'youtube', url: `https://www.youtube-nocookie.com/embed/${youtubeId}` };
    if (host === 'drive.google.com') {
      const driveId = url.pathname.match(/^\/file\/d\/([A-Za-z0-9_-]+)(?:\/.*)?$/)?.[1] || '';
      if (driveId) return { type: 'drive', url: `https://drive.google.com/file/d/${driveId}/preview` };
    }
    if (/\.(mp4|webm)$/i.test(url.pathname)) {
      return { type: 'file', url: value, mime: /\.webm$/i.test(url.pathname) ? 'video/webm' : 'video/mp4' };
    }
    return { type: 'invalid' };
  } catch { return { type: 'invalid' }; }
}

function renderGrammarVideo() {
  const video = safeVideoInfo(currentLesson?.videoUrl);
  if (!video) return '';
  if (video.type === 'invalid') {
    return `<section class="grammar-video-card video-load-failed"><div class="video-label"><span>▶ Video bài học</span></div><div class="video-error">Không tải được video bài học</div></section>`;
  }
  const player = video.type === 'youtube' || video.type === 'drive'
    ? `<iframe data-video-player src="${esc(video.url)}" title="Video bài học: ${esc(currentLesson.title)}" loading="lazy" referrerpolicy="strict-origin-when-cross-origin" allow="encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe>`
    : `<video data-video-player controls playsinline preload="metadata"><source src="${esc(video.url)}" type="${video.mime}">Trình duyệt không hỗ trợ video.</video>`;
  return `<section class="grammar-video-card"><div class="video-label"><span>▶ Video bài học</span><small>Nhấn phát để xem</small></div><div class="video-frame">${player}</div><div class="video-error" data-video-error hidden>Không tải được video bài học</div><h3>${esc(currentLesson.title)}</h3></section>`;
}

function showLessonVideoError(player) {
  if (!player?.isConnected) return;
  const card = player.closest('.grammar-video-card');
  const frame = player.closest('.video-frame');
  const error = card?.querySelector('[data-video-error]');
  if (frame) frame.hidden = true;
  if (error) error.hidden = false;
  card?.classList.add('video-load-failed');
}

function bindLessonVideoErrors() {
  const player = root.querySelector('[data-video-player]');
  if (!player) return;
  player.addEventListener('error', () => showLessonVideoError(player), { once: true });
  if (player.tagName === 'VIDEO') {
    player.querySelector('source')?.addEventListener('error', () => showLessonVideoError(player), { once: true });
    return;
  }
  const timeout = setTimeout(() => showLessonVideoError(player), 12000);
  player.addEventListener('load', () => clearTimeout(timeout), { once: true });
}

function renderGrammarTab() {
  const content = String(lessonTextSource()).trim();
  const paragraphs = content ? content.split(/\n{2,}/).map(part => part.trim()).filter(Boolean) : [];
  const formulaParagraph = paragraphs.find(part => /(?:công thức|formula|structure|cấu trúc)\s*[:：-]/i.test(part));
  const formula = formulaParagraph ? (formulaParagraph.match(/(?:công thức|formula|structure|cấu trúc)\s*[:：-]\s*(.+)$/i)?.[1] || '') : '';
  const bodyParagraphs = paragraphs.filter(part => part !== formulaParagraph && !/^(ví dụ|example|e\.g|vd)\b/i.test(part));
  const exampleParagraphs = paragraphs.filter(part => /^(ví dụ|example|e\.g|vd)\b/i.test(part));

  return `
    ${renderGrammarVideo()}
    <div class="section-head">
      <div><h2>Ngữ pháp</h2><p class="subtitle">${esc(currentLesson.title)} — nội dung được trình bày theo luồng đọc dễ theo dõi</p></div>
      <div class="page-count">${bodyParagraphs.length + (formula ? 1 : 0)} phần</div>
    </div>
    <article class="card grammar-reader-card">
      <div class="grammar-reader-top">
        <span class="kicker">Grammar overview</span>
        <h3>${esc(currentLesson.title)}</h3>
        ${currentLesson.description ? `<p class="grammar-reader-summary">${esc(currentLesson.description)}</p>` : ''}
      </div>
      <div class="grammar-reader-body">
        ${formula ? `<div class="grammar-highlight"><span>Cấu trúc</span><strong>${esc(formula)}</strong></div>` : ''}
        ${bodyParagraphs.length ? `<div class="grammar-paragraphs">${bodyParagraphs.map(part => `<p>${esc(part.replace(/\n/g, ' '))}</p>`).join('')}</div>` : `<p class="empty">Nội dung bài học đang được cập nhật.</p>`}
        ${exampleParagraphs.length ? `<div class="grammar-examples"><h4>Ví dụ</h4>${exampleParagraphs.map(part => `<div class="example-box"><p>${esc(part.replace(/\n/g, ' '))}</p></div>`).join('')}</div>` : ''}
      </div>
    </article>`;
}

function renderVocabTab() {
  const types = ['all', ...Array.from(new Set(vocabularies.map(getVocabType).filter(Boolean))).slice(0, 8)];
  const filtered = vocabFilter === 'all' ? vocabularies : vocabularies.filter(item => getVocabType(item) === vocabFilter);
  if (!vocabularies.length) return `<div class="empty">Chưa có từ vựng trong bài học này.</div>`;
  return `
    <div class="section-head"><div><h2>Từ vựng</h2><p class="subtitle">${esc(currentLesson.title)} — ${vocabularies.length} từ cần học</p></div></div>
    <div class="filter-row">
      ${types.map(type => `<button class="filter-btn ${vocabFilter === type ? 'active' : ''}" data-vocab-filter="${esc(type)}">${type === 'all' ? 'Tất cả' : esc(typeLabel(type))}</button>`).join('')}
    </div>
    <div class="vocab-grid">
      ${filtered.map(renderVocabCard).join('')}
    </div>`;
}

function renderVocabCard(vocab) {
  const word = vocab.word || '';
  const pronunciation = vocab.phonetic || vocab.pronunciation || '';
  const type = getVocabType(vocab);
  const meaning = vocab.meaningVi || vocab.meaning || vocab.definition || '';
  const example = vocab.exampleSentence || vocab.example || '';
  return `
    <article class="card vocab-card" data-vocab-word="${esc(normalize(word))}">
      <div class="vocab-top">
        <div>
          <div class="word-row"><h3 class="word">${esc(word || 'Vocabulary')}</h3>${type ? `<span class="tag ${esc(type)}">${esc(typeLabel(type))}</span>` : ''}</div>
          ${pronunciation ? `<p class="pronunciation">${esc(pronunciation)}</p>` : ''}
        </div>
        <div class="vocab-audio-actions">
          <button class="sound-btn speak-word" type="button" data-speak="${esc(word)}" aria-label="Nghe phát âm">🔊</button>
          <button class="sound-btn record-pronunciation" type="button" data-word="${esc(word)}" aria-label="Ghi âm phát âm">🎙️</button>
        </div>
      </div>
      <div class="vocab-hidden"><div class="vocab-detail">
        <p class="meaning">${esc(meaning || 'Chưa có nghĩa.')}</p>
        ${example ? `<div class="example-box"><p class="example-en">${esc(example)}</p></div>` : ''}
      </div></div>
      <p class="hint">Nhấn để xem nghĩa & ví dụ →</p>
    </article>`;
}

function renderExerciseTab() {
  if (!exercises.length) {
    return `<article class="card result-card"><h2>✍️ Bài tập</h2><p>Chưa có bài tập riêng cho bài học này.</p><div class="result-actions"><a class="primary-link" href="exercise.html">Đi tới trang bài tập</a><a class="secondary-link" href="ai-chat.html">Hỏi AI giải thích thêm</a></div></article>`;
  }
  return `
    <div class="section-head"><div><h2>Bài tập</h2><p class="subtitle">Làm từng câu rồi bấm kiểm tra đáp án.</p></div><div class="page-count">${exercises.length} câu</div></div>
    <div class="quiz-card card">
      ${exercises.map((exercise, index) => `
        <article class="question-card" data-exercise-card="${exercise.id}">
          <div class="question-head"><span>Câu hỏi ${index + 1}</span><span>${esc(exercise.questionType || exercise.category || 'Practice')}</span></div>
          <h3>${esc(exercise.question)}</h3>
          ${renderExerciseOptions(exercise)}
          <div class="exercise-result" id="exerciseResult-${exercise.id}" hidden></div>
          <button class="check-btn submit-exercise" type="button" data-exercise="${exercise.id}">Kiểm tra đáp án</button>
        </article>`).join('')}
    </div>`;
}

function renderExerciseOptions(exercise) {
  const options = [['A', exercise.optionA || exercise.option_a], ['B', exercise.optionB || exercise.option_b], ['C', exercise.optionC || exercise.option_c], ['D', exercise.optionD || exercise.option_d]].filter(([, value]) => value);
  if (!options.length) return `<input class="answer-input" data-answer-for="${exercise.id}" placeholder="Nhập câu trả lời của bạn...">`;
  return `<div class="choices">${options.map(([key, value]) => `<label class="choice"><input type="radio" name="answer-${exercise.id}" value="${esc(key)}"><span>${key}. ${esc(value)}</span></label>`).join('')}</div>`;
}

async function submitExercise(exerciseId) {
  const exercise = exercises.find(e => Number(e.id) === Number(exerciseId));
  if (!exercise) return;

  const card = document.querySelector(`[data-exercise-card="${exerciseId}"]`);
  const radio = document.querySelector(`input[name="answer-${exerciseId}"]:checked`);
  const input = document.querySelector(`[data-answer-for="${exerciseId}"]`);
  const userAnswer = radio?.value || input?.value || '';
  const resultBox = document.getElementById(`exerciseResult-${exerciseId}`);
  const submitButton = card?.querySelector('.submit-exercise');

  if (!userAnswer.trim()) {
    resultBox.hidden = false;
    resultBox.className = 'exercise-result wrong';
    resultBox.innerHTML = 'Bạn chưa chọn/nhập đáp án.';
    return;
  }

  if (submitButton) {
    submitButton.disabled = true;
    submitButton.textContent = 'Đang chấm...';
  }

  try {
    // Backend is the only source of truth for grading. correctAnswer is never
    // present in the question payload before this submit response.
    const response = await apiFetch(`/api/exercises/${exerciseId}/submit`, {
      method: 'POST',
      body: JSON.stringify({ userAnswer })
    });
    const feedback = response?.data || response || {};
    const correct = feedback.correct === true;
    const index = exercises.findIndex(e => Number(e.id) === Number(exerciseId));
    const nextExercise = index >= 0 ? exercises[index + 1] : null;

    resultBox.hidden = false;
    resultBox.className = `exercise-result ${correct ? 'correct' : 'wrong'}`;
    resultBox.innerHTML = `
      <b>${esc(correct ? 'Chính xác!' : 'Chưa chính xác!')}</b>
      <p>Đáp án đúng: <b>${esc(feedback.correctAnswer || '—')}</b></p>
      ${feedback.explanation ? `<p>${esc(feedback.explanation)}</p>` : ''}
      <p>Điểm: <b>${esc(feedback.score ?? 0)}/10</b></p>
      ${nextExercise
        ? `<button class="check-btn next-exercise" type="button" data-next-exercise="${nextExercise.id}">Câu tiếp theo →</button>`
        : `<button class="check-btn finish-exercises" type="button">Hoàn thành nhóm bài tập</button>`}
    `;

    card?.querySelectorAll('input').forEach(el => { el.disabled = true; });
    if (submitButton) submitButton.hidden = true;
  } catch (error) {
    resultBox.hidden = false;
    resultBox.className = 'exercise-result wrong';
    resultBox.textContent = error?.message || 'Không thể chấm bài. Vui lòng thử lại.';
    if (submitButton) {
      submitButton.disabled = false;
      submitButton.textContent = 'Kiểm tra đáp án';
    }
  }
}

async function togglePronunciationRecording(button) {
  if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === 'undefined') {
    alert('Trình duyệt này không hỗ trợ ghi âm microphone.');
    return;
  }

  if (activeRecorder && activeRecorder.state === 'recording') {
    activeRecorder.stop();
    return;
  }

  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
    recordedChunks = [];
    activeRecordButton = button;
    activeRecorder = new MediaRecorder(stream);
    button.textContent = '⏹️';
    button.title = 'Dừng ghi âm';

    activeRecorder.addEventListener('dataavailable', event => {
      if (event.data?.size) recordedChunks.push(event.data);
    });
    activeRecorder.addEventListener('stop', () => {
      stream.getTracks().forEach(track => track.stop());
      if (recordedAudioUrl) URL.revokeObjectURL(recordedAudioUrl);
      const blob = new Blob(recordedChunks, { type: activeRecorder.mimeType || 'audio/webm' });
      recordedAudioUrl = URL.createObjectURL(blob);
      const audio = new Audio(recordedAudioUrl);
      audio.play().catch(() => {});
      if (activeRecordButton) {
        activeRecordButton.textContent = '🎙️';
        activeRecordButton.title = `Ghi lại phát âm: ${activeRecordButton.dataset.word || ''}`;
      }
      activeRecorder = null;
      activeRecordButton = null;
      recordedChunks = [];
    }, { once: true });
    activeRecorder.start();
  } catch (error) {
    alert(error?.name === 'NotAllowedError'
      ? 'Bạn cần cho phép quyền microphone để ghi âm phát âm.'
      : 'Không thể mở microphone. Vui lòng thử lại.');
  }
}

async function completeCurrentLesson(button) {
  if (!getToken()) {
    window.location.href = 'login.html';
    return;
  }
  if (!currentLesson?.id) return;
  button.disabled = true;
  const oldText = button.textContent;
  button.textContent = 'Đang lưu...';
  try {
    const wasCompleted = Number(currentLessonProgress()?.progressPercent || 0) >= 100;
    await saveLessonProgress(100);
    if (!wasCompleted) {
      await window.EnglishAIAPI.saveHistory({
        lessonId: currentLesson.id,
        activityType: 'LESSON',
        durationMinutes: Number(currentLesson.estimatedMinutes || 15),
        progressPercent: 100
      });
    }
    button.textContent = 'Đã hoàn thành ✓';
  } catch (error) {
    button.disabled = false;
    button.textContent = oldText;
    alert(error?.message || 'Không thể lưu trạng thái hoàn thành bài học.');
  }
}

async function init() {
  if (!window.EnglishAIAPI) { root.innerHTML = '<div class="empty">Thiếu file assets/js/core/api.js.</div>'; return; }
  root.innerHTML = `<section class="study-hero"><div><h1>Chương trình học</h1><p>Đang tải Unit từ database...</p></div></section>`;
  try {
    const currentUser = window.EnglishAIAPI.getCurrentUser?.();
    const level = currentUser?.learningLevel || '';
    const [unitResponse] = await Promise.all([window.EnglishAIAPI.units(level), refreshLessonProgress()]);
    units = apiData(unitResponse);
    renderUnits();
  }
  catch (error) { root.innerHTML = `<div class="empty">Không tải được Unit: ${esc(error.message)}</div>`; }
}

document.addEventListener('click', event => {
  const unitBtn = event.target.closest('[data-unit]');
  if (unitBtn) { renderLessons(unitBtn.dataset.unit); return; }
  const lessonRow = event.target.closest('[data-lesson]');
  if (lessonRow) { renderLessonDetail(lessonRow.dataset.lesson, 'grammar'); return; }
  const tabBtn = event.target.closest('.plain-tabs [data-tab]');
  if (tabBtn) { nav.tab = tabBtn.dataset.tab; drawLessonDetail(); saveLessonProgress(nav.tab === 'exercise' ? 80 : nav.tab === 'vocab' ? 55 : 30).catch(() => {}); return; }
  const goBtn = event.target.closest('[data-go]');
  if (goBtn?.dataset.go === 'units') { renderUnits(); return; }
  if (goBtn?.dataset.go === 'lessons') { renderLessons(nav.unitId); return; }
  const grammarBtn = event.target.closest('.grammar-toggle');
  if (grammarBtn) {
    const card = grammarBtn.closest('[data-grammar-index]');
    const key = card?.dataset.grammarIndex;
    if (key) grammarOpen.has(key) ? grammarOpen.delete(key) : grammarOpen.add(key);
    drawLessonDetail(); return;
  }
  const filterBtn = event.target.closest('[data-vocab-filter]');
  if (filterBtn) { vocabFilter = filterBtn.dataset.vocabFilter; drawLessonDetail(); return; }
  const vocabCard = event.target.closest('.vocab-card');
  if (vocabCard && !event.target.closest('.sound-btn')) { vocabCard.classList.toggle('flipped'); return; }
  const recordBtn = event.target.closest('.record-pronunciation');
  if (recordBtn) { togglePronunciationRecording(recordBtn); return; }
  const completeBtn = event.target.closest('.complete-lesson');
  if (completeBtn) { completeCurrentLesson(completeBtn); return; }
  const submitBtn = event.target.closest('.submit-exercise');
  if (submitBtn) { submitExercise(submitBtn.dataset.exercise); return; }
  const nextBtn = event.target.closest('[data-next-exercise]');
  if (nextBtn) {
    const nextCard = document.querySelector(`[data-exercise-card="${nextBtn.dataset.nextExercise}"]`);
    nextCard?.scrollIntoView({ behavior: 'smooth', block: 'center' });
    nextCard?.querySelector('input')?.focus();
    return;
  }
  const finishBtn = event.target.closest('.finish-exercises');
  if (finishBtn) {
    finishBtn.disabled = true;
    finishBtn.textContent = 'Đã hoàn thành ✓';
    return;
  }
  const speakBtn = event.target.closest('.speak-word');
  if (speakBtn) {
    const text = speakBtn.dataset.speak;
    if ('speechSynthesis' in window && text) { const utter = new SpeechSynthesisUtterance(text); utter.lang = 'en-US'; speechSynthesis.speak(utter); }
  }
});

document.addEventListener('DOMContentLoaded', init);
