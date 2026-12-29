'use strict';

(() => {
  const api = window.EnglishAIAPI;
  if (!api) {
    console.error('EnglishAIAPI chưa được tải.');
    return;
  }

  const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  const codePattern = /^\d{6}$/;
  const state = { email: '', code: '', step: 1, resendTimer: null, resendRemaining: 0 };

  const emailForm = document.getElementById('emailStepForm');
  const codeForm = document.getElementById('codeStepForm');
  const passwordForm = document.getElementById('passwordStepForm');
  const forgotCard = document.getElementById('forgotCard');
  const successCard = document.getElementById('forgotSuccess');
  const messageBox = document.getElementById('resetMessage');

  const emailInput = document.getElementById('forgotEmail');
  const codeInput = document.getElementById('resetCode');
  const newPasswordInput = document.getElementById('newPassword');
  const confirmPasswordInput = document.getElementById('confirmPassword');

  function setFieldError(id, message) {
    const el = document.getElementById(id);
    if (el) el.textContent = message || '';
  }

  function showMessage(message, type = 'error') {
    messageBox.textContent = message || '';
    messageBox.className = `reset-message ${type}`;
    messageBox.classList.toggle('hidden', !message);
  }

  function clearMessage() {
    showMessage('');
  }

  function setButtonLoading(button, loading) {
    if (!button) return;
    button.disabled = loading;
    const text = button.querySelector('.btn-text');
    const loader = button.querySelector('.btn-loader');
    if (text) text.classList.toggle('hidden', loading);
    if (loader) loader.classList.toggle('hidden', !loading);
  }


  function startResendCooldown(seconds = 60) {
    const button = document.getElementById('resendOtpBtn');
    if (!button) return;
    if (state.resendTimer) clearInterval(state.resendTimer);
    state.resendRemaining = Math.max(1, Number(seconds) || 60);

    const render = () => {
      if (state.resendRemaining <= 0) {
        clearInterval(state.resendTimer);
        state.resendTimer = null;
        button.disabled = false;
        button.textContent = 'Gửi lại mã mới';
        return;
      }
      button.disabled = true;
      button.textContent = `Gửi lại mã (${state.resendRemaining}s)`;
      state.resendRemaining -= 1;
    };
    render();
    state.resendTimer = setInterval(render, 1000);
  }

  function goToStep(step) {
    state.step = step;
    emailForm.classList.toggle('hidden', step !== 1);
    codeForm.classList.toggle('hidden', step !== 2);
    passwordForm.classList.toggle('hidden', step !== 3);
    document.querySelectorAll('[data-step-indicator]').forEach((el) => {
      el.classList.toggle('active', Number(el.dataset.stepIndicator) <= step);
    });
    clearMessage();
    if (step === 2) codeInput.focus();
    if (step === 3) newPasswordInput.focus();
  }

  async function requestOtp() {
    const email = emailInput.value.trim().toLowerCase();
    setFieldError('forgotEmailErr', '');
    if (!email) {
      setFieldError('forgotEmailErr', 'Vui lòng nhập email.');
      emailInput.focus();
      return false;
    }
    if (!emailPattern.test(email)) {
      setFieldError('forgotEmailErr', 'Email không hợp lệ.');
      emailInput.focus();
      return false;
    }

    state.email = email;
    const button = document.getElementById('sendOtpBtn');
    setButtonLoading(button, true);
    clearMessage();
    try {
      const response = await api.forgotPassword(email);
      if (response?.success === false) throw new Error(response.message || 'Không thể tạo OTP.');
      goToStep(2);
      startResendCooldown(response?.data?.resendAfterSeconds || 60);
      showMessage(response?.message || 'Mã OTP đã được gửi.', 'success');
      return true;
    } catch (error) {
      showMessage(error.message || 'Không thể gửi yêu cầu đặt lại mật khẩu.');
      return false;
    } finally {
      setButtonLoading(button, false);
    }
  }

  emailForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    await requestOtp();
  });

  codeForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const code = codeInput.value.trim();
    setFieldError('resetCodeErr', '');
    if (!codePattern.test(code)) {
      setFieldError('resetCodeErr', 'Mã OTP phải gồm đúng 6 chữ số.');
      codeInput.focus();
      return;
    }

    const button = document.getElementById('verifyOtpBtn');
    setButtonLoading(button, true);
    clearMessage();
    try {
      const response = await api.verifyResetCode(state.email, code);
      if (response?.success === false) throw new Error(response.message || 'OTP không hợp lệ.');
      state.code = code;
      goToStep(3);
      showMessage('Xác minh thành công. Hãy đặt mật khẩu mới.', 'success');
    } catch (error) {
      showMessage(error.message || 'OTP không hợp lệ.');
    } finally {
      setButtonLoading(button, false);
    }
  });

  document.getElementById('resendOtpBtn').addEventListener('click', async () => {
    if (state.resendRemaining > 0) return;
    codeInput.value = '';
    state.code = '';
    const button = document.getElementById('resendOtpBtn');
    button.disabled = true;
    clearMessage();
    try {
      const response = await api.forgotPassword(state.email);
      if (response?.success === false) throw new Error(response.message || 'Không thể tạo OTP mới.');
      startResendCooldown(response?.data?.resendAfterSeconds || 60);
      showMessage('Đã gửi mã OTP mới. Mã cũ không còn hiệu lực.', 'success');
    } catch (error) {
      showMessage(error.message || 'Không thể gửi lại OTP.');
      button.disabled = false;
    }
  });

  passwordForm.addEventListener('submit', async (event) => {
    event.preventDefault();
    const newPassword = newPasswordInput.value;
    const confirmPassword = confirmPasswordInput.value;
    setFieldError('newPasswordErr', '');
    setFieldError('confirmPasswordErr', '');

    if (!newPassword || newPassword.length < 8) {
      setFieldError('newPasswordErr', 'Mật khẩu phải có ít nhất 8 ký tự.');
      newPasswordInput.focus();
      return;
    }
    if (newPassword !== confirmPassword) {
      setFieldError('confirmPasswordErr', 'Mật khẩu xác nhận không khớp.');
      confirmPasswordInput.focus();
      return;
    }

    const button = document.getElementById('resetPasswordBtn');
    setButtonLoading(button, true);
    clearMessage();
    try {
      const response = await api.resetPassword(state.email, state.code, newPassword);
      if (response?.success === false) throw new Error(response.message || 'Không thể đặt lại mật khẩu.');
      forgotCard.classList.add('hidden');
      successCard.classList.remove('hidden');
    } catch (error) {
      showMessage(error.message || 'Không thể đặt lại mật khẩu.');
    } finally {
      setButtonLoading(button, false);
    }
  });

  emailInput.addEventListener('input', () => setFieldError('forgotEmailErr', ''));
  codeInput.addEventListener('input', () => {
    codeInput.value = codeInput.value.replace(/\D/g, '').slice(0, 6);
    setFieldError('resetCodeErr', '');
  });
})();
