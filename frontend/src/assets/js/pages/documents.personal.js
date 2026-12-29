/* documents.personal.js — handles listing, rename, delete and asking AI for personal documents */
'use strict';

(function initPersonalDocs() {
  const listEl = document.getElementById('documents-list');
  const emptyEl = document.getElementById('documents-empty');
  const summaryEl = document.getElementById('documents-summary');
  const alertEl = document.getElementById('documents-alert');
  const selectedBox = document.getElementById('selected-doc');
  const selectedName = document.getElementById('selected-doc-name');
  const clearSelected = document.getElementById('clear-selected-doc');
  const chatMessages = document.getElementById('chat-messages');
  const chatForm = document.getElementById('document-chat-form');
  const chatInput = document.getElementById('document-chat-input');
  const chatButton = document.querySelector('#document-chat-form button');
  const chatHint = document.getElementById('chat-hint');

  let state = { selected: null, messages: [] };
  // whether the currently selected document is a system document (chat via system API)
  let selectedIsSystem = false;

  function notify(msg, type) { if (typeof showToast === 'function') showToast(msg, type); else console.log(msg); }
  function escapeHtml(text) { return String(text || '').replace(/[&<>'"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": "&#39;", '"': '&quot;' }[c])); }

  function renderChat() { chatMessages.innerHTML = state.messages.map(m => `<div class="chat-message ${m.role}">${escapeHtml(m.content)}</div>`).join(''); chatMessages.scrollTop = chatMessages.scrollHeight; if (state.selected) { selectedBox.hidden = false; selectedName.textContent = state.selected.title; } else { selectedBox.hidden = true; selectedName.textContent = ''; } const enabled = !!state.selected; chatInput.disabled = !enabled; chatButton.disabled = !enabled; chatInput.placeholder = enabled ? 'Đặt câu hỏi về tài liệu...' : 'Chọn tài liệu để bắt đầu...'; chatHint.textContent = enabled ? (selectedIsSystem ? 'AI sẽ trả lời dựa trên tài liệu hệ thống đang chọn.' : 'AI sẽ ưu tiên trả lời theo tài liệu đang chọn.') : 'Chọn tài liệu để hỏi AI.'; }

  function formatFileSize(bytes) { if (!bytes) return '0 KB'; const mb = bytes / (1024 * 1024); return mb >= 1 ? `${mb.toFixed(1)} MB` : `${(bytes / 1024).toFixed(1)} KB`; }
  function formatDate(v) { if (!v) return 'Chưa rõ'; try { return new Date(v).toLocaleDateString('vi-VN') } catch { return v } };
  function fileType(name, type) { const raw = (type || name?.split('.').pop() || 'txt').toLowerCase(); if (raw.includes('pdf')) return 'pdf'; if (raw.includes('doc')) return 'docx'; return 'txt'; }
  function iconFor(t) { if (t === 'pdf') return 'fa-regular fa-file-pdf'; if (t === 'docx') return 'fa-regular fa-file-word'; return 'fa-regular fa-file-lines'; }
  function mapDoc(raw) { const type = fileType(raw.originalFileName || raw.fileName || raw.name || raw.title, raw.fileType || raw.type); return { id: raw.id, title: raw.title || raw.name || raw.fileName || raw.originalFileName, originalFileName: raw.originalFileName || raw.fileName || raw.name, fileType: type, fileSize: raw.fileSize || raw.size || 0, status: String(raw.status || 'PROCESSED').toLowerCase(), uploadedAt: raw.uploadedAt || raw.updatedAt || raw.createdAt, isSystem: !!raw.isSystem, downloadUrl: raw.downloadUrl || (raw.id ? `/api/documents/personal/${raw.id}/download` : '#') } }

  async function loadAndRender() { if (!listEl) return; alertEl && (alertEl.textContent = 'Đang tải tài liệu cá nhân...'); try { const data = await window.EnglishAIAPI.listPersonalDocuments?.(); const all = Array.isArray(data) ? data : (data.documents || []); const docs = all.map(mapDoc); renderList(docs); alertEl && (alertEl.textContent = ''); } catch (err) { alertEl && (alertEl.textContent = err.message || 'Không tải được tài liệu cá nhân.'); renderList([]); } }

  function renderList(docs) {
    listEl.innerHTML = ''; emptyEl.hidden = docs.length > 0; summaryEl.innerHTML = ""; docs.forEach(doc => {
      const card = document.createElement('article'); card.className = 'document-card'; card.dataset.id = doc.id; const canEdit = true; card.innerHTML = `
        <div class="document-card-main">
          <div class="doc-file-icon ${doc.fileType}"><i class="${iconFor(doc.fileType)}"></i></div>
          <div class="doc-meta">
            <div class="doc-title-row"><h3 class="doc-title">${escapeHtml(doc.title)}</h3></div>
            <div class="doc-sub"><span>${formatDate(doc.uploadedAt)}</span><span>•</span><span>${formatFileSize(doc.fileSize)}</span></div>
            <span class="status-pill ${doc.status === 'processed' ? 'processed' : ''}"><i class="fa-solid ${doc.status === 'processed' ? 'fa-circle-check' : 'fa-arrows-rotate'}"></i> ${doc.status === 'processed' ? 'Sẵn sàng' : escapeHtml(doc.status)}</span>
          </div>
        </div>
        <div class="document-actions">
          <a class="doc-ghost-btn doc-download-btn" href="${doc.downloadUrl}" rel="noopener" data-docid="${doc.id}" data-filename="${escapeHtml(doc.originalFileName || doc.title)}"><i class="fa-solid fa-download"></i> Tải xuống</a>
          <button class="doc-ghost-btn btn-ask" type="button"><i class="fa-solid fa-wand-magic-sparkles"></i> Hỏi AI</button>
          <button class="doc-ghost-btn btn-reprocess" type="button"><i class="fa-solid fa-arrows-rotate"></i> Lập chỉ mục AI</button>
          <button class="doc-ghost-btn btn-rename" type="button"><i class="fa-solid fa-pen"></i> Đổi tên</button>
          <button class="doc-danger-btn btn-delete" type="button"><i class="fa-solid fa-trash"></i> Xóa</button>
        </div>`;
      card.querySelector('.btn-ask')?.addEventListener('click', e => { e.stopPropagation(); selectDocument(doc); });
      const dl = card.querySelector('.doc-download-btn'); dl?.addEventListener('click', e => { e.preventDefault(); e.stopPropagation(); downloadDocument(doc); });
      card.querySelector('.btn-reprocess')?.addEventListener('click', e => { e.stopPropagation(); reprocessDocument(doc); });
      card.querySelector('.btn-rename')?.addEventListener('click', e => { e.stopPropagation(); renameDocument(doc); });
      card.querySelector('.btn-delete')?.addEventListener('click', e => { e.stopPropagation(); deleteDocument(doc); });
      card.addEventListener('click', () => selectDocument(doc));
      listEl.appendChild(card);
    });
  }

  function selectDocument(doc) { selectedIsSystem = false; state.selected = doc; state.messages = state.messages || []; renderChat(); }

  // handle selection of a system document dispatched from system list
  document.addEventListener('documents:selectSystem', e => {
    const doc = e?.detail?.doc;
    if (!doc) return;
    selectedIsSystem = true;
    state.selected = doc;
    state.messages = state.messages || [{ role: 'assistant', content: 'Bạn đang hỏi về tài liệu hệ thống.' }];
    renderChat();
  });

  async function reprocessDocument(doc) {
    try {
      notify('Đang trích xuất và lập chỉ mục AI...');
      await window.EnglishAIAPI.reprocessPersonalDocument(doc.id);
      notify('Lập chỉ mục AI thành công', 'success');
      await loadAndRender();
    } catch (err) { notify(err.message || 'Lập chỉ mục AI thất bại', 'error'); }
  }

  async function renameDocument(doc) { const title = prompt('Nhập tên tài liệu mới:', doc.title); if (!title || title.trim() === doc.title) return; try { const updated = await window.EnglishAIAPI.renamePersonalDocument(doc.id, title.trim()); notify('Đổi tên thành công', 'success'); loadAndRender(); } catch (err) { notify(err.message || 'Đổi tên thất bại', 'error'); } }

  async function deleteDocument(doc) { if (!confirm(`Xóa tài liệu "${doc.title}"?`)) return; try { await window.EnglishAIAPI.deletePersonalDocument(doc.id); notify('Đã xóa tài liệu', 'success'); loadAndRender(); } catch (err) { notify(err.message || 'Xóa thất bại', 'error'); } }

  async function downloadDocument(doc) { try { notify('Đang tải xuống...'); const blob = await window.EnglishAIAPI.download(doc.downloadUrl); const url = URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = doc.originalFileName || doc.title || 'download'; document.body.appendChild(a); a.click(); a.remove(); URL.revokeObjectURL(url); notify('Tải xuống hoàn tất', 'success'); } catch (err) { notify(err.message || 'Tải xuống thất bại', 'error'); } }

  chatForm?.addEventListener('submit', async e => {
    e.preventDefault();
    const message = chatInput.value.trim();
    if (!message || !state.selected) return;
    state.messages.push({ role: 'user', content: message });
    chatInput.value = '';
    renderChat();
    try {
      const data = selectedIsSystem
        ? await window.EnglishAIAPI.chatWithSystemDocument(state.selected.id, message)
        : await window.EnglishAIAPI.chatWithPersonalDocument(state.selected.id, message);
      const sourceText = Array.isArray(data.sources) && data.sources.length
        ? `\n\nNguồn: ${data.sources.map(s => `${s.documentName || state.selected.title} - chunk ${s.chunkIndex}${s.pageNumber ? ` - trang ${s.pageNumber}` : ''}`).join('; ')}`
        : '';
      state.messages.push({ role: 'assistant', content: (data.answer || 'AI chưa có câu trả lời.') + sourceText });
    } catch (err) {
      state.messages.push({ role: 'assistant', content: err.message || 'Có lỗi khi gọi AI.' });
    }
    renderChat();
  });

  clearSelected?.addEventListener('click', () => { state.selected = null; renderChat(); });

  // tab handling
  document.querySelectorAll('.doc-tab').forEach(btn => btn.addEventListener('click', () => { if (btn.dataset.tab === 'personal') loadAndRender(); }));
  const active = document.querySelector('.doc-tab.active'); if (active && active.dataset.tab === 'personal') loadAndRender();
  renderChat();
})();
