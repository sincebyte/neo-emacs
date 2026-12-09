const copyText = async (text) => {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    const field = document.createElement("textarea");
    field.value = text;
    field.setAttribute("readonly", "");
    field.style.position = "fixed";
    field.style.top = "-1000px";
    document.body.append(field);
    field.select();
    const ok = document.execCommand("copy");
    field.remove();
    return ok;
  }
};

document.querySelectorAll("[data-copy]").forEach((button) => {
  const source = document.getElementById(button.dataset.copy);
  const status = button.closest(".install, .close")?.querySelector('[role="status"]');
  if (!source || !status) return;
  button.hidden = false;

  button.addEventListener("click", async () => {
    const text = source.tagName === "OL"
      ? [...source.querySelectorAll("code")].map((code) => code.textContent.trim()).join("\n")
      : source.textContent.trim();
    const ok = await copyText(text);
    status.textContent = ok
      ? "Copied to the clipboard."
      : "The clipboard is blocked here; select the text and copy it.";
  });
});

/* The Emacs tab bar at the bottom of the frame is the workspace switcher:
   [1] SSH, [2] IDE, [3] SQL, [4] HTTP and [5] ORG each open their own buffer. */
const views = {
  SSH: { label: 'SSH', file: 'assets/modules/vterm.png', tool: 'Vterm · fish' },
  IDE: { label: 'Java', file: 'assets/order-ledger.png', tool: 'Eglot · Java' },
  SQL: { label: 'SQL', file: 'assets/clutch-console.png', tool: 'Clutch · MySQL' },
  HTTP: { label: 'HTTP', file: 'assets/verb-http.png', tool: 'Verb · Org' },
  ORG: { label: 'ORG', file: 'assets/modules/org.png', tool: 'Org · Notes' },
};
const tabs = [...document.querySelectorAll('.tabbar .tab[data-view]')];

const showView = (view) => {
  const target = views[view];
  if (!target) return;
  for (const buffer of document.querySelectorAll('[data-buffer]')) {
    buffer.hidden = buffer.dataset.buffer !== target.label;
  }
  document.querySelector('#expand').href = target.file;
  document.querySelector('#tool').textContent = target.tool;
  for (const tab of tabs) {
    const active = tab.dataset.view === view;
    tab.classList.toggle('is-active', active);
    tab.setAttribute('aria-pressed', String(active));
  }
  initScope(document.querySelector(`[data-buffer="${target.label}"]`));
};

for (const tab of tabs) {
  tab.addEventListener('click', () => showView(tab.dataset.view));
}

if ('IntersectionObserver' in window) {
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        entry.target.classList.add('reveal');
        observer.unobserve(entry.target);
      }
    }
  });
  document.querySelectorAll('.paper h2, .paper figure, .module, .install > div').forEach(item => observer.observe(item));
}

/* ── scrollable buffers ─────────────────────────────────────────────
   Every code pane keeps a fixed frame and scrolls its buffer, the way
   Emacs does.  The pane-mode "Top / All / Bot (line,col)" indicator
   follows the scroll position, and each tab remembers where it was. */
const scrollers = [...document.querySelectorAll('.code-body, .result-grid')];
const homes = new Map();

const lineHeight = (body) => {
  const line = body.querySelector('.cl');
  return line ? line.getBoundingClientRect().height : 0;
};

const positionText = (body) => {
  const height = lineHeight(body);
  if (!height) return null;
  const max = body.scrollHeight - body.clientHeight;
  const top = Math.max(0, body.scrollTop);
  const index = Math.round(top / height);
  const lines = body.querySelectorAll('.cl');
  const number = lines[index]?.querySelector('.ln')?.textContent.trim();
  const where = max <= 1 ? 'All' : top <= 1 ? 'Top' : top >= max - 1 ? 'Bot' : 'All';
  return `${where} (${number ?? index + 1},0)`;
};

const syncPositions = () => {
  for (const label of document.querySelectorAll('[data-pos]')) {
    const body = document.getElementById(label.dataset.pos);
    /* A hidden buffer cannot report a real scroll height, so keep the
       authored label until its tab is opened. */
    if (!body || body.offsetParent === null) continue;
    const text = positionText(body);
    if (text) label.textContent = text;
  }
};

const homeFor = (body) => {
  if (homes.has(body)) return homes.get(body);
  /* A terminal keeps its prompt at the bottom of the frame, unlike a source
     buffer, which only scrolls when the cursor line is off screen.  Pad the
     body so the bottom lands on a row boundary and no top row is sliced. */
  if (body.closest('.screen-vterm')) {
    const height = lineHeight(body);
    if (!body.clientHeight || !height) return 0;
    const pad = parseFloat(getComputedStyle(body).paddingTop) || 0;
    body.style.paddingBottom = `${pad + ((body.clientHeight - pad) % height)}px`;
    const bottom = Math.max(0, body.scrollHeight - body.clientHeight);
    homes.set(body, bottom);
    return bottom;
  }
  const height = lineHeight(body);
  if (!body.clientHeight || !height) return 0;
  const current = body.querySelector('.cl.cur');
  /* Emacs only scrolls when the cursor line is off screen; a buffer whose
     cursor already shows keeps its first line at the top. */
  if (!current || current.offsetTop + height <= body.clientHeight) {
    homes.set(body, 0);
    return 0;
  }
  const pad = parseFloat(getComputedStyle(body).paddingTop) || 0;
  const half = Math.round(body.clientHeight / height / 2);
  /* Land on a line boundary, otherwise the first row is sliced in half. */
  const step = Math.round((current.offsetTop - half * height - pad) / height);
  homes.set(body, pad + Math.max(0, step) * height);
  return homes.get(body);
};

for (const body of scrollers) {
  if (body.clientHeight) homeFor(body);
  body.addEventListener('scroll', syncPositions, { passive: true });
}

const initScope = (scope) => {
  for (const body of scope.querySelectorAll('.code-body, .result-grid')) {
    if (!homes.has(body)) body.scrollTop = homeFor(body);
  }
  for (const grid of scope.querySelectorAll('.result-grid')) enableGridPan(grid);
  syncPositions();
};

for (const body of scrollers) if (body.clientHeight) body.scrollTop = homeFor(body);
syncPositions();

/* The result grid is wider than the frame, so it can be dragged or
   wheeled sideways even when the pointer has no horizontal wheel. */
const enableGridPan = (grid) => {
  if (grid.dataset.pan || grid.scrollWidth <= grid.clientWidth) return;
  grid.dataset.pan = "on";
  grid.classList.add("is-scrollable");

  let startX = 0;
  let startLeft = 0;
  let dragging = false;

  grid.addEventListener('pointerdown', (event) => {
    if (event.button !== 0) return;
    dragging = true;
    startX = event.clientX;
    startLeft = grid.scrollLeft;
    grid.classList.add('is-dragging');
    grid.setPointerCapture(event.pointerId);
  });
  grid.addEventListener('pointermove', (event) => {
    if (dragging) grid.scrollLeft = startLeft - (event.clientX - startX);
  });
  const stop = () => { dragging = false; grid.classList.remove('is-dragging'); };
  grid.addEventListener('pointerup', stop);
  grid.addEventListener('pointercancel', stop);

  grid.addEventListener('wheel', (event) => {
    if (Math.abs(event.deltaX) >= Math.abs(event.deltaY)) return;
    grid.scrollLeft += event.deltaY;
    event.preventDefault();
  }, { passive: false });
};

for (const grid of document.querySelectorAll('.result-grid')) enableGridPan(grid);
