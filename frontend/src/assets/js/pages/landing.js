const menuBtn = document.getElementById('menuBtn');
const mobileMenu = document.getElementById('mobileMenu');

menuBtn.addEventListener('click', () => {
  mobileMenu.classList.toggle('open');
  menuBtn.textContent = mobileMenu.classList.contains('open') ? '×' : '☰';
});

document.querySelectorAll('.mobile-menu a').forEach(link => {
  link.addEventListener('click', () => {
    mobileMenu.classList.remove('open');
    menuBtn.textContent = '☰';
  });
});

const observer = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) entry.target.classList.add('visible');
  });
}, { threshold: 0.12 });

document.querySelectorAll('.reveal').forEach(el => observer.observe(el));

document.querySelectorAll('button').forEach(button => {
  button.addEventListener('click', () => {
    const text = button.textContent.trim();
    if (text.includes('Đăng ký') || text.includes('Bắt đầu')) {
      console.log('Đi tới trang đăng ký');
    }
    if (text.includes('Đăng nhập')) {
      console.log('Đi tới trang đăng nhập');
    }
  });
});


(function loadRealLandingReviews() {
  const container = document.getElementById('landingReviews');
  const api = window.EnglishAIAPI;
  if (!container || !api?.publicReviews) return;
  const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;'
  }[c]));
  api.publicReviews().then(response => {
    const reviews = Array.isArray(response) ? response : (response?.data || []);
    if (!reviews.length) {
      container.innerHTML = '<article class="card testimonial"><p>Chưa có đánh giá đã được duyệt.</p></article>';
      return;
    }
    // Hiển thị cả lời khen lẫn góp ý để phần đánh giá tự nhiên hơn.
    const visibleReviews = reviews.slice(0, 12);
    container.innerHTML = visibleReviews.map((review, index) => {
      const rating = Math.max(0, Math.min(5, Number(review.rating || 0)));
      const rawName = review.userFullName || 'Người dùng';
      const displayName = /^User Test/i.test(rawName) ? `Học viên EnglishAI ${index + 1}` : rawName;
      const typeLabel = review.reviewType === 'LESSON' ? 'Bài học' : review.reviewType === 'DOCUMENT' ? 'Tài liệu' : 'Ứng dụng';
      const reviewKind = rating >= 5 ? 'Rất hài lòng' : rating === 4 ? 'Khá hài lòng' : 'Góp ý';
      return `
      <article class="card testimonial visible">
        <div class="testimonial-top">
          <div class="stars">${'★'.repeat(rating)}${'☆'.repeat(5 - rating)}</div>
          <span class="review-kind">${esc(reviewKind)}</span>
        </div>
        <h3 class="review-title">${esc(review.title || 'Cảm nhận của người học')}</h3>
        <p>“${esc(review.comment || 'Người học chưa để lại nội dung chi tiết.')}”</p>
        <div class="person"><span>👤</span><div><strong>${esc(displayName)}</strong><small>${esc(typeLabel)}</small></div></div>
      </article>`;
    }).join('');

    const approvedCount = reviews.length;
    const averageRating = approvedCount
      ? (reviews.reduce((sum, review) => sum + Math.max(0, Math.min(5, Number(review.rating || 0))), 0) / approvedCount).toFixed(1)
      : '0.0';
    const fiveStarCount = reviews.filter(review => Number(review.rating || 0) === 5).length;
    const goodReviewCount = reviews.filter(review => Number(review.rating || 0) >= 4).length;
    const setText = (id, value) => { const el = document.getElementById(id); if (el) el.textContent = value; };
    setText('reviewTotal', approvedCount);
    setText('reviewAverage', averageRating);
    setText('reviewFiveStar', fiveStarCount);
    setText('reviewPositive', goodReviewCount);
  }).catch(error => {
    container.innerHTML = `<article class="card testimonial"><p>${esc(error.message || 'Không tải được đánh giá.')}</p></article>`;
  });
})();
