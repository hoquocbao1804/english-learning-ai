'use strict';

(function initEnglishAIAPI() {
  const configuredBaseUrl = window.ENGLISHAI_API_BASE_URL;
  const isServedByBackend = window.location.port === '8080';
  const baseUrl = (configuredBaseUrl || (isServedByBackend ? '' : 'http://localhost:8080')).replace(/\/$/, '');

  const TOKEN_KEY = 'englishai_token';
  const USER_KEY = 'englishai_user';

  function clearSession() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
  }

  function getToken() {
    return localStorage.getItem(TOKEN_KEY);
  }

  function decodeJwtPayload(token) {
    try {
      const parts = String(token || '').split('.');
      if (parts.length !== 3) return null;
      const normalized = parts[1].replace(/-/g, '+').replace(/_/g, '/');
      const padded = normalized + '='.repeat((4 - normalized.length % 4) % 4);
      return JSON.parse(decodeURIComponent(escape(atob(padded))));
    } catch (_) {
      return null;
    }
  }

  function isTokenExpired(token) {
    const payload = decodeJwtPayload(token);
    if (!payload || !payload.exp) return false;
    return Number(payload.exp) * 1000 <= Date.now();
  }

  function isPublicPage() {
    const page = (window.location.pathname.split('/').pop() || 'index.html').toLowerCase();
    return [
      '', 'index.html', 'login.html', 'register.html', 'forgot-password.html',
      'features.html', 'oauth-callback.html'
    ].includes(page);
  }

  function redirectToLogin() {
    if (!window.location.pathname.toLowerCase().endsWith('/login.html')) {
      window.location.replace('login.html');
    }
  }

  function expireSessionAndRedirect() {
    clearSession();
    redirectToLogin();
  }

  function resolveUrl(path) {
    const value = String(path || '');
    if (/^https?:\/\//i.test(value)) return value;
    return `${baseUrl}${value}`;
  }

  async function parseResponse(response) {
    const contentType = response.headers.get('content-type') || '';
    if (contentType.includes('application/json')) return response.json();
    return response.text();
  }

  async function request(path, options = {}) {
    const headers = { ...(options.headers || {}) };
    const body = options.body;
    const isFormData = body instanceof FormData;
    const token = getToken();

    if (token && isTokenExpired(token)) {
      expireSessionAndRedirect();
      throw new Error('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    if (body !== undefined && !isFormData && !headers['Content-Type']) {
      headers['Content-Type'] = 'application/json';
    }

    if (token && !headers.Authorization) {
      headers.Authorization = `Bearer ${token}`;
    }

    let response;
    try {
      response = await fetch(resolveUrl(path), { ...options, headers });
    } catch (error) {
      throw new Error('Không kết nối được backend. Hãy kiểm tra Spring Boot có đang chạy ở http://localhost:8080 không.');
    }

    if (response.status === 401) {
      expireSessionAndRedirect();
      throw new Error('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    const data = await parseResponse(response);

    if (!response.ok) {
      const message = data && typeof data === 'object' && data.message
        ? data.message
        : `Backend trả về lỗi ${response.status}`;
      throw new Error(message);
    }

    return data;
  }

  async function download(path, options = {}) {
    const headers = { ...(options.headers || {}) };
    const token = getToken();

    if (token && isTokenExpired(token)) {
      expireSessionAndRedirect();
      throw new Error('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    if (token && !headers.Authorization) {
      headers.Authorization = `Bearer ${token}`;
    }

    let response;
    try {
      response = await fetch(resolveUrl(path), { ...options, headers });
    } catch (error) {
      throw new Error('Không kết nối được backend.');
    }

    if (response.status === 401) {
      expireSessionAndRedirect();
      throw new Error('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }

    if (!response.ok) {
      throw new Error(`Lỗi khi tải file (HTTP ${response.status})`);
    }

    return response.blob();
  }

  window.EnglishAIAPI = {
    baseUrl,
    request,
    download,
    clearSession,
    isTokenExpired,

    health: () => request('/api/health'),

    login: (payload) => request('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify(payload)
    }),

    register: (payload) => request('/api/auth/register', {
      method: 'POST',
      body: JSON.stringify(payload)
    }),

    forgotPassword: (email) => request('/api/auth/forgot-password', {
      method: 'POST',
      body: JSON.stringify({ email })
    }),

    verifyResetCode: (email, code) => request('/api/auth/verify-reset-code', {
      method: 'POST',
      body: JSON.stringify({ email, code })
    }),

    resetPassword: (email, code, newPassword) => request('/api/auth/reset-password', {
      method: 'POST',
      body: JSON.stringify({ email, code, newPassword })
    }),

    getPlacementQuestions: () => request('/api/placement-test/questions'),

    evaluatePlacementTest: (answers) => request('/api/placement-test/evaluate', {
      method: 'POST',
      body: JSON.stringify({ answers })
    }),

    completePlacementTest: (answers) => request('/api/placement-test/complete', {
      method: 'POST',
      body: JSON.stringify({ answers })
    }),

    getOnboardingStatus: () => request('/api/auth/onboarding-status'),

    updateLearningLevel: (learningLevel) => request('/api/profile/learning-level', {
      method: 'PUT',
      body: JSON.stringify({ learningLevel })
    }),

    getProfile: () => request('/api/profile/me'),

    updateProfile: (payload) => request('/api/profile/me', {
      method: 'PUT',
      body: JSON.stringify(payload)
    }),

    changePassword: (oldPassword, newPassword) => request('/api/profile/password', {
      method: 'PUT',
      body: JSON.stringify({ oldPassword, newPassword })
    }),

    uploadAvatar: (file) => {
      const formData = new FormData();
      formData.append('file', file);
      return request('/api/profile/avatar', { method: 'POST', body: formData });
    },

    googleLogin: (credential) => request('/api/auth/google', {
      method: 'POST',
      body: JSON.stringify({ credential })
    }),

    getGoogleClientId: () => request('/api/auth/google/client-id'),

    oauthLoginUrl: (provider) => `${baseUrl}/oauth2/authorization/${encodeURIComponent(provider)}`,

    logout: () => clearSession(),

    getCurrentUser: () => {
      const user = localStorage.getItem(USER_KEY);
      if (!user) return null;
      try { return JSON.parse(user); } catch (_) { return null; }
    },

    getDashboard: (range = 'week') => request(`/api/dashboard/me?range=${encodeURIComponent(range)}`),

    notifications: (unreadOnly = false) => request(`/api/notifications?unreadOnly=${unreadOnly ? 'true' : 'false'}`),
    notificationUnreadCount: () => request('/api/notifications/unread-count'),
    markNotificationRead: (id) => request(`/api/notifications/${id}/read`, { method: 'PUT' }),
    markAllNotificationsRead: () => request('/api/notifications/read-all', { method: 'PUT' }),
    deleteNotification: (id) => request(`/api/notifications/${id}`, { method: 'DELETE' }),

    adminDashboard: () => request('/api/admin/dashboard'),
    adminAiStatus: () => request('/api/admin/ai'),
    setAdminAiModel: (model) => request('/api/admin/ai/model', { method: 'PUT', body: JSON.stringify({ model }) }),
    setAdminAiBehavior: (key, enabled) => request('/api/admin/ai/behavior', { method: 'PUT', body: JSON.stringify({ key, enabled }) }),
    adminReports: (range = 'month') => request(`/api/admin/reports?range=${encodeURIComponent(range)}`),
    adminUsers: (params = {}) => {
      const query = new URLSearchParams(Object.entries(params).filter(([, v]) => v !== undefined && v !== null && v !== '')).toString();
      return request(`/api/admin/users${query ? '?' + query : ''}`);
    },
    updateAdminUser: (id, payload) => request(`/api/admin/users/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteAdminUser: (id) => request(`/api/admin/users/${id}`, { method: 'DELETE' }),
    sendAdminNotification: (payload) => request('/api/admin/notifications', { method: 'POST', body: JSON.stringify(payload) }),
    broadcastAdminNotification: (payload) => request('/api/admin/notifications/broadcast', { method: 'POST', body: JSON.stringify(payload) }),
    adminUnits: () => request('/api/admin/units'),
    adminExercises: (lessonId = '') => request(`/api/admin/exercises${lessonId ? '?lessonId=' + encodeURIComponent(lessonId) : ''}`),

    chat: (message, mode = 'GENERAL_LEARNING', documentId = null, sessionId = null) => request('/api/chat', {
      method: 'POST',
      body: JSON.stringify({ message, mode, documentId, sessionId })
    }),

    getAiChatHistory: (sessionId = null) => request(`/api/chat/history${sessionId ? '?sessionId=' + encodeURIComponent(sessionId) : ''}`),

    currentUserId: () => {
      const user = window.EnglishAIAPI.getCurrentUser?.();
      return user?.id || user?.user?.id || null;
    },

    listPersonalDocuments: () => request('/api/documents/personal'),

    listSystemDocuments: () => request('/api/documents/system'),

    chatWithSystemDocument: (id, message) =>
      request(`/api/documents/system/${encodeURIComponent(id)}/chat`, {
        method: 'POST',
        body: JSON.stringify({ message })
      }),

    uploadPersonalDocument: (file) => {
      const formData = new FormData();
      formData.append('file', file);
      return request('/api/documents/personal/upload', { method: 'POST', body: formData });
    },

    reprocessPersonalDocument: (id) =>
      request(`/api/documents/personal/${encodeURIComponent(id)}/reprocess`, { method: 'POST' }),

    renamePersonalDocument: (id, title) =>
      request(`/api/documents/personal/${encodeURIComponent(id)}`, {
        method: 'PUT',
        body: JSON.stringify({ title })
      }),

    deletePersonalDocument: (id) =>
      request(`/api/documents/personal/${encodeURIComponent(id)}`, {
        method: 'DELETE'
      }),

    uploadSystemDocument: (file, title = '', learningLevel = '') => {
      const formData = new FormData();
      formData.append('file', file);
      if (title) formData.append('title', title);
      if (learningLevel) formData.append('learningLevel', learningLevel);
      return request('/api/documents/system/upload', { method: 'POST', body: formData });
    },

    renameSystemDocument: (id, title) => request(`/api/documents/system/${encodeURIComponent(id)}`, {
      method: 'PUT',
      body: JSON.stringify({ title })
    }),

    deleteSystemDocument: (id) => request(`/api/documents/system/${encodeURIComponent(id)}`, { method: 'DELETE' }),

    saveHistory: (payload) => request('/api/learning/histories', {
      method: 'POST',
      body: JSON.stringify(payload)
    }),

    units: (level = '') => request(`/api/units${level ? '?level=' + encodeURIComponent(level) : ''}`),
    createUnit: (payload) => request('/api/units', { method: 'POST', body: JSON.stringify(payload) }),
    updateUnit: (id, payload) => request(`/api/units/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteUnit: (id) => request(`/api/units/${id}`, { method: 'DELETE' }),
    unitLessons: (unitId, includeDrafts = false) => request(`/api/units/${unitId}/lessons${includeDrafts ? '?includeDrafts=true' : ''}`),
    lessonSections: (lessonId) => request(`/api/lessons/${encodeURIComponent(lessonId)}/sections`),
    lessons: (includeDrafts = false) => request(`/api/lessons${includeDrafts ? '?includeDrafts=true' : ''}`),
    lessonFileUrl: (id) => `${baseUrl}/api/lessons/${id}/file`,

    createLesson: (payload) => request('/api/lessons', { method: 'POST', body: JSON.stringify(payload) }),
    updateLesson: (id, payload) => request(`/api/lessons/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),

    createLessonWithFile: (payload, file) => {
      const formData = new FormData();
      Object.entries(payload || {}).forEach(([key, value]) => {
        if (value !== undefined && value !== null) formData.append(key, value);
      });
      if (file) formData.append('file', file);
      return request('/api/lessons/upload', { method: 'POST', body: formData });
    },

    updateLessonWithFile: (id, payload, file) => {
      const formData = new FormData();
      Object.entries(payload || {}).forEach(([key, value]) => {
        if (value !== undefined && value !== null) formData.append(key, value);
      });
      if (file) formData.append('file', file);
      return request(`/api/lessons/${id}/upload`, { method: 'PUT', body: formData });
    },

    vocabularies: (lessonId = '') => request(`/api/vocabularies${lessonId ? '?lessonId=' + encodeURIComponent(lessonId) : ''}`),
    createVocabulary: (payload) => request('/api/vocabularies', { method: 'POST', body: JSON.stringify(payload) }),
    updateVocabulary: (id, payload) => request(`/api/vocabularies/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteVocabulary: (id) => request(`/api/vocabularies/${id}`, { method: 'DELETE' }),

    grammars: () => request('/api/grammars'),
    createGrammar: (payload) => request('/api/grammars', { method: 'POST', body: JSON.stringify(payload) }),
    updateGrammar: (id, payload) => request(`/api/grammars/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteGrammar: (id) => request(`/api/grammars/${id}`, { method: 'DELETE' }),

    exercises: (lessonId = '') => request(`/api/exercises${lessonId ? '?lessonId=' + encodeURIComponent(lessonId) : ''}`),
    createExercise: (payload) => request('/api/exercises', { method: 'POST', body: JSON.stringify(payload) }),
    updateExercise: (id, payload) => request(`/api/exercises/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteExercise: (id) => request(`/api/exercises/${id}`, { method: 'DELETE' }),

    publicReviews: () => request('/api/reviews/public'),
    myReviews: () => request('/api/reviews/me'),
    reviewLessonOptions: () => request('/api/reviews/options/lessons'),
    reviewDocumentOptions: () => request('/api/reviews/options/documents'),
    createReview: (payload) => request('/api/reviews', { method: 'POST', body: JSON.stringify(payload) }),
    updateReview: (id, payload) => request(`/api/reviews/${id}`, { method: 'PUT', body: JSON.stringify(payload) }),
    deleteReview: (id) => request(`/api/reviews/${id}`, { method: 'DELETE' }),

    submitExercise: (id, payload) => request(`/api/exercises/${id}/submit`, {
      method: 'POST',
      body: JSON.stringify(payload)
    }),

    myExerciseResults: () => request('/api/exercises/results/me'),

    deleteLesson: (id) => request(`/api/lessons/${id}`, { method: 'DELETE' }),

    chatWithPersonalDocument: (documentId, message) =>
      request(`/api/documents/personal/${encodeURIComponent(documentId)}/chat`, {
        method: 'POST',
        body: JSON.stringify({ message })
      })
  };

  const existingToken = getToken();
  if (existingToken && isTokenExpired(existingToken)) {
    clearSession();
    if (!isPublicPage()) redirectToLogin();
  }
})();
