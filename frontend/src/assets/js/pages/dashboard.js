'use strict';

(function initDashboard() {
  const api = window.EnglishAIAPI;
  if (!api) return;

  const $ = id => document.getElementById(id);
  const elements = {
    greeting: $('dashboard-greeting'),
    subtitle: $('dashboard-subtitle'),
    error: $('dashboard-error'),
    lessons: $('stat-lessons'),
    minutes: $('stat-minutes'),
    exercises: $('stat-exercises'),
    correctRate: $('stat-correct-rate'),
    averageScore: $('stat-average-score'),
    level: $('stat-level'),
    streak: $('stat-streak'),
    overallLabel: $('overall-progress-label'),
    overallBar: $('overall-progress-bar'),
    overallDetail: $('overall-progress-detail'),
    chart: $('study-chart'),
    chartTotal: $('chart-total'),
    recentBody: $('recent-activity-body')
  };

  function unwrap(response) {
    return response && Object.prototype.hasOwnProperty.call(response, 'data') ? response.data : response;
  }

  function number(value, digits = 0) {
    const n = Number(value ?? 0);
    return Number.isFinite(n) ? n.toLocaleString('vi-VN', { maximumFractionDigits: digits, minimumFractionDigits: digits }) : '0';
  }

  function percent(value) {
    return `${number(value, 1)}%`;
  }

  function rangeText(range) {
    if (range === 'day') return 'Hôm nay';
    if (range === 'month') return '30 ngày gần nhất';
    return '7 ngày gần nhất';
  }

  function activityType(type) {
    const map = {
      EXERCISE: 'Bài tập',
      LESSON_COMPLETED: 'Hoàn thành bài',
      LESSON: 'Bài học',
      DOCUMENT: 'Tài liệu',
      LEARNING: 'Học tập'
    };
    return map[String(type || '').toUpperCase()] || String(type || 'Học tập').replaceAll('_', ' ');
  }

  function formatDateTime(value) {
    if (!value) return '--';
    const d = new Date(value);
    if (Number.isNaN(d.getTime())) return '--';
    return d.toLocaleString('vi-VN', { hour: '2-digit', minute: '2-digit', day: '2-digit', month: '2-digit', year: 'numeric' });
  }

  function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>'"]/g, ch => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;' }[ch]));
  }

  function renderChart(points) {
    const data = Array.isArray(points) ? points : [];
    const maxMinutes = Math.max(1, ...data.map(p => Number(p.minutes || 0)));
    const total = data.reduce((sum, p) => sum + Number(p.minutes || 0), 0);
    elements.chartTotal.textContent = `${number(total)} phút`;
    elements.chart.innerHTML = data.map(p => {
      const minutes = Number(p.minutes || 0);
      const height = minutes === 0 ? 3 : Math.max(8, Math.round(minutes / maxMinutes * 100));
      return `<div class="bar-chart-col" title="${escapeHtml(p.date)}: ${number(minutes)} phút">
        <span class="bar-value">${number(minutes)}</span>
        <div class="bar" style="height:${height}%"></div>
        <span class="bar-label">${escapeHtml(p.label || '')}</span>
      </div>`;
    }).join('');
  }

  function renderActivities(activities) {
    if (!Array.isArray(activities) || activities.length === 0) {
      elements.recentBody.innerHTML = '<tr><td colspan="5" class="empty-cell">Chưa có hoạt động học tập.</td></tr>';
      return;
    }
    elements.recentBody.innerHTML = activities.slice(0, 5).map(item => {
      const rawScore = item.score === null || item.score === undefined ? null : Number(item.score);
      const score = rawScore === null || !Number.isFinite(rawScore)
        ? '--'
        : String(item.type || '').toUpperCase() === 'EXERCISE'
          ? `${number(rawScore, 1)}/10`
          : percent(rawScore);
      const duration = item.durationMinutes === null || item.durationMinutes === undefined ? '--' : `${number(item.durationMinutes)} phút`;
      return `<tr>
        <td><strong>${escapeHtml(item.title || 'Hoạt động học tập')}</strong></td>
        <td>${escapeHtml(activityType(item.type))}</td>
        <td class="score-cell">${score}</td>
        <td>${duration}</td>
        <td class="muted">${escapeHtml(formatDateTime(item.occurredAt))}</td>
      </tr>`;
    }).join('');
  }

  function render(data) {
    const progress = Math.max(0, Math.min(100, Number(data.overallProgressPercent || 0)));
    elements.greeting.textContent = `Xin chào, ${data.fullName || 'bạn'} 👋`;
    elements.subtitle.textContent = `${data.learningLevel || 'Chưa xác định level'} · ${rangeText(data.range)}`;
    elements.lessons.textContent = number(data.totalLessonsCompleted);
    elements.minutes.textContent = number(data.totalStudyMinutes);
    elements.exercises.textContent = number(data.totalExercisesDone);
    elements.correctRate.textContent = percent(data.correctAnswerRate);
    elements.averageScore.textContent = number(data.averageScore, 1);
    elements.level.textContent = data.learningLevel || '--';
    elements.streak.textContent = `${number(data.studyStreakDays)} ngày`;
    elements.overallLabel.textContent = percent(progress);
    elements.overallBar.style.width = `${progress}%`;
    elements.overallDetail.textContent = `${number(data.overallCompletedLessons)} / ${number(data.overallTotalLessons)} bài học`;
    renderChart(data.studyTimeLast7Days);
    renderActivities(data.recentActivities);
  }

  async function load(range) {
    elements.error.hidden = true;
    document.querySelectorAll('.range-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.range === range);
      btn.disabled = true;
    });
    try {
      const response = await api.getDashboard(range);
      render(unwrap(response) || {});
    } catch (error) {
      elements.error.textContent = error?.message || 'Không tải được dashboard.';
      elements.error.hidden = false;
      if (typeof showToast === 'function') showToast(elements.error.textContent, 'error');
    } finally {
      document.querySelectorAll('.range-btn').forEach(btn => { btn.disabled = false; });
    }
  }

  document.querySelectorAll('.range-btn').forEach(btn => {
    btn.addEventListener('click', () => load(btn.dataset.range));
  });

  load('week');
})();
