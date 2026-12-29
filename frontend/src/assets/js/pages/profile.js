'use strict';

(function initProfileEditor() {
  const api = window.EnglishAIAPI;
  const form = document.getElementById('edit-profile-form');
  const modal = document.getElementById('modal-edit-profile');
  const passwordForm = document.getElementById('change-password-form');
  const passwordModal = document.getElementById('modal-change-password');
  if (!api || !form || !modal || !passwordForm || !passwordModal) return;

  const elements = {
    avatar: document.getElementById('profile-avatar'),
    name: document.getElementById('profile-name'),
    email: document.getElementById('profile-email'),
    fullName: document.getElementById('profile-full-name'),
    phone: document.getElementById('profile-phone'),
    learningLevel: document.getElementById('profile-learning-level'),
    role: document.getElementById('profile-role'),
    createdAt: document.getElementById('profile-created-at'),
    nameInput: document.getElementById('profile-name-input'),
    emailInput: document.getElementById('profile-email-input'),
    phoneInput: document.getElementById('profile-phone-input'),
    avatarPreview: document.getElementById('avatar-upload-preview'),
    avatarPreviewImg: document.getElementById('avatar-upload-img'),
    avatarPlaceholder: document.getElementById('avatar-upload-placeholder'),
    avatarPickBtn: document.getElementById('avatar-upload-btn'),
    avatarFileInput: document.getElementById('profile-avatar-file-input')
  };

  let currentProfile = null;
  let selectedAvatarFile = null;
  const MAX_AVATAR_BYTES = 5 * 1024 * 1024;
  const ALLOWED_AVATAR_TYPES = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];

  function resolveAvatarUrl(avatarUrl) {
    if (!avatarUrl) return '';
    return /^https?:\/\//i.test(avatarUrl) ? avatarUrl : `${api.baseUrl}${avatarUrl}`;
  }

  function unwrap(response) {
    return response && Object.prototype.hasOwnProperty.call(response, 'data') ? response.data : response;
  }

  function roleName(role) {
    return typeof role === 'string' ? role : (role?.name || '--');
  }

  function initials(name) {
    return String(name || '').trim().split(/\s+/).slice(-2)
      .map(part => part.charAt(0)).join('').toUpperCase() || '--';
  }

  function formatDate(value) {
    if (!value) return '--';
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? '--' : date.toLocaleDateString('vi-VN');
  }

  function renderProfile(profile) {
    currentProfile = profile || {};
    const fullName = currentProfile.fullName || '--';
    elements.name.textContent = fullName;
    elements.email.textContent = currentProfile.email || '--';
    elements.fullName.textContent = fullName;
    elements.phone.textContent = currentProfile.phone || '--';
    elements.learningLevel.textContent = currentProfile.learningLevel || '--';
    elements.role.textContent = roleName(currentProfile.role);
    elements.createdAt.textContent = formatDate(currentProfile.createdAt);
    const resolvedAvatarUrl = resolveAvatarUrl(currentProfile.avatarUrl);
    elements.avatar.textContent = resolvedAvatarUrl ? '' : initials(fullName);
    elements.avatar.style.backgroundImage = resolvedAvatarUrl
      ? `url("${resolvedAvatarUrl.replace(/"/g, '%22')}")` : '';
    elements.avatar.style.backgroundSize = resolvedAvatarUrl ? 'cover' : '';
    elements.avatar.style.backgroundPosition = resolvedAvatarUrl ? 'center' : '';

    // Đồng bộ avatar ở header ngay lập tức (không cần tải lại trang).
    if (window.EnglishAIHeader && typeof window.EnglishAIHeader.setAvatar === 'function') {
      window.EnglishAIHeader.setAvatar(currentProfile);
    }
  }

  function showAvatarPreview(url) {
    if (!url) {
      elements.avatarPreviewImg.hidden = true;
      elements.avatarPreviewImg.removeAttribute('src');
      elements.avatarPlaceholder.hidden = false;
      return;
    }
    elements.avatarPreviewImg.src = url;
    elements.avatarPreviewImg.hidden = false;
    elements.avatarPlaceholder.hidden = true;
  }

  function resetAvatarSelection() {
    selectedAvatarFile = null;
    elements.avatarFileInput.value = '';
    showAvatarPreview(resolveAvatarUrl(currentProfile?.avatarUrl));
  }

  function saveLocalUser(profile) {
    let stored = {};
    try { stored = JSON.parse(localStorage.getItem('englishai_user') || '{}'); } catch (_) { stored = {}; }
    localStorage.setItem('englishai_user', JSON.stringify({ ...stored, ...profile }));
  }

  function showError(error) {
    if (typeof showToast === 'function') showToast(error?.message || 'Có lỗi xảy ra.', 'error');
  }

  async function loadProfile() {
    try {
      const profile = unwrap(await api.getProfile());
      renderProfile(profile);
      saveLocalUser(profile);
    } catch (error) {
      showError(error);
    }
  }

  window.openEditProfile = function openEditProfile() {
    if (!currentProfile) return;
    elements.nameInput.value = currentProfile.fullName || '';
    elements.emailInput.value = currentProfile.email || '';
    elements.phoneInput.value = currentProfile.phone || '';
    resetAvatarSelection();
    modal.classList.add('open');
    elements.nameInput.focus();
  };

  elements.avatarPickBtn?.addEventListener('click', () => elements.avatarFileInput.click());
  elements.avatarPreview?.addEventListener('click', () => elements.avatarFileInput.click());
  elements.avatarPreview?.addEventListener('keydown', event => {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault();
      elements.avatarFileInput.click();
    }
  });

  elements.avatarFileInput?.addEventListener('change', event => {
    const file = event.target.files?.[0];
    if (!file) return;
    if (!ALLOWED_AVATAR_TYPES.includes(file.type)) {
      showError({ message: 'Chỉ hỗ trợ ảnh JPG, PNG, GIF hoặc WEBP.' });
      elements.avatarFileInput.value = '';
      return;
    }
    if (file.size > MAX_AVATAR_BYTES) {
      showError({ message: 'Ảnh đại diện tối đa 5MB.' });
      elements.avatarFileInput.value = '';
      return;
    }
    selectedAvatarFile = file;
    showAvatarPreview(URL.createObjectURL(file));
  });

  window.openChangePassword = function openChangePassword() {
    passwordForm.reset();
    passwordModal.classList.add('open');
    document.getElementById('current-password-input').focus();
  };

  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (!form.reportValidity()) return;
    const submitButton = form.querySelector('[type="submit"]');
    submitButton.disabled = true;
    try {
      // Nếu người dùng đã chọn ảnh mới, upload ảnh trước để cập nhật avatar ngay lập tức.
      if (selectedAvatarFile) {
        const avatarResponse = await api.uploadAvatar(selectedAvatarFile);
        const profileAfterAvatar = unwrap(avatarResponse);
        renderProfile(profileAfterAvatar);
        saveLocalUser(profileAfterAvatar);
        selectedAvatarFile = null;
      }

      const response = await api.updateProfile({
        fullName: elements.nameInput.value.trim(),
        phone: elements.phoneInput.value.trim() || null
      });
      const profile = unwrap(response);
      renderProfile(profile);
      saveLocalUser(profile);
      modal.classList.remove('open');
      if (typeof showToast === 'function') showToast(response?.message || 'Cập nhật hồ sơ thành công', 'success');
    } catch (error) {
      showError(error);
    } finally {
      submitButton.disabled = false;
    }
  });

  passwordForm.addEventListener('submit', async event => {
    event.preventDefault();
    const oldPassword = document.getElementById('current-password-input');
    const newPassword = document.getElementById('new-password-input');
    const confirmPassword = document.getElementById('confirm-password-input');
    if (!passwordForm.reportValidity()) return;
    if (newPassword.value !== confirmPassword.value) {
      confirmPassword.setCustomValidity('Mật khẩu xác nhận không khớp.');
      confirmPassword.reportValidity();
      confirmPassword.setCustomValidity('');
      return;
    }

    const submitButton = passwordForm.querySelector('[type="submit"]');
    submitButton.disabled = true;
    try {
      const response = await api.changePassword(oldPassword.value, newPassword.value);
      passwordModal.classList.remove('open');
      passwordForm.reset();
      if (typeof showToast === 'function') showToast(response?.message || 'Đổi mật khẩu thành công', 'success');
    } catch (error) {
      showError(error);
    } finally {
      submitButton.disabled = false;
    }
  });

  modal.addEventListener('click', event => {
    if (event.target === modal || event.target.closest('[data-close-modal="modal-edit-profile"]')) {
      modal.classList.remove('open');
      resetAvatarSelection();
    }
  });

  passwordModal.addEventListener('click', event => {
    if (event.target === passwordModal || event.target.closest('[data-close-modal="modal-change-password"]')) {
      passwordModal.classList.remove('open');
      passwordForm.reset();
    }
  });

  loadProfile();
})();
