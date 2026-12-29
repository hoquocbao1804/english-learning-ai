'use strict';

(function initReviews() {
  const api = window.EnglishAIAPI;
  const form = document.getElementById('review-form');
  const list = document.getElementById('review-list');
  if (!api || !form || !list) return;

  let myReviews = [];
  const stars = [...document.querySelectorAll('#review-stars [data-rating]')];
  const typeSelect = document.getElementById('review-type');
  const lessonField = document.getElementById('lesson-field');
  const documentField = document.getElementById('document-field');
  const lessonSelect = document.getElementById('review-lesson');
  const documentSelect = document.getElementById('review-document');
  const fields = form.elements;

  function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>'"]/g, char => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;'
    }[char]));
  }

  function toast(message, type = 'info') {
    const container = document.getElementById('toast-container');
    if (!container) return alert(message);
    const item = document.createElement('div');
    item.className = `toast ${type}`;
    item.textContent = message;
    container.appendChild(item);
    setTimeout(() => item.remove(), 3000);
  }

  function setRating(rating) {
    fields.rating.value = String(rating || 0);
    stars.forEach(star => {
      const active = Number(star.dataset.rating) <= Number(rating || 0);
      star.classList.toggle('active', active);
      star.setAttribute('aria-checked', String(Number(star.dataset.rating) === Number(rating)));
    });
  }

  function updateTargetFields() {
    const type = typeSelect.value;
    lessonField.hidden = type !== 'LESSON';
    documentField.hidden = type !== 'DOCUMENT';
    lessonSelect.required = type === 'LESSON';
    documentSelect.required = type === 'DOCUMENT';
    if (type !== 'LESSON') lessonSelect.value = '';
    if (type !== 'DOCUMENT') documentSelect.value = '';
  }

  function targetLabel(review) {
    if (review.reviewType === 'LESSON') return `Bài học: ${review.lessonTitle || review.lessonId || ''}`;
    if (review.reviewType === 'DOCUMENT') return `Tài liệu: ${review.documentTitle || review.documentId || ''}`;
    return 'Đánh giá hệ thống EnglishAI';
  }

  function statusLabel(status) {
    return ({ PENDING: 'Chờ duyệt', APPROVED: 'Đã duyệt', REJECTED: 'Từ chối' })[status] || status;
  }

  function render() {
    list.innerHTML = myReviews.map(review => `<article class="item">
      <span class="pill">${'⭐'.repeat(review.rating || 0)}</span>
      <span class="review-status ${String(review.status || '').toLowerCase()}">${escapeHtml(statusLabel(review.status))}</span>
      <h3>${escapeHtml(review.title || 'Đánh giá')}</h3>
      <p class="review-target">${escapeHtml(targetLabel(review))}</p>
      <p>${escapeHtml(review.comment || '')}</p>
      ${review.adminReply ? `<p class="admin-reply"><b>Phản hồi Admin:</b> ${escapeHtml(review.adminReply)}</p>` : ''}
      <div class="review-item-actions">
        <button class="btn secondary" type="button" data-edit-review="${review.id}">Sửa</button>
        <button class="btn danger" type="button" data-delete-review="${review.id}">Xóa</button>
      </div>
    </article>`).join('') || '<p>Chưa có đánh giá.</p>';
  }

  async function loadOptions() {
    const [lessonResponse, documentResponse] = await Promise.all([
      api.reviewLessonOptions(),
      api.reviewDocumentOptions()
    ]);
    lessonSelect.innerHTML = '<option value="">-- Chọn bài học --</option>' +
      (lessonResponse.data || []).map(item => `<option value="${item.id}">${escapeHtml(item.title)}</option>`).join('');
    documentSelect.innerHTML = '<option value="">-- Chọn tài liệu --</option>' +
      (documentResponse.data || []).map(item => `<option value="${item.id}">${escapeHtml(item.title)}</option>`).join('');
  }

  async function loadMine() {
    const response = await api.myReviews();
    myReviews = response.data || [];
    render();
  }

  function resetForm() {
    form.reset();
    fields.id.value = '';
    typeSelect.value = 'SYSTEM';
    setRating(0);
    updateTargetFields();
    document.getElementById('review-form-title').textContent = 'Gửi đánh giá';
    document.getElementById('review-submit').textContent = 'Gửi đánh giá';
    document.getElementById('review-cancel').hidden = true;
  }

  function editReview(id) {
    const review = myReviews.find(item => Number(item.id) === Number(id));
    if (!review) return;
    fields.id.value = review.id;
    fields.title.value = review.title || '';
    fields.comment.value = review.comment || '';
    typeSelect.value = review.reviewType;
    updateTargetFields();
    if (review.lessonId) lessonSelect.value = String(review.lessonId);
    if (review.documentId) documentSelect.value = String(review.documentId);
    setRating(review.rating);
    document.getElementById('review-form-title').textContent = 'Chỉnh sửa đánh giá';
    document.getElementById('review-submit').textContent = 'Lưu thay đổi';
    document.getElementById('review-cancel').hidden = false;
    form.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }

  stars.forEach(star => star.addEventListener('click', () => setRating(Number(star.dataset.rating))));
  typeSelect.addEventListener('change', updateTargetFields);
  document.getElementById('review-cancel').addEventListener('click', resetForm);

  form.addEventListener('submit', async event => {
    event.preventDefault();
    const rating = Number(fields.rating.value);
    if (rating < 1 || rating > 5) return toast('Vui lòng chọn từ 1 đến 5 sao.', 'error');
    if (!form.reportValidity()) return;

    const payload = {
      rating,
      title: fields.title.value.trim(),
      comment: fields.comment.value.trim(),
      reviewType: typeSelect.value,
      lessonId: typeSelect.value === 'LESSON' ? Number(lessonSelect.value) : null,
      documentId: typeSelect.value === 'DOCUMENT' ? Number(documentSelect.value) : null
    };
    const submit = document.getElementById('review-submit');
    submit.disabled = true;
    try {
      const response = fields.id.value
        ? await api.updateReview(fields.id.value, payload)
        : await api.createReview(payload);
      resetForm();
      await loadMine();
      toast(response.message || 'Đã lưu đánh giá.', 'success');
    } catch (error) {
      toast(error.message || 'Không lưu được đánh giá.', 'error');
    } finally {
      submit.disabled = false;
    }
  });

  list.addEventListener('click', async event => {
    const editButton = event.target.closest('[data-edit-review]');
    if (editButton) return editReview(editButton.dataset.editReview);
    const deleteButton = event.target.closest('[data-delete-review]');
    if (!deleteButton || !confirm('Bạn có chắc muốn xóa đánh giá này?')) return;
    try {
      const response = await api.deleteReview(deleteButton.dataset.deleteReview);
      await loadMine();
      toast(response.message || 'Đã xóa đánh giá.', 'success');
    } catch (error) {
      toast(error.message || 'Không xóa được đánh giá.', 'error');
    }
  });

  updateTargetFields();
  Promise.all([loadOptions(), loadMine()]).catch(error => toast(error.message, 'error'));
})();
