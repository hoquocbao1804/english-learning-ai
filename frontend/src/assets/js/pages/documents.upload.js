/* Upload tài liệu cá nhân: không chat AI, không hiện số tài liệu đã upload */
'use strict';

(function initUploadDocs(){
  const dropzone = document.getElementById('documents-dropzone');
  const fileInput = document.getElementById('documents-file-input');
  const queueCard = document.getElementById('upload-queue-card');
  const queue = document.getElementById('upload-queue');
  const emptyUploadBtn = document.getElementById('empty-upload-btn');
  const openUploadBtn = document.getElementById('btn-open-upload');
  const pickFileBtn = dropzone?.querySelector('button');

  function notify(msg,type){ if(typeof showToast==='function') showToast(msg,type); else console.log(msg); }
  function formatFileSize(bytes){ if(!bytes) return '0 KB'; const mb = bytes/(1024*1024); return mb>=1? `${mb.toFixed(1)} MB`:`${(bytes/1024).toFixed(1)} KB`; }

  async function uploadFiles(fileList){
    const files = Array.from(fileList || []);
    if(!files.length) return;
    queueCard.hidden = false;

    for(const file of files){
      const row = document.createElement('div');
      row.className = 'queue-item';
      row.innerHTML = `<div class="queue-item-row"><strong>${file.name.replace(/&/g, '&amp;').replace(/</g, '&lt;')}</strong><span>${formatFileSize(file.size)} - Đang lưu...</span></div>`;
      queue.prepend(row);

      try{
        await window.EnglishAIAPI.uploadPersonalDocument(file);
        row.querySelector('span').textContent = `${formatFileSize(file.size)} - Đã lưu vào tài liệu cá nhân`;
        notify(`Upload thành công: ${file.name}`, 'success');
      }catch(err){
        row.querySelector('span').textContent = `${formatFileSize(file.size)} - Lỗi upload`;
        notify(err.message || `Upload thất bại: ${file.name}`, 'error');
      }
    }

    document.querySelector('.doc-tab[data-tab="personal"]')?.click();
  }

  fileInput?.addEventListener('change', e => { uploadFiles(e.target.files); e.target.value = ''; });
  emptyUploadBtn?.addEventListener('click', () => document.querySelector('.doc-tab[data-tab="upload"]')?.click());
  // open upload tab from hero button
  openUploadBtn?.addEventListener('click', () => document.querySelector('.doc-tab[data-tab="upload"]')?.click());
  // clicking the dropzone or its internal button should open file picker
  pickFileBtn?.addEventListener('click', e => { e.stopPropagation(); fileInput?.click(); });
  dropzone?.addEventListener('click', e => { if (e.target === fileInput) return; fileInput?.click(); });

  ['dragenter','dragover'].forEach(n => dropzone?.addEventListener(n, e => { e.preventDefault(); dropzone.classList.add('dragging'); }));
  ['dragleave','drop'].forEach(n => dropzone?.addEventListener(n, e => { e.preventDefault(); dropzone.classList.remove('dragging'); }));
  dropzone?.addEventListener('drop', e => { uploadFiles(e.dataTransfer.files); });
})();
