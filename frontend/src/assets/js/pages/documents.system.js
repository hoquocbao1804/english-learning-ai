/* documents.system.js — lists published lessons as system documents */
'use strict';

(function initSystemDocs() {
  const listEl = document.getElementById('documents-list');
  const emptyEl = document.getElementById('documents-empty');
  const summaryEl = document.getElementById('documents-summary');
  const alertEl = document.getElementById('documents-alert');

  function notify(msg, type) { if (typeof showToast === 'function') showToast(msg, type); else console.log(msg); }
  function formatFileSize(bytes) { if (!bytes) return '0 KB'; const mb = bytes / (1024*1024); return mb>=1? `${mb.toFixed(1)} MB` : `${(bytes/1024).toFixed(1)} KB`; }
  function formatDate(v){ if(!v) return 'Chưa rõ'; try{return new Date(v).toLocaleDateString('vi-VN')}catch{return v}};
  function escapeHtml(text){ return String(text||'').replace(/[&<>'"]/g, c=>({'&':'&amp;','<':'&lt;','>':'&gt;',"'":"&#39;",'"':'&quot;'}[c])); }
  function fileType(name, type){ const raw = (type || name?.split('.').pop() || 'txt').toLowerCase(); if(raw.includes('pdf')) return 'pdf'; if(raw.includes('doc')) return 'docx'; return 'txt'; }
  function iconFor(t){ if(t==='pdf') return 'fa-regular fa-file-pdf'; if(t==='docx') return 'fa-regular fa-file-word'; return 'fa-regular fa-file-lines'; }

  function mapDoc(raw){ const type = fileType(raw.originalFileName||raw.fileName||raw.name||raw.title, raw.fileType||raw.type); return { id: raw.id, title: raw.title||raw.name||raw.fileName||raw.originalFileName, originalFileName: raw.originalFileName||raw.fileName||raw.name, fileType: type, fileSize: raw.fileSize||raw.size||0, status: 'processed', uploadedAt: raw.uploadedAt||raw.updatedAt||raw.createdAt, isSystem: !!raw.isSystem, downloadUrl: raw.downloadUrl || (raw.id? `${window.EnglishAIAPI.baseUrl}/api/documents/system/${raw.id}/download`:'#') } }

  async function loadAndRender() {
    if (!listEl) return;
    alertEl && (alertEl.textContent = 'Đang tải tài liệu hệ thống...');
    try {
      const data = await window.EnglishAIAPI.listSystemDocuments?.();
      const all = Array.isArray(data)? data : (data.documents||[]);
      const docs = all.map(mapDoc);
      render(docs);
      alertEl && (alertEl.textContent = '');
    } catch (err) {
      alertEl && (alertEl.textContent = err.message || 'Không tải được tài liệu hệ thống.');
      render([]);
    }
  }

  function render(docs) {
    listEl.innerHTML = '';
    emptyEl.hidden = docs.length > 0;
    summaryEl.innerHTML = "";

    docs.forEach(doc => {
      const card = document.createElement('article');
      card.className = 'document-card';
      card.dataset.id = doc.id;

      card.innerHTML = `
        <div class="document-card-main">
          <div class="doc-file-icon ${doc.fileType}"><i class="${iconFor(doc.fileType)}"></i></div>
          <div class="doc-meta">
            <div class="doc-title-row"><h3 class="doc-title">${escapeHtml(doc.title)}</h3></div>
            <div class="doc-sub"><span>${formatDate(doc.uploadedAt)}</span><span>•</span><span>${formatFileSize(doc.fileSize)}</span></div>
            <span class="status-pill processed"><i class="fa-solid fa-circle-check"></i> Sẵn sàng</span>
          </div>
        </div>
        <div class="document-actions">
          <a class="doc-ghost-btn doc-download-btn" href="${doc.downloadUrl}" rel="noopener" data-docid="${doc.id}" data-filename="${escapeHtml(doc.originalFileName||doc.title)}"><i class="fa-solid fa-download"></i> Tải xuống</a>
          <button class="doc-ghost-btn doc-ask-btn" type="button"><i class="fa-solid fa-wand-magic-sparkles"></i> Hỏi AI</button>
        </div>`;

      const dl = card.querySelector('.doc-download-btn');
      dl?.addEventListener('click', e => { e.preventDefault(); e.stopPropagation(); downloadDocument(doc); });
      card.querySelector('.doc-ask-btn')?.addEventListener('click', e => {
        e.preventDefault();
        e.stopPropagation();
        document.dispatchEvent(new CustomEvent('documents:selectSystem', { detail: { doc } }));
        document.getElementById('document-chat-input')?.focus();
      });
      // allow selecting a system document to chat with AI
      card.addEventListener('click', () => {
        // notify personal module (or any listener) that a system document was selected
        document.dispatchEvent(new CustomEvent('documents:selectSystem', { detail: { doc } }));
      });

      listEl.appendChild(card);
    });
  }

  async function downloadDocument(doc){ try{ notify('Đang tải xuống...'); const blob = await window.EnglishAIAPI.download(doc.downloadUrl); const url = URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = doc.originalFileName||doc.title||'download'; document.body.appendChild(a); a.click(); a.remove(); URL.revokeObjectURL(url); notify('Tải xuống hoàn tất','success'); }catch(err){ notify(err.message||'Tải xuống thất bại','error'); } }

  // load when tab clicked or on initial load if system tab active
  document.querySelectorAll('.doc-tab').forEach(btn => btn.addEventListener('click', () => {
    if (btn.dataset.tab === 'system') loadAndRender();
  }));
  // initial
  const active = document.querySelector('.doc-tab.active'); if(active && active.dataset.tab === 'system') loadAndRender();
})();
