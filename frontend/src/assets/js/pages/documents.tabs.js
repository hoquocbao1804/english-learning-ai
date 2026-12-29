/* Tách giao diện: upload không có AI, system không có AI, personal mới có AI */
'use strict';

(function initDocumentTabs(){
  const tabs = Array.from(document.querySelectorAll('.doc-tab'));
  const uploadView = document.getElementById('upload-view');
  const workspace = document.getElementById('documents-workspace');
  const aiPanel = document.querySelector('.ai-panel');

  function setActive(tabName){
    tabs.forEach(b => b.classList.toggle('active', b.dataset.tab === tabName));

    if(tabName === 'upload'){
      if(uploadView) uploadView.hidden = false;
      if(workspace) workspace.hidden = true;
      if(aiPanel) aiPanel.hidden = true;
    }else{
      if(uploadView) uploadView.hidden = true;
      if(workspace) workspace.hidden = false;
      // show AI panel for both personal and system documents so chat can work in-place
      if(aiPanel) aiPanel.hidden = !(tabName === 'personal' || tabName === 'system');
    }

    document.dispatchEvent(new CustomEvent('documents:tabchange', { detail: { tab: tabName } }));
  }

  tabs.forEach(btn => btn.addEventListener('click', () => setActive(btn.dataset.tab)));
  const active = tabs.find(b => b.classList.contains('active')) || tabs[0];
  setActive(active?.dataset.tab || 'system');
})();
