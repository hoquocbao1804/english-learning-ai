'use strict';

const choiceGrid = document.getElementById('choiceGrid');
const manualPanel = document.getElementById('manualPanel');
const placementPanel = document.getElementById('placementPanel');
const placementQuestions = document.getElementById('placementQuestions');
const manualStatus = document.getElementById('manualStatus');
const placementStatus = document.getElementById('placementStatus');
let questionsLoaded = false;

function setStatus(element, text, type = '') {
  if (!element) return;
  element.textContent = text || '';
  element.className = `status ${type}`.trim();
}

function goDashboard(level) {
  const stored = localStorage.getItem('englishai_user');
  const user = stored ? JSON.parse(stored) : {};
  user.level = level;
  user.learningLevel = level;
  localStorage.setItem('englishai_user', JSON.stringify(user));
  window.location.replace('dashboard.html');
}

async function ensureStillNeedsOnboarding() {
  try {
    const status = await window.EnglishAIAPI.getOnboardingStatus();
    if (status.completed) goDashboard(status.learningLevel);
  } catch (error) {
    localStorage.removeItem('englishai_token');
    localStorage.removeItem('englishai_user');
    window.location.replace('login.html');
  }
}

function showPanel(panel) {
  choiceGrid.classList.add('hidden');
  manualPanel.classList.add('hidden');
  placementPanel.classList.add('hidden');
  panel.classList.remove('hidden');
}

document.getElementById('chooseManual')?.addEventListener('click', () => showPanel(manualPanel));
document.getElementById('choosePlacement')?.addEventListener('click', async () => {
  showPanel(placementPanel);
  if (!questionsLoaded) await loadQuestions();
});

document.querySelectorAll('[data-back]').forEach((button) => button.addEventListener('click', () => {
  manualPanel.classList.add('hidden');
  placementPanel.classList.add('hidden');
  choiceGrid.classList.remove('hidden');
}));

document.querySelectorAll('[data-level]').forEach((button) => button.addEventListener('click', async () => {
  const level = button.dataset.level;
  setStatus(manualStatus, 'Đang lưu...');
  try {
    const result = await window.EnglishAIAPI.updateLearningLevel(level);
    setStatus(manualStatus, 'Đã lưu trình độ. Đang chuyển vào hệ thống...', 'success');
    goDashboard(result?.data?.learningLevel || level);
  } catch (error) {
    setStatus(manualStatus, error.message || 'Không lưu được trình độ.', 'error');
  }
}));

async function loadQuestions() {
  try {
    const result = await window.EnglishAIAPI.getPlacementQuestions();
    const questions = result.questions || [];
    placementQuestions.innerHTML = questions.map((q) => `
      <div class="question" data-question-id="${q.id}">
        <p>${q.id}. ${escapeHtml(q.question)}</p>
        <div class="options">
          ${(q.options || []).map((option) => `
            <label><input type="radio" name="q${q.id}" value="${escapeAttr(option)}"> ${escapeHtml(option)}</label>
          `).join('')}
        </div>
      </div>
    `).join('');
    questionsLoaded = true;
  } catch (error) {
    setStatus(placementStatus, error.message || 'Không tải được bài kiểm tra.', 'error');
  }
}

function collectAnswers() {
  const answers = {};
  placementQuestions.querySelectorAll('.question').forEach((node) => {
    const id = node.dataset.questionId;
    const checked = node.querySelector('input[type="radio"]:checked');
    if (checked) answers[id] = checked.value;
  });
  return answers;
}

document.getElementById('submitPlacement')?.addEventListener('click', async () => {
  const answers = collectAnswers();
  if (Object.keys(answers).length !== 20) {
    setStatus(placementStatus, 'Bạn cần trả lời đủ 20 câu trước khi nộp.', 'error');
    return;
  }
  setStatus(placementStatus, 'Đang chấm điểm và lưu trình độ...');
  try {
    const result = await window.EnglishAIAPI.completePlacementTest(answers);
    setStatus(placementStatus, `Bạn đúng ${result.score}/${result.total}. Trình độ: ${result.label}.`, 'success');
    goDashboard(result.level);
  } catch (error) {
    setStatus(placementStatus, error.message || 'Không lưu được kết quả kiểm tra.', 'error');
  }
});

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>'"]/g, (ch) => ({'&':'&amp;','<':'&lt;','>':'&gt;',"'":'&#39;','"':'&quot;'}[ch]));
}
function escapeAttr(value) { return escapeHtml(value); }

if (!localStorage.getItem('englishai_token')) window.location.replace('login.html');
else ensureStillNeedsOnboarding();
