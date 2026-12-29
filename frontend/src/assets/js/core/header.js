'use strict';

// ── Mobile menu toggle ───────────────────────────────────────
const menuButton = document.querySelector('.mobile-menu-btn');
const mobileMenu = document.querySelector('#mobile-menu');
const mobileLinks = document.querySelectorAll('.mobile-link');

function closeMobileMenu() {
  if (!menuButton || !mobileMenu) return;
  menuButton.classList.remove('active');
  menuButton.setAttribute('aria-expanded', 'false');
  menuButton.setAttribute('aria-label', 'Mở menu');
  mobileMenu.classList.remove('active');
}

function toggleMobileMenu() {
  if (!menuButton || !mobileMenu) return;
  const isOpen = mobileMenu.classList.toggle('active');
  menuButton.classList.toggle('active', isOpen);
  menuButton.setAttribute('aria-expanded', String(isOpen));
  menuButton.setAttribute('aria-label', isOpen ? 'Đóng menu' : 'Mở menu');
}

if (menuButton) {
  menuButton.addEventListener('click', toggleMobileMenu);
}

mobileLinks.forEach((link) => {
  link.addEventListener('click', closeMobileMenu);
});

window.addEventListener('resize', () => {
  if (window.innerWidth >= 1024) closeMobileMenu();
});

// ── Sticky scroll effect ─────────────────────────────────────
(function initScrollHeader() {
  const header = document.querySelector('.header');
  if (!header) return;

  const SCROLL_THRESHOLD = 20; // px trước khi kích hoạt hiệu ứng

  function onScroll() {
    if (window.scrollY > SCROLL_THRESHOLD) {
      header.classList.add('scrolled');
    } else {
      header.classList.remove('scrolled');
    }
  }

  // Đảm bảo trạng thái đúng ngay khi load
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });
})();

// ── User menu dropdown toggle ─────────────────────────────────
(function initUserMenu() {
  const menuBtn = document.getElementById('user-menu-button');
  const menu = document.getElementById('user-dropdown');
  if (!menuBtn || !menu) return;

  function closeMenu() {
    menu.hidden = true;
    menuBtn.setAttribute('aria-expanded', 'false');
  }

  function openMenu() {
    menu.hidden = false;
    menuBtn.setAttribute('aria-expanded', 'true');
  }

  function toggleMenu(e) {
    const isOpen = menu.hidden === false;
    if (isOpen) closeMenu(); else openMenu();
  }

  menuBtn.addEventListener('click', (e) => { e.stopPropagation(); toggleMenu(); });

  // Close when clicking outside
  document.addEventListener('click', (e) => {
    if (!menu.hidden && !menu.contains(e.target) && !menuBtn.contains(e.target)) closeMenu();
  });

  // Close on Esc
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeMenu(); });
})();

// ── User avatar (ảnh đại diện) đồng bộ trên toàn site ──────────
(function initHeaderAvatar() {
  function resolveAvatarUrl(avatarUrl) {
    if (!avatarUrl) return '';
    if (/^https?:\/\//i.test(avatarUrl)) return avatarUrl;
    const base = (window.EnglishAIAPI && window.EnglishAIAPI.baseUrl) ||
      (window.location.port === '8080' ? '' : 'http://localhost:8080');
    return `${base}${avatarUrl}`;
  }

  function initials(name) {
    return String(name || '').trim().split(/\s+/).slice(-2)
      .map((part) => part.charAt(0)).join('').toUpperCase() || '--';
  }

  function applyAvatar(user) {
    const el = document.getElementById('header-user-avatar');
    if (!el) return;
    const avatarUrl = resolveAvatarUrl(user && user.avatarUrl);
    if (avatarUrl) {
      el.style.backgroundImage = `url("${avatarUrl.replace(/"/g, '%22')}")`;
      el.textContent = '';
    } else {
      el.style.backgroundImage = '';
      el.textContent = initials(user && user.fullName);
    }
  }

  function getStoredUser() {
    try { return JSON.parse(localStorage.getItem('englishai_user') || 'null'); } catch (_) { return null; }
  }

  // Cho phép các trang khác (ví dụ profile.js ngay sau khi upload avatar)
  // gọi cập nhật avatar trên header lập tức, không cần tải lại trang.
  window.EnglishAIHeader = window.EnglishAIHeader || {};
  window.EnglishAIHeader.setAvatar = function setAvatar(user) {
    applyAvatar(user);
  };

  // Hiển thị ngay theo dữ liệu đã lưu (không phải chờ gọi API).
  applyAvatar(getStoredUser());

  // Nếu đã đăng nhập, đồng bộ lại avatar mới nhất từ server —
  // phòng trường hợp người dùng vừa đổi avatar ở phiên/thiết bị khác.
  if (window.EnglishAIAPI && typeof window.EnglishAIAPI.getProfile === 'function'
      && localStorage.getItem('englishai_token')) {
    window.EnglishAIAPI.getProfile()
      .then((response) => {
        const profile = response && Object.prototype.hasOwnProperty.call(response, 'data')
          ? response.data : response;
        if (profile) {
          applyAvatar(profile);
          try {
            const stored = JSON.parse(localStorage.getItem('englishai_user') || '{}');
            localStorage.setItem('englishai_user', JSON.stringify({ ...stored, ...profile }));
          } catch (_) { /* bỏ qua nếu localStorage lỗi */ }
        }
      })
      .catch(() => {});
  }
})();

// ── Active nav highlight ──────────────────────────────────────
(function setActiveNav() {
  const currentPage = window.location.pathname.split('/').pop() || 'index.html';

  // Desktop nav
  document.querySelectorAll('.nav-link').forEach((link) => {
    const href = (link.getAttribute('href') || '').split('/').pop().split('?')[0];
    if (href && href === currentPage) {
      link.classList.add('active');
    }
  });

  // If any dropdown child link matches current page, mark the dropdown toggle as active
  document.querySelectorAll('.nav-dropdown').forEach((drop) => {
    const toggle = drop.querySelector('.nav-dropdown-toggle');
    if (!toggle) return;
    const anchors = Array.from(drop.querySelectorAll('.nav-dropdown-menu a'));
    const found = anchors.some((a) => {
      const href = (a.getAttribute('href') || '').split('/').pop().split('?')[0];
      return href && href === currentPage;
    });
    if (found) {
      toggle.classList.add('active');
    } else {
      toggle.classList.remove('active');
    }
  });


// ── Dropdown hover/open with delay ───────────────────────────
(function initDropdownHoverDelay() {
  const CLOSE_DELAY = 300; // ms delay before closing after mouseleave
  document.querySelectorAll('.nav-dropdown').forEach((drop) => {
    const toggle = drop.querySelector('.nav-dropdown-toggle');
    if (!toggle) return;
    let closeTimer = null;

    function open() {
      clearTimeout(closeTimer);
      drop.classList.add('open');
      toggle.setAttribute('aria-expanded', 'true');
    }

    function scheduleClose() {
      clearTimeout(closeTimer);
      closeTimer = setTimeout(() => {
        drop.classList.remove('open');
        toggle.setAttribute('aria-expanded', 'false');
      }, CLOSE_DELAY);
    }

    drop.addEventListener('mouseenter', open);
    drop.addEventListener('mouseleave', scheduleClose);

    // Keyboard focus support: open on focusin, close after delay on focusout
    drop.addEventListener('focusin', open);
    drop.addEventListener('focusout', scheduleClose);
  });

  // Close any open dropdown when clicking outside
  document.addEventListener('click', (e) => {
    document.querySelectorAll('.nav-dropdown.open').forEach((d) => {
      if (!d.contains(e.target)) {
        d.classList.remove('open');
        const t = d.querySelector('.nav-dropdown-toggle');
        if (t) t.setAttribute('aria-expanded', 'false');
      }
    });
  });

  // Close on Escape
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      document.querySelectorAll('.nav-dropdown.open').forEach((d) => {
        d.classList.remove('open');
        const t = d.querySelector('.nav-dropdown-toggle');
        if (t) t.setAttribute('aria-expanded', 'false');
      });
    }
  });
})();
  // Mobile nav
  document.querySelectorAll('.mobile-link').forEach((link) => {
    const href = (link.getAttribute('href') || '').split('/').pop().split('?')[0];
    if (href && href === currentPage) {
      link.classList.add('active');
    }
  });
})();
