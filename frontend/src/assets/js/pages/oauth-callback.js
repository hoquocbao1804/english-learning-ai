'use strict';

(function handleOAuthCallback() {
  const params = new URLSearchParams(window.location.hash.replace(/^#/, ''));
  const error = params.get('error');
  const title = document.getElementById('oauthTitle');
  const message = document.getElementById('oauthMessage');

  // Remove the token-bearing fragment from browser history as early as possible.
  history.replaceState(null, '', window.location.pathname + window.location.search);

  if (error) {
    title.textContent = 'Đăng nhập chưa thành công';
    message.textContent = error;
    setTimeout(() => { window.location.href = 'login.html'; }, 1800);
    return;
  }

  const token = params.get('token');
  if (!token) {
    title.textContent = 'Thiếu thông tin đăng nhập';
    message.textContent = 'Backend không trả JWT EnglishAI. Vui lòng thử lại.';
    return;
  }

  const learningLevel = params.get('learningLevel') || null;
  const onboardingRequired = params.get('onboardingRequired') === 'true' || !learningLevel;
  const user = {
    id: Number(params.get('userId')) || params.get('userId'),
    fullName: params.get('fullName') || '',
    email: params.get('email') || '',
    role: params.get('role') || 'USER',
    level: learningLevel,
    learningLevel
  };

  localStorage.setItem('englishai_token', token);
  localStorage.setItem('englishai_user', JSON.stringify(user));

  if (user.role === 'ADMIN') {
    window.location.replace('admin.html');
  } else if (onboardingRequired) {
    window.location.replace('onboarding.html');
  } else {
    window.location.replace('dashboard.html');
  }
})();
