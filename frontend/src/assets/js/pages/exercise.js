'use strict';

(function () {
  const api = window.EnglishAIAPI;
  const lessonSelect = document.getElementById('exerciseLesson');
  const app = document.getElementById('exerciseApp');

  let exercises = [];
  let currentIndex = 0;

  const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;'
  }[c]));

  function unwrap(response) {
    return Array.isArray(response) ? response : (response?.data || []);
  }

  function renderEmpty(message) {
    app.className = 'exercise-status';
    app.innerHTML = esc(message);
  }

  function optionsFor(exercise) {
    return [['A', exercise.optionA], ['B', exercise.optionB], ['C', exercise.optionC], ['D', exercise.optionD]]
      .filter(([, text]) => text != null && String(text).trim() !== '');
  }

  function renderQuestion() {
    if (!exercises.length) {
      renderEmpty('Lesson này chưa có exercise. Bạn có thể quay lại chọn lesson khác; trang sẽ không bị crash.');
      return;
    }

    const exercise = exercises[currentIndex];
    const options = optionsFor(exercise);
    app.className = '';
    app.innerHTML = `
      <article class="exercise-question" data-question-id="${exercise.id}">
        <div><b>Câu ${currentIndex + 1}/${exercises.length}</b></div>
        <h2>${esc(exercise.question)}</h2>
        ${options.length
          ? `<div class="exercise-options">${options.map(([key, text]) => `
              <label class="exercise-option">
                <input type="radio" name="exerciseAnswer" value="${key}">
                <span><b>${key}.</b> ${esc(text)}</span>
              </label>`).join('')}</div>`
          : `<input id="exerciseTextAnswer" class="answer-input" placeholder="Nhập câu trả lời...">`}
        <div id="exerciseFeedback" hidden></div>
        <div class="exercise-actions">
          <button id="submitExerciseBtn" class="primary-action" type="button">Nộp đáp án</button>
        </div>
      </article>`;
  }

  async function loadLessons() {
    try {
      const response = await api.lessons();
      const lessons = unwrap(response);
      lessonSelect.innerHTML = '<option value="">-- Chọn bài học --</option>' + lessons.map(lesson =>
        `<option value="${lesson.id}">${esc(lesson.title || `Lesson ${lesson.id}`)}</option>`
      ).join('');

      const lessonIdFromUrl = new URLSearchParams(window.location.search).get('lessonId');
      if (lessonIdFromUrl && lessons.some(lesson => String(lesson.id) === String(lessonIdFromUrl))) {
        lessonSelect.value = lessonIdFromUrl;
        await loadExercises(lessonIdFromUrl);
      }
    } catch (error) {
      lessonSelect.innerHTML = '<option value="">Không tải được bài học</option>';
      renderEmpty(error?.message || 'Không tải được danh sách bài học.');
    }
  }

  async function loadExercises(lessonId) {
    currentIndex = 0;
    exercises = [];
    if (!lessonId) {
      renderEmpty('Chọn một bài học để bắt đầu.');
      return;
    }

    renderEmpty('Đang tải bài tập...');
    try {
      const response = await api.exercises(lessonId);
      exercises = unwrap(response);
      renderQuestion();
    } catch (error) {
      renderEmpty(error?.message || 'Không tải được bài tập.');
    }
  }

  async function submitCurrent() {
    const exercise = exercises[currentIndex];
    if (!exercise) return;

    const selected = document.querySelector('input[name="exerciseAnswer"]:checked');
    const textInput = document.getElementById('exerciseTextAnswer');
    const userAnswer = selected?.value || textInput?.value || '';
    const feedbackBox = document.getElementById('exerciseFeedback');
    const submitBtn = document.getElementById('submitExerciseBtn');

    if (!String(userAnswer).trim()) {
      feedbackBox.hidden = false;
      feedbackBox.className = 'exercise-feedback wrong';
      feedbackBox.textContent = 'Bạn chưa chọn hoặc nhập đáp án.';
      return;
    }

    submitBtn.disabled = true;
    submitBtn.textContent = 'Đang chấm...';

    try {
      const response = await api.submitExercise(exercise.id, { userAnswer });
      const result = response?.data || response || {};
      feedbackBox.hidden = false;
      feedbackBox.className = `exercise-feedback ${result.correct ? 'correct' : 'wrong'}`;
      feedbackBox.innerHTML = `
        <b>${esc(result.correct ? 'Chính xác' : 'Chưa chính xác')}</b>
        <p>Đáp án đúng: <b>${esc(result.correctAnswer || '—')}</b></p>
        ${result.explanation ? `<p>${esc(result.explanation)}</p>` : ''}
        <p>Điểm: <b>${esc(result.score ?? 0)}/10</b></p>`;

      document.querySelectorAll('input[name="exerciseAnswer"], #exerciseTextAnswer').forEach(el => el.disabled = true);
      submitBtn.remove();

      const actions = document.querySelector('.exercise-actions');
      const hasNext = currentIndex < exercises.length - 1;
      actions.insertAdjacentHTML('beforeend', `
        <button id="nextExerciseBtn" class="secondary-action" type="button">
          ${hasNext ? 'Câu tiếp theo →' : 'Hoàn thành ✓'}
        </button>`);
    } catch (error) {
      feedbackBox.hidden = false;
      feedbackBox.className = 'exercise-feedback wrong';
      feedbackBox.textContent = error?.message || 'Không thể chấm bài. Vui lòng thử lại.';
      submitBtn.disabled = false;
      submitBtn.textContent = 'Nộp đáp án';
    }
  }

  lessonSelect?.addEventListener('change', event => loadExercises(event.target.value));

  app?.addEventListener('click', event => {
    if (event.target.closest('#submitExerciseBtn')) {
      submitCurrent();
      return;
    }
    if (event.target.closest('#nextExerciseBtn')) {
      if (currentIndex < exercises.length - 1) {
        currentIndex += 1;
        renderQuestion();
      } else {
        app.className = 'exercise-status';
        app.innerHTML = 'Bạn đã hoàn thành nhóm exercise của lesson này. bestScore và attemptCount được backend cập nhật khi đủ nhóm câu hỏi.';
      }
    }
  });

  if (!api) {
    renderEmpty('EnglishAIAPI chưa được tải.');
    return;
  }

  loadLessons();
})();
