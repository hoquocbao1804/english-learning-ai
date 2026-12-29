'use strict';

// Show the shared logout confirmation modal (modal id: modal-logout)
function showLogoutModal() {
  if (typeof openModal === 'function') return openModal('modal-logout');
  const m = document.getElementById('modal-logout'); if (m) m.classList.add('open');
}

// Perform logout: call API helper if available, clear storage, notify and redirect
async function performLogout() {
  try {
    if (window.EnglishAIAPI && typeof window.EnglishAIAPI.logout === 'function') {
      // call API logout (may be a client-side cleanup)
      await window.EnglishAIAPI.logout();
    } else {
      localStorage.removeItem('englishai_token');
      localStorage.removeItem('englishai_user');
    }
  } catch (err) {
    console.warn('Logout API error', err);
  }

  if (typeof closeModal === 'function') closeModal('modal-logout');
  if (typeof showToast === 'function') showToast('Đã đăng xuất', 'info');
  // small delay to allow toast to show
  setTimeout(() => {
    window.location.href = 'index.html';
  }, 700);
}

// Expose to global scope and wire common logout buttons
window.showLogoutModal = showLogoutModal;
window.performLogout = performLogout;

// Wire any elements with data-logout to call performLogout directly
document.addEventListener('click', (e) => {
  const btn = e.target.closest('[data-logout], .user-logout, .logout-btn');
  if (!btn) return;
  e.preventDefault();
  // If button explicitly wants a modal, show it
  if (btn.dataset && btn.dataset.confirm === 'modal') {
    showLogoutModal();
    return;
  }
  performLogout();
});
