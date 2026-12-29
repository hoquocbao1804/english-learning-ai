'use strict';

const $ = (id) => document.getElementById(id);
const isEmail = (value) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());
const isEmpty = (value) => !value || value.trim() === '';
let currentStep = 1;
let placementQuestionsLoaded = false;
let placementScore = null;
let placementLevel = null;
let placementLevelLabel = null;
let placementTotal = 20;

function normalizeUserLevel(level) {
  return String(level || '').toUpperCase() === 'BEGINNER' ? 'BEGINNER' : 'RECOGNITION';
}

function setError(inputId, errId, message) {
  const input = $(inputId);
  const error = $(errId);
  if (!error) return;
  error.textContent = message;
  if (input) input.classList.toggle('error', Boolean(message));
}

function clearErrorById(id) {
  const element = $(id);
  if (element) element.textContent = '';
}

function bindClearError(inputId, errId) {
  const input = $(inputId);
  if (!input) return;
  input.addEventListener('input', () => setError(inputId, errId, ''));
}

function showLoader(button) {
  if (!button) return;
  button.querySelector('.btn-text')?.classList.add('hidden');
  button.querySelector('.btn-loader')?.classList.remove('hidden');
  button.disabled = true;
}

function hideLoader(button) {
  if (!button) return;
  button.querySelector('.btn-text')?.classList.remove('hidden');
  button.querySelector('.btn-loader')?.classList.add('hidden');
  button.disabled = false;
}

function saveSession(result) {
  if (!result) return;
  if (result.token) localStorage.setItem('englishai_token', result.token);
  if (result.user) localStorage.setItem('englishai_user', JSON.stringify(result.user));
}

function showSuccessAndRedirect() {
  const card = $('registerCard');
  const success = $('registerSuccess');
  const footer = document.querySelector('.form-footer');
  if (card) card.style.display = 'none';
  if (footer) footer.style.display = 'none';
  if (success) success.classList.remove('hidden');
  setTimeout(() => { window.location.href = 'dashboard.html'; }, 1000);
}

function goToStep(step, reverse = false) {
  const from = $(`step${currentStep}`);
  const to = $(`step${step}`);
  if (!to) return;
  if (from) from.classList.remove('active', 'step-back-anim');
  to.classList.remove('step-back-anim');
  if (reverse) to.classList.add('step-back-anim');
  to.classList.add('active');
  currentStep = step;
  updateStepUI();
}

function updateStepUI() {
  document.querySelectorAll('.step').forEach((element) => {
    const number = parseInt(element.dataset.step, 10);
    element.classList.remove('active', 'done');
    if (number === currentStep) element.classList.add('active');
    if (number < currentStep) element.classList.add('done');
  });
  document.querySelectorAll('.step-line').forEach((line, index) => {
    line.classList.toggle('done', index + 1 < currentStep);
  });
}

function getPasswordStrength(password) {
  if (!password) return 0;
  let score = 0;
  if (password.length >= 8) score++;
  if (/[A-Z]/.test(password)) score++;
  if (/[0-9]/.test(password)) score++;
  if (/[^A-Za-z0-9]/.test(password)) score++;
  return Math.min(score, 4);
}

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

async function loadPlacementQuestions() {
  if (placementQuestionsLoaded) return;
  const box = $('placementQuestions');
  if (!box) return;
  box.innerHTML = '<p>Đang tải câu hỏi...</p>';
  const result = await window.EnglishAIAPI.getPlacementQuestions();
  const questions = result.questions || [];
  placementTotal = Number(result.total || questions.length || 20);
  box.innerHTML = questions.map((q, index) => `
    <div class="placement-question" data-question-id="${q.id}">
      <p>${index + 1}. ${escapeHtml(q.question)}</p>
      <div class="placement-options">
        ${(q.options || []).map((option) => `
          <label>
            <input type="radio" name="placement_${q.id}" value="${escapeHtml(option)}">
            <span>${escapeHtml(option)}</span>
          </label>
        `).join('')}
      </div>
    </div>
  `).join('');
  placementQuestionsLoaded = true;
}

function collectPlacementAnswers() {
  const answers = {};
  document.querySelectorAll('.placement-question').forEach((question) => {
    const id = question.dataset.questionId;
    const checked = question.querySelector('input[type="radio"]:checked');
    if (id && checked) answers[id] = checked.value;
  });
  return answers;
}

document.querySelectorAll('.toggle-pw').forEach((button) => {
  button.addEventListener('click', () => {
    const target = $(button.dataset.target);
    if (!target) return;
    const isText = target.type === 'text';
    target.type = isText ? 'password' : 'text';
    button.textContent = isText ? '👁' : '🙈';
  });
});

const nextBtn1 = $('nextBtn1');
if (nextBtn1) {
  bindClearError('regName', 'regNameErr');
  bindClearError('regEmail', 'regEmailErr');
  nextBtn1.addEventListener('click', () => {
    const name = $('regName').value;
    const email = $('regEmail').value;
    let valid = true;
    if (isEmpty(name)) { setError('regName', 'regNameErr', 'Vui lòng nhập họ tên.'); valid = false; }
    if (isEmpty(email)) { setError('regEmail', 'regEmailErr', 'Vui lòng nhập email.'); valid = false; }
    else if (!isEmail(email)) { setError('regEmail', 'regEmailErr', 'Email không hợp lệ.'); valid = false; }
    if (valid) goToStep(2);
  });
}

const regPassword = $('regPassword');
if (regPassword) {
  bindClearError('regPassword', 'regPasswordErr');
  bindClearError('regConfirm', 'regConfirmErr');
  regPassword.addEventListener('input', () => {
    const levels = [
      { pct: 0, color: '#e2e8f4', label: 'Nhập mật khẩu' },
      { pct: 25, color: '#e05c5c', label: 'Yếu' },
      { pct: 50, color: '#f6a623', label: 'Trung bình' },
      { pct: 75, color: '#3dba7f', label: 'Mạnh' },
      { pct: 100, color: '#1a9e60', label: 'Rất mạnh' }
    ];
    const level = levels[getPasswordStrength(regPassword.value)];
    $('pwFill').style.width = `${level.pct}%`;
    $('pwFill').style.background = level.color;
    $('pwLabel').textContent = level.label;
    $('pwLabel').style.color = level.color;
  });
}

$('nextBtn2')?.addEventListener('click', () => {
  const password = $('regPassword').value;
  const confirm = $('regConfirm').value;
  let valid = true;
  if (isEmpty(password)) { setError('regPassword', 'regPasswordErr', 'Vui lòng nhập mật khẩu.'); valid = false; }
  else if (password.length < 8) { setError('regPassword', 'regPasswordErr', 'Mật khẩu phải ít nhất 8 ký tự.'); valid = false; }
  if (isEmpty(confirm)) { setError('regConfirm', 'regConfirmErr', 'Vui lòng xác nhận mật khẩu.'); valid = false; }
  else if (password !== confirm) { setError('regConfirm', 'regConfirmErr', 'Mật khẩu không khớp.'); valid = false; }
  if (valid) goToStep(3);
});

$('backBtn2')?.addEventListener('click', () => goToStep(1, true));
$('backBtn3')?.addEventListener('click', () => goToStep(2, true));

document.querySelectorAll('.lang-btn').forEach((button) => {
  button.addEventListener('click', () => {
    document.querySelectorAll('.lang-btn').forEach((item) => item.classList.remove('selected'));
    button.classList.add('selected');
    clearErrorById('langErr');
  });
});

document.querySelectorAll('.level-btn').forEach((button) => {
  button.addEventListener('click', async () => {
    document.querySelectorAll('.level-btn').forEach((item) => item.classList.remove('selected'));
    button.classList.add('selected');
    clearErrorById('levelErr');
    const isPlacement = button.dataset.level === 'PLACEMENT_TEST';
    $('placementBox')?.classList.toggle('hidden', !isPlacement);
    placementScore = null;
    placementLevel = null;
    placementLevelLabel = null;
    $('placementResult').textContent = '';
    if (isPlacement) {
      try { await loadPlacementQuestions(); }
      catch (error) { $('levelErr').textContent = error.message || 'Không tải được câu hỏi kiểm tra.'; }
    }
  });
});

$('submitPlacementBtn')?.addEventListener('click', async () => {
  const answers = collectPlacementAnswers();
  if (Object.keys(answers).length < placementTotal) {
    $('placementResult').textContent = `Bạn cần trả lời đủ ${placementTotal} câu trước khi chấm điểm.`;
    $('placementResult').style.color = '#b45309';
    return;
  }
  const result = await window.EnglishAIAPI.evaluatePlacementTest(answers);
  placementScore = result.score;
  placementLevel = normalizeUserLevel(result.level);
  placementLevelLabel = result.label;
  $('placementResult').style.color = '#166534';
  $('placementResult').textContent = `Bạn đúng ${result.score}/${result.total}. Hệ thống xếp bạn vào nhóm: ${result.label}.`;
});

const registerForm = $('registerForm');
if (registerForm) {
  registerForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const langSelected = document.querySelector('.lang-btn.selected');
    const levelSelected = document.querySelector('.level-btn.selected');
    const termsChecked = $('agreeTerms')?.checked;
    let valid = true;

    if (!langSelected) { $('langErr').textContent = 'Vui lòng chọn ngôn ngữ muốn học.'; valid = false; }
    else clearErrorById('langErr');
    if (!levelSelected) { $('levelErr').textContent = 'Vui lòng chọn trình độ hoặc làm bài kiểm tra.'; valid = false; }
    else clearErrorById('levelErr');
    if (levelSelected?.dataset.level === 'PLACEMENT_TEST' && placementScore === null) {
      $('levelErr').textContent = 'Vui lòng chấm điểm bài kiểm tra trước khi tạo tài khoản.';
      valid = false;
    }
    if (!termsChecked) { $('termsErr').textContent = 'Vui lòng đồng ý với điều khoản dịch vụ.'; valid = false; }
    else clearErrorById('termsErr');
    if (!valid) return;

    const payload = {
      username: $('regEmail').value,
      fullName: $('regName').value,
      email: $('regEmail').value,
      password: $('regPassword').value,
      language: langSelected.dataset.lang || 'english',
      level: normalizeUserLevel(placementLevel || levelSelected.dataset.level),
      levelSource: levelSelected.dataset.source || 'DIRECT_CHOICE',
      placementScore
    };

    const button = $('registerBtn');
    showLoader(button);
    try {
      const result = await window.EnglishAIAPI.register(payload);
      if (!result.success) {
        $('termsErr').textContent = result.message || 'Đăng ký thất bại.';
        return;
      }
      saveSession(result);
      if (levelSelected?.dataset.level === 'PLACEMENT_TEST') {
        const answers = collectPlacementAnswers();
        const completed = await window.EnglishAIAPI.completePlacementTest(answers);
        const updatedUser = { ...(result.user || {}), learningLevel: normalizeUserLevel(completed.level) };
        localStorage.setItem('englishai_user', JSON.stringify(updatedUser));
      }
      showSuccessAndRedirect();
    } catch (error) {
      $('termsErr').textContent = error.message || 'Đăng ký thất bại.';
    } finally {
      hideLoader(button);
    }
  });
}


// Social registration reuses the same secure authentication endpoints as login.
// New OAuth users are created by backend and then sent to onboarding to choose a level or take placement test.
const registerFacebook = document.getElementById('btnFacebook');

function redirectOAuthRegistration(result) {
  saveSession(result);
  setTimeout(() => {
    const role = String(result?.user?.role || '').toUpperCase();
    if (role === 'ADMIN') window.location.href = 'admin.html';
    else if (!result?.user?.learningLevel) window.location.href = 'onboarding.html';
    else window.location.href = 'dashboard.html';
  }, 250);
}

async function handleGoogleRegisterCredential(response) {
  const credential = response?.credential;
  if (!credential) {
    alert('Google không trả về credential hợp lệ.');
    return;
  }
  try {
    const result = await window.EnglishAIAPI.googleLogin(credential);
    if (!result?.success) {
      alert(result?.message || 'Đăng ký bằng Google thất bại.');
      return;
    }
    redirectOAuthRegistration(result);
  } catch (error) {
    alert(error.message || 'Đăng ký bằng Google thất bại.');
  }
}

async function initGoogleRegistration() {
  const target = document.getElementById('googleRegisterButton');
  if (!target) return;
  try {
    const config = await window.EnglishAIAPI.getGoogleClientId();
    const clientId = config?.clientId;
    if (!clientId) {
      target.innerHTML = '<button class="btn-social" type="button" disabled>Google chưa cấu hình Client ID</button>';
      return;
    }

    let retries = 0;
    while (!window.google?.accounts?.id && retries < 50) {
      await new Promise((resolve) => setTimeout(resolve, 100));
      retries += 1;
    }
    if (!window.google?.accounts?.id) throw new Error('Không tải được Google Identity Services.');

    google.accounts.id.initialize({
      client_id: clientId,
      callback: handleGoogleRegisterCredential
    });
    google.accounts.id.renderButton(target, {
      theme: 'outline',
      size: 'large',
      text: 'signup_with',
      shape: 'rectangular',
      width: Math.max(280, Math.floor(target.getBoundingClientRect().width || 320))
    });
  } catch (error) {
    target.innerHTML = `<button class="btn-social" type="button" disabled>${escapeHtml(error.message || 'Google Sign-Up chưa sẵn sàng')}</button>`;
  }
}

function startRegisterOAuth(provider, button) {
  if (!button) return;
  button.disabled = true;
  window.location.href = window.EnglishAIAPI.oauthLoginUrl(provider);
}

if (registerFacebook) registerFacebook.addEventListener('click', () => startRegisterOAuth('facebook', registerFacebook));
initGoogleRegistration();
