/*
  Neutral prototype runtime. Page visuals and interactions must be generated from
  project requirements, discovery answers, logo analysis, and approved tokens.
*/
(() => {
  'use strict';

  const state = { registry: [], route: '', renderers: new Map() };
  const main = document.querySelector('#prototype-main');
  const nav = document.querySelector('#prototype-nav');
  const breadcrumb = document.querySelector('#prototype-breadcrumb');
  const sidebar = document.querySelector('.prototype-navigation');
  const toast = document.querySelector('#prototype-toast');

  function escapeHtml(value) {
    return String(value).replace(/[&<>'"]/g, (character) => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;',
    })[character]);
  }

  function pageFor(route) {
    return state.registry.find((page) => page.route === route || page.id === route);
  }

  function routeFromLocation() {
    return new URL(window.location.href).searchParams.get('page') || state.registry[0]?.route || 'home';
  }

  function navigate(route, options = {}) {
    const url = new URL(window.location.href);
    url.searchParams.set('page', route);
    const method = options.replace ? 'replaceState' : 'pushState';
    window.history[method]({ route }, '', url);
    state.route = route;
    render();
    sidebar.classList.remove('open');
    requestAnimationFrame(() => main.focus({ preventScroll: true }));
  }

  function renderNavigation() {
    nav.innerHTML = state.registry.filter((page) => page.showInNavigation).map((page) => `
      <button class="prototype-nav-item ${state.route === page.route ? 'active' : ''}" type="button" data-route="${escapeHtml(page.route)}" ${state.route === page.route ? 'aria-current="page"' : ''}>
        <span>${escapeHtml(page.label)}</span><span class="prototype-status">${escapeHtml(page.status)}</span>
      </button>`).join('');
  }

  function placeholder(label, route, planned = true) {
    return `<section class="prototype-placeholder" aria-labelledby="placeholder-title">
      <div class="prototype-placeholder-mark" aria-hidden="true">${escapeHtml(label.charAt(0) || '?')}</div>
      <h1 id="placeholder-title">${escapeHtml(label)}</h1>
      <p>${planned ? 'This page has not been designed yet.' : 'This page is marked as designed, but its renderer is missing.'}</p>
      <div class="prototype-code">Route: ${escapeHtml(route)} · Status: ${planned ? 'planned' : 'implementation required'}</div>
      <button class="prototype-button" type="button" data-action="go-back">← Back</button>
    </section>`;
  }

  function render() {
    const page = pageFor(state.route);
    renderNavigation();
    breadcrumb.textContent = page?.label || 'Undesigned destination';
    document.title = `${page?.label || 'Undesigned page'} · Design prototype`;
    const renderer = page && state.renderers.get(page.id);
    if (!page || page.status === 'planned') {
      main.innerHTML = placeholder(page?.label || state.route, state.route, true);
    } else if (!renderer) {
      main.innerHTML = placeholder(page.label, page.route, false);
    } else {
      main.innerHTML = renderer({ page, state, navigate, showToast });
    }
  }

  function showToast(message) {
    toast.textContent = `${message} · simulated prototype behavior`;
    toast.hidden = false;
    window.clearTimeout(showToast.timeout);
    showToast.timeout = window.setTimeout(() => { toast.hidden = true; }, 3500);
  }

  function registerPageRenderer(pageId, renderer) {
    if (typeof renderer !== 'function') throw new TypeError('Page renderer must be a function');
    state.renderers.set(pageId, renderer);
  }

  document.addEventListener('click', (event) => {
    const routeTarget = event.target.closest('[data-route]');
    if (routeTarget) return navigate(routeTarget.dataset.route);
    const actionTarget = event.target.closest('[data-action]');
    if (!actionTarget) return;
    if (actionTarget.dataset.action === 'go-back') {
      if (window.history.length > 1) window.history.back();
      else navigate(state.registry[0]?.route || 'home', { replace: true });
    }
    if (actionTarget.dataset.action === 'toggle-nav') sidebar.classList.toggle('open');
    if (actionTarget.dataset.action === 'show-runtime-note') showToast('Page approvals happen in Claude Code, not in the preview');
  });

  window.addEventListener('popstate', () => {
    state.route = routeFromLocation();
    render();
  });

  async function initialize() {
    try {
      const response = await fetch('../pages.json', { cache: 'no-store' });
      if (!response.ok) throw new Error(`Registry returned HTTP ${response.status}`);
      const payload = await response.json();
      state.registry = payload.pages;
      state.route = routeFromLocation();
      navigate(state.route, { replace: true });
    } catch (error) {
      console.error(error);
      main.innerHTML = placeholder('Preview server required', 'design/pages.json', false);
    }
  }

  window.PrototypeRuntime = { navigate, registerPageRenderer, showToast, getState: () => ({ ...state, renderers: [...state.renderers.keys()] }) };
  initialize();
})();

