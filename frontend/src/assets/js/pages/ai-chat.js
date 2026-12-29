'use strict';

(function initAiChatPage() {
  const chatForm = document.getElementById('chat-form');
  const chatInput = document.getElementById('chat-input');
  const chatMessages = document.getElementById('chat-messages');
  const sendButton = document.getElementById('send-chat-btn');
  const newChatButton = document.getElementById('new-chat-btn');
  const historyList = document.getElementById('chat-history-list');

  if (!chatForm || !chatInput || !chatMessages || !window.EnglishAIAPI) return;

  const ACTIVE_SESSION_KEY = 'englishai.aiChat.activeSessionId';
  const state = {
    loading: false,
    sessionId: localStorage.getItem(ACTIVE_SESSION_KEY) || null
  };

  function createSessionId() {
    if (window.crypto?.randomUUID) return window.crypto.randomUUID();
    return `chat-${Date.now()}-${Math.random().toString(16).slice(2)}`;
  }

  function setActiveSession(sessionId) {
    state.sessionId = sessionId || null;
    if (state.sessionId) localStorage.setItem(ACTIVE_SESSION_KEY, state.sessionId);
    else localStorage.removeItem(ACTIVE_SESSION_KEY);
  }

  function setEmptyVisible(visible) {
    const empty = document.getElementById('empty-chat');
    if (empty) empty.hidden = !visible;
  }

  function clearMessages() {
    chatMessages.innerHTML = `
      <div class="empty-chat" id="empty-chat">
        <div class="empty-chat-icon"><i class="fa-solid fa-wand-magic-sparkles"></i></div>
        <h2>Hỏi EnglishAI</h2>
        <p>Đặt câu hỏi bất kỳ để EnglishAI hỗ trợ bạn.</p>
      </div>`;
  }

  function appendMessage(text, role, source, isError = false) {
    setEmptyVisible(false);
    const row = document.createElement('div');
    row.className = `msg ${role}${isError ? ' error' : ''}`;

    const avatar = document.createElement('div');
    avatar.className = `msg-avatar ${role}`;
    avatar.textContent = role === 'ai' ? 'AI' : 'Bạn';

    const content = document.createElement('div');
    content.className = 'msg-content';
    const bubble = document.createElement('div');
    bubble.className = 'msg-bubble';
    bubble.textContent = text || '';
    content.appendChild(bubble);

    if (role === 'ai' && source) {
      const sourceEl = document.createElement('div');
      sourceEl.className = 'msg-source';
      sourceEl.innerHTML = '<i class="fa-solid fa-database"></i> ';
      sourceEl.appendChild(document.createTextNode(source));
      content.appendChild(sourceEl);
    }

    row.appendChild(avatar);
    row.appendChild(content);
    chatMessages.appendChild(row);
    chatMessages.scrollTop = chatMessages.scrollHeight;
  }

  function appendLoading() {
    setEmptyVisible(false);
    const row = document.createElement('div');
    const id = `ai-loading-${Date.now()}`;
    row.id = id;
    row.className = 'msg ai';
    row.innerHTML = `
      <div class="msg-avatar ai">AI</div>
      <div class="msg-content">
        <div class="msg-bubble loading-bubble">
          <span class="typing-dots"><span>.</span><span>.</span><span>.</span></span>
          <span>Đang xử lý câu hỏi</span>
        </div>
      </div>`;
    chatMessages.appendChild(row);
    chatMessages.scrollTop = chatMessages.scrollHeight;
    return id;
  }

  function removeLoading(id) {
    document.getElementById(id)?.remove();
  }

  function setLoading(loading) {
    state.loading = loading;
    sendButton.disabled = loading;
    chatInput.disabled = loading;
  }

  function groupSessions(items) {
    const sessions = new Map();
    items.forEach(item => {
      if (!item.sessionId) return;
      const existing = sessions.get(item.sessionId);
      if (!existing || new Date(item.createdAt || 0) > new Date(existing.createdAt || 0)) {
        sessions.set(item.sessionId, item);
      }
    });
    return Array.from(sessions.values()).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
  }

  function renderHistoryItems(items) {
    if (!historyList) return;
    historyList.innerHTML = '';
    const sessions = groupSessions(items);

    if (!sessions.length) {
      historyList.innerHTML = '<div class="history-empty">Chưa có cuộc trò chuyện nào.</div>';
      return;
    }

    sessions.forEach(item => {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = `chat-history-item${item.sessionId === state.sessionId ? ' active' : ''}`;
      button.textContent = item.question || 'Cuộc trò chuyện';
      button.title = item.question || '';
      button.addEventListener('click', async () => {
        setActiveSession(item.sessionId);
        await loadSession(item.sessionId);
        await loadHistorySidebarOnly();
      });
      historyList.appendChild(button);
    });
  }

  async function loadSession(sessionId) {
    clearMessages();
    if (!sessionId) return;
    try {
      const items = await window.EnglishAIAPI.getAiChatHistory(sessionId);
      if (!Array.isArray(items) || !items.length) {
        setActiveSession(null);
        clearMessages();
        return;
      }

      items.forEach(item => {
        appendMessage(item.question, 'user');
        appendMessage(item.answer, 'ai', item.source || 'AI tổng quát + dữ liệu EnglishAI');
      });
    } catch (_) {
      setActiveSession(null);
      clearMessages();
    }
  }

  async function loadHistory() {
    if (!historyList || typeof window.EnglishAIAPI.getAiChatHistory !== 'function') return;
    try {
      const items = await window.EnglishAIAPI.getAiChatHistory();
      renderHistoryItems(Array.isArray(items) ? items : []);
      if (state.sessionId) await loadSession(state.sessionId);
      else clearMessages();
    } catch (error) {
      historyList.innerHTML = `<div class="history-error">${String(error.message || 'Không tải được lịch sử trò chuyện.').replace(/</g, '&lt;')}</div>`;
      clearMessages();
    }
  }

  async function sendMessage() {
    const message = chatInput.value.trim();
    if (!message || state.loading) return;

    if (!state.sessionId) setActiveSession(createSessionId());

    appendMessage(message, 'user');
    chatInput.value = '';
    chatInput.style.height = 'auto';
    const loadingId = appendLoading();
    setLoading(true);

    try {
      const result = await window.EnglishAIAPI.chat(
        message,
        'GENERAL_LEARNING',
        null,
        state.sessionId
      );

      removeLoading(loadingId);
      appendMessage(
        result?.answer || '',
        'ai',
        result?.source || 'AI tổng quát + dữ liệu EnglishAI'
      );
      await loadHistorySidebarOnly();
    } catch (error) {
      removeLoading(loadingId);
      appendMessage(error.message || 'Có lỗi xảy ra khi gửi câu hỏi.', 'ai', null, true);
    } finally {
      setLoading(false);
      chatInput.focus();
    }
  }

  async function loadHistorySidebarOnly() {
    if (!historyList) return;
    try {
      const items = await window.EnglishAIAPI.getAiChatHistory();
      renderHistoryItems(Array.isArray(items) ? items : []);
    } catch (_) {}
  }

  chatForm.addEventListener('submit', event => {
    event.preventDefault();
    sendMessage();
  });

  chatInput.addEventListener('keydown', event => {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      sendMessage();
    }
  });

  chatInput.addEventListener('input', () => {
    chatInput.style.height = 'auto';
    chatInput.style.height = `${Math.min(chatInput.scrollHeight, 140)}px`;
  });

  newChatButton?.addEventListener('click', async () => {
    setActiveSession(null);
    clearMessages();
    await loadHistorySidebarOnly();
    chatInput.focus();
  });

  (async () => {
    await loadHistory();
    chatInput.focus();
  })();
})();
