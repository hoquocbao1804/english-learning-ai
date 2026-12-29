'use strict';

const $ = (s, root = document) => root.querySelector(s);
const $$ = (s, root = document) => [...root.querySelectorAll(s)];
const api = window.EnglishAIAPI;

let users = [];
let adminUnits = [];
let adminLessons = [];
let vocabularies = [];
let grammars = [];
let exercises = [];
let systemDocuments = [];
let activeContentType = 'lessons';
let editingLessonId = null;
let usersPage = 1;
let dashboardPage = 1;
const USERS_PAGE_SIZE = 15;
const DASHBOARD_PAGE_SIZE = 20;
let reportRange = 'day';
let currentReportData = null;

function esc(value) {
  return String(value ?? '').replace(/[&<>'"]/g, c => ({ '&':'&amp;', '<':'&lt;', '>':'&gt;', "'":'&#39;', '"':'&quot;' }[c]));
}
function fmt(value) { return new Intl.NumberFormat('vi-VN').format(Number(value || 0)); }
function date(value) { if (!value) return '—'; const d = new Date(value); return Number.isNaN(d.getTime()) ? '—' : d.toLocaleDateString('vi-VN'); }
function initials(name) { return String(name || 'A').trim().split(/\s+/).slice(-2).map(x => x[0] || '').join('').toUpperCase(); }
function toast(message, type = 'info') {
  if (typeof window.showToast === 'function') return window.showToast(message, type);
  const box = $('#toast-container'); if (!box) return alert(message);
  const el = document.createElement('div'); el.className = `toast ${type}`; el.textContent = message; box.appendChild(el); setTimeout(() => el.remove(), 2800);
}
function dataOf(response) { return response?.data ?? response ?? []; }
function lessonIdOf(item) { return item?.lesson?.id ?? item?.lessonId ?? null; }
function lessonTitle(id) { return adminLessons.find(x => Number(x.id) === Number(id))?.title || `Lesson #${id || '—'}`; }
function unitTitle(id) { return adminUnits.find(x => Number(x.id) === Number(id))?.title || `Unit #${id || '—'}`; }

function requireAdmin() {
  const current = api?.getCurrentUser?.();
  if (!current || String(current.role || current?.user?.role || '').toUpperCase() !== 'ADMIN') {
    window.location.replace('login.html');
    return false;
  }
  const profile = $('.admin-profile');
  if (profile) profile.innerHTML = `<div class="avatar">${esc(initials(current.fullName))}</div><div><strong>${esc(current.fullName || 'Admin')}</strong><small>${esc(current.email || '')}</small></div><i class="fa-solid fa-chevron-down"></i>`;
  return true;
}

async function loadUsers() {
  const q = $('#userSearch')?.value?.trim() || '';
  const learningLevel = $('#levelFilter')?.value || '';
  const response = await api.adminUsers({ q, learningLevel: learningLevel === 'Tất cả' ? '' : learningLevel });
  users = dataOf(response);
  renderUsers(); renderRecentUsers();
}
function paginate(items, page, size) {
  const pages = Math.max(1, Math.ceil(items.length / size));
  const current = Math.min(Math.max(1, page), pages);
  return { current, pages, items: items.slice((current - 1) * size, current * size) };
}
function renderPagination(container, page, pages, onPage) {
  if (!container) return;
  if (pages <= 1) { container.innerHTML = ''; return; }
  const parts = [];
  parts.push(`<button ${page===1?'disabled':''} data-page="${page-1}">‹</button>`);
  for (let i = 1; i <= pages; i++) {
    if (pages > 9 && i > 2 && i < pages - 1 && Math.abs(i - page) > 1) {
      if (parts[parts.length-1] !== '<span>…</span>') parts.push('<span>…</span>');
      continue;
    }
    parts.push(`<button class="${i===page?'active':''}" data-page="${i}">${i}</button>`);
  }
  parts.push(`<button ${page===pages?'disabled':''} data-page="${page+1}">›</button>`);
  container.innerHTML = parts.join('');
  container.querySelectorAll('button[data-page]').forEach(btn => btn.addEventListener('click', () => onPage(Number(btn.dataset.page))));
}
function renderUsers() {
  const body = $('#usersTable'); if (!body) return;
  const sorted = [...users].sort((a,b) => {
    const aa = String(a.role||'').toUpperCase()==='ADMIN', bb = String(b.role||'').toUpperCase()==='ADMIN';
    if (aa !== bb) return aa ? -1 : 1;
    return new Date(b.createdAt||0) - new Date(a.createdAt||0);
  });
  const pg = paginate(sorted, usersPage, USERS_PAGE_SIZE); usersPage = pg.current;
  body.innerHTML = pg.items.map(u => `<tr data-user-id="${u.id}">
    <td></td>
    <td><div class="user-cell"><div class="avatar">${esc(initials(u.fullName))}</div><strong>${esc(u.fullName || '')}</strong></div></td>
    <td>${esc(u.email || '')}</td>
    <td><select class="form-input user-level"><option value="BEGINNER" ${u.learningLevel==='BEGINNER'?'selected':''}>BEGINNER</option><option value="RECOGNITION" ${u.learningLevel==='RECOGNITION'?'selected':''}>RECOGNITION</option></select></td>
    <td><select class="form-input user-role"><option value="USER" ${u.role==='USER'?'selected':''}>USER</option><option value="ADMIN" ${u.role==='ADMIN'?'selected':''}>ADMIN</option></select></td>
    <td><select class="form-input user-status"><option value="ACTIVE" ${u.status==='ACTIVE'?'selected':''}>ACTIVE</option><option value="LOCKED" ${u.status==='LOCKED'?'selected':''}>LOCKED</option></select></td>
    <td>${date(u.createdAt)}</td>
    <td><button class="ghost-btn save-user-btn"><i class="fa-solid fa-floppy-disk"></i> Lưu</button> ${u.role==='ADMIN'?'':'<button class="ghost-btn delete-user-btn"><i class="fa-solid fa-trash"></i> Xóa</button>'}</td>
  </tr>`).join('') || '<tr><td colspan="8">Không tìm thấy người dùng.</td></tr>';
  renderPagination($('#usersPagination'), pg.current, pg.pages, p => { usersPage = p; renderUsers(); });
}
function renderRecentUsers() {
  const body = $('#recentUsers'); if (!body) return;
  const sorted = [...users].sort((a,b)=>new Date(b.createdAt||0)-new Date(a.createdAt||0));
  const pg = paginate(sorted, dashboardPage, DASHBOARD_PAGE_SIZE); dashboardPage = pg.current;
  body.innerHTML = pg.items.map(u => `<tr><td><div class="user-cell"><div class="avatar">${esc(initials(u.fullName))}</div><strong>${esc(u.fullName || '')}</strong></div></td><td>${esc(u.email || '')}</td><td><span class="badge level">${esc(u.learningLevel || '—')}</span></td><td>${date(u.createdAt)}</td></tr>`).join('');
  renderPagination($('#dashboardPagination'), pg.current, pg.pages, p => { dashboardPage = p; renderRecentUsers(); });
}
async function saveUserRow(row) {
  const id = row.dataset.userId;
  await api.updateAdminUser(id, { learningLevel: $('.user-level', row).value, role: $('.user-role', row).value, status: $('.user-status', row).value });
  toast('Đã cập nhật người dùng', 'success'); await loadUsers();
}

async function loadUnits() { adminUnits = dataOf(await api.adminUnits()); }
async function loadLessons() { adminLessons = dataOf(await api.lessons(true)); }
async function loadVocabulary() { vocabularies = dataOf(await api.vocabularies()); }
async function loadGrammar() { grammars = dataOf(await api.grammars()); }
async function loadExercises() { exercises = dataOf(await api.adminExercises()); }
async function loadDocuments() { const r = await api.listSystemDocuments(); systemDocuments = r.documents || r.data || []; }

async function loadContentData() {
  await Promise.all([loadUnits(), loadLessons()]);
  if (activeContentType === 'vocabulary') await loadVocabulary();
  if (activeContentType === 'grammar') await loadGrammar();
  if (activeContentType === 'exercises') await loadExercises();
  if (activeContentType === 'documents') await loadDocuments();
  renderContent();
}

function setHead(columns) { $('#contentTableHead').innerHTML = `<tr>${columns.map(x => `<th>${esc(x)}</th>`).join('')}</tr>`; }
function renderContent() {
  const body = $('#contentTableBody'); if (!body) return;
  const q = ($('#contentSearch')?.value || '').toLowerCase().trim();
  const title = $('#contentPanelTitle'); const desc = $('#contentPanelDescription');
  const filter = (arr, textFn) => arr.filter(x => !q || textFn(x).toLowerCase().includes(q));

  if (activeContentType === 'units') {
    title.textContent = 'Units'; desc.textContent = 'Quản lý Unit theo trình độ và thứ tự.';
    setHead(['Unit','Level','Thứ tự','Status','Hành động']);
    body.innerHTML = filter(adminUnits, x => `${x.title} ${x.level}`).map(x => `<tr><td><strong>${esc(x.title)}</strong><small>${esc(x.description || '')}</small></td><td>${esc(x.level || '')}</td><td>${x.sortOrder ?? 0}</td><td>${x.isActive === false ? 'DISABLED' : 'ACTIVE'}</td><td><button class="ghost-btn" data-edit-unit="${x.id}">Sửa</button> <button class="ghost-btn" data-delete-unit="${x.id}">Disable</button></td></tr>`).join('');
  } else if (activeContentType === 'lessons') {
    title.textContent = 'Lessons'; desc.textContent = 'Create, edit, publish hoặc disable bài học.';
    setHead(['Tiêu đề','Unit','Loại','Level','Phút / Điểm đạt','Status','Hành động']);
    body.innerHTML = filter(adminLessons, x => `${x.title} ${x.lessonType} ${x.level}`).map(x => `<tr><td><strong>${esc(x.title)}</strong><small>${esc(x.objective || '')}</small></td><td>${esc(unitTitle(x.unitId))}</td><td>${esc(x.lessonType || '')}</td><td>${esc(x.level || '')}</td><td>${x.estimatedMinutes ?? 15} / ${x.passingScore ?? 60}%</td><td>${esc(x.status || 'DRAFT')}</td><td><button class="ghost-btn" data-edit-lesson="${x.id}">Sửa</button> <button class="ghost-btn" data-delete-lesson="${x.id}">Disable</button></td></tr>`).join('');
  } else if (activeContentType === 'vocabulary') {
    title.textContent = 'Vocabulary'; desc.textContent = 'Quản lý từ vựng gắn với Lesson.';
    setHead(['Từ','Nghĩa VI','Lesson','Level','Hành động']);
    body.innerHTML = filter(vocabularies, x => `${x.word} ${x.meaningVi} ${x.level}`).map(x => `<tr><td><strong>${esc(x.word)}</strong><small>${esc(x.phonetic || '')}</small></td><td>${esc(x.meaningVi || '')}</td><td>${esc(lessonTitle(lessonIdOf(x)))}</td><td>${esc(x.level || '')}</td><td><button class="ghost-btn" data-edit-vocab="${x.id}">Sửa</button> <button class="ghost-btn" data-delete-vocab="${x.id}">Xóa</button></td></tr>`).join('');
  } else if (activeContentType === 'grammar') {
    title.textContent = 'Grammar'; desc.textContent = 'Quản lý điểm ngữ pháp gắn với Lesson.';
    setHead(['Tiêu đề','Cấu trúc','Lesson','Hành động']);
    body.innerHTML = filter(grammars, x => `${x.title} ${x.structureText}`).map(x => `<tr><td><strong>${esc(x.title)}</strong></td><td>${esc(x.structureText || '')}</td><td>${esc(lessonTitle(lessonIdOf(x)))}</td><td><button class="ghost-btn" data-edit-grammar="${x.id}">Sửa</button> <button class="ghost-btn" data-delete-grammar="${x.id}">Xóa</button></td></tr>`).join('');
  } else if (activeContentType === 'exercises') {
    title.textContent = 'Exercises'; desc.textContent = 'Quản lý câu hỏi, đáp án và trạng thái bài tập.';
    setHead(['Câu hỏi','Lesson','Loại','Đáp án đúng','Status','Hành động']);
    body.innerHTML = filter(exercises, x => `${x.question} ${x.questionType} ${x.correctOption} ${x.correctAnswer}`).map(x => `<tr><td><strong>${esc(x.question)}</strong></td><td>${esc(lessonTitle(lessonIdOf(x)))}</td><td>${esc(x.questionType || '')}</td><td>${esc(x.correctOption || x.correctAnswer || '')}</td><td>${x.isActive === false ? 'DISABLED' : 'ACTIVE'}</td><td><button class="ghost-btn" data-edit-exercise="${x.id}">Sửa</button> <button class="ghost-btn" data-delete-exercise="${x.id}">Disable</button></td></tr>`).join('');
  } else {
    title.textContent = 'System documents'; desc.textContent = 'Upload, đổi tên và xóa tài liệu hệ thống.';
    setHead(['Tài liệu','Loại','Level','Ngày upload','Hành động']);
    body.innerHTML = filter(systemDocuments, x => `${x.title} ${x.originalFileName} ${x.learningLevel}`).map(x => `<tr><td><strong>${esc(x.title)}</strong><small>${esc(x.originalFileName || '')}</small></td><td>${esc(x.fileType || '')}</td><td>${esc(x.learningLevel || 'ALL')}</td><td>${date(x.uploadedAt)}</td><td><button class="ghost-btn" data-edit-document="${x.id}">Đổi tên</button> <button class="ghost-btn" data-delete-document="${x.id}">Xóa</button></td></tr>`).join('');
  }
  if (!body.innerHTML.trim()) body.innerHTML = '<tr><td colspan="7">Chưa có dữ liệu phù hợp.</td></tr>';
}

function ask(label, current = '', required = true) {
  const value = window.prompt(label, current ?? '');
  if (value === null) return null;
  if (required && !value.trim()) { toast(`${label} không được để trống`, 'error'); return null; }
  return value.trim();
}
function chooseLesson(currentId = '') {
  const hint = adminLessons.slice(0, 15).map(x => `${x.id}: ${x.title}`).join('\n');
  return ask(`Lesson ID:\n${hint}`, currentId || '');
}
async function createUnit() {
  const title = ask('Tên Unit'); if (title === null) return;
  const level = ask('Level (BEGINNER/RECOGNITION)', 'BEGINNER'); if (level === null) return;
  const sortOrder = Number(ask('Thứ tự', String(adminUnits.length + 1)) || 0);
  const description = ask('Mô tả', '', false); if (description === null) return;
  await api.createUnit({ title, level: level.toUpperCase(), sortOrder, description, isActive: true });
}
async function editUnit(id) {
  const x = adminUnits.find(v => Number(v.id) === Number(id)); if (!x) return;
  const title = ask('Tên Unit', x.title); if (title === null) return;
  const level = ask('Level (BEGINNER/RECOGNITION)', x.level || 'BEGINNER'); if (level === null) return;
  const sortOrder = Number(ask('Thứ tự', String(x.sortOrder ?? 0)) || 0);
  const description = ask('Mô tả', x.description || '', false); if (description === null) return;
  await api.updateUnit(id, { title, level: level.toUpperCase(), sortOrder, description, isActive: x.isActive !== false });
}
async function createVocabulary() {
  const word = ask('Từ vựng'); if (word === null) return; const lessonId = chooseLesson(); if (lessonId === null) return;
  const meaningVi = ask('Nghĩa tiếng Việt'); if (meaningVi === null) return;
  const phonetic = ask('Phiên âm', '', false); if (phonetic === null) return;
  const exampleSentence = ask('Ví dụ', '', false); if (exampleSentence === null) return;
  await api.createVocabulary({ word, meaningVi, phonetic, exampleSentence, level:'BEGINNER', lesson:{ id:Number(lessonId) } });
}
async function editVocabulary(id) {
  const x=vocabularies.find(v=>Number(v.id)===Number(id)); if(!x)return;
  const word=ask('Từ vựng',x.word); if(word===null)return; const meaningVi=ask('Nghĩa tiếng Việt',x.meaningVi||''); if(meaningVi===null)return;
  const lessonId=chooseLesson(lessonIdOf(x)); if(lessonId===null)return; const phonetic=ask('Phiên âm',x.phonetic||'',false); if(phonetic===null)return;
  await api.updateVocabulary(id,{...x,word,meaningVi,phonetic,lesson:{id:Number(lessonId)}});
}
async function createGrammar() {
  const title=ask('Tên điểm ngữ pháp'); if(title===null)return; const lessonId=chooseLesson(); if(lessonId===null)return;
  const structureText=ask('Cấu trúc', '', false); if(structureText===null)return; const explanation=ask('Giải thích','',false); if(explanation===null)return;
  await api.createGrammar({title,structureText,explanation,lesson:{id:Number(lessonId)}});
}
async function editGrammar(id) {
  const x=grammars.find(v=>Number(v.id)===Number(id)); if(!x)return; const title=ask('Tên điểm ngữ pháp',x.title); if(title===null)return;
  const lessonId=chooseLesson(lessonIdOf(x)); if(lessonId===null)return; const structureText=ask('Cấu trúc',x.structureText||'',false); if(structureText===null)return;
  const explanation=ask('Giải thích',x.explanation||'',false); if(explanation===null)return; await api.updateGrammar(id,{...x,title,structureText,explanation,lesson:{id:Number(lessonId)}});
}
async function createExercise() {
  const question=ask('Câu hỏi'); if(question===null)return; const lessonId=chooseLesson(); if(lessonId===null)return;
  const optionA=ask('Đáp án A','',false); if(optionA===null)return; const optionB=ask('Đáp án B','',false); if(optionB===null)return;
  const optionC=ask('Đáp án C','',false); if(optionC===null)return; const optionD=ask('Đáp án D','',false); if(optionD===null)return;
  const correctOption=ask('Đáp án đúng (A/B/C/D)','A'); if(correctOption===null)return;
  await api.createExercise({question,questionType:'MULTIPLE_CHOICE',optionA,optionB,optionC,optionD,correctOption:correctOption.toUpperCase(),lesson:{id:Number(lessonId)},level:'BEGINNER',isActive:true,sortOrder:0});
}
async function editExercise(id) {
  const x=exercises.find(v=>Number(v.id)===Number(id)); if(!x)return; const question=ask('Câu hỏi',x.question); if(question===null)return;
  const lessonId=chooseLesson(lessonIdOf(x)); if(lessonId===null)return; const correctOption=ask('Đáp án đúng (A/B/C/D)',x.correctOption||'A'); if(correctOption===null)return;
  const optionA=ask('Đáp án A',x.optionA||'',false); if(optionA===null)return; const optionB=ask('Đáp án B',x.optionB||'',false); if(optionB===null)return;
  const optionC=ask('Đáp án C',x.optionC||'',false); if(optionC===null)return; const optionD=ask('Đáp án D',x.optionD||'',false); if(optionD===null)return;
  await api.updateExercise(id,{...x,question,optionA,optionB,optionC,optionD,correctOption:correctOption.toUpperCase(),lesson:{id:Number(lessonId)}});
}
async function uploadSystemDocument() {
  const input=document.createElement('input'); input.type='file'; input.accept='.pdf,.docx,.txt';
  input.onchange=async()=>{ const file=input.files?.[0]; if(!file)return; const title=ask('Tên tài liệu',file.name.replace(/\.[^.]+$/,'')); if(title===null)return; const level=ask('Learning level (BEGINNER/RECOGNITION hoặc để trống)', '', false); if(level===null)return; try{await api.uploadSystemDocument(file,title,level);toast('Upload tài liệu hệ thống thành công','success');await loadContentData();await loadDashboard();}catch(e){toast(e.message,'error');} };
  input.click();
}

function fillUnitOptions(select, selectedId='') { select.innerHTML='<option value="">-- Chọn Unit --</option>'+adminUnits.filter(x=>x.isActive!==false).map(x=>`<option value="${x.id}" ${Number(x.id)===Number(selectedId)?'selected':''}>${esc(x.title)}</option>`).join(''); }
function openLessonModal(id=null) {
  editingLessonId=id; const form=$('#lessonForm'); if(!form)return; form.reset(); fillUnitOptions(form.unitId);
  $('#lessonModalTitle').textContent=id?'Sửa bài học':'Thêm bài học mới';
  if(id){ const x=adminLessons.find(v=>Number(v.id)===Number(id)); if(!x)return; form.id.value=x.id; fillUnitOptions(form.unitId,x.unitId); form.sortOrder.value=x.sortOrder??1; form.title.value=x.title||''; form.description.value=x.description||''; form.objective.value=x.objective||''; form.lessonType.value=x.lessonType||'READING'; form.level.value=x.level||'BEGINNER'; form.estimatedMinutes.value=x.estimatedMinutes??15; form.passingScore.value=x.passingScore??60; form.content.value=x.content||''; form.videoUrl.value=x.videoUrl||''; form.status.value=x.status||'DRAFT'; $('#currentFileInfo').textContent=x.fileName?`File hiện tại: ${x.fileName}`:'Không có file đính kèm.'; } else { form.estimatedMinutes.value=15; form.passingScore.value=60; form.status.value='DRAFT'; }
  $('#lessonModal').classList.add('open');
}
function closeLessonModal(){ $('#lessonModal')?.classList.remove('open'); editingLessonId=null; }
async function submitLesson(event){ event.preventDefault(); const f=event.target; const current=api.getCurrentUser()||{}; const payload={title:f.title.value.trim(),unitId:Number(f.unitId.value),sortOrder:Number(f.sortOrder.value),description:f.description.value.trim(),objective:f.objective.value.trim(),lessonType:f.lessonType.value,level:f.level.value,estimatedMinutes:Number(f.estimatedMinutes.value),passingScore:Number(f.passingScore.value),content:f.content.value.trim(),videoUrl:f.videoUrl.value.trim(),status:f.status.value,createdById:current.id,removeFile:f.removeFile?.checked||false}; if(!payload.title||!payload.unitId)throw new Error('Vui lòng nhập tiêu đề và chọn Unit'); const file=f.file.files?.[0]; if(editingLessonId)await api.updateLessonWithFile(editingLessonId,payload,file); else await api.createLessonWithFile(payload,file); closeLessonModal(); toast('Đã lưu bài học','success'); await loadContentData(); await loadDashboard(); }

async function addActiveContent(){ if(activeContentType==='lessons')return openLessonModal(); if(activeContentType==='documents')return uploadSystemDocument(); try{ if(activeContentType==='units')await createUnit(); if(activeContentType==='vocabulary')await createVocabulary(); if(activeContentType==='grammar')await createGrammar(); if(activeContentType==='exercises')await createExercise(); toast('Đã thêm dữ liệu','success'); await loadContentData(); await loadDashboard(); }catch(e){toast(e.message||'Không thể thêm dữ liệu','error');} }

async function handleContentAction(event){ const b=event.target.closest('button'); if(!b)return; try{
  if(b.dataset.editUnit) await editUnit(b.dataset.editUnit);
  else if(b.dataset.deleteUnit){ if(confirm('Disable Unit này?')) await api.deleteUnit(b.dataset.deleteUnit); else return; }
  else if(b.dataset.editLesson) return openLessonModal(Number(b.dataset.editLesson));
  else if(b.dataset.deleteLesson){ if(confirm('Disable bài học này?')) await api.deleteLesson(b.dataset.deleteLesson); else return; }
  else if(b.dataset.editVocab) await editVocabulary(b.dataset.editVocab);
  else if(b.dataset.deleteVocab){ if(confirm('Xóa từ vựng này?')) await api.deleteVocabulary(b.dataset.deleteVocab); else return; }
  else if(b.dataset.editGrammar) await editGrammar(b.dataset.editGrammar);
  else if(b.dataset.deleteGrammar){ if(confirm('Xóa grammar này?')) await api.deleteGrammar(b.dataset.deleteGrammar); else return; }
  else if(b.dataset.editExercise) await editExercise(b.dataset.editExercise);
  else if(b.dataset.deleteExercise){ if(confirm('Disable exercise này?')) await api.deleteExercise(b.dataset.deleteExercise); else return; }
  else if(b.dataset.editDocument){ const x=systemDocuments.find(v=>Number(v.id)===Number(b.dataset.editDocument)); const title=ask('Tên tài liệu',x?.title||''); if(title===null)return; await api.renameSystemDocument(b.dataset.editDocument,title); }
  else if(b.dataset.deleteDocument){ if(confirm('Xóa tài liệu hệ thống này?')) await api.deleteSystemDocument(b.dataset.deleteDocument); else return; }
  else return;
  toast('Đã cập nhật','success'); await loadContentData(); await loadDashboard();
}catch(e){toast(e.message||'Thao tác thất bại','error');} }

async function loadDashboard(){ const d=dataOf(await api.adminDashboard()); const map={kpiTotalUsers:'totalUsers',kpiTotalLessons:'totalLessons',kpiTotalDocuments:'totalDocuments',kpiTotalReviews:'totalReviews',kpiExerciseResults:'totalExerciseResults'}; Object.entries(map).forEach(([id,key])=>{const el=$('#'+id); if(el)el.textContent=fmt(d[key]);}); }

async function loadAiAdmin(){
  const d=dataOf(await api.adminAiStatus());
  $('#aiActiveModels') && ($('#aiActiveModels').textContent='1');
  $('#aiProcessedDocuments') && ($('#aiProcessedDocuments').textContent=fmt(d.processedDocuments));
  $('#aiQueriesToday') && ($('#aiQueriesToday').textContent=fmt(d.queriesToday));
  $('#aiVectorDocs') && ($('#aiVectorDocs').textContent=fmt(d.vectorChunks));
  const modelList=$('#modelList');
  if(modelList) modelList.innerHTML=(d.models||[]).map(m=>`<div class="model-row"><div><strong>${esc(m.name)}</strong><small>${esc(m.status||'')}</small></div><div class="model-actions"><span class="chip ${m.selected?'green':''}">${m.selected?'Đang dùng':'Khả dụng'}</span>${m.selected?'':`<button class="ghost-btn" data-select-model="${esc(m.name)}">Chọn</button>`}</div></div>`).join('');
  const labels={strictDocumentGrounding:['Bám tài liệu nghiêm ngặt','Không dùng kiến thức ngoài tài liệu ở chế độ document'],allowGeneralKnowledge:['Cho phép kiến thức tổng quát','Dùng kiến thức nền ở chế độ học tổng quát'],preferVietnamese:['Ưu tiên tiếng Việt','Phản hồi tiếng Việt khi phù hợp'],saveChatHistory:['Lưu lịch sử AI','Phục vụ tra cứu và thống kê']};
  const settings=$('#aiSettings');
  if(settings) settings.innerHTML=Object.entries(d.behaviors||{}).map(([k,v])=>`<button class="toggle-row ${v?'active':''}" data-ai-behavior="${esc(k)}" data-enabled="${v}"><span><strong>${esc(labels[k]?.[0]||k)}</strong><small>${esc(labels[k]?.[1]||'')}</small></span><i></i></button>`).join('');
}
function renderReportBars(series){ const box=$('#reportChart'); if(!box)return; const max=Math.max(1,...series.flatMap(x=>[x.sessions||0,x.completed||0,x.newLearners||0])); box.innerHTML=`<div class="report-bars">${series.map(x=>`<div class="report-bar-col" title="${esc(x.date)}"><i style="height:${Math.max(2,(x.sessions||0)*100/max)}%"></i><i style="height:${Math.max(2,(x.completed||0)*100/max)}%"></i><i style="height:${Math.max(2,(x.newLearners||0)*100/max)}%"></i><small>${esc(x.date.slice(5))}</small></div>`).join('')}</div>`; }
async function loadReports(range=reportRange){ reportRange=range; const d=dataOf(await api.adminReports(range)); currentReportData=d; $('#kpiSessions').textContent=fmt(d.sessions); $('#kpiCompletion').textContent=`${Number(d.completionRate||0).toFixed(1)}%`; $('#kpiNewLearners').textContent=fmt(d.newLearners); $('#kpiMinutes').textContent=`${fmt(d.averageMinutesPerDay)} phút`; renderReportBars(d.series||[]); const total=(d.levelDistribution||[]).reduce((a,x)=>a+Number(x.count||0),0)||1; $('#levelDistributionList').innerHTML=(d.levelDistribution||[]).map(x=>`<div class="level-row"><strong>${esc(x.level)}</strong><span class="level-track"><i style="width:${Number(x.count||0)*100/total}%"></i></span><span>${fmt(x.count)}</span></div>`).join(''); $('#lessonCompletionList').innerHTML=(d.lessonCompletion||[]).map(x=>`<div class="completion-row"><span>${esc(x.status)}</span><strong>${fmt(x.count)}</strong></div>`).join(''); }

function exportReportCsv(){
  if(!currentReportData){toast('Chưa có dữ liệu báo cáo','error');return;}
  const rows=[['Ngày','Phiên học','Hoàn thành','Người học mới'],...(currentReportData.series||[]).map(x=>[x.date,x.sessions,x.completed,x.newLearners])];
  rows.push([]); rows.push(['Chỉ số','Giá trị']); rows.push(['Phiên học',currentReportData.sessions]); rows.push(['Tỷ lệ hoàn thành',`${currentReportData.completionRate}%`]); rows.push(['Người học mới',currentReportData.newLearners]); rows.push(['Phút học TB/ngày',currentReportData.averageMinutesPerDay]);
  const csv='\ufeff'+rows.map(r=>r.map(v=>`"${String(v??'').replace(/"/g,'""')}"`).join(',')).join('\n');
  const blob=new Blob([csv],{type:'text/csv;charset=utf-8'}); const url=URL.createObjectURL(blob); const a=document.createElement('a'); a.href=url; a.download=`englishai-report-${reportRange}-${new Date().toISOString().slice(0,10)}.csv`; a.click(); URL.revokeObjectURL(url);
}
function bindNavigation(){ $$('.admin-nav-item,[data-goto]').forEach(btn=>btn.addEventListener('click',()=>{const key=btn.dataset.admin||btn.dataset.goto; $$('.admin-nav-item').forEach(x=>x.classList.toggle('active',x.dataset.admin===key)); $$('.admin-section').forEach(s=>{const on=s.dataset.section===key;s.classList.toggle('active',on);if(on)$('#page-title').textContent=s.dataset.title||'Admin Panel';});})); }

async function init(){ if(!requireAdmin())return; bindNavigation();
  $('#logoutBtn')?.addEventListener('click',()=>{api.logout();window.location.replace('index.html');});
  let userTimer; $('#userSearch')?.addEventListener('input',()=>{clearTimeout(userTimer);userTimer=setTimeout(()=>{usersPage=1;loadUsers().catch(e=>toast(e.message,'error'));},250);}); $('#levelFilter')?.addEventListener('change',()=>{usersPage=1;loadUsers().catch(e=>toast(e.message,'error'));});
  $('#usersTable')?.addEventListener('click',e=>{const row=e.target.closest('tr[data-user-id]'); if(!row)return; const save=e.target.closest('.save-user-btn'); if(save){saveUserRow(row).catch(err=>toast(err.message,'error'));return;} const del=e.target.closest('.delete-user-btn'); if(del&&confirm('Xóa tài khoản người dùng này? Dữ liệu liên quan có thể bị xóa theo.')){api.deleteAdminUser(row.dataset.userId).then(()=>{toast('Đã xóa tài khoản','success');return loadUsers();}).then(()=>loadDashboard()).catch(err=>toast(err.message,'error'));}});
  $$('.content-tabs button').forEach(btn=>btn.addEventListener('click',()=>{activeContentType=btn.dataset.contentType||'lessons'; $$('.content-tabs button').forEach(x=>x.classList.toggle('active',x===btn)); loadContentData().catch(e=>toast(e.message,'error'));}));
  $('#contentSearch')?.addEventListener('input',renderContent); $('#addContentBtn')?.addEventListener('click',addActiveContent); $('#contentTableBody')?.addEventListener('click',handleContentAction);
  $('#closeLessonModal')?.addEventListener('click',closeLessonModal); $('#cancelLessonBtn')?.addEventListener('click',closeLessonModal); $('#lessonModal')?.addEventListener('click',e=>{if(e.target.id==='lessonModal')closeLessonModal();}); $('#lessonForm')?.addEventListener('submit',e=>submitLesson(e).catch(err=>toast(err.message,'error')));
  $('#addUnitBtn')?.addEventListener('click',()=>createUnit().then(()=>loadContentData()).then(()=>loadDashboard()).catch(e=>toast(e.message,'error'))); $('#uploadSystemDocumentBtn')?.addEventListener('click',uploadSystemDocument);
  $('#refreshModels')?.addEventListener('click',()=>loadAiAdmin().catch(e=>toast(e.message,'error'))); $('#modelList')?.addEventListener('click',e=>{const b=e.target.closest('[data-select-model]');if(!b)return;api.setAdminAiModel(b.dataset.selectModel).then(loadAiAdmin).catch(err=>toast(err.message,'error'));}); $('#aiSettings')?.addEventListener('click',e=>{const b=e.target.closest('[data-ai-behavior]');if(!b)return;api.setAdminAiBehavior(b.dataset.aiBehavior,b.dataset.enabled!=='true').then(loadAiAdmin).catch(err=>toast(err.message,'error'));}); $$('.report-actions [data-report-range]').forEach(b=>b.addEventListener('click',()=>{$$('.report-actions [data-report-range]').forEach(x=>x.classList.toggle('active',x===b));loadReports(b.dataset.reportRange).catch(e=>toast(e.message,'error'));})); $('.report-actions .export')?.addEventListener('click',exportReportCsv);
  try{ await Promise.all([loadUsers(),loadContentData(),loadDashboard(),loadAiAdmin(),loadReports()]); }catch(e){toast(e.message||'Không tải được dữ liệu admin','error');}
}

document.addEventListener('DOMContentLoaded', init);
