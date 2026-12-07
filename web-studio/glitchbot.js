import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';

// ================= DATA =================
const SPECIES = [
  { name: 'Bolt Pup', rar: 'Common', inc: 2, color: 0x54b9ff },
  { name: 'Circuit Cat', rar: 'Common', inc: 3, color: 0x9aa7ff },
  { name: 'Pixel Bee', rar: 'Common', inc: 4, color: 0xffd94d },
  { name: 'Turbo Turtle', rar: 'Rare', inc: 8, color: 0x51d88a },
  { name: 'Neon Fox', rar: 'Rare', inc: 12, color: 0xff7ad9 },
  { name: 'Hacker Owl', rar: 'Epic', inc: 22, color: 0x8a5cff },
  { name: 'Plasma Shark', rar: 'Epic', inc: 35, color: 0x36d6d0 },
  { name: 'Void Reaper', rar: 'Legendary', inc: 65, color: 0x59337a },
  { name: 'Golden Golem', rar: 'Legendary', inc: 100, color: 0xd9a72e },
  { name: 'Rainbow Dragon', rar: 'Mythic', inc: 180, color: 0xff5c8a },
  { name: 'WARDEN Jr.', rar: 'Mythic', inc: 300, color: 0x173f3a },
  { name: 'OMEGA GLITCH', rar: 'Secret', inc: 600, color: 0x00ffc8 },
];
const MUTATIONS = [
  { name: 'Normal', mult: 1, w: 74 }, { name: 'Gold', mult: 3, w: 14 },
  { name: 'Shadow', mult: 5, w: 7 }, { name: 'Rainbow', mult: 8, w: 4 },
  { name: 'WARDEN', mult: 15, w: 1 },
];
const EGGS = [
  { name: 'Basic Egg', cost: 100, pool: [0, 0, 0, 1, 1, 1, 2, 2, 3, 3, 4, 5], need: null },
  { name: 'Advanced Egg', cost: 850, pool: [2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 8], need: 'neon' },
  { name: 'GLITCH EGG', cost: 6000, pool: [5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 11], need: 'void' },
];
const PERSONALITIES = ['Sleepy', 'Hyper', 'Greedy', 'Brave', 'Shy', 'Chaotic'];
const $ = id => document.getElementById(id);
const fmt = n => Math.floor(n).toLocaleString('en-US');
const uid = () => Math.random().toString(36).slice(2, 9);

// ================= SAVE =================
const SAVE_KEY = 'glitchbot-save-v1';
function defaultSave() {
  return {
    data: 250, robux: 100, rebirths: 0, bots: [], discovered: {},
    zones: { neon: false, void: false }, passes: {}, claimedQuests: {},
    luckUntil: 0, lastDaily: 0, lastSeen: Date.now(),
    stats: { hatched: 0, earned: 0, stolen: 0, fused: 0, rebirths: 0 },
  };
}
let S;
try { S = { ...defaultSave(), ...JSON.parse(localStorage.getItem(SAVE_KEY) || '{}') }; }
catch { S = defaultSave(); }
if (!S.bots) S = defaultSave();
function save() { S.lastSeen = Date.now(); localStorage.setItem(SAVE_KEY, JSON.stringify(S)); $('btnSave').textContent = '💾 Saved ✓'; setTimeout(() => $('btnSave').textContent = '💾 Saved', 700); }
$('btnSave').onclick = save;
$('btnWipe').onclick = () => { localStorage.removeItem(SAVE_KEY); location.reload(); };

// offline earnings
{
  const awaySec = Math.min(8 * 3600, Math.max(0, (Date.now() - (S.lastSeen || Date.now())) / 1000));
  const rate = incomePerSec();
  if (awaySec > 120 && rate > 0) {
    const gain = Math.floor(rate * awaySec * 0.5);
    S.data += gain; S.stats.earned += gain;
    setTimeout(() => toast(`💤 Offline earnings: +${fmt(gain)} Data`), 800);
  }
}

function capacity() { return S.passes.slots ? 12 : 6; }
function botIncome(b) {
  const sp = SPECIES[b.sp], mut = MUTATIONS[b.mut] || MUTATIONS[0];
  const pers = b.pers === 'Greedy' ? 1.3 : b.pers === 'Sleepy' ? 0.85 : 1;
  return sp.inc * mut.mult * pers * (1 + (b.lvl || 0) * 0.12);
}
function globalMult() {
  let m = 1 + S.rebirths * 0.5;
  if (S.passes.double) m *= 2;
  if (S.passes.vip) m *= 1.5;
  if (S.zones.neon) m *= 1.25;
  if (S.zones.void) m *= 1.5;
  return m;
}
function incomePerSec() {
  return S.bots.filter(b => b.loc === 'base').reduce((a, b) => a + botIncome(b), 0) * globalMult();
}
function placedCount() { return S.bots.filter(b => b.loc === 'base').length; }

// ================= THREE SETUP =================
const canvas = $('game');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.shadowMap.enabled = true;
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x0a0e18);
scene.fog = new THREE.Fog(0x0a0e18, 90, 260);
const camera = new THREE.PerspectiveCamera(66, 1, 0.1, 600);
camera.position.set(34, 28, 52);
const controls = new OrbitControls(camera, canvas);
controls.target.set(0, 2, 20);
scene.add(new THREE.HemisphereLight(0xcfe0ff, 0x11131c, 1.15));
const sun = new THREE.DirectionalLight(0xfff1d6, 1.5);
sun.position.set(50, 90, 40); sun.castShadow = true; scene.add(sun);

function mat(c, extra = {}) { return new THREE.MeshStandardMaterial({ color: c, roughness: 0.65, metalness: 0.2, ...extra }); }
function neon(c) { return new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: 1.5, roughness: 0.4 }); }
function box(parent, x, y, z, sx, sy, sz, material) {
  const m = new THREE.Mesh(new THREE.BoxGeometry(sx, sy, sz), material);
  m.position.set(x, y, z); m.castShadow = true; m.receiveShadow = true; parent.add(m); return m;
}
function textTex(text, color = '#00ffc8', px = 58) {
  const c = document.createElement('canvas'); c.width = 1024; c.height = 256;
  const g = c.getContext('2d');
  g.fillStyle = 'rgba(7,10,16,.92)'; g.fillRect(0, 0, 1024, 256);
  g.strokeStyle = color; g.lineWidth = 6; g.strokeRect(10, 10, 1004, 236);
  g.fillStyle = color; g.font = `800 ${px}px Arial`; g.textAlign = 'center'; g.textBaseline = 'middle';
  text.split('\n').forEach((ln, i, a) => g.fillText(ln, 512, 128 + (i - (a.length - 1) / 2) * (px + 12)));
  return new THREE.CanvasTexture(c);
}
function sign(parent, x, y, z, w, h, text, color = '#00ffc8', ry = 0) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: textTex(text, color), transparent: true }));
  m.position.set(x, y, z); m.rotation.y = ry; parent.add(m); return m;
}
function holo(parent, x, y, z, text, color = '#00ffc8') {
  const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: textTex(text, color, 50), transparent: true, depthWrite: false }));
  sp.position.set(x, y, z); sp.scale.set(14, 3.5, 1); parent.add(sp); return sp;
}

// ================= WORLD =================
const world = new THREE.Group(); scene.add(world);
{
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(190, 190), mat(0x232733, { roughness: 0.95 }));
  ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; world.add(ground);
  box(world, 0, 0.06, 0, 34, 0.12, 34, mat(0x2d3242)); // plaza
  box(world, 0, 0.16, 0, 3, 0.05, 34, neon(0x00ffc8));
  box(world, 0, 0.16, 0, 34, 0.05, 3, neon(0x00ffc8));
  sign(world, 0, 9, -14, 24, 5, '🤖 GLITCHBOT PLAZA 🤖', '#00ffc8');
  box(world, 0, 4.5, -15, 1, 9, 1, mat(0x171a24)); box(world, 0, 4.5, 15, 1, 1, 1, mat(0x171a24));
  holo(world, 0, 13, -14, 'WARDEN IS WATCHING', '#ff6464');
}

// bot mesh builder
function makeBotMesh(spIdx, mutIdx) {
  const sp = SPECIES[spIdx], mut = MUTATIONS[mutIdx] || MUTATIONS[0];
  const g = new THREE.Group();
  let bodyColor = sp.color;
  if (mut.name === 'Gold') bodyColor = 0xffc933;
  if (mut.name === 'Shadow') bodyColor = 0x1c1426;
  if (mut.name === 'WARDEN') bodyColor = 0x0d2b26;
  const body = box(g, 0, 0.9, 0, 1.5, 1.3, 1.1, mat(bodyColor, { metalness: mut.name === 'Gold' ? 0.8 : 0.3, roughness: 0.35 }));
  box(g, 0, 1.95, 0, 1.1, 0.8, 0.9, mat(0xdde5f0, { metalness: 0.5, roughness: 0.3 }));
  const eye = box(g, 0, 2, -0.48, 0.7, 0.22, 0.08, neon(mut.name === 'WARDEN' || mut.name === 'Shadow' ? 0xff3232 : 0x00ffc8));
  box(g, 0, 2.75, 0, 0.09, 0.8, 0.09, mat(0x888f9e));
  const bulb = new THREE.Mesh(new THREE.SphereGeometry(0.2, 10, 8), neon(0xffdf6b));
  bulb.position.set(0, 3.25, 0); g.add(bulb);
  box(g, -0.45, 0.15, 0, 0.4, 0.3, 0.7, mat(0x22242e));
  box(g, 0.45, 0.15, 0, 0.4, 0.3, 0.7, mat(0x22242e));
  box(g, -0.95, 1.1, 0, 0.3, 0.8, 0.3, mat(bodyColor));
  box(g, 0.95, 1.1, 0, 0.3, 0.8, 0.3, mat(bodyColor));
  if (mut.name === 'Rainbow') g.userData.rainbow = body;
  g.userData.eye = eye;
  return g;
}
function makeHuman(color) {
  const g = new THREE.Group();
  box(g, 0, 1, 0, 0.9, 2, 0.9, mat(0x2e3242));
  box(g, 0, 3.1, 0, 1.8, 2.2, 0.9, mat(color));
  const head = new THREE.Mesh(new THREE.SphereGeometry(0.62, 12, 10), mat(0xe8be9b));
  head.position.set(0, 4.7, 0); head.castShadow = true; g.add(head);
  box(g, -1.2, 3.1, 0, 0.45, 1.9, 0.45, mat(color));
  box(g, 1.2, 3.1, 0, 0.45, 1.9, 0.45, mat(color));
  return g;
}

// bases
const BASES = [
  { name: 'YOUR LAB', x: 0, z: 58, color: 0x00ffc8, owner: null },
  { name: "Nova's Lab", x: -58, z: 22, color: 0x54b9ff, owner: 'Nova' },
  { name: "Pixel's Lab", x: 58, z: 22, color: 0xff7ad9, owner: 'Pixel' },
  { name: "Ghost's Lab", x: -58, z: -34, color: 0x8a5cff, owner: 'Ghost' },
  { name: "Turbo's Lab", x: 58, z: -34, color: 0xffd94d, owner: 'Turbo' },
  { name: "Vex's Lab", x: 0, z: -62, color: 0xff6464, owner: 'Vex' },
];
const baseObjs = [];
for (const [i, b] of BASES.entries()) {
  const g = new THREE.Group(); world.add(g);
  box(g, b.x, 0.15, b.z, 36, 0.3, 28, mat(i === 0 ? 0x27343a : 0x272b38));
  box(g, b.x, 3, b.z + (b.z > 0 ? 14.5 : -14.5), 36, 6, 1, mat(0x1b1e28));
  sign(g, b.x, 7.5, b.z + (b.z > 0 ? 13.5 : -13.5), 20, 4, (i === 0 ? '🏠 ' : '🔬 ') + b.name, i === 0 ? '#00ffc8' : '#d7dce8', b.z > 0 ? Math.PI : 0);
  // pads
  b.pads = [];
  for (let p = 0; p < 6; p++) {
    const px = b.x - 12 + (p % 3) * 12, pz = b.z + (p < 3 ? -6 : 5);
    b.pads.push(new THREE.Vector3(px, 0.3, pz));
    const padMesh = new THREE.Mesh(new THREE.CylinderGeometry(2.5, 2.5, 0.25, 20), neon(b.color));
    padMesh.position.set(px, 0.3, pz); g.add(padMesh);
  }
  // lock barrier (front edge facing plaza)
  const dirZ = b.z > 0 ? -1 : 1;
  const barrier = box(g, b.x, 3, b.z + dirZ * 14, 36, 6, 0.4, new THREE.MeshStandardMaterial({ color: 0xff3232, transparent: true, opacity: 0.22, emissive: 0xff3232, emissiveIntensity: 0.7 }));
  barrier.visible = false;
  b.barrier = barrier; b.dirZ = dirZ;
  baseObjs.push(b);
  if (i > 0) {
    b.ownerMesh = makeHuman(b.color);
    b.ownerMesh.position.set(b.x + 8, 0, b.z - 6);
    world.add(b.ownerMesh);
    b.locked = Math.random() > 0.5;
    b.lockTimer = 8 + Math.random() * 20;
    holo(g, b.x, 10.5, b.z + dirZ * 10, b.owner + "'s lab", '#ffffff');
  }
}
let ownLockUntil = 0;

// terminals
const terminals = [];
for (const [i, egg] of EGGS.entries()) {
  const x = -10 + i * 10;
  const ped = new THREE.Mesh(new THREE.CylinderGeometry(1.6, 2, 3.4, 14), mat(0x1b1f2a, { metalness: 0.6 }));
  ped.position.set(x, 1.7, -6); world.add(ped);
  const eggMesh = new THREE.Mesh(new THREE.SphereGeometry(1.5, 16, 12), neon([0x54b9ff, 0xc07dff, 0x00ffc8][i]));
  eggMesh.scale.y = 1.25; eggMesh.position.set(x, 4.6, -6); world.add(eggMesh);
  holo(world, x, 8, -6, egg.name + '\n' + fmt(egg.cost) + ' Data', '#ffffff');
  terminals.push({ egg, mesh: eggMesh, pos: new THREE.Vector3(x, 0, -6) });
}

// zones + gates + shards
const zoneGates = {};
for (const zone of ['neon', 'void']) {
  const x0 = zone === 'neon' ? -62 : 62;
  const gate = box(world, x0, 4, -56, 48, 8, 0.6, new THREE.MeshStandardMaterial({ color: zone === 'neon' ? 0x36d6d0 : 0x8a5cff, transparent: true, opacity: 0.35, emissive: zone === 'neon' ? 0x36d6d0 : 0x8a5cff, emissiveIntensity: 0.8 }));
  sign(world, x0, 10, -55, 20, 4, zone === 'neon' ? 'NEON ZONE — 2,500' : 'VOID ZONE — 15,000', '#ffffff');
  const floor = box(world, x0, 0.08, -70, 48, 0.16, 26, mat(zone === 'neon' ? 0x14333a : 0x241a38));
  floor.receiveShadow = true;
  zoneGates[zone] = gate;
}
const shards = [];
function spawnShard() {
  const zones = [[0, 0, 30]];
  if (S.zones.neon) zones.push([-62, -70, 20]);
  if (S.zones.void) zones.push([62, -70, 20]);
  const z = zones[Math.floor(Math.random() * zones.length)];
  const m = new THREE.Mesh(new THREE.OctahedronGeometry(0.8), neon(0xffdf6b));
  m.position.set(z[0] + (Math.random() - 0.5) * z[2], 1.4, z[1] + (Math.random() - 0.5) * z[2]);
  world.add(m);
  shards.push({ mesh: m, value: z[2] === 30 ? 25 : 150, alive: true });
}
for (let i = 0; i < 16; i++) spawnShard();

// ================= NPC BOTS =================
const npcBots = [];
function spawnNpcBot(baseIdx) {
  const b = BASES[baseIdx];
  const used = npcBots.filter(n => n.base === baseIdx && !n.stolen).length;
  if (used >= 4) return;
  const sp = [0, 1, 2, 3, 3, 4, 4, 5, 6][Math.floor(Math.random() * 9)];
  const mut = Math.random() < 0.18 ? 1 : 0;
  const mesh = makeBotMesh(sp, mut);
  const pad = b.pads[used % b.pads.length];
  mesh.position.copy(pad).setY(0.35);
  world.add(mesh);
  npcBots.push({ id: uid(), sp, mut, base: baseIdx, mesh, pad, stolen: false });
}
for (let i = 1; i < BASES.length; i++) { spawnNpcBot(i); spawnNpcBot(i); spawnNpcBot(i); }

// player bot meshes
const playerBotMeshes = new Map();
function rebuildPlayerBots() {
  for (const [, m] of playerBotMeshes) world.remove(m);
  playerBotMeshes.clear();
  const base = BASES[0];
  for (const b of S.bots) {
    if (b.loc !== 'base') continue;
    const mesh = makeBotMesh(b.sp, b.mut);
    const pad = base.pads[playerBotMeshes.size % base.pads.length];
    mesh.position.set(pad.x + (Math.random() - 0.5) * 5, 0.35, pad.z + (Math.random() - 0.5) * 5);
    mesh.userData.target = mesh.position.clone();
    world.add(mesh);
    playerBotMeshes.set(b.id, mesh);
  }
}
rebuildPlayerBots();

// ================= GAME STATE / UI =================
let playing = false, carrying = null, currentAction = null;
const playerPos = new THREE.Vector3(0, 0, 26);
let yaw = Math.PI, pitch = 0;
const keys = {};
let toastTimer = null;
function toast(msg, ms = 2600) {
  const t = $('toast');
  t.textContent = msg; t.style.opacity = 1;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => t.style.opacity = 0, ms);
}
function speak(text, pitch = 0.3) {
  if ('speechSynthesis' in window) {
    const u = new SpeechSynthesisUtterance(text);
    u.pitch = pitch; u.rate = 0.88;
    speechSynthesis.speak(u);
  }
}

function updateHUD() {
  $('rData').textContent = fmt(S.data);
  $('rPerSec').textContent = fmt(incomePerSec());
  $('rRobux').textContent = fmt(S.robux);
  $('rRebirth').textContent = S.rebirths;
  $('botCount').textContent = `(${S.bots.length})`;
  const obj = $('objective');
  if (S.bots.length === 0) obj.textContent = 'Objective: Hatch your first Glitchbot at a plaza terminal!';
  else if (S.stats.stolen === 0) obj.textContent = 'Objective: Your bots earn Data. Now STEAL a bot from an unlocked lab (walk close + E)!';
  else if (!S.zones.neon) obj.textContent = 'Objective: Save 2,500 Data and unlock the NEON ZONE gate (north).';
  else if (S.stats.fused === 0) obj.textContent = 'Objective: Fuse 3 identical bots in MY BOTS to evolve!';
  else obj.textContent = 'Objective: Grow rich. Unlock VOID ZONE (15,000), chase Legendaries, Rebirth for +50% forever.';
}
setInterval(() => { if (playing) updateHUD(); }, 300);
setInterval(save, 8000);

// income + xp tick
setInterval(() => {
  if (!playing) return;
  const gain = incomePerSec();
  S.data += gain; S.stats.earned += gain;
  for (const b of S.bots) if (b.loc === 'base') b.xp = (b.xp || 0) + 1;
  for (const b of S.bots) {
    const newLvl = Math.min(20, Math.floor((b.xp || 0) / 10));
    if (newLvl > (b.lvl || 0)) { b.lvl = newLvl; }
  }
}, 1000);

// ================= PANELS =================
let panelType = null;
function openPanel(type) {
  panelType = type;
  $('panel').classList.remove('hidden');
  renderPanel();
}
function closePanel() { panelType = null; $('panel').classList.add('hidden'); }
$('btnClose').onclick = closePanel;
document.querySelectorAll('#menu [data-open]').forEach(b => b.onclick = () => panelType === b.dataset.open ? closePanel() : openPanel(b.dataset.open));

function weightedMut() {
  let total = MUTATIONS.reduce((a, m) => a + m.w, 0);
  if (Date.now() < S.luckUntil || S.passes.luck) total += 6;
  let r = Math.random() * total;
  for (let i = 0; i < MUTATIONS.length; i++) {
    if (Date.now() < S.luckUntil || S.passes.luck) { if (i === 4) r -= 5; if (i === 3) r -= 4; }
    r -= MUTATIONS[i].w;
    if (r <= 0) return i;
  }
  return 0;
}
function hatch(eggIdx) {
  const egg = EGGS[eggIdx];
  if (egg.need && !S.zones[egg.need]) { toast('🔒 Unlock the ' + egg.need.toUpperCase() + ' ZONE first!'); return; }
  if (S.data < egg.cost) { toast('❌ Not enough Data! Need ' + fmt(egg.cost)); return; }
  S.data -= egg.cost; S.stats.hatched++;
  const sp = egg.pool[Math.floor(Math.random() * egg.pool.length)];
  const bot = { id: uid(), sp, mut: weightedMut(), pers: PERSONALITIES[Math.floor(Math.random() * PERSONALITIES.length)], loc: placedCount() < capacity() ? 'base' : 'storage', xp: 0, lvl: 0 };
  S.bots.push(bot);
  S.discovered[sp] = true;
  // animation
  $('hatchFx').classList.remove('hidden');
  $('egg').textContent = '🥚';
  $('reveal').textContent = '';
  if ('speechSynthesis' in window) speechSynthesis.cancel();
  setTimeout(() => {
    $('egg').textContent = '💥';
    const rar = SPECIES[sp].rar;
    $('reveal').innerHTML = `<span class="rar-${rar}">${SPECIES[sp].name}</span><br><small>${rar} · ${MUTATIONS[bot.mut].name} · ${bot.pers} · ${fmt(botIncome(bot))} Data/sec</small>`;
    speak(SPECIES[sp].name + '! ' + rar + '!', 0.7);
    setTimeout(() => $('hatchFx').classList.add('hidden'), 2100);
  }, 1100);
  rebuildPlayerBots(); save(); updateHUD();
  if (panelType === 'hatch') renderPanel();
}

function renderPanel() {
  const body = $('panelBody');
  if (!panelType) return;
  if (panelType === 'hatch') {
    $('panelTitle').textContent = '🥚 Hatch Terminals';
    body.innerHTML = EGGS.map((e, i) => `
      <div class="card"><b>${e.name}</b> — ${fmt(e.cost)} Data
      ${e.need && !S.zones[e.need] ? '<br><small>🔒 Requires ' + e.need.toUpperCase() + ' ZONE</small>' : ''}
      <button class="buy" data-hatch="${i}">HATCH</button></div>`).join('') +
      `<p>Placed bots earn Data every second. Capacity: ${placedCount()}/${capacity()} pads.</p>`;
  }
  if (panelType === 'bots') {
    $('panelTitle').textContent = '🤖 My Glitchbots';
    if (!S.bots.length) { body.innerHTML = '<p>No bots yet. Hatch one!</p>'; return; }
    // fuse groups
    const groups = {};
    for (const b of S.bots) { const k = b.sp + '-' + b.mut; (groups[k] ||= []).push(b); }
    let fuseHtml = '';
    for (const [k, arr] of Object.entries(groups)) {
      if (arr.length >= 3) fuseHtml += `<div class="card">🧬 Fuse 3× ${SPECIES[arr[0].sp].name} → evolve!<button class="buy" data-fuse="${k}">FUSE</button></div>`;
    }
    body.innerHTML = fuseHtml + S.bots.map(b => `
      <div class="card"><b class="rar-${SPECIES[b.sp].rar}">${SPECIES[b.sp].name}</b> <small>(${SPECIES[b.sp].rar})</small><br>
      <small>${MUTATIONS[b.mut].name} · ${b.pers} · Lv${b.lvl || 0} · ${fmt(botIncome(b))}/sec · ${b.loc === 'base' ? '🟢 Earning' : '📦 Storage'}</small><br>
      ${b.loc === 'storage' ? `<button class="smallbtn" data-place="${b.id}">Place</button>` : `<button class="smallbtn" data-store="${b.id}">Store</button>`}
      <button class="smallbtn sell" data-sell="${b.id}">Sell ${fmt(SPECIES[b.sp].inc * 22 * (MUTATIONS[b.mut]?.mult || 1))}</button></div>`).join('');
  }
  if (panelType === 'shop') {
    $('panelTitle').textContent = '🛒 Shop (Demo Robux)';
    const item = (key, name, price, desc) => S.passes[key]
      ? `<div class="card"><b>${name}</b> ✅ OWNED</div>`
      : `<div class="card"><b>${name}</b> — ${price} Robux<br><small>${desc}</small><button class="buy" data-pass="${key}" data-price="${price}">BUY</button></div>`;
    body.innerHTML =
      `<div class="card">💎 Demo Robux balance: <b>${fmt(S.robux)}</b><button class="buy" data-freerobux="1">+500 FREE (demo)</button></div>` +
      item('double', '2× Data Forever', 149, 'Double ALL bot income.') +
      item('slots', '+6 Bot Pads', 199, 'Place 12 bots instead of 6.') +
      item('luck', 'Permanent Luck', 199, 'Better mutations forever.') +
      item('vip', 'VIP Lab +50%', 399, '1.5× income + VIP status.') +
      `<div class="card"><b>🍀 Luck Boost 15 min</b> — 49 Robux<button class="buy" data-luckboost="1">BUY</button></div>
       <div class="card"><b>⚡ +10,000 Data</b> — 79 Robux<button class="buy" data-datapack="10000" data-price="79">BUY</button></div>
       <div class="card"><b>⚡ +150,000 Data</b> — 499 Robux<button class="buy" data-datapack="150000" data-price="499">BUY</button></div>
       <div class="card"><b>🎁 Daily Reward</b><br><small>Free Data (demo: every 60 sec)</small><button class="buy" data-daily="1">CLAIM</button></div>`;
  }
  if (panelType === 'quests') {
    $('panelTitle').textContent = '🎯 Quests';
    const Q = [
      { id: 'h5', name: 'Hatch 5 bots', cur: S.stats.hatched, goal: 5, reward: 500 },
      { id: 'e5k', name: 'Earn 5,000 Data', cur: S.stats.earned, goal: 5000, reward: 800 },
      { id: 's2', name: 'Steal 2 bots', cur: S.stats.stolen, goal: 2, reward: 1500 },
      { id: 'f1', name: 'Fuse 1 bot', cur: S.stats.fused, goal: 1, reward: 2000 },
      { id: 'e100k', name: 'Earn 100,000 Data', cur: S.stats.earned, goal: 100000, reward: 12000 },
    ];
    body.innerHTML = Q.map(q => {
      const done = q.cur >= q.goal, claimed = S.claimedQuests[q.id];
      return `<div class="card"><b>${q.name}</b> — reward ${fmt(q.reward)} Data
        <div class="progress"><i style="width:${Math.min(100, q.cur / q.goal * 100)}%"></i></div>
        <small>${fmt(Math.min(q.cur, q.goal))} / ${fmt(q.goal)}</small>
        ${claimed ? ' ✅' : done ? `<button class="buy" data-quest="${q.id}" data-reward="${q.reward}">CLAIM</button>` : ''}</div>`;
    }).join('');
  }
  if (panelType === 'index') {
    $('panelTitle').textContent = '📖 Glitchbot Index';
    body.innerHTML = SPECIES.map((s, i) => `
      <div class="card">${S.discovered[i] ? `<b class="rar-${s.rar}">${s.name}</b><br><small>${s.rar} · ${s.inc} Data/sec base</small>` : '<b>???</b><br><small>Not discovered yet</small>'}</div>`).join('') +
      `<p>Discovered: ${Object.keys(S.discovered).length}/${SPECIES.length}</p>`;
  }
  if (panelType === 'rebirth') {
    const cost = Math.floor(25000 * Math.pow(S.rebirths + 1, 1.7));
    $('panelTitle').textContent = '♻️ Rebirth';
    body.innerHTML = `<div class="card"><b>Rebirth ${S.rebirths + 1}</b><br>
      Cost: <b>${fmt(cost)} Data</b><br><small>Resets your Data and zones. KEEPS bots, passes, index.<br>Permanent: +50% income per rebirth (now: ×${globalMult().toFixed(1)})</small><br><br>
      <button class="buy" data-rebirth="${cost}" ${S.data < cost ? 'disabled' : ''}>REBIRTH NOW</button></div>`;
  }
}

$('panelBody').addEventListener('click', e => {
  const t = e.target;
  if (t.dataset.hatch !== undefined) hatch(+t.dataset.hatch);
  if (t.dataset.place) { const b = S.bots.find(x => x.id === t.dataset.place); if (placedCount() >= capacity()) { toast('❌ No free pads! Buy +6 Pads or store a bot.'); return; } b.loc = 'base'; rebuildPlayerBots(); renderPanel(); save(); }
  if (t.dataset.store) { const b = S.bots.find(x => x.id === t.dataset.store); b.loc = 'storage'; rebuildPlayerBots(); renderPanel(); save(); }
  if (t.dataset.sell) {
    const b = S.bots.find(x => x.id === t.dataset.sell);
    const val = Math.floor(SPECIES[b.sp].inc * 22 * (MUTATIONS[b.mut]?.mult || 1));
    S.data += val; S.bots = S.bots.filter(x => x.id !== b.id);
    toast(`Sold for ${fmt(val)} Data`); rebuildPlayerBots(); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.fuse) {
    const [sp, mut] = t.dataset.fuse.split('-').map(Number);
    const arr = S.bots.filter(b => b.sp === sp && b.mut === mut).slice(0, 3);
    if (arr.length < 3) return;
    S.bots = S.bots.filter(b => !arr.includes(b));
    const newSp = Math.min(SPECIES.length - 1, sp + 1 + (Math.random() < 0.3 ? 1 : 0));
    const bot = { id: uid(), sp: newSp, mut, pers: PERSONALITIES[Math.floor(Math.random() * PERSONALITIES.length)], loc: placedCount() < capacity() ? 'base' : 'storage', xp: 0, lvl: 0 };
    S.bots.push(bot); S.discovered[newSp] = true; S.stats.fused++;
    toast(`🧬 EVOLVED into ${SPECIES[newSp].name}!`);
    speak(SPECIES[newSp].name + '!', 0.6);
    rebuildPlayerBots(); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.pass) {
    const price = +t.dataset.price;
    if (S.robux < price) { toast('❌ Not enough Demo Robux — claim FREE in shop!'); return; }
    S.robux -= price; S.passes[t.dataset.pass] = true;
    toast('✅ Purchased!'); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.freerobux) { S.robux += 500; toast('+500 Demo Robux 💎'); renderPanel(); save(); updateHUD(); }
  if (t.dataset.luckboost) {
    if (S.robux < 49) { toast('❌ Need 49 Robux'); return; }
    S.robux -= 49; S.luckUntil = Date.now() + 15 * 60000; toast('🍀 Luck boost active 15 min!'); renderPanel(); save();
  }
  if (t.dataset.datapack) {
    const price = +t.dataset.price;
    if (S.robux < price) { toast('❌ Not enough Robux'); return; }
    S.robux -= price; S.data += +t.dataset.datapack; S.stats.earned += +t.dataset.datapack;
    toast(`+${fmt(+t.dataset.datapack)} Data ⚡`); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.daily) {
    if (Date.now() - S.lastDaily < 60000) { toast('⏳ Daily reward not ready (demo timer 60s)'); return; }
    S.lastDaily = Date.now(); const gain = 2500 * (S.rebirths + 1); S.data += gain;
    toast(`🎁 Daily +${fmt(gain)} Data`); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.quest) {
    S.claimedQuests[t.dataset.quest] = true; S.data += +t.dataset.reward;
    toast(`🎯 +${fmt(+t.dataset.reward)} Data`); renderPanel(); save(); updateHUD();
  }
  if (t.dataset.rebirth) {
    const cost = +t.dataset.rebirth;
    if (S.data < cost) return;
    S.data = 250; S.rebirths++; S.stats.rebirths++;
    S.zones = { neon: false, void: false };
    zoneGates.neon.visible = true; zoneGates.void.visible = true;
    toast('♻️ REBIRTH! Permanent income ×' + globalMult().toFixed(1));
    speak('Rebirth complete. Growing stronger.', 0.5);
    renderPanel(); save(); updateHUD();
  }
});

$('btnLock').onclick = () => {
  ownLockUntil = Date.now() + 60000;
  BASES[0].barrier.visible = true;
  toast('🔒 Your base is LOCKED for 60 seconds!');
};

// ================= PLAY / MOVEMENT =================
$('btnStart').onclick = () => {
  $('startCard').classList.add('hidden');
  $('hud').classList.remove('hidden');
  $('menu').classList.remove('hidden');
  playing = true;
  controls.enabled = false;
  canvas.requestPointerLock?.();
  updateHUD();
  toast('Welcome to Glitchbot Plaza!');
};
addEventListener('keydown', e => {
  keys[e.code] = true;
  if (e.code === 'KeyE' && currentAction) currentAction();
});
addEventListener('keyup', e => keys[e.code] = false);
canvas.addEventListener('click', () => { if (playing) canvas.requestPointerLock?.(); });
addEventListener('mousemove', e => {
  if (document.pointerLockElement === canvas && playing) {
    yaw -= e.movementX * 0.0021;
    pitch = Math.max(-1.1, Math.min(1.1, pitch - e.movementY * 0.0021));
  }
});

function trySteal(npc) {
  const base = BASES[npc.base];
  if (base.locked) { toast('🔒 That lab is LOCKED! Wait for it to open.'); return; }
  if (carrying) return;
  carrying = npc; npc.stolen = true;
  toast(`🏃 You stole ${SPECIES[npc.sp].name}! RUN home!`);
  speak('Alarm! Theft detected!', 0.25);
}
function completeSteal() {
  const npc = carrying; carrying = null;
  const bot = { id: uid(), sp: npc.sp, mut: npc.mut, pers: PERSONALITIES[Math.floor(Math.random() * PERSONALITIES.length)], loc: placedCount() < capacity() ? 'base' : 'storage', xp: 0, lvl: 0 };
  S.bots.push(bot); S.discovered[bot.sp] = true; S.stats.stolen++;
  world.remove(npc.mesh);
  const idx = npcBots.indexOf(npc); if (idx >= 0) npcBots.splice(idx, 1);
  setTimeout(() => spawnNpcBot(npc.base), 15000);
  toast(`✅ STOLEN! ${SPECIES[bot.sp].name} is yours!`);
  rebuildPlayerBots(); save(); updateHUD();
}
function caught() {
  const npc = carrying; carrying = null;
  npc.stolen = false;
  npc.mesh.position.copy(npc.pad).setY(0.35);
  playerPos.set(0, 0, 10);
  toast('🚨 CAUGHT! The owner took the bot back!');
}

// ================= MAIN LOOP =================
function resize() {
  const w = canvas.clientWidth, h = canvas.clientHeight;
  renderer.setSize(w, h, false);
  camera.aspect = w / h; camera.updateProjectionMatrix();
}
addEventListener('resize', resize); resize();
const clock = new THREE.Clock();

function animate() {
  requestAnimationFrame(animate);
  const dt = Math.min(0.05, clock.getDelta());
  const now = performance.now();

  for (const t of terminals) { t.mesh.rotation.y += dt * 1.2; t.mesh.position.y = 4.6 + Math.sin(now * 0.002 + t.pos.x) * 0.25; }
  for (const s of shards) if (s.alive) { s.mesh.rotation.y += dt * 2; s.mesh.position.y = 1.4 + Math.sin(now * 0.003 + s.mesh.position.x) * 0.3; }
  for (const [, m] of playerBotMeshes) {
    if (Math.random() < 0.005) m.userData.target = new THREE.Vector3(BASES[0].x + (Math.random() - 0.5) * 26, 0.35, BASES[0].z + (Math.random() - 0.5) * 18);
    const t = m.userData.target;
    m.position.lerp(new THREE.Vector3(t.x, 0.35, t.z), dt * 0.7);
    m.position.y = 0.35 + Math.abs(Math.sin(now * 0.006 + m.position.x)) * 0.12;
    if (m.userData.rainbow) m.userData.rainbow.material.color.setHSL((now * 0.0004 + m.position.x) % 1, 0.85, 0.55);
  }
  for (const n of npcBots) if (!n.stolen) n.mesh.position.y = 0.35 + Math.sin(now * 0.004 + n.mesh.position.x) * 0.08;

  // NPC base lock cycles
  for (let i = 1; i < BASES.length; i++) {
    const b = BASES[i];
    b.lockTimer -= dt;
    if (b.lockTimer <= 0) { b.locked = !b.locked; b.lockTimer = b.locked ? 26 : 18; }
    b.barrier.visible = b.locked;
  }
  if (BASES[0].barrier.visible && Date.now() > ownLockUntil) BASES[0].barrier.visible = false;

  if (playing) {
    const speedBase = carrying ? 6.2 : (keys.ShiftLeft || keys.ShiftRight ? 13 : 8.5);
    const fwd = new THREE.Vector3(-Math.sin(yaw), 0, -Math.cos(yaw));
    const right = new THREE.Vector3(Math.cos(yaw), 0, -Math.sin(yaw));
    if (keys.KeyW) playerPos.addScaledVector(fwd, speedBase * dt);
    if (keys.KeyS) playerPos.addScaledVector(fwd, -speedBase * dt);
    if (keys.KeyD) playerPos.addScaledVector(right, speedBase * dt);
    if (keys.KeyA) playerPos.addScaledVector(right, -speedBase * dt);
    playerPos.x = Math.max(-88, Math.min(88, playerPos.x));
    playerPos.z = Math.max(-86, Math.min(84, playerPos.z));
    // zone gates collision
    if (!S.zones.neon && playerPos.z < -55 && playerPos.x < -36) playerPos.z = -55;
    if (!S.zones.void && playerPos.z < -55 && playerPos.x > 36) playerPos.z = -55;
    playerPos.y = 0;
    camera.position.set(playerPos.x, 5, playerPos.z);
    camera.rotation.set(0, 0, 0); camera.rotateY(yaw); camera.rotateX(pitch);

    // shards
    for (const s of shards) {
      if (s.alive && s.mesh.position.distanceTo(new THREE.Vector3(playerPos.x, 1.4, playerPos.z)) < 3) {
        s.alive = false; world.remove(s.mesh);
        S.data += s.value; S.stats.earned += s.value;
        toast(`+${s.value} Data ⚡`);
        setTimeout(() => { const ns = shards.indexOf(s); if (ns >= 0) shards.splice(ns, 1); spawnShard(); }, 4000);
        updateHUD();
      }
    }

    // context actions
    currentAction = null;
    let ctx = '';
    // terminals
    for (const t of terminals) {
      if (playerPos.distanceTo(t.pos) < 6) { ctx = 'E — Open Hatch Terminal'; currentAction = () => openPanel('hatch'); }
    }
    // gates
    if (playerPos.z < -48 && playerPos.x < -36 && !S.zones.neon) {
      ctx = 'E — Unlock NEON ZONE (2,500 Data)';
      currentAction = () => { if (S.data < 2500) { toast('❌ Need 2,500 Data'); return; } S.data -= 2500; S.zones.neon = true; zoneGates.neon.visible = false; toast('🌆 NEON ZONE UNLOCKED! +25% income'); save(); updateHUD(); };
    }
    if (playerPos.z < -48 && playerPos.x > 36 && !S.zones.void) {
      ctx = 'E — Unlock VOID ZONE (15,000 Data)';
      currentAction = () => { if (S.data < 15000) { toast('❌ Need 15,000 Data'); return; } S.data -= 15000; S.zones.void = true; zoneGates.void.visible = false; toast('🌌 VOID ZONE UNLOCKED! +50% income'); save(); updateHUD(); };
    }
    // steal
    if (!carrying) {
      for (const n of npcBots) {
        if (!n.stolen && n.mesh.position.distanceTo(new THREE.Vector3(playerPos.x, 0.35, playerPos.z)) < 4.5) {
          ctx = BASES[n.base].locked ? '🔒 Lab LOCKED — wait…' : `E — STEAL ${SPECIES[n.sp].name}!`;
          currentAction = () => trySteal(n);
        }
      }
    }
    // carried bot visual + owner chase
    if (carrying) {
      carrying.mesh.position.set(playerPos.x, 3.4 + Math.sin(now * 0.01) * 0.2, playerPos.z);
      const owner = BASES[carrying.base].ownerMesh;
      if (owner) {
        const dir = new THREE.Vector3(playerPos.x - owner.position.x, 0, playerPos.z - owner.position.z);
        const dist = dir.length();
        if (dist > 2.2) owner.position.addScaledVector(dir.normalize(), Math.min(dist, 7.2 * dt));
        else caught();
      }
      if (playerPos.x > -18 && playerPos.x < 18 && playerPos.z > 44 && playerPos.z < 74) completeSteal();
    }
    // owners wander home
    for (let i = 1; i < BASES.length; i++) {
      const b = BASES[i];
      if (!carrying || carrying.base !== i) {
        const home = new THREE.Vector3(b.x + 8, 0, b.z - 6);
        b.ownerMesh.position.lerp(home, dt * 0.8);
      }
    }

    const ctxEl = $('context');
    if (ctx) { ctxEl.textContent = ctx; ctxEl.classList.remove('hidden'); }
    else ctxEl.classList.add('hidden');
  } else {
    controls.update();
  }
  renderer.render(scene, camera);
}
animate();
zoneGates.neon.visible = !S.zones.neon;
zoneGates.void.visible = !S.zones.void;
updateHUD();
