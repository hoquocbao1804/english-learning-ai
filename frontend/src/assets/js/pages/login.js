'use strict';

const $ = (id) => document.getElementById(id);
const isEmail = (value) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());
const isEmpty = (value) => !value || value.trim() === '';

function setError(inputId, errId, message) {
  const input = $(inputId);
  const error = $(errId);
  if (!input || !error) return;
  error.textContent = message;
  input.classList.toggle('error', Boolean(message));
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

  if (result.token) {
    localStorage.setItem('englishai_token', result.token);
  }

  const user = result.user;
  if (!user) return;

  localStorage.setItem('englishai_user', JSON.stringify(user));
}

function showSuccessAndRedirect(result) {
  const loginCard = $('loginCard');
  const loginSuccess = $('loginSuccess');

  if (loginCard) loginCard.style.display = 'none';
  if (loginSuccess) loginSuccess.classList.remove('hidden');

  setTimeout(() => {
    // Redirect based on role: admins go to admin panel
    const role = String(result?.user?.role || '').toUpperCase();
    if (role === 'ADMIN') {
      window.location.href = 'admin.html';
    } else if (!result?.user?.learningLevel) {
      window.location.href = 'onboarding.html';
    } else {
      window.location.href = 'dashboard.html';
    }
  }, 1000);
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

const loginForm = $('loginForm');

if (loginForm) {
  bindClearError('loginEmail', 'loginEmailErr');
  bindClearError('loginPassword', 'loginPasswordErr');

  loginForm.addEventListener('submit', async (event) => {
    event.preventDefault();

    const email = $('loginEmail').value;
    const password = $('loginPassword').value;
    let valid = true;

    if (isEmpty(email)) {
      setError('loginEmail', 'loginEmailErr', 'Vui lòng nhập email.');
      valid = false;
    } else if (!isEmail(email)) {
      setError('loginEmail', 'loginEmailErr', 'Email không hợp lệ.');
      valid = false;
    }

    if (isEmpty(password)) {
      setError('loginPassword', 'loginPasswordErr', 'Vui lòng nhập mật khẩu.');
      valid = false;
    }

    if (!valid) return;

    const button = $('loginBtn');
    showLoader(button);

    try {
      const result = await window.EnglishAIAPI.login({
        email: email.trim(),
        password
      });

      if (!result.success) {
        setError('loginPassword', 'loginPasswordErr', result.message || 'Đăng nhập thất bại.');
        return;
      }

      saveSession(result);
      showSuccessAndRedirect(result);
    } catch (error) {
      setError('loginPassword', 'loginPasswordErr', error.message || 'Đăng nhập thất bại.');
    } finally {
      hideLoader(button);
    }
  });
}

// login with google
const btnGoogle = document.getElementById('btnGoogle');

async function handleGoogleCredential(response) {
  const credential = response?.credential;
  if (!credential) {
    alert('Google không trả về credential hợp lệ.');
    return;
  }

  try {
    const result = await window.EnglishAIAPI.googleLogin(credential);
    if (!result.success) {
      alert(result.message || 'Đăng nhập Google thất bại.');
      return;
    }
    saveSession(result);
    showSuccessAndRedirect(result);
  } catch (error) {
    alert(error.message || 'Đăng nhập Google thất bại.');
  }
}

async function initGoogleSignIn() {
  const target = document.getElementById('googleSignInButton');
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
    if (!window.google?.accounts?.id) {
      throw new Error('Không tải được Google Identity Services.');
    }

    google.accounts.id.initialize({
      client_id: clientId,
      callback: handleGoogleCredential
    });
    google.accounts.id.renderButton(target, {
      theme: 'outline',
      size: 'large',
      text: 'continue_with',
      shape: 'rectangular',
      width: Math.max(280, Math.floor(target.getBoundingClientRect().width || 320))
    });
  } catch (error) {
    target.innerHTML = `<button class="btn-social" type="button" disabled>${String(error.message || 'Google Sign-In chưa sẵn sàng').replace(/</g, '&lt;')}</button>`;
  }
}

function startOAuth(provider, button) {
  if (!button) return;
  button.disabled = true;
  window.location.href = window.EnglishAIAPI.oauthLoginUrl(provider);
}


if (btnGoogle) btnGoogle.addEventListener('click', () => startOAuth('google', btnGoogle));
initGoogleSignIn();
