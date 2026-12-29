'use strict';

// ── Load HTML partials vào target element ────────────────────
async function loadSharedPartial(targetId, url) {
  const target = document.getElementById(targetId);
  if (!target) return;
  const response = await fetch(url);
  if (!response.ok) throw new Error(`Không tải được ${url}`);
  const html = await response.text();

  // Trích phần nằm trong <body> nếu partial là file HTML đầy đủ
  const bodyMatch = html.match(/<body[^>]*>([\s\S]*?)<\/body>/i);
  target.innerHTML = bodyMatch ? bodyMatch[1] : html;

  target.querySelectorAll('script').forEach((oldScript) => {
    const newScript = cloneInjectedScript(oldScript);
    if (!newScript) return;
    document.body.appendChild(newScript);
    oldScript.remove();
  });
}

function cloneInjectedScript(oldScript) {
  const src = oldScript.src;
  if (src && (src.includes('/@vite/client') || src.includes('vite/dist/client/env.mjs'))) {
    return null;
  }

  const newScript = document.createElement('script');
  if (oldScript.type) newScript.type = oldScript.type;
  if (oldScript.src) newScript.src = oldScript.src;
  if (oldScript.defer) newScript.defer = true;
  if (oldScript.async) newScript.async = true;
  if (oldScript.noModule) newScript.noModule = true;
  if (oldScript.crossOrigin) newScript.crossOrigin = oldScript.crossOrigin;
  if (oldScript.integrity) newScript.integrity = oldScript.integrity;
  if (oldScript.referrerPolicy) newScript.referrerPolicy = oldScript.referrerPolicy;
  if (!oldScript.src) newScript.textContent = oldScript.textContent;
  return newScript;
}

// Load any element that uses the `data-include` attribute (e.g. <div data-include="assets/partials/header.html"></div>)
async function processDataIncludes() {
  const nodes = Array.from(document.querySelectorAll('[data-include]'));
  await Promise.all(nodes.map(async (el) => {
    const url = el.getAttribute('data-include');
    if (!url) return;
    try {
      const res = await fetch(url);
      if (!res.ok) throw new Error(`Không tải được ${url}`);
      const html = await res.text();
      const bodyMatch = html.match(/<body[^>]*>([\s\S]*?)<\/body>/i);
      el.innerHTML = bodyMatch ? bodyMatch[1] : html;

      el.querySelectorAll('script').forEach((oldScript) => {
        const newScript = cloneInjectedScript(oldScript);
        if (!newScript) return;
        document.body.appendChild(newScript);
        oldScript.remove();
      });
    } catch (err) {
      console.error('Lỗi load include:', url, err);
    }
  }));
}

document.addEventListener('DOMContentLoaded', async () => {
  try {
    await Promise.all([
      loadSharedPartial('site-header', 'assets/partials/header.html'),
      loadSharedPartial('site-footer', 'assets/partials/footer.html'),
      processDataIncludes(),
    ]);
  } catch (error) {
    console.error('Lỗi load partial:', error);
  }
});
