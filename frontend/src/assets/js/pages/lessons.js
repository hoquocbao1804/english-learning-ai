'use strict';

const user = EnglishAIAPI.getCurrentUser();
if (!user?.id) { window.location.replace('login.html'); }
const isAdmin = String(user?.role || '').toUpperCase() === 'ADMIN';
const $ = s => document.querySelector(s);
const list = $('#list');
const form = $('#form');
let editingId = null;

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>'"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' }[c]));
}

function renderLesson(x) {
  const fileLink = x.fileName ? `<a class="btn secondary" href="${EnglishAIAPI.lessonFileUrl(x.id)}" target="_blank">Tải file</a>` : '';
  const adminActions = isAdmin ? `<button class="btn secondary" onclick='edit(${JSON.stringify(x).replace(/'/g, '&apos;')})'>Sửa</button><button class="btn danger" onclick="removeItem(${x.id})">Xóa</button>` : '';
  return `<div class="item">
    <span class="pill">${escapeHtml(x.level || '')}</span>
    <span class="pill ${String(x.status).toUpperCase() === 'PUBLISHED' ? 'published' : 'draft'}">${String(x.status).toUpperCase() === 'PUBLISHED' ? 'Đã xuất bản' : 'Bản nháp'}</span>
    <h3>${escapeHtml(x.title)}</h3>
    <p>${escapeHtml(x.description || '')}</p>
    <p><b>Loại:</b> ${escapeHtml(x.lessonType || '')}</p>
    <div class="lesson-content">${escapeHtml(x.content || '').slice(0, 500)}</div>
    <div class="actions">${fileLink}${adminActions}<button class="btn" onclick="completeLesson(${x.id})">Đã học xong</button></div>
  </div>`;
}

async function load() {
  try {
    const res = await EnglishAIAPI.lessons(isAdmin);
    const lessons = res.data || [];
    list.innerHTML = lessons.map(renderLesson).join('') || '<p>Chưa có bài học đã xuất bản.</p>';
  } catch (e) { list.innerHTML = e.message; }
}

if (!isAdmin && form) form.closest('.card')?.classList.add('hidden');

window.edit = x => {
  if (!isAdmin || !form) return;
  editingId = x.id;
  form.title.value = x.title || '';
  form.description.value = x.description || '';
  form.lessonType.value = x.lessonType || 'VOCABULARY';
  form.level.value = x.level || 'BEGINNER';
  form.status.value = x.status || 'PUBLISHED';
  form.content.value = x.content || '';
};
window.removeItem = async id => { if (isAdmin && confirm('Xóa bài học này?')) { await EnglishAIAPI.deleteLesson(id); load(); } };
window.completeLesson = async id => { await EnglishAIAPI.saveHistory({ lessonId: id, activityType: 'LESSON', durationMinutes: 15, progressPercent: 100 }); alert('Đã lưu lịch sử học và thống kê hôm nay'); };

if (form) {
  form.onsubmit = async e => {
    e.preventDefault();
    if (!isAdmin) return;
    const file = form.file?.files?.[0];
    const payload = {
      title: form.title.value,
      description: form.description.value,
      lessonType: form.lessonType.value,
      level: form.level.value,
      content: form.content.value,
      status: form.status.value,
      createdById: user.id,
      removeFile: form.removeFile?.checked || false
    };
    editingId ? await EnglishAIAPI.updateLessonWithFile(editingId, payload, file) : await EnglishAIAPI.createLessonWithFile(payload, file);
    editingId = null;
    form.reset();
    load();
  };
}
load();
