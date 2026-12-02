// vanta-doorlock page: the /newdoor form, the lockpicking skill check (from vanta-vehiclekeys) and door sounds.
// The server decides everything; this page only collects input and reports whether the zones were hit.
(() => {
    const IN_GAME = typeof GetParentResourceName === 'function';
    const $ = (id) => document.getElementById(id);
    const post = (name, data) => IN_GAME
        ? fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) }).then((r) => r.json()).catch(() => ({}))
        : Promise.resolve(console.log('[preview]', name, data));

    $('creatorIcon').innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 21V4a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v17"/><path d="M3 21h18"/><circle cx="15" cy="12" r="1"/></svg>';

    // ── door creator ──────────────────────────────────────────────────────────
    const form = $('creatorForm');
    let doorType = 'door';

    function setType(type) {
        doorType = type;
        document.querySelectorAll('#doorTypes [data-type]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.type === type)));
    }
    document.querySelectorAll('#doorTypes [data-type]').forEach((b) => b.addEventListener('click', () => setType(b.dataset.type)));

    function openCreator(values) {
        form.reset();
        setType('door');
        const v = values || {};
        for (const el of form.elements) {
            if (!el.name || !(el.name in v)) continue;
            if (el.type === 'checkbox') el.checked = v[el.name] === true || v[el.name] === 'true';
            else el.value = v[el.name] == null ? '' : String(v[el.name]);
        }
        if (v.doortype) setType(String(v.doortype));
        $('creator').classList.remove('is-hidden');
        $('f-configfile').focus();
    }

    function closeCreator(send) {
        $('creator').classList.add('is-hidden');
        if (send) post('creatorClose');
    }

    form.addEventListener('submit', (e) => {
        e.preventDefault();
        if (!form.checkValidity()) return form.reportValidity();
        const data = { doortype: doorType };
        for (const el of form.elements) {
            if (!el.name) continue;
            data[el.name] = el.type === 'checkbox' ? el.checked : el.value.trim();
        }
        closeCreator(false);
        post('creatorSubmit', data);
    });
    document.querySelectorAll('[data-close]').forEach((b) => b.addEventListener('click', () => closeCreator(true)));

    // ── skill check ───────────────────────────────────────────────────────────
    // Each round a zone appears and the line sweeps back and forth; hit the key while it's inside.
    const LEVELS = { easy: { rounds: 2, zone: 22, speed: 0.9 }, medium: { rounds: 3, zone: 16, speed: 1.15 }, hard: { rounds: 4, zone: 11, speed: 1.45 } };
    let skill = null;

    function newRound() {
        const s = skill;
        s.zoneStart = 15 + Math.random() * (80 - s.level.zone);
        $('skillZone').style.left = `${s.zoneStart}%`;
        $('skillZone').style.width = `${s.level.zone}%`;
        $('skillCount').textContent = `${s.done + 1} / ${s.level.rounds}`;
        $('skill').classList.remove('is-hit', 'is-miss');
    }

    function tick(t) {
        if (!skill) return;
        if (skill.last == null) skill.last = t;
        const dt = (t - skill.last) / 1000;
        skill.last = t;
        skill.pos += skill.dir * skill.level.speed * 100 * dt;
        if (skill.pos >= 100) { skill.pos = 100; skill.dir = -1; }
        if (skill.pos <= 0) { skill.pos = 0; skill.dir = 1; }
        $('skillNeedle').style.left = `${skill.pos}%`;
        skill.frame = requestAnimationFrame(tick);
    }

    function startSkill(difficulty) {
        const level = LEVELS[difficulty] || LEVELS.medium;
        skill = { level, done: 0, pos: 0, dir: 1, last: null, locked: false };
        newRound();
        $('skill').classList.remove('is-hidden');
        skill.frame = requestAnimationFrame(tick);
    }

    function endSkill(success) {
        if (!skill) return;
        cancelAnimationFrame(skill.frame);
        skill = null;
        setTimeout(() => $('skill').classList.add('is-hidden'), 250);
        post('skillDone', { success });
    }

    function press() {
        const s = skill;
        if (!s || s.locked) return;
        const hit = s.pos >= s.zoneStart && s.pos <= s.zoneStart + s.level.zone;
        $('skill').classList.add(hit ? 'is-hit' : 'is-miss');
        if (!hit) { s.locked = true; return setTimeout(() => endSkill(false), 300); }
        s.done += 1;
        if (s.done >= s.level.rounds) { s.locked = true; return setTimeout(() => endSkill(true), 300); }
        s.locked = true;
        setTimeout(() => { if (skill === s) { s.locked = false; newRound(); } }, 300);
    }

    window.addEventListener('keydown', (e) => {
        if (skill) {
            if (e.key === 'Escape') { e.preventDefault(); return endSkill(false); }
            if (e.key === 'e' || e.key === 'E' || e.key === ' ') { e.preventDefault(); if (!e.repeat) press(); }
            return;
        }
        if (e.key === 'Escape' && !$('creator').classList.contains('is-hidden')) closeCreator(true);
    });

    // ── sounds ────────────────────────────────────────────────────────────────
    // Only files shipped in html/sounds can play (names come from the config, but check anyway).
    function playAudio(d) {
        const file = String(d.file || '');
        if (!/^[\w-]+\.ogg$/.test(file)) return;
        let volume = ((Number(d.volume) || 0.1) / 10) * (Number(d.sfx) || 5);
        if (Number(d.distance) > 0) volume /= Number(d.distance);
        const sound = new Audio(`sounds/${file}`);
        sound.volume = Math.max(0, Math.min(1, volume));
        sound.play().catch(() => {});
    }

    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'creator') { if (d.open) openCreator(d.values); else closeCreator(false); }
        if (d.action === 'skill') startSkill(d.difficulty);
        if (d.action === 'audio') playAudio(d);
    });

    if (IN_GAME) {
        post('vantaAccent').then((d) => { if (d && /^#[0-9a-f]{3,8}$/i.test(d.accent || '')) document.documentElement.style.setProperty('--v-accent', d.accent); });
    } else {
        // Browser preview with sample data
        document.body.style.background = 'radial-gradient(ellipse at 60% 40%, #64748b, #1e293b 60%, #0f172a)';
        if (location.search.includes('skill')) startSkill('medium');
        else openCreator({ configfile: 'missionrow', dooridentifier: 'armory', doorlabel: 'Armory', job: 'police', jobGrade: 2, distance: 2, locked: true, doortype: 'double' });
    }
})();
