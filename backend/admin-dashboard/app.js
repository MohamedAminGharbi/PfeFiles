/* ═══════════════════════════════════════════════════════════════════
   ISET Admin Dashboard — Application Logic (Extended)
   Ce fichier gère toute l'interface Web d'administration (SPA - Single Page Application).
   Il s'occupe de la communication avec l'API Node.js, de la gestion de l'état global
   et des interactions du Document Object Model (DOM).
   ═══════════════════════════════════════════════════════════════════ */

(() => {
  'use strict';

  // ── Configuration ────────────────────────────────────────────────
  // Variables globales pour stocker temporairement les données récupérées du serveur.
  const API_BASE = window.location.origin + '/api'; // URL de base pour requêter l'API locale ou distante.
  let AUTH_TOKEN  = localStorage.getItem('admin_token') || ''; // Jeton de session persisté dans le navigateur.
  let CURRENT_USER = JSON.parse(localStorage.getItem('admin_user') || 'null'); // Profil de l'admin.
  
  // Tableaux de cache en mémoire pour éviter de spammer le serveur à chaque recherche.
  let ALL_USERS   = [];
  let ALL_ANN     = [];
  let ALL_DOCS    = [];
  let ALL_JOBS    = [];
  let ALL_EXAMS   = [];
  let ALL_DELIB   = [];
  let DELETE_TARGET = null; // { id, entity, name } - Cible en cours de suppression.

  // ── DOM helpers ──────────────────────────────────────────────────
  // Raccourcis pratiques (similaires à jQuery) pour sélectionner des éléments HTML.
  const $ = (sel) => document.querySelector(sel);
  const $$ = (sel) => document.querySelectorAll(sel);

  // ── Utility ──────────────────────────────────────────────────────
  function apiHeaders() {
    return { 
      'Content-Type': 'application/json', 
      'Authorization': `Bearer ${AUTH_TOKEN}`,
      'ngrok-skip-browser-warning': 'true'
    };
  }

  async function apiFetch(endpoint, options = {}) {
    const defaultHeaders = apiHeaders();
    // Merge headers instead of strict override so we don't drop auth/ngrok if caller passes custom headers
    const finalHeaders = { ...defaultHeaders, ...(options.headers || {}) };
    
    const res  = await fetch(API_BASE + endpoint, { ...options, headers: finalHeaders });
    
    let data;
    try {
      data = await res.json();
    } catch (e) {
      throw new Error("L'API a renvoyé une réponse invalide (HTML). 1) Vérifiez que le tunnel Ngrok est actif. 2) REDÉMARREZ votre serveur Node.js si vous venez de modifier le code.");
    }
    
    if (!res.ok) throw new Error(data.message || 'Erreur serveur');
    return data;
  }

  async function apiFetchForm(endpoint, formData) {
    const res  = await fetch(API_BASE + endpoint, {
      method: 'POST',
      headers: { 
        'Authorization': `Bearer ${AUTH_TOKEN}`,
        'ngrok-skip-browser-warning': 'true'
      },
      body: formData,
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.message || 'Erreur serveur');
    return data;
  }

  function showToast(message, type = 'success') {
    $$('.toast').forEach(el => el.remove());
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.textContent = message;
    document.body.appendChild(toast);
    setTimeout(() => toast.remove(), 3200);
  }

  function formatDate(d) {
    if (!d) return '—';
    return new Date(d).toLocaleDateString('fr-FR', { day: '2-digit', month: 'short', year: 'numeric' });
  }

  function esc(str) {
    if (!str) return '';
    const div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  function roleBadge(role) {
    const labels = { student: 'Étudiant', teacher: 'Enseignant', admin: 'Admin' };
    return `<span class="role-badge ${role}">${labels[role] || role}</span>`;
  }

  function priorityBadge(p) {
    const c = { urgent: '#EF4444', important: '#F59E0B', info: '#3B82F6' };
    const l = { urgent: 'Urgent', important: 'Important', info: 'Info' };
    return `<span class="role-badge" style="background:${c[p]}22;color:${c[p]}">${l[p]||p}</span>`;
  }

  function typeBadge(t) {
    const c = { stage: '#10B981', emploi: '#3B82F6' };
    return `<span class="role-badge" style="background:${c[t]||'#6B7280'}22;color:${c[t]||'#6B7280'}">${t}</span>`;
  }

  function statusBadge(s) {
    const c = { scheduled:'#3B82F6', today:'#10B981', passed:'#64748B', cancelled:'#EF4444' };
    const l = { scheduled:'Planifié', today:"Aujourd'hui", passed:'Passé', cancelled:'Annulé' };
    return `<span class="role-badge" style="background:${c[s]||'#888'}22;color:${c[s]||'#888'}">${l[s]||s}</span>`;
  }

  function setLoading(btn, loading) {
    const text = btn.querySelector('.btn-text');
    const loader = btn.querySelector('.btn-loader');
    if (text) text.style.display = loading ? 'none' : '';
    if (loader) loader.style.display = loading ? 'inline-block' : 'none';
    btn.disabled = loading;
  }

  function animateNumber(el, target) {
    if (!el) return;
    const duration = 800, startTime = performance.now();
    function update(now) {
      const p = Math.min((now - startTime) / duration, 1);
      const e = 1 - Math.pow(1 - p, 3);
      el.textContent = Math.round(target * e);
      if (p < 1) requestAnimationFrame(update);
    }
    requestAnimationFrame(update);
  }

  // Global modal close helper
  window.closeModal = function(id) { $(`#${id}`).style.display = 'none'; };

  // ══════════════════════════════════════════════════════════════════
  //  THEME
  // ══════════════════════════════════════════════════════════════════
  function initTheme() {
    if (localStorage.getItem('admin_theme') === 'dark')
      document.documentElement.setAttribute('data-theme', 'dark');
  }
  function toggleTheme() {
    const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
    if (isDark) { document.documentElement.removeAttribute('data-theme'); localStorage.setItem('admin_theme','light'); }
    else        { document.documentElement.setAttribute('data-theme','dark'); localStorage.setItem('admin_theme','dark'); }
  }
  $('#login-theme-toggle').addEventListener('click', toggleTheme);
  $('#dashboard-theme-toggle').addEventListener('click', toggleTheme);

  // ══════════════════════════════════════════════════════════════════
  //  AUTH
  // ══════════════════════════════════════════════════════════════════
  function checkAuth() {
    if (AUTH_TOKEN && CURRENT_USER?.role === 'admin') showDashboard();
    else showLogin();
  }

  function showLogin() {
    $('#login-screen').style.display  = 'flex';
    $('#dashboard').style.display     = 'none';
    $('#login-email').focus();
  }

  function showDashboard() {
    $('#login-screen').style.display  = 'none';
    $('#dashboard').style.display     = 'flex';
    $('#admin-name').textContent = CURRENT_USER.full_name || 'Admin';
    $('#topbar-date').textContent = new Date().toLocaleDateString('fr-FR', { weekday:'long', day:'numeric', month:'long', year:'numeric' });
    loadAll();
  }

  $('#login-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    const loginError = $('#login-error');
    loginError.style.display = 'none';
    const email    = $('#login-email').value.trim();
    const password = $('#login-password').value;
    if (!email || !password) { loginError.textContent = 'Veuillez remplir tous les champs.'; loginError.style.display = 'block'; return; }
    const loginBtn = $('#login-btn');
    setLoading(loginBtn, true);
    try {
      const data = await apiFetch('/auth/login', { method:'POST', body: JSON.stringify({ cin_or_email: email, password }) });
      if (data.user.role !== 'admin') { loginError.textContent = "Ce compte n'est pas un compte administrateur."; loginError.style.display = 'block'; return; }
      AUTH_TOKEN   = data.token;
      CURRENT_USER = data.user;
      localStorage.setItem('admin_token', AUTH_TOKEN);
      localStorage.setItem('admin_user', JSON.stringify(CURRENT_USER));
      showDashboard();
    } catch (err) {
      loginError.textContent = err.message || 'Erreur de connexion.';
      loginError.style.display = 'block';
    } finally { setLoading(loginBtn, false); }
  });

  $('#logout-btn').addEventListener('click', () => {
    AUTH_TOKEN = ''; CURRENT_USER = null;
    localStorage.removeItem('admin_token'); localStorage.removeItem('admin_user');
    $('#login-email').value = ''; $('#login-password').value = '';
    $('#login-error').style.display = 'none';
    showLogin();
  });

  // ══════════════════════════════════════════════════════════════════
  //  NAVIGATION
  // ══════════════════════════════════════════════════════════════════
  const pages = {
    overview:       { el: '#page-overview',      title: "Vue d'ensemble" },
    users:          { el: '#page-users',          title: 'Gestion des Utilisateurs' },
    announcements:  { el: '#page-announcements',  title: 'Annonces' },
    documents:      { el: '#page-documents',      title: 'Documents' },
    jobs:           { el: '#page-jobs',           title: 'Stages & Emplois' },
    exams:          { el: '#page-exams',          title: 'Calendrier des Examens' },
    deliberation:   { el: '#page-deliberation',   title: 'Délibération' },
    'schedule-ocr': { el: '#page-schedule-ocr',   title: 'Emploi du Temps — Extraction IA' },
  };

  function navigateTo(name) {
    Object.keys(pages).forEach(k => { $(pages[k].el).style.display = k === name ? '' : 'none'; });
    $$('.nav-item').forEach(item => item.classList.toggle('active', item.dataset.page === name));
    $('#topbar-title').textContent = pages[name]?.title || name;
    $('#sidebar').classList.remove('open');
  }

  $$('.nav-item').forEach(item => item.addEventListener('click', e => { e.preventDefault(); navigateTo(item.dataset.page); }));
  $('#sidebar-toggle').addEventListener('click', () => $('#sidebar').classList.toggle('open'));
  document.addEventListener('click', e => {
    const sidebar = $('#sidebar'), toggle = $('#sidebar-toggle');
    if (window.innerWidth <= 768 && sidebar.classList.contains('open') && !sidebar.contains(e.target) && !toggle.contains(e.target))
      sidebar.classList.remove('open');
  });

  // ══════════════════════════════════════════════════════════════════
  //  LOAD ALL DATA
  // ══════════════════════════════════════════════════════════════════
  async function loadAll() {
    await Promise.all([ loadStats(), loadUsers(), loadAnnouncements(), loadDocuments(), loadJobs(), loadExams(), loadDeliberation() ]);
  }

  // ══════════════════════════════════════════════════════════════════
  //  OVERVIEW
  // ══════════════════════════════════════════════════════════════════
  async function loadStats() {
    try {
      const data = await apiFetch('/admin/stats');
      animateNumber($('#stat-total'),         data.stats.total);
      animateNumber($('#stat-students'),      data.stats.students);
      animateNumber($('#stat-teachers'),      data.stats.teachers);
      animateNumber($('#stat-admins'),        data.stats.admins);
      animateNumber($('#stat-announcements'), data.stats.announcements || 0);
      animateNumber($('#stat-documents'),     data.stats.documents || 0);
      animateNumber($('#stat-jobs'),          data.stats.jobOffers || 0);
      animateNumber($('#stat-exams'),         data.stats.exams || 0);
      renderRecentUsers(data.recentUsers || []);
    } catch (err) { showToast('Erreur stats: ' + err.message, 'error'); }
  }

  function renderRecentUsers(users) {
    const tbody = $('#recent-users-body');
    tbody.innerHTML = !users.length ? '<tr><td colspan="4" class="table-empty">Aucun utilisateur trouvé</td></tr>'
      : users.map(u => `<tr><td><strong>${esc(u.full_name||'—')}</strong></td><td>${esc(u.cin_or_email)}</td><td>${roleBadge(u.role)}</td><td>${formatDate(u.created_at)}</td></tr>`).join('');
  }

  // ══════════════════════════════════════════════════════════════════
  //  USERS
  // ══════════════════════════════════════════════════════════════════
  async function loadUsers() {
    try {
      const data = await apiFetch('/admin/users');
      ALL_USERS = data.users || [];
      renderUsers(ALL_USERS);
    } catch (err) { showToast('Erreur utilisateurs: ' + err.message, 'error'); }
  }

  function renderUsers(users) {
    const tbody = $('#users-body');
    if (!users.length) { tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Aucun utilisateur trouvé</td></tr>'; return; }
    tbody.innerHTML = users.map(u => `
      <tr>
        <td><strong>${esc(u.full_name||'—')}</strong></td>
        <td>${esc(u.cin_or_email)}</td>
        <td>${roleBadge(u.role)}</td>
        <td>${esc(u.department||'—')}</td>
        <td>${esc(u.classe||'—')}</td>
        <td>${formatDate(u.created_at)}</td>
        <td><div class="td-actions">
          <button class="icon-btn edit" title="Modifier" onclick="window.__editUser(${u.id})"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg></button>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('users',${u.id},'${esc(u.full_name||u.cin_or_email)}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`).join('');
  }

  // Search & filter
  let searchDebounce;
  $('#search-input').addEventListener('input', () => {
    clearTimeout(searchDebounce);
    searchDebounce = setTimeout(() => {
      const q = $('#search-input').value.toLowerCase().trim();
      const role = $('#filter-role').value;
      renderUsers(ALL_USERS.filter(u => {
        const matchRole = !role || u.role === role;
        const matchQ = !q || [u.full_name,u.cin_or_email,u.email,u.department,u.classe].some(v => (v||'').toLowerCase().includes(q));
        return matchRole && matchQ;
      }));
    }, 200);
  });
  $('#filter-role').addEventListener('change', () => $('#search-input').dispatchEvent(new Event('input')));

  // User Modal
  function openUserModal(user = null) {
    const form = $('#user-form');
    form.reset();
    $('#form-user-id').value = '';
    $('#form-error').style.display = 'none';
    if (user) {
      $('#modal-title').textContent  = "Modifier l'utilisateur";
      $('#modal-submit-text').textContent = 'Enregistrer';
      $('#pwd-hint').textContent = '(laisser vide pour ne pas changer)';
      $('#form-user-id').value   = user.id;
      $('#form-cin').value       = user.cin_or_email || '';
      $('#form-fullname').value  = user.full_name || '';
      $('#form-email').value     = user.email || '';
      $('#form-telephone').value = user.telephone || '';
      $('#form-niveau').value    = user.niveau || '';
      $('#form-department').value = user.department || '';
      $('#form-specialite').value = user.specialite || '';
      $('#form-classe').value    = user.classe || '';
      $('#form-role').value      = user.role || 'student';
      $('#form-password').removeAttribute('required');
    } else {
      $('#modal-title').textContent  = 'Ajouter un utilisateur';
      $('#modal-submit-text').textContent = 'Créer';
      $('#pwd-hint').textContent = '(requis)';
      $('#form-password').setAttribute('required','true');
    }
    $('#user-modal').style.display = 'flex';
    setTimeout(() => $('#form-cin').focus(), 100);
  }

  $('#add-user-btn').addEventListener('click', () => openUserModal());
  $('#modal-close').addEventListener('click', () => closeModal('user-modal'));
  $('#modal-cancel').addEventListener('click', () => closeModal('user-modal'));
  $('#user-modal').addEventListener('click', e => { if (e.target === $('#user-modal')) closeModal('user-modal'); });

  $('#user-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#form-error').style.display = 'none';
    const userId = $('#form-user-id').value;
    const isEdit = !!userId;
    const body   = {
      cin_or_email: $('#form-cin').value.trim(),
      full_name:    $('#form-fullname').value.trim(),
      email:        $('#form-email').value.trim(),
      telephone:    $('#form-telephone').value.trim(),
      niveau:       $('#form-niveau').value.trim(),
      department:   $('#form-department').value.trim(),
      specialite:   $('#form-specialite').value.trim(),
      classe:       $('#form-classe').value.trim(),
      role:         $('#form-role').value,
    };
    const pwd = $('#form-password').value;
    if (pwd) body.password = pwd;
    if (!isEdit && !pwd) { $('#form-error').textContent = 'Le mot de passe est requis.'; $('#form-error').style.display = 'block'; return; }
    const btn = $('#modal-submit');
    setLoading(btn, true);
    try {
      if (isEdit) await apiFetch(`/admin/users/${userId}`, { method:'PUT', body: JSON.stringify(body) });
      else        await apiFetch('/admin/users', { method:'POST', body: JSON.stringify(body) });
      showToast(isEdit ? 'Utilisateur mis à jour' : 'Utilisateur créé');
      closeModal('user-modal');
      await loadUsers(); await loadStats();
    } catch (err) { $('#form-error').textContent = err.message; $('#form-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  window.__editUser = id => { const u = ALL_USERS.find(u => u.id == id); if (u) openUserModal(u); };

  // ══════════════════════════════════════════════════════════════════
  //  GENERIC DELETE
  // ══════════════════════════════════════════════════════════════════
  const entityEndpoints = {
    users:         '/admin/users',
    announcements: '/admin/announcements',
    documents:     '/admin/documents',
    jobs:          '/admin/job-offers',
    exams:         '/admin/exams',
    deliberation:  '/admin/deliberation',
  };

  const entityReloaders = {
    users:         () => Promise.all([loadUsers(), loadStats()]),
    announcements: () => Promise.all([loadAnnouncements(), loadStats()]),
    documents:     () => Promise.all([loadDocuments(), loadStats()]),
    jobs:          () => Promise.all([loadJobs(), loadStats()]),
    exams:         () => Promise.all([loadExams(), loadStats()]),
    deliberation:  () => loadDeliberation(),
  };

  window.__delete = function(entity, id, name) {
    DELETE_TARGET = { entity, id, name };
    $('#delete-target-name').textContent = name;
    $('#delete-modal').style.display = 'flex';
  };

  $('#delete-modal-close').addEventListener('click', () => { closeModal('delete-modal'); DELETE_TARGET = null; });
  $('#delete-cancel').addEventListener('click',       () => { closeModal('delete-modal'); DELETE_TARGET = null; });
  $('#delete-modal').addEventListener('click', e => { if (e.target === $('#delete-modal')) { closeModal('delete-modal'); DELETE_TARGET = null; } });

  $('#delete-confirm').addEventListener('click', async () => {
    if (!DELETE_TARGET) return;
    const btn = $('#delete-confirm');
    btn.disabled = true; btn.textContent = 'Suppression…';
    try {
      await apiFetch(`${entityEndpoints[DELETE_TARGET.entity]}/${DELETE_TARGET.id}`, { method:'DELETE' });
      showToast('Supprimé avec succès');
      closeModal('delete-modal');
      await entityReloaders[DELETE_TARGET.entity]();
    } catch (err) { showToast(err.message || 'Erreur lors de la suppression', 'error'); }
    finally { btn.disabled = false; btn.textContent = 'Supprimer'; DELETE_TARGET = null; }
  });

  // ══════════════════════════════════════════════════════════════════
  //  ANNOUNCEMENTS
  // ══════════════════════════════════════════════════════════════════
  async function loadAnnouncements() {
    try {
      const data = await apiFetch('/admin/announcements');
      ALL_ANN = data.announcements || [];
      renderAnn(ALL_ANN);
    } catch (err) { showToast('Erreur annonces: ' + err.message, 'error'); }
  }

  function renderAnn(list) {
    const tbody = $('#ann-body');
    if (!list.length) { tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Aucune annonce</td></tr>'; return; }
    tbody.innerHTML = list.map(a => `
      <tr>
        <td><strong>${esc(a.title)}</strong></td>
        <td>${esc(a.author||'—')}</td>
        <td>${priorityBadge(a.priority)}</td>
        <td>${esc(a.category)}</td>
        <td><span class="role-badge ${a.is_active?'admin':'student'}" style="background:${a.is_active?'#10B98122':'#6B728022'};color:${a.is_active?'#10B981':'#6B7280'}">${a.is_active?'Actif':'Inactif'}</span></td>
        <td>${formatDate(a.created_at)}</td>
        <td><div class="td-actions">
          <button class="icon-btn edit" title="Modifier" onclick="window.__editAnn(${a.id})"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg></button>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('announcements',${a.id},'${esc(a.title).replace(/'/g,'')}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`).join('');
  }

  let annSearch;
  $('#ann-search').addEventListener('input', () => {
    clearTimeout(annSearch);
    annSearch = setTimeout(() => {
      const q = $('#ann-search').value.toLowerCase();
      renderAnn(ALL_ANN.filter(a => [a.title,a.body,a.author].some(v => (v||'').toLowerCase().includes(q))));
    }, 200);
  });

  function openAnnModal(ann = null) {
    $('#ann-form').reset();
    $('#ann-id').value = '';
    $('#ann-error').style.display = 'none';
    if (ann) {
      $('#ann-modal-title').textContent = 'Modifier l\'annonce';
      $('#ann-id').value = ann.id;
      $('#ann-title').value = ann.title || '';
      $('#ann-body').value  = ann.body  || '';
      $('#ann-author').value = ann.author || '';
      $('#ann-priority').value  = ann.priority  || 'info';
      $('#ann-category').value  = ann.category  || 'administratif';
      const atts = ann.attachments ? (typeof ann.attachments === 'string' ? JSON.parse(ann.attachments) : ann.attachments) : [];
      $('#ann-attachments').value = atts.map(a => a.name || a).join(', ');
    } else {
      $('#ann-modal-title').textContent = 'Nouvelle annonce';
    }
    $('#ann-modal').style.display = 'flex';
    setTimeout(() => $('#ann-title').focus(), 100);
  }

  $('#add-ann-btn').addEventListener('click', () => openAnnModal());
  window.__editAnn = id => { const a = ALL_ANN.find(a => a.id == id); if (a) openAnnModal(a); };

  $('#ann-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#ann-error').style.display = 'none';
    const id     = $('#ann-id').value;
    const attStr = $('#ann-attachments').value.trim();
    const attachments = attStr ? attStr.split(',').map(s => ({ name: s.trim(), url: '' })) : [];
    const body = {
      title:       $('#ann-title').value.trim(),
      body:        $('#ann-body').value.trim(),
      author:      $('#ann-author').value.trim() || 'Administration',
      priority:    $('#ann-priority').value,
      category:    $('#ann-category').value,
      attachments,
      is_active:   1,
    };
    const btn = $('#ann-submit');
    setLoading(btn, true);
    try {
      if (id) await apiFetch(`/admin/announcements/${id}`, { method:'PUT', body: JSON.stringify(body) });
      else    await apiFetch('/admin/announcements', { method:'POST', body: JSON.stringify(body) });
      showToast(id ? 'Annonce mise à jour' : 'Annonce créée');
      closeModal('ann-modal');
      await loadAnnouncements(); await loadStats();
    } catch (err) { $('#ann-error').textContent = err.message; $('#ann-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  // ══════════════════════════════════════════════════════════════════
  //  DOCUMENTS
  // ══════════════════════════════════════════════════════════════════
  async function loadDocuments() {
    try {
      const data = await apiFetch('/admin/documents');
      ALL_DOCS = data.documents || [];
      renderDocs(ALL_DOCS);
    } catch (err) { showToast('Erreur documents: ' + err.message, 'error'); }
  }

  function renderDocs(list) {
    const tbody = $('#doc-body');
    if (!list.length) { tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Aucun document</td></tr>'; return; }
    tbody.innerHTML = list.map(d => `
      <tr>
        <td><strong>${esc(d.title)}</strong></td>
        <td>${esc(d.subject||'—')}</td>
        <td>${esc(d.category)}</td>
        <td><span class="role-badge" style="background:#8B5CF622;color:#8B5CF6">${(d.file_type||'?').toUpperCase()}</span></td>
        <td>${esc(d.file_size||'—')}</td>
        <td>${formatDate(d.created_at)}</td>
        <td><div class="td-actions">
          <a class="icon-btn" title="Télécharger" href="${window.location.origin}${d.file_url}" target="_blank"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg></a>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('documents',${d.id},'${esc(d.title).replace(/'/g,'')}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`).join('');
  }

  let docSearch;
  $('#doc-search').addEventListener('input', () => {
    clearTimeout(docSearch);
    docSearch = setTimeout(() => {
      const q = $('#doc-search').value.toLowerCase();
      renderDocs(ALL_DOCS.filter(d => [d.title,d.subject,d.category].some(v => (v||'').toLowerCase().includes(q))));
    }, 200);
  });

  $('#add-doc-btn').addEventListener('click', () => {
    $('#doc-form').reset();
    $('#doc-id').value = '';
    $('#doc-error').style.display = 'none';
    $('#doc-modal-title').textContent = 'Ajouter un document';
    $('#doc-file-group').style.display = '';
    $('#doc-submit').querySelector('.btn-text').textContent = 'Téléverser';
    $('#doc-modal').style.display = 'flex';
    setTimeout(() => $('#doc-title').focus(), 100);
  });

  $('#doc-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#doc-error').style.display = 'none';
    const fileInput = $('#doc-file');
    if (!fileInput.files.length) { $('#doc-error').textContent = 'Veuillez sélectionner un fichier.'; $('#doc-error').style.display = 'block'; return; }
    const fd = new FormData();
    fd.append('file',     fileInput.files[0]);
    fd.append('title',    $('#doc-title').value.trim());
    fd.append('subject',  $('#doc-subject').value.trim());
    fd.append('category', $('#doc-category').value);
    const btn = $('#doc-submit');
    setLoading(btn, true);
    try {
      await apiFetchForm('/admin/documents', fd);
      showToast('Document téléversé avec succès');
      closeModal('doc-modal');
      await loadDocuments(); await loadStats();
    } catch (err) { $('#doc-error').textContent = err.message; $('#doc-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  // ══════════════════════════════════════════════════════════════════
  //  JOB OFFERS
  // ══════════════════════════════════════════════════════════════════
  async function loadJobs() {
    try {
      const data = await apiFetch('/admin/job-offers');
      ALL_JOBS = data.offers || [];
      renderJobs(ALL_JOBS);
    } catch (err) { showToast('Erreur offres: ' + err.message, 'error'); }
  }

  function renderJobs(list) {
    const tbody = $('#job-body');
    if (!list.length) { tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Aucune offre</td></tr>'; return; }
    tbody.innerHTML = list.map(j => `
      <tr>
        <td><strong>${esc(j.title)}</strong></td>
        <td>${esc(j.company)}</td>
        <td>${esc(j.location||'—')}</td>
        <td>${typeBadge(j.type)}</td>
        <td>${esc(j.duration||'—')}</td>
        <td>${formatDate(j.created_at)}</td>
        <td><div class="td-actions">
          <button class="icon-btn edit" title="Modifier" onclick="window.__editJob(${j.id})"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg></button>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('jobs',${j.id},'${esc(j.title).replace(/'/g,'')}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`).join('');
  }

  let jobSearch;
  $('#job-search').addEventListener('input', () => {
    clearTimeout(jobSearch);
    jobSearch = setTimeout(() => {
      const q = $('#job-search').value.toLowerCase();
      renderJobs(ALL_JOBS.filter(j => [j.title,j.company,j.location].some(v => (v||'').toLowerCase().includes(q))));
    }, 200);
  });

  function openJobModal(j = null) {
    $('#job-form').reset();
    $('#job-id').value = '';
    $('#job-error').style.display = 'none';
    if (j) {
      $('#job-modal-title').textContent = 'Modifier l\'offre';
      $('#job-id').value          = j.id;
      $('#job-title').value       = j.title || '';
      $('#job-company').value     = j.company || '';
      $('#job-location').value    = j.location || '';
      $('#job-type').value        = j.type || 'stage';
      $('#job-duration').value    = j.duration || '';
      $('#job-salary').value      = j.salary || '';
      const skills = j.skills ? (typeof j.skills === 'string' ? JSON.parse(j.skills) : j.skills) : [];
      $('#job-skills').value      = skills.join(', ');
      $('#job-description').value = j.description || '';
    } else {
      $('#job-modal-title').textContent = 'Nouvelle offre';
    }
    $('#job-modal').style.display = 'flex';
    setTimeout(() => $('#job-title').focus(), 100);
  }

  $('#add-job-btn').addEventListener('click', () => openJobModal());
  window.__editJob = id => { const j = ALL_JOBS.find(j => j.id == id); if (j) openJobModal(j); };

  $('#job-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#job-error').style.display = 'none';
    const id     = $('#job-id').value;
    const skills = $('#job-skills').value.split(',').map(s => s.trim()).filter(Boolean);
    const body = {
      title:       $('#job-title').value.trim(),
      company:     $('#job-company').value.trim(),
      location:    $('#job-location').value.trim(),
      type:        $('#job-type').value,
      duration:    $('#job-duration').value.trim(),
      salary:      $('#job-salary').value.trim(),
      skills,
      description: $('#job-description').value.trim(),
      is_active:   1,
    };
    const btn = $('#job-submit');
    setLoading(btn, true);
    try {
      if (id) await apiFetch(`/admin/job-offers/${id}`, { method:'PUT', body: JSON.stringify(body) });
      else    await apiFetch('/admin/job-offers', { method:'POST', body: JSON.stringify(body) });
      showToast(id ? 'Offre mise à jour' : 'Offre créée');
      closeModal('job-modal');
      await loadJobs(); await loadStats();
    } catch (err) { $('#job-error').textContent = err.message; $('#job-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  // ══════════════════════════════════════════════════════════════════
  //  EXAMS
  // ══════════════════════════════════════════════════════════════════
  async function loadExams() {
    try {
      const data = await apiFetch('/admin/exams');
      ALL_EXAMS = data.exams || [];
      renderExams(ALL_EXAMS);
    } catch (err) { showToast('Erreur examens: ' + err.message, 'error'); }
  }

  function renderExams(list) {
    const tbody = $('#exam-body');
    if (!list.length) { tbody.innerHTML = '<tr><td colspan="8" class="table-empty">Aucun examen</td></tr>'; return; }
    tbody.innerHTML = list.map(ex => `
      <tr>
        <td><strong>${esc(ex.subject)}</strong></td>
        <td>${esc(ex.code||'—')}</td>
        <td>${formatDate(ex.exam_date)}</td>
        <td>${ex.exam_time?.slice(0,5)||'—'}</td>
        <td>${esc(ex.room||'—')}</td>
        <td>${esc(ex.duration||'—')}</td>
        <td>${statusBadge(ex.status)}</td>
        <td><div class="td-actions">
          <button class="icon-btn edit" title="Modifier" onclick="window.__editExam(${ex.id})"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg></button>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('exams',${ex.id},'${esc(ex.subject).replace(/'/g,'')}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`).join('');
  }

  let examSearch;
  $('#exam-search').addEventListener('input', () => {
    clearTimeout(examSearch);
    examSearch = setTimeout(() => {
      const q = $('#exam-search').value.toLowerCase();
      renderExams(ALL_EXAMS.filter(ex => [ex.subject,ex.code,ex.room,ex.responsible].some(v => (v||'').toLowerCase().includes(q))));
    }, 200);
  });

  function openExamModal(ex = null) {
    $('#exam-form').reset();
    $('#exam-id').value = '';
    $('#exam-error').style.display = 'none';
    if (ex) {
      $('#exam-modal-title').textContent = 'Modifier l\'examen';
      $('#exam-id').value          = ex.id;
      $('#exam-subject').value     = ex.subject || '';
      $('#exam-code').value        = ex.code || '';
      $('#exam-date').value        = ex.exam_date?.slice(0,10) || '';
      $('#exam-time').value        = ex.exam_time?.slice(0,5) || '';
      $('#exam-room').value        = ex.room || '';
      $('#exam-duration').value    = ex.duration || '2h';
      $('#exam-status').value      = ex.status || 'scheduled';
      $('#exam-responsible').value = ex.responsible || '';
    } else {
      $('#exam-modal-title').textContent = 'Ajouter un examen';
    }
    $('#exam-modal').style.display = 'flex';
    setTimeout(() => $('#exam-subject').focus(), 100);
  }

  $('#add-exam-btn').addEventListener('click', () => openExamModal());
  window.__editExam = id => { const ex = ALL_EXAMS.find(ex => ex.id == id); if (ex) openExamModal(ex); };

  $('#exam-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#exam-error').style.display = 'none';
    const id   = $('#exam-id').value;
    const body = {
      subject:     $('#exam-subject').value.trim(),
      code:        $('#exam-code').value.trim(),
      exam_date:   $('#exam-date').value,
      exam_time:   $('#exam-time').value,
      room:        $('#exam-room').value.trim(),
      duration:    $('#exam-duration').value.trim(),
      status:      $('#exam-status').value,
      responsible: $('#exam-responsible').value.trim(),
      is_active:   1,
    };
    const btn = $('#exam-submit');
    setLoading(btn, true);
    try {
      if (id) await apiFetch(`/admin/exams/${id}`, { method:'PUT', body: JSON.stringify(body) });
      else    await apiFetch('/admin/exams', { method:'POST', body: JSON.stringify(body) });
      showToast(id ? 'Examen mis à jour' : 'Examen ajouté');
      closeModal('exam-modal');
      await loadExams(); await loadStats();
    } catch (err) { $('#exam-error').textContent = err.message; $('#exam-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  // ══════════════════════════════════════════════════════════════════
  //  DELIBERATION
  // ══════════════════════════════════════════════════════════════════
  async function loadDeliberation() {
    try {
      const data = await apiFetch('/admin/deliberation');
      ALL_DELIB = data.results || [];
      renderDelib(ALL_DELIB);
    } catch (err) { showToast('Erreur délibération: ' + err.message, 'error'); }
  }

  function moyenne(r) {
    return (r.note_cc * 0.20 + r.note_tp * 0.30 + r.note_exam * 0.50).toFixed(2);
  }

  function renderDelib(list) {
    const tbody = $('#delib-body');
    if (!list.length) { tbody.innerHTML = '<tr><td colspan="9" class="table-empty">Aucun résultat</td></tr>'; return; }
    tbody.innerHTML = list.map(r => {
      const moy = parseFloat(moyenne(r));
      const color = moy >= 14 ? '#10B981' : moy >= 10 ? '#3B82F6' : '#EF4444';
      return `<tr>
        <td><strong>${esc(r.full_name||'—')}</strong><br><small style="color:#94A3B8">${esc(r.cin_or_email||'')} • ${esc(r.classe||'')}</small></td>
        <td>${esc(r.subject)}</td>
        <td>${esc(r.code||'—')}</td>
        <td><span class="role-badge" style="background:#6366F122;color:#6366F1">${r.semester}</span></td>
        <td>${r.note_cc}</td>
        <td>${r.note_tp}</td>
        <td>${r.note_exam}</td>
        <td><strong style="color:${color}">${moy}</strong></td>
        <td><div class="td-actions">
          <button class="icon-btn edit" title="Modifier" onclick="window.__editDelib(${r.id})"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg></button>
          <button class="icon-btn delete" title="Supprimer" onclick="window.__delete('deliberation',${r.id},'${esc(r.subject).replace(/'/g,'')} — ${esc(r.full_name||'').replace(/'/g,'')}')"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg></button>
        </div></td>
      </tr>`;
    }).join('');
  }

  let delibSearch;
  $('#delib-search').addEventListener('input', () => {
    clearTimeout(delibSearch);
    delibSearch = setTimeout(() => {
      const q   = $('#delib-search').value.toLowerCase();
      const sem = $('#delib-filter-sem').value;
      renderDelib(ALL_DELIB.filter(r => {
        const matchSem = !sem || r.semester === sem;
        const matchQ   = !q || [r.full_name,r.subject,r.code,r.cin_or_email].some(v => (v||'').toLowerCase().includes(q));
        return matchSem && matchQ;
      }));
    }, 200);
  });
  $('#delib-filter-sem').addEventListener('change', () => $('#delib-search').dispatchEvent(new Event('input')));

  function populateStudentSelect() {
    const sel = $('#delib-student');
    const students = ALL_USERS.filter(u => u.role === 'student');
    sel.innerHTML = '<option value="">-- Sélectionner un étudiant --</option>' +
      students.map(s => `<option value="${s.id}">${esc(s.full_name)} — ${esc(s.cin_or_email)} ${s.classe?'('+esc(s.classe)+')':''}</option>`).join('');
  }

  function openDelibModal(r = null) {
    $('#delib-form').reset();
    $('#delib-id').value = '';
    $('#delib-error').style.display = 'none';
    populateStudentSelect();
    if (r) {
      $('#delib-modal-title').textContent = 'Modifier le résultat';
      $('#delib-id').value       = r.id;
      $('#delib-student').value  = r.student_id;
      $('#delib-subject').value  = r.subject || '';
      $('#delib-code').value     = r.code || '';
      $('#delib-semester').value = r.semester || 'S1';
      $('#delib-cc').value       = r.note_cc;
      $('#delib-tp').value       = r.note_tp;
      $('#delib-exam').value     = r.note_exam;
      $('#delib-coeff').value    = r.coefficient;
    } else {
      $('#delib-modal-title').textContent = 'Ajouter un résultat';
    }
    $('#delib-modal').style.display = 'flex';
    setTimeout(() => $('#delib-student').focus(), 100);
  }

  $('#add-delib-btn').addEventListener('click', () => openDelibModal());
  window.__editDelib = id => { const r = ALL_DELIB.find(r => r.id == id); if (r) openDelibModal(r); };

  $('#delib-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    $('#delib-error').style.display = 'none';
    const id   = $('#delib-id').value;
    const body = {
      student_id:  $('#delib-student').value,
      subject:     $('#delib-subject').value.trim(),
      code:        $('#delib-code').value.trim(),
      semester:    $('#delib-semester').value,
      note_cc:     parseFloat($('#delib-cc').value)   || 0,
      note_tp:     parseFloat($('#delib-tp').value)   || 0,
      note_exam:   parseFloat($('#delib-exam').value) || 0,
      coefficient: parseFloat($('#delib-coeff').value) || 1,
    };
    if (!body.student_id) { $('#delib-error').textContent = 'Veuillez sélectionner un étudiant.'; $('#delib-error').style.display = 'block'; return; }
    const btn = $('#delib-submit');
    setLoading(btn, true);
    try {
      if (id) await apiFetch(`/admin/deliberation/${id}`, { method:'PUT', body: JSON.stringify(body) });
      else    await apiFetch('/admin/deliberation', { method:'POST', body: JSON.stringify(body) });
      showToast(id ? 'Résultat mis à jour' : 'Résultat enregistré');
      closeModal('delib-modal');
      await loadDeliberation();
    } catch (err) { $('#delib-error').textContent = err.message; $('#delib-error').style.display = 'block'; }
    finally { setLoading(btn, false); }
  });

  // ════════════════════════════════════════════════════════════════
  //  SCHEDULE OCR
  // ════════════════════════════════════════════════════════════════
  (function initOCR() {
    const dropZone  = $('#ocr-drop-zone');
    const fileInput = $('#ocr-image');
    const preview   = $('#ocr-preview');
    const dropText  = $('#ocr-drop-text');

    // Click on drop zone opens file picker
    dropZone.addEventListener('click', () => fileInput.click());

    // Drag-and-drop support
    dropZone.addEventListener('dragover', e => { e.preventDefault(); dropZone.classList.add('drag-over'); });
    dropZone.addEventListener('dragleave', () => dropZone.classList.remove('drag-over'));
    dropZone.addEventListener('drop', e => {
      e.preventDefault();
      dropZone.classList.remove('drag-over');
      const file = e.dataTransfer.files[0];
      if (file && file.type.startsWith('image/')) handleFileSelect(file);
    });

    // File input change
    fileInput.addEventListener('change', () => {
      if (fileInput.files[0]) handleFileSelect(fileInput.files[0]);
    });

    function handleFileSelect(file) {
      // Show preview
      const reader = new FileReader();
      reader.onload = e => {
        preview.src = e.target.result;
        preview.style.display = 'block';
        dropText.textContent = `✅ Image chargée : ${file.name}`;
      };
      reader.readAsDataURL(file);

      // Manually assign to the hidden input using DataTransfer
      const dt = new DataTransfer();
      dt.items.add(file);
      fileInput.files = dt.files;
    }

    // OCR Form Submit
    $('#ocr-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const errorEl   = $('#ocr-error');
      const successEl = $('#ocr-success');
      errorEl.style.display   = 'none';
      successEl.style.display = 'none';
      $('#ocr-result-section').style.display = 'none';

      const classe = $('#ocr-classe').value.trim();
      if (!classe) {
        errorEl.textContent = 'La classe cible est requise.';
        errorEl.style.display = 'block';
        return;
      }

      if (!fileInput.files || !fileInput.files[0]) {
        errorEl.textContent = "Veuillez sélectionner une image d'emploi du temps.";
        errorEl.style.display = 'block';
        return;
      }

      const fd = new FormData();
      fd.append('classe', classe);
      fd.append('scheduleImage', fileInput.files[0]);

      const btn = $('#ocr-submit');
      setLoading(btn, true);

      try {
        const data = await apiFetchForm('/schedule/upload-ocr', fd);

        // Show success banner
        successEl.textContent = `✨ ${data.message}`;
        successEl.style.display = 'block';

        // Render extracted results in a table
        if (data.items && data.items.length) {
          const typeBadgeColor = { 'Cours':'#3B82F6', 'TD':'#10B981', 'TP':'#F59E0B' };
          $('#ocr-result-title').textContent = `${data.items.length} créneau(x) reconnu(s) pour ${classe}`;
          $('#ocr-result-body').innerHTML = data.items.map(item => `
            <tr>
              <td><strong>${esc(item.day_of_week || '')}</strong></td>
              <td>${esc(item.start_time || '')}</td>
              <td>${esc(item.end_time || '')}</td>
              <td>${esc(item.subject || '—')}</td>
              <td>${esc(item.room || '—')}</td>
              <td><span class="role-badge" style="background:${typeBadgeColor[item.class_type]||'#6B7280'}22;color:${typeBadgeColor[item.class_type]||'#6B7280'}">${esc(item.class_type || 'Cours')}</span></td>
            </tr>
          `).join('');
          $('#ocr-result-section').style.display = '';
        }

        showToast(`Emploi du temps de ${classe} enregistré avec succès !`);
        // Refresh manage panel so the new class appears immediately
        if (window.__refreshScheduleManager) window.__refreshScheduleManager();
      } catch (err) {
        errorEl.textContent = err.message;
        errorEl.style.display = 'block';
        showToast(err.message || 'Erreur OCR', 'error');
      } finally {
        setLoading(btn, false);
      }
    });
  })();

  // ══════════════════════════════════════════════════════════════════
  //  SCHEDULE MANAGE (Delete by class / by slot)
  // ══════════════════════════════════════════════════════════════════
  (function initScheduleManager() {
    const TYPE_COLOR = { 'Cours': '#3B82F6', 'TD': '#10B981', 'TP': '#F59E0B' };

    // Load and render all published class schedules using apiFetch (has ngrok + auth headers)
    async function loadPublishedSchedules() {
      // Only run if logged in
      if (!AUTH_TOKEN) return;
      const listEl = $('#manage-schedules-list');
      listEl.innerHTML = '<p class="table-empty" style="padding:24px;">Chargement…</p>';
      $('#slot-detail-section').style.display = 'none';
      try {
        const data = await apiFetch('/schedule/admin/classes');
        const classes = data.classes || [];

        if (!classes.length) {
          listEl.innerHTML = '<p class="table-empty" style="padding:28px;">Aucun emploi du temps publié pour le moment.</p>';
          return;
        }

        listEl.innerHTML = classes.map(c => `
          <div class="sched-class-row">
            <div class="sched-class-name">🎓 ${esc(c.classe)}</div>
            <span class="sched-slot-badge">${c.slot_count} créneau${c.slot_count > 1 ? 'x' : ''}</span>
            <div class="sched-actions">
              <button class="btn-view-slots" onclick="window.__viewSlots('${esc(c.classe)}')">
                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                Voir les créneaux
              </button>
              <button class="btn-delete-class" onclick="window.__deleteClassSchedule('${esc(c.classe)}')">
                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                Supprimer tout
              </button>
            </div>
          </div>
        `).join('');
      } catch (err) {
        listEl.innerHTML = `<p class="table-empty" style="padding:24px; color:var(--red);">Erreur: ${err.message}</p>`;
      }
    }

    // View individual slots for a class
    window.__viewSlots = async function(classe) {
      const section = $('#slot-detail-section');
      const tbody   = $('#slot-detail-body');
      $('#slot-detail-title').textContent = `Créneaux — ${classe}`;
      tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Chargement…</td></tr>';
      section.style.display = '';
      section.scrollIntoView({ behavior: 'smooth', block: 'start' });
      try {
        const data  = await apiFetch(`/schedule/${encodeURIComponent(classe)}`);
        const slots = data.schedule || [];
        if (!slots.length) {
          tbody.innerHTML = '<tr><td colspan="7" class="table-empty">Aucun créneau trouvé.</td></tr>';
          return;
        }
        tbody.innerHTML = slots.map(s => `
          <tr>
            <td><strong>${esc(s.day_of_week)}</strong></td>
            <td>${esc(s.start_time)}</td>
            <td>${esc(s.end_time)}</td>
            <td>${esc(s.subject || '—')}</td>
            <td>${esc(s.room || '—')}</td>
            <td><span class="role-badge" style="background:${TYPE_COLOR[s.class_type]||'#6B7280'}22;color:${TYPE_COLOR[s.class_type]||'#6B7280'}">${esc(s.class_type || 'Cours')}</span></td>
            <td>
              <button class="icon-btn delete" title="Supprimer ce créneau" onclick="window.__deleteSlot(${s.id}, '${esc((s.subject||'').replace(/'/g,""))}', '${esc(classe.replace(/'/g,""))}')">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
              </button>
            </td>
          </tr>
        `).join('');
      } catch (err) {
        tbody.innerHTML = `<tr><td colspan="7" class="table-empty" style="color:var(--red)">Erreur: ${err.message}</td></tr>`;
      }
    };

    // Delete ENTIRE schedule for a class
    window.__deleteClassSchedule = async function(classe) {
      if (!confirm(`Supprimer TOUT l'emploi du temps de "${classe}" ?\nCette action est irréversible.`)) return;
      try {
        const data = await apiFetch(`/schedule/admin/class/${encodeURIComponent(classe)}`, { method: 'DELETE' });
        showToast(`🗑️ ${data.message}`);
        $('#slot-detail-section').style.display = 'none';
        await loadPublishedSchedules();
      } catch (err) {
        showToast(err.message || 'Erreur lors de la suppression', 'error');
      }
    };

    // Delete a SINGLE slot by ID
    window.__deleteSlot = async function(slotId, subjectName, classe) {
      if (!confirm(`Supprimer le créneau "${subjectName}" ?\nCette action est irréversible.`)) return;
      try {
        await apiFetch(`/schedule/admin/slot/${slotId}`, { method: 'DELETE' });
        showToast('Créneau supprimé');
        await window.__viewSlots(classe);
        await loadPublishedSchedules();
      } catch (err) {
        showToast(err.message || 'Erreur', 'error');
      }
    };

    // Close slot detail panel
    $('#close-slot-detail').addEventListener('click', () => {
      $('#slot-detail-section').style.display = 'none';
    });

    // Refresh button
    $('#refresh-schedules-btn').addEventListener('click', loadPublishedSchedules);

    // Expose so post-OCR can trigger a refresh
    window.__refreshScheduleManager = loadPublishedSchedules;

    // Load the list whenever admin navigates to this page
    document.querySelectorAll('.nav-item').forEach(item => {
      item.addEventListener('click', () => {
        if (item.dataset.page === 'schedule-ocr') {
          setTimeout(loadPublishedSchedules, 250);
        }
      });
    });

    // NOTE: No auto-load on init — waits until user is authenticated and navigates to the page
  })();

  // ══════════════════════════════════════════════════════════════════
  //  KEYBOARD
  // ══════════════════════════════════════════════════════════════════
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
      ['user-modal','ann-modal','doc-modal','job-modal','exam-modal','delib-modal','delete-modal'].forEach(id => {
        const el = $(`#${id}`);
        if (el && el.style.display !== 'none') { el.style.display = 'none'; DELETE_TARGET = null; }
      });
    }
  });

  // ══════════════════════════════════════════════════════════════════
  //  INIT
  // ══════════════════════════════════════════════════════════════════
  initTheme();
  checkAuth();
})();

