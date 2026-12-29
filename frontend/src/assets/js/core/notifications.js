'use strict';

(function initNotifications() {
  const TOKEN_KEY = 'englishai_token';
  const button = document.getElementById('notification-button');
  const dropdown = document.getElementById('notification-dropdown');
  const badge = document.getElementById('notification-badge');
  const list = document.getElementById('notification-list');
  const readAll = document.getElementById('notification-read-all');
  const menu = document.getElementById('notification-menu');
  if (!button || !dropdown || !badge || !list || !menu) return;

  const token = localStorage.getItem(TOKEN_KEY);
  if (!token) {
    menu.hidden = true;
    return;
  }

  const baseUrl = (window.ENGLISHAI_API_BASE_URL || (window.location.port === '8080' ? '' : 'http://localhost:8080')).replace(/\/$/, '');

  function escapeHtml(value) {
    return String(value ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }

  async function api(path, options = {}) {
    const response = await fetch(`${baseUrl}${path}`, {
      ...options,
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${localStorage.getItem(TOKEN_KEY) || ''}`,
        ...(options.headers || {})
      }
    });
    if (response.status === 401) return null;
    const data = await response.json().catch(() => null);
    if (!response.ok) throw new Error(data?.message || `HTTP ${response.status}`);
    return data;
  }

  function formatTime(value) {
    if (!value) return '';
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return '';
    return new Intl.DateTimeFormat('vi-VN', { dateStyle: 'short', timeStyle: 'short' }).format(date);
  }

  function render(items) {
    if (!Array.isArray(items) || items.length === 0) {
      list.innerHTML = '<div class="notification-empty">Bạn chưa có thông báo.</div>';
      return;
    }
    list.innerHTML = items.map(item => `
      <button class="notification-item ${item.read ? '' : 'unread'}" type="button" data-notification-id="${item.id}">
        <span class="notification-item-title">${escapeHtml(item.title)}</span>
        <span class="notification-item-message">${escapeHtml(item.message)}</span>
        <span class="notification-item-time">${escapeHtml(formatTime(item.createdAt))}</span>
      </button>
    `).join('');
  }

  async function refresh() {
    try {
      const [itemsResponse, countResponse] = await Promise.all([
        api('/api/notifications'),
        api('/api/notifications/unread-count')
      ]);
      if (!itemsResponse || !countResponse) return;
      render(itemsResponse.data || []);
      const count = Number(countResponse.data?.count || 0);
      badge.textContent = count > 99 ? '99+' : String(count);
      badge.hidden = count <= 0;
    } catch (error) {
      console.warn('Không tải được thông báo:', error.message);
      list.innerHTML = '<div class="notification-empty">Không tải được thông báo.</div>';
    }
  }

  async function markRead(id) {
    try {
      await api(`/api/notifications/${id}/read`, { method: 'PUT' });
      await refresh();
    } catch (error) {
      console.warn('Không cập nhật được thông báo:', error.message);
    }
  }

  button.addEventListener('click', async event => {
    event.stopPropagation();
    const open = dropdown.hidden;
    dropdown.hidden = !open;
    button.setAttribute('aria-expanded', String(open));
    if (open) await refresh();
  });

  list.addEventListener('click', event => {
    const item = event.target.closest('[data-notification-id]');
    if (item) markRead(item.dataset.notificationId);
  });

  readAll?.addEventListener('click', async event => {
    event.stopPropagation();
    try {
      await api('/api/notifications/read-all', { method: 'PUT' });
      await refresh();
    } catch (error) {
      console.warn('Không đánh dấu được tất cả thông báo:', error.message);
    }
  });

  document.addEventListener('click', event => {
    if (!dropdown.hidden && !menu.contains(event.target)) {
      dropdown.hidden = true;
      button.setAttribute('aria-expanded', 'false');
    }
  });

  document.addEventListener('keydown', event => {
    if (event.key === 'Escape') {
      dropdown.hidden = true;
      button.setAttribute('aria-expanded', 'false');
    }
  });

  refresh();
})();
