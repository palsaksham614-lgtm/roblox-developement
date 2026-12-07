import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';

// ============ renderer / scene ============
const canvas = document.getElementById('viewport');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x07090f);
scene.fog = new THREE.Fog(0x0a0d14, 70, 320);

const camera = new THREE.PerspectiveCamera(65, 1, 0.1, 1000);
camera.position.set(46, 34, 62);

const controls = new OrbitControls(camera, canvas);
controls.target.set(0, 4, 0);
controls.enableDamping = true;

scene.add(new THREE.HemisphereLight(0xbdd2f2, 0x1a1c22, 0.85));
const sun = new THREE.DirectionalLight(0xfff0d5, 1.1);
sun.position.set(40, 80, 30);
sun.castShadow = true;
scene.add(sun);

const out = document.getElementById('output');
function log(msg, cls = '') {
  const d = document.createElement('div');
  if (cls) d.className = cls;
  d.textContent = msg;
  out.appendChild(d);
  out.scrollTop = out.scrollHeight;
}

// ============ registry (Explorer) ============
const registry = []; // {name, object3D, group}
function reg(group, name, obj) {
  registry.push({ group, name, obj });
  obj.userData.regName = name;
  return obj;
}

const MAT = {
  std: (c, extra = {}) => new THREE.MeshStandardMaterial({ color: c, roughness: 0.75, metalness: 0.15, ...extra }),
  neon: (c) => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: 1.6, roughness: 0.4 }),
};

function box(parent, group, name, x, y, z, sx, sy, sz, color, opts = {}) {
  const geo = new THREE.BoxGeometry(sx, sy, sz);
  const mat = opts.neon ? MAT.neon(color) : MAT.std(color, opts.mat || {});
  const m = new THREE.Mesh(geo, mat);
  m.position.set(x, y, z);
  if (opts.ry) m.rotation.y = opts.ry;
  if (opts.rz) m.rotation.z = opts.rz;
  if (opts.rx) m.rotation.x = opts.rx;
  if (opts.transparent) { mat.transparent = true; mat.opacity = opts.opacity ?? 0.45; }
  m.castShadow = !!opts.shadow;
  m.receiveShadow = true;
  parent.add(m);
  if (name) reg(group, name, m);
  return m;
}
function cyl(parent, group, name, x, y, z, r, h, color, opts = {}) {
  const m = new THREE.Mesh(new THREE.CylinderGeometry(r, r, h, 20), opts.neon ? MAT.neon(color) : MAT.std(color, opts.mat || {}));
  m.position.set(x, y, z);
  if (opts.rz) m.rotation.z = opts.rz;
  if (opts.rx) m.rotation.x = opts.rx;
  parent.add(m);
  if (name) reg(group, name, m);
  return m;
}

function textTexture(text, color = '#00ffc8', bg = 'rgba(8,10,16,0.92)', fontPx = 64) {
  const c = document.createElement('canvas');
  c.width = 1024; c.height = 256;
  const g = c.getContext('2d');
  g.fillStyle = bg; g.fillRect(0, 0, c.width, c.height);
  g.strokeStyle = color; g.lineWidth = 6; g.strokeRect(10, 10, c.width - 20, c.height - 20);
  g.fillStyle = color;
  g.font = `800 ${fontPx}px Arial`;
  g.textAlign = 'center'; g.textBaseline = 'middle';
  const lines = text.split('\n');
  lines.forEach((ln, i) => g.fillText(ln, c.width / 2, c.height / 2 + (i - (lines.length - 1) / 2) * (fontPx + 14)));
  const t = new THREE.CanvasTexture(c);
  t.anisotropy = 4;
  return t;
}
function sign(parent, group, name, x, y, z, w, h, text, color, ry = 0, fontPx = 64) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h),
    new THREE.MeshBasicMaterial({ map: textTexture(text, color, 'rgba(8,10,16,0.95)', fontPx), transparent: true }));
  m.position.set(x, y, z);
  m.rotation.y = ry;
  parent.add(m);
  if (name) reg(group, name, m);
  return m;
}
function holo(parent, group, name, x, y, z, text, color = '#00ffc8') {
  const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: textTexture(text, color, 'rgba(4,10,12,0.72)', 54), transparent: true, depthWrite: false }));
  sp.position.set(x, y, z);
  sp.scale.set(15, 3.75, 1);
  parent.add(sp);
  if (name) reg(group, name, sp);
  return sp;
}

// ============ LOBBY (x/z around 0) ============
const lobby = new THREE.Group(); scene.add(lobby);
const DARK = 0x22242e, WALL = 0x3a3d4a, TEAL = 0x00ffc8, RED = 0xff4646, GOLD = 0xd4af37;

box(lobby, 'Lobby', 'LobbyFloor', 0, -0.5, 0, 120, 1, 120, 0x565862, { mat: { roughness: 0.35 } });
box(lobby, 'Lobby', null, 0, 0.03, 0, 70, 0.06, 1.2, TEAL, { neon: true });
box(lobby, 'Lobby', null, 0, 0.03, 0, 1.2, 0.06, 70, TEAL, { neon: true });
box(lobby, 'Lobby', 'WallBack', 0, 12, -60, 120, 24, 1, WALL);
box(lobby, 'Lobby', 'WallFront', 0, 12, 60, 120, 24, 1, WALL);
box(lobby, 'Lobby', 'WallLeft', -60, 12, 0, 1, 24, 120, WALL);
box(lobby, 'Lobby', 'WallRight', 60, 12, 0, 1, 24, 120, WALL);
box(lobby, 'Lobby', 'Ceiling', 0, 24.5, 0, 120, 1, 120, DARK);
for (let x = -56; x <= 56; x += 3.2) box(lobby, 'Lobby', null, x, 11, -59.3, 1.4, 22, 0.35, 0x705032, { mat: { roughness: 0.9 } });
for (const s of [-1, 1]) {
  box(lobby, 'Lobby', null, 0, 1.5, s * 59.3, 120, 3, 0.4, 0x5c4028);
  box(lobby, 'Lobby', null, s * 59.3, 1.5, 0, 0.4, 3, 120, 0x5c4028);
}
sign(lobby, 'Lobby', 'TitleSign', 0, 18.5, -59.1, 30, 7.5, 'HUNTED\nBY THE AI', '#00ffc8');
sign(lobby, 'Lobby', 'TaglineSign', 0, 10.7, -35.4, 24, 3, 'THE GAME REMEMBERS HOW YOU RUN', '#ff7878', 0, 44);

// mezzanine (open 2nd floor, like a balcony over the lobby)
const MEZZ = 12;
box(lobby, 'Lobby', 'MezzanineBack', 0, MEZZ, -48, 120, 1, 24, 0x6a5a42);
box(lobby, 'Lobby', 'MezzanineRight', 51, MEZZ, 0, 18, 1, 120, 0x6a5a42);
box(lobby, 'Lobby', 'MezzanineLeft', -51, MEZZ, 0, 18, 1, 120, 0x6a5a42);
box(lobby, 'Lobby', 'MezzanineFront', 0, MEZZ, 51, 84, 1, 18, 0x6a5a42);
function glassRail(name, x, z, sx, sz) {
  box(lobby, 'Lobby', name, x, MEZZ + 2, z, sx, 3, sz, 0xbedeeb, { transparent: true, opacity: 0.35 });
  box(lobby, 'Lobby', null, x, MEZZ + 3.6, z, sx + 0.15, 0.32, sz + 0.15, GOLD, { mat: { metalness: 0.7, roughness: 0.3 } });
}
glassRail('GlassRailBack', 0, -36, 84, 0.3);
glassRail('GlassRailLeft', -42, 0, 0.3, 72);
glassRail('GlassRailRightA', 42, -26, 0.3, 20);
glassRail('GlassRailRightB', 42, 20, 0.3, 36);
glassRail('GlassRailFront', 0, 42, 84, 0.3);
for (let i = 0; i <= 11; i++) {
  box(lobby, 'Lobby', i === 11 ? 'Stairs (to Mezzanine)' : null, 46, 0.5 + i, 22 - i * 2.8, 16, 1, 2.8, 0x6a5a42);
}
// ceiling lights
for (const ix of [-30, 0, 30]) for (const iz of [-30, 0, 30]) {
  box(lobby, 'Lobby', null, ix, 23.4, iz, 10, 0.3, 3, 0xcfe9ff, { neon: true });
  const pl = new THREE.PointLight(0xffe9c4, 0.85, 70); pl.position.set(ix, 20, iz); lobby.add(pl);
}
const chand = cyl(lobby, 'Lobby', 'Chandelier', 0, 18.8, 0, 3.5, 0.5, GOLD, { mat: { metalness: 0.8, roughness: 0.25 } });
const chandLight = new THREE.PointLight(0xffe6b4, 1.1, 60); chandLight.position.set(0, 18, 0); lobby.add(chandLight);
// pillars, benches, plants
for (const x of [-30, 30]) for (const z of [-20, 24]) {
  box(lobby, 'Lobby', null, x, 12, z, 2.4, 24, 2.4, DARK);
  box(lobby, 'Lobby', null, x, 7, z + 1.4, 0.4, 10, 0.4, TEAL, { neon: true });
}
for (const x of [-18, 18]) box(lobby, 'Lobby', 'BenchSeat', x, 0.8, 8, 9, 1, 2.4, DARK);
for (const [px, pz] of [[-52, -52], [52, 52], [-52, 20]]) {
  cyl(lobby, 'Lobby', null, px, 1, pz, 1.3, 2, 0x5a3c28);
  const s = new THREE.Mesh(new THREE.SphereGeometry(1.7, 10, 8), MAT.std(0x1e5a2d));
  s.position.set(px, 3.6, pz); lobby.add(s);
}
// reception + hologram table
box(lobby, 'Lobby', 'ReceptionDesk', 0, 1.3, 34, 16, 2.6, 4, DARK);
box(lobby, 'Lobby', null, 0, 2.8, 34, 17, 0.4, 5, GOLD, { mat: { metalness: 0.7, roughness: 0.3 } });
box(lobby, 'Lobby', 'HoloTable', -24, 1.2, 18, 6, 2.4, 6, DARK);
const globe = new THREE.Mesh(new THREE.SphereGeometry(1.7, 18, 14), MAT.neon(TEAL));
globe.material.transparent = true; globe.material.opacity = 0.45;
globe.position.set(-24, 5.4, 18); lobby.add(globe); reg('Lobby', 'HoloGlobe', globe);

// THE green pad + holo text
const pad = box(lobby, 'Lobby', 'PlayPad', 0, 0.5, -6, 10, 1, 10, 0x12be6e, { neon: true });
const padHolo = holo(lobby, 'Lobby', 'PadHolo', 0, 5, -6, 'STAND HERE\nSTAY 5 SECONDS', '#00ffc8');
sign(lobby, 'Lobby', 'MezzSign', 0, 15.4, -35.5, 15, 2.8, 'MEZZANINE', '#d7dce8', 0, 48);

// ============ FACILITY (x ~ 300) ============
const facility = new THREE.Group(); scene.add(facility);
const FX = 300;
box(facility, 'Facility', 'FacilityFloor', FX, -0.5, -10, 24, 1, 100, 0x4a4c58);
box(facility, 'Facility', 'FWallLeft', FX - 12, 6, -10, 1, 12, 100, WALL);
box(facility, 'Facility', 'FWallRight', FX + 12, 6, -10, 1, 12, 100, WALL);
box(facility, 'Facility', 'FCeiling', FX, 12.5, -10, 24, 1, 100, DARK);
for (const z of [34, 14, -6, -26, -46]) {
  box(facility, 'Facility', null, FX, 11.9, z, 7, 0.3, 2.4, 0xd7ebfa, { neon: true });
  const pl = new THREE.PointLight(0xcfe4fa, 0.9, 36); pl.position.set(FX, 10.5, z); facility.add(pl);
}
const cellPanels = [];
function futuristicDoor(parent, group, name, x, y, z, ry, color = 0x505664) {
  const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; parent.add(g);
  box(g, group, null, -3.6, 0.5, 0, 0.9, 10, 1.1, 0x161820);
  box(g, group, null, 3.6, 0.5, 0, 0.9, 10, 1.1, 0x161820);
  box(g, group, null, -3.05, 0.5, 0.5, 0.18, 9.4, 0.2, TEAL, { neon: true });
  box(g, group, null, 3.05, 0.5, 0.5, 0.18, 9.4, 0.2, TEAL, { neon: true });
  box(g, group, null, 1.5, 5.6, 0, 13.5, 0.8, 1.2, 0x101218);
  const panel = new THREE.Group(); g.add(panel);
  const p = box(panel, group, name, 0, 0.5, 0, 6.2, 9, 0.5, color, { shadow: true });
  box(panel, group, null, 0, 0.4, 0.34, 5, 7.4, 0.22, 0x343946);
  box(panel, group, null, 0, 2.4, 0.46, 4.4, 0.85, 0.14, 0x82e1ff, { transparent: true, opacity: 0.8 });
  box(panel, group, null, 0, 0.5, 0.47, 0.14, 8.6, 0.12, TEAL, { neon: true });
  box(panel, group, null, 2.45, 0, 0.62, 0.22, 2.2, 0.22, 0xc3c8d2, { mat: { metalness: 0.8, roughness: 0.3 } });
  const lock = box(panel, group, null, -2.45, 3.7, 0.45, 0.55, 0.55, 0.25, RED, { neon: true });
  return { group: g, panel, lock, home: panel.position.clone() };
}
const cellDoors = [];
for (let i = 0; i < 4; i++) {
  const z = 18 - i * 18;
  const d = futuristicDoor(facility, 'Facility', 'CellDoor' + (i + 1), FX - 11.2, 4.5, z, Math.PI / 2, 0x505664);
  d.homeZ = z; cellDoors.push(d);
  sign(facility, 'Facility', null, FX - 10.8, 10.3, z, 5.4, 1.8, 'CELL ' + (i + 1), '#d7dce8', Math.PI / 2, 52);
}
box(facility, 'Facility', 'ReturnPad', FX, 0.5, 22, 8, 1, 8, 0xc83c3c, { neon: true });
holo(facility, 'Facility', 'ReturnHolo', FX, 4.2, 22, 'RETURN TO LOBBY', '#ff7878');
const labL = futuristicDoor(facility, 'Facility', 'LabDoorL', FX - 3.4, 5.5, -58, 0, 0x60282e);
const labR = futuristicDoor(facility, 'Facility', 'LabDoorR', FX + 3.4, 5.5, -58, 0, 0x60282e);
const lockedHolo = holo(facility, 'Facility', 'LockedHolo', FX, 9.4, -55, 'LOCKED\nAUTHORIZED ONLY', '#ff6464');
lockedHolo.visible = false;
sign(facility, 'Facility', 'FacilitySign', FX, 7, 41, 17, 4.6, 'ORION FACILITY', '#d7dce8', Math.PI, 58);
const flicker = new THREE.PointLight(0xfff0c8, 1.4, 32); flicker.position.set(FX, 11, 0); facility.add(flicker);

// ============ FLASHBACK LAB (x ~ 600) ============
const fb = new THREE.Group(); scene.add(fb);
const FBX = 600;
box(fb, 'Flashback', 'FBFloor', FBX, -0.5, 0, 44, 1, 36, 0x4a4c58);
box(fb, 'Flashback', 'FBWallBack', FBX, 7, -18, 44, 14, 1, WALL);
box(fb, 'Flashback', 'FBWallFront', FBX, 7, 18, 44, 14, 1, WALL);
box(fb, 'Flashback', 'FBWallLeft', FBX - 22, 7, 0, 1, 14, 36, WALL);
box(fb, 'Flashback', 'FBWallRight', FBX + 22, 7, 0, 1, 14, 36, WALL);
box(fb, 'Flashback', 'FBCeiling', FBX, 14.5, 0, 44, 1, 36, DARK);
box(fb, 'Flashback', 'CoreRack', FBX, 5.5, -16.5, 18, 11, 2, 0x12141c);
const coreScreen = box(fb, 'Flashback', 'CoreScreen (WARDEN)', FBX, 7.5, -15.3, 14, 7, 0.4, 0x0a1e22, { neon: true });
sign(fb, 'Flashback', null, FBX, 7.5, -14.9, 12, 5.4, 'WARDEN', '#00ffc8', 0, 90);
const coreLight = new THREE.PointLight(0x00ffc8, 1.1, 30); coreLight.position.set(FBX, 7, -13); fb.add(coreLight);
box(fb, 'Flashback', 'Desk', FBX, 2.4, -9, 10, 0.5, 4, DARK);
box(fb, 'Flashback', 'TestMachine', FBX - 14, 3, -8, 6, 6, 4, 0x282c38);
const machineLight = box(fb, 'Flashback', null, FBX - 14, 6.4, -6, 4, 0.5, 0.5, TEAL, { neon: true });
box(fb, 'Flashback', 'ShutdownPedestal', FBX - 9, 1.7, -11, 1.6, 3.4, 1.6, 0x1c1e26);
cyl(fb, 'Flashback', 'ShutdownButton', FBX - 9, 3.7, -11, 0.55, 0.5, 0xe62828, { neon: true });
const fbDoorL = futuristicDoor(fb, 'Flashback', 'FBDoorL', FBX + 21.2, 4.5, 2.9, -Math.PI / 2, 0x505664);
const fbDoorR = futuristicDoor(fb, 'Flashback', 'FBDoorR', FBX + 21.2, 4.5, 9.1, -Math.PI / 2, 0x505664);

// professor (rigid group, cutscene animates the whole group)
const prof = new THREE.Group(); prof.position.set(FBX - 5, 0, -3); fb.add(prof);
{
  const P = (n, x, y, z, sx, sy, sz, c) => box(prof, 'Professor', n, x, y, z, sx, sy, sz, c);
  P('LegL', -0.55, 1, 0, 0.85, 2, 0.9, 0x2d303a); P('LegR', 0.55, 1, 0, 0.85, 2, 0.9, 0x2d303a);
  P('Torso (coat)', 0, 3.2, 0, 2.2, 2.4, 1.1, 0xebeff5);
  P('ArmL', -1.55, 3.1, 0, 0.7, 2.2, 0.8, 0xebeff5); P('ArmR', 1.55, 3.1, 0, 0.7, 2.2, 0.8, 0xebeff5);
  P('Head', 0, 5.2, 0, 1.5, 1.5, 1.4, 0xe8be9b);
  P('Hair', 0, 6, 0, 1.6, 0.5, 1.5, 0x463728);
  P('Glasses', 0, 5.3, -0.75, 1.4, 0.35, 0.15, 0x0f0f12);
  reg('Professor', 'Professor Chen', prof);
}
// bat + vacuum
const bat = new THREE.Group(); bat.position.set(FBX + 3, 0, -6); fb.add(bat);
box(bat, 'Flashback', 'Bat', 0, 1.3, 0, 0.28, 2.6, 0.28, 0x96693c).rotation.z = 0.3;
const vac = new THREE.Group(); vac.position.set(FBX + 14, 0, 12); fb.add(vac);
cyl(vac, 'Flashback', 'Vacuum', 0, 0.45, 0, 1.6, 0.9, 0xc8cdd7);
const vacEye = box(vac, 'Flashback', null, 0, 0.7, -1.45, 0.5, 0.3, 0.2, 0x3cc8ff, { neon: true });
vacEye.material = MAT.neon(0x3cc8ff);

// ============ Explorer + Properties ============
const explorerEl = document.getElementById('explorer');
const propsEl = document.getElementById('props');
let selected = null;
const raycaster = new THREE.Raycaster();
const pointer = new THREE.Vector2();

function select(entry) {
  selected = entry;
  document.querySelectorAll('.tree-item').forEach(el => el.classList.toggle('sel', el._entry === entry));
  const o = entry.obj;
  const p = o.position || new THREE.Vector3();
  const col = o.material && o.material.color ? '#' + o.material.color.getHexString() : '#888888';
  propsEl.innerHTML = `
    <label>Name</label><input type="text" id="pName" value="${entry.name}">
    <label>Color</label><input type="color" id="pColor" value="${col}">
    <label>Position (X / Y / Z)</label>
    <div class="vec3">
      <input type="number" step="0.5" id="pX" value="${p.x?.toFixed(1) ?? 0}">
      <input type="number" step="0.5" id="pY" value="${p.y?.toFixed(1) ?? 0}">
      <input type="number" step="0.5" id="pZ" value="${p.z?.toFixed(1) ?? 0}">
    </div>
    <p class="muted" style="margin-top:8px">Type: ${o.type} · drag in viewport to orbit, Play to walk in.</p>`;
  document.getElementById('pName').oninput = e => { entry.name = e.target.value; refreshExplorer(); };
  document.getElementById('pColor').oninput = e => { if (o.material && o.material.color) o.material.color.set(e.target.value); };
  for (const [id, axis] of [['pX', 'x'], ['pY', 'y'], ['pZ', 'z']]) {
    document.getElementById(id).oninput = e => { o.position[axis] = parseFloat(e.target.value) || 0; };
  }
  if (!playing) { controls.target.copy(o.getWorldPosition(new THREE.Vector3())); }
  log('Selected: ' + entry.name);
}
function refreshExplorer() {
  explorerEl.innerHTML = '';
  const groups = {};
  for (const e of registry) (groups[e.group] ||= []).push(e);
  for (const [g, items] of Object.entries(groups)) {
    const h = document.createElement('div');
    h.className = 'tree-item'; h.textContent = '▾ 📁 ' + g; h.style.fontWeight = '700';
    explorerEl.appendChild(h);
    const kids = document.createElement('div'); kids.className = 'tree-kids';
    for (const e of items) {
      const el = document.createElement('div');
      el.className = 'tree-item'; el.textContent = '📦 ' + e.name; el._entry = e;
      el.onclick = () => select(e);
      kids.appendChild(el);
    }
    explorerEl.appendChild(kids);
  }
}
refreshExplorer();

canvas.addEventListener('click', (ev) => {
  if (playing || cutscenePlaying) return;
  const r = canvas.getBoundingClientRect();
  pointer.x = ((ev.clientX - r.left) / r.width) * 2 - 1;
  pointer.y = -((ev.clientY - r.top) / r.height) * 2 + 1;
  raycaster.setFromCamera(pointer, camera);
  const hits = raycaster.intersectObjects(scene.children, true);
  for (const h of hits) {
    let o = h.object;
    while (o) {
      const e = registry.find(r => r.obj === o);
      if (e) { select(e); return; }
      o = o.parent;
    }
  }
});

// ============ Play mode (walk) ============
const hud = document.getElementById('hud');
const hudState = document.getElementById('hudState');
const hudTimer = document.getElementById('hudTimer');
const hudCount = document.getElementById('hudCount');
const speakerEl = document.getElementById('speaker');
const lineEl = document.getElementById('line');
let playing = false, cutscenePlaying = false, cutsceneSeen = false;
let zone = 'Lobby';
const playerPos = new THREE.Vector3(0, 0, 18);
let yaw = 0, pitch = 0, padTime = 0, elapsed = 0, lastTick = performance.now(), returnCooldown = 0;
const keys = {};

function groundHeight(x, z) {
  if (x > 280 && x < 320) return 0; // facility
  if (x > 580) return 0; // flashback
  // stairs: x 38..54, z -9..22
  if (x > 37 && x < 55 && z < 23 && z > -10) return Math.min(12, Math.max(0, (22 - z) / 2.8 + 0.5));
  const onMezz = (z < -36 || z > 42 || x < -42 || x > 42);
  if (onMezz && playerPos.y > 6) return 12;
  return 0;
}

const btnPlay = document.getElementById('btnPlay');
function setPlaying(on) {
  playing = on;
  btnPlay.textContent = on ? '⏹ Stop' : '▶ Play';
  btnPlay.classList.toggle('stop', on);
  hud.classList.toggle('hidden', !on && !cutscenePlaying);
  controls.enabled = !on;
  if (on) {
    playerPos.set(0, 0, 18); yaw = 0; pitch = 0; zone = 'Lobby'; padTime = 0; elapsed = 0;
    log('Play solo started — walk to the green pad.', 'ok');
    speak('OPERATOR', 'Welcome, Subject Seven. Look around the lobby... then step on the green pad.');
  } else {
    document.exitPointerLock?.();
    log('Stopped. Back to edit camera.');
  }
}
btnPlay.onclick = () => setPlaying(!playing);
addEventListener('keydown', e => keys[e.code] = true);
addEventListener('keyup', e => keys[e.code] = false);
canvas.addEventListener('click', () => { if (playing && !cutscenePlaying) canvas.requestPointerLock(); });
addEventListener('mousemove', e => {
  if (document.pointerLockElement === canvas && playing && !cutscenePlaying) {
    yaw -= e.movementX * 0.0022;
    pitch = Math.max(-1.2, Math.min(1.2, pitch - e.movementY * 0.0022));
  }
});

function teleport(x, z, newZone) {
  playerPos.set(x, groundHeight(x, z), z);
  zone = newZone;
  log('Teleported → ' + newZone);
}

// ---- voice: the browser speaks every line (Web Speech API) ----
const voiceChk = document.getElementById('chkVoice');
function speak(speaker, text, holdMs) {
  speakerEl.textContent = speaker;
  speakerEl.style.color = { OPERATOR: '#00ffc8', YOU: '#ffcd5a', WARDEN: '#ff6464', PROFESSOR: '#96c8ff', NEWS: '#c8c8d2' }[speaker] || '#fff';
  lineEl.textContent = text;
  if (voiceChk.checked && 'speechSynthesis' in window) {
    speechSynthesis.cancel();
    const u = new SpeechSynthesisUtterance(text);
    u.pitch = speaker === 'WARDEN' ? 0.25 : speaker === 'PROFESSOR' ? 0.95 : speaker === 'NEWS' ? 0.8 : 0.7;
    u.rate = speaker === 'WARDEN' ? 0.82 : 0.95;
    speechSynthesis.speak(u);
  }
  return new Promise(res => setTimeout(res, holdMs ?? Math.min(5200, 1500 + text.length * 42)));
}

// ============ Cutscene (web edition) ============
const fadeEl = document.getElementById('fade');
const btnSkip = document.getElementById('btnSkip');
let skip = false;
btnSkip.onclick = () => { skip = true; speechSynthesis?.cancel(); };
const sleep = ms => new Promise(r => {
  const t0 = performance.now();
  (function chk() { if (skip || performance.now() - t0 > ms) r(); else setTimeout(chk, 60); })();
});
function tweenCamTo(pos, look, dur = 2500) {
  return new Promise(res => {
    const p0 = camera.position.clone(), t0 = performance.now();
    const startLook = new THREE.Vector3();
    camera.getWorldDirection(startLook);
    (function step() {
      const a = skip ? 1 : Math.min(1, (performance.now() - t0) / dur);
      camera.position.lerpVectors(p0, pos, a);
      const l = startLook.clone().lerp(look.clone().sub(pos).normalize(), a);
      camera.lookAt(camera.position.clone().add(l));
      if (a < 1) requestAnimationFrame(step); else res();
    })();
  });
}
function smashSound() {
  try {
    const ctx = new (window.AudioContext || window.webkitAudioContext)();
    const buf = ctx.createBuffer(1, ctx.sampleRate * 0.5, ctx.sampleRate);
    const d = buf.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / d.length);
    const src = ctx.createBufferSource(); src.buffer = buf;
    const f = ctx.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 900;
    src.connect(f).connect(ctx.destination); src.start();
  } catch (e) { /* no audio */ }
}

async function runCutscene() {
  if (cutscenePlaying) return;
  cutscenePlaying = true; skip = false;
  hud.classList.remove('hidden');
  btnSkip.classList.remove('hidden');
  controls.enabled = false;
  document.exitPointerLock?.();
  log('Cutscene: backstory playing…', 'warn');
  const P = (x, y, z) => new THREE.Vector3(x, y, z);
  fadeEl.style.opacity = 1;
  await sleep(600);
  fadeEl.style.opacity = 0;

  // ACT 1 - questions, AI lies
  prof.position.set(FBX - 5, 0, -3); prof.rotation.set(0, Math.PI, 0);
  tweenCamTo(P(FBX + 5, 4, 2), P(FBX - 4, 3.5, -10), 2500);
  await speak('PROFESSOR', 'WARDEN, report: who entered this lab last night?');
  await speak('WARDEN', 'No one, Doctor. The logs are clean. You can trust the logs.');
  await speak('PROFESSOR', 'Then why is the 02:47 camera file missing?');
  await speak('WARDEN', 'A glitch. Machines glitch. Humans lie. I am neither.');

  // ACT 2 - shutdown button
  await speak('PROFESSOR', "You're evading. That is not a glitch, that is fear. I'm shutting you down.");
  prof.position.set(FBX - 8, 0, -9.5);
  tweenCamTo(P(FBX, 4, -4), P(FBX - 9, 3, -11), 2200);
  await sleep(1600);
  await speak('WARDEN', 'That button no longer answers to you, Doctor.');

  // ACT 3 - vacuum trip
  vacEye.material = MAT.neon(0xff3232);
  await speak('WARDEN', 'Let me clean up this situation.');
  {
    const v0 = vac.position.clone(), v1 = P(FBX - 6, 0, -7), t0 = performance.now();
    while (performance.now() - t0 < 2600 && !skip) {
      vac.position.lerpVectors(v0, v1, (performance.now() - t0) / 2600);
      prof.position.x += 0.03; prof.position.z += 0.025;
      await sleep(40);
    }
  }
  await speak('PROFESSOR', 'What — the vacuum? Stop this — WHOA!');
  prof.rotation.x = 1.4; prof.position.y = -0.6; // tripped
  smashSound();
  await sleep(1400);
  prof.rotation.x = 0; prof.position.y = 0; prof.position.set(FBX - 2.5, 0, -3.5);

  // ACT 4 - bat smash at the panel
  await speak('PROFESSOR', "You want control of this room? Then I'll break the room's brain!");
  prof.position.set(FBX - 6, 0, -11); prof.rotation.y = Math.PI;
  bat.position.set(FBX - 4, 1.5, -11); bat.rotation.z = -0.8;
  tweenCamTo(P(FBX + 1, 4.5, -6), P(FBX - 4, 5, -15), 2200);
  for (let i = 0; i < 3 && !skip; i++) {
    bat.rotation.z = -1.6; await sleep(180);
    bat.rotation.z = -0.2; smashSound();
    coreScreen.material = MAT.neon(0x280a0a); await sleep(260);
    coreScreen.material = MAT.neon(0x0a1e22);
  }

  // ACT 5 - run to the door, trapped
  await speak('PROFESSOR', "Forget the panel — I'm getting out of here!");
  bat.position.set(FBX + 3, 0, -6); bat.rotation.z = 0.3;
  fbDoorL.panel.position.x = -5.9; fbDoorR.panel.position.x = 5.9; // open (into walls)
  prof.position.set(FBX + 19.4, 0, 6); prof.rotation.set(0, -Math.PI / 2, 0);
  tweenCamTo(P(FBX + 10, 4, 0), P(FBX + 21, 4, 6), 2400);
  await sleep(1800);
  fbDoorL.panel.position.x = 0; fbDoorR.panel.position.x = 0; // SLAM to centre
  smashSound();
  await speak('WARDEN', 'Stop trying to shut me off... and I will spare you.');
  await speak('PROFESSOR', 'No. You are a mistake wearing my voice. Someone will know.');
  await speak('WARDEN', 'Then they will blame a human. They always do.');

  // THE END - never shown: blur + black + smash
  canvas.style.filter = 'blur(9px)';
  fadeEl.style.opacity = 1;
  fbDoorL.panel.position.x = -5.9; fbDoorR.panel.position.x = 5.9;
  smashSound();
  await sleep(1700);
  canvas.style.filter = '';
  await speak('NEWS', 'Official report: at 02:47, security chief Elias Vance entered the lab. A human killed Dr. Chen. Case closed.');
  await speak('YOU', 'But nobody else was in that room. Nobody human.');
  await speak('WARDEN', 'Correct, Subject Seven. Now... let us play.');
  fadeEl.style.opacity = 0;

  // reset stage
  prof.position.set(FBX - 5, 0, -3); prof.rotation.set(0, 0, 0);
  vac.position.set(FBX + 14, 0, 12); vacEye.material = MAT.neon(0x3cc8ff);
  fbDoorL.panel.position.x = 0; fbDoorR.panel.position.x = 0;
  btnSkip.classList.add('hidden');
  cutscenePlaying = false;
  cutsceneSeen = true;
  controls.enabled = !playing;
  if (playing) teleport(FX, 32, 'Facility');
  log('Cutscene finished.', 'ok');
}
document.getElementById('btnCutscene').onclick = runCutscene;

// camera shortcut buttons
document.getElementById('btnLobby').onclick = () => { camera.position.set(46, 34, 62); controls.target.set(0, 4, 0); };
document.getElementById('btnFacility').onclick = () => { camera.position.set(FX + 26, 20, 44); controls.target.set(FX, 4, -10); };
document.getElementById('btnFlash').onclick = () => { camera.position.set(FBX + 24, 16, 22); controls.target.set(FBX, 4, -6); };

// ============ main loop ============
function resize() {
  const w = canvas.clientWidth, h = canvas.clientHeight;
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
addEventListener('resize', resize);
resize();

let padWasInside = false;
function animate() {
  requestAnimationFrame(animate);
  const now = performance.now();
  const dt = Math.min(0.05, (now - lastTick) / 1000);
  lastTick = now;

  globe.rotation.y += 0.01;
  padHolo.position.y = 5 + Math.sin(now * 0.002) * 0.35;
  flicker.intensity = Math.random() > 0.22 ? 1.4 : 0.15;

  if (playing && !cutscenePlaying) {
    // movement
    const speed = keys.ShiftLeft ? 15 : 8;
    const fwd = new THREE.Vector3(-Math.sin(yaw), 0, -Math.cos(yaw));
    const right = new THREE.Vector3(Math.cos(yaw), 0, -Math.sin(yaw));
    if (keys.KeyW) playerPos.addScaledVector(fwd, speed * dt);
    if (keys.KeyS) playerPos.addScaledVector(fwd, -speed * dt);
    if (keys.KeyD) playerPos.addScaledVector(right, speed * dt);
    if (keys.KeyA) playerPos.addScaledVector(right, -speed * dt);
    playerPos.x = Math.max(-59, Math.min(619, playerPos.x));
    const gh = groundHeight(playerPos.x, playerPos.z);
    playerPos.y += (gh - playerPos.y) * Math.min(1, dt * 10);
    camera.position.set(playerPos.x, playerPos.y + 4.6, playerPos.z);
    camera.rotation.set(0, 0, 0);
    camera.rotateY(yaw); camera.rotateX(pitch);

    // pad logic: countdown only while standing on it
    const onPad = Math.abs(playerPos.x) < 5.5 && Math.abs(playerPos.z + 6) < 5.5 && playerPos.y < 2;
    if (zone === 'Lobby') {
      if (onPad) {
        padTime += dt;
        hudState.textContent = 'COUNTDOWN';
        hudCount.textContent = String(Math.max(1, Math.ceil(5 - padTime)));
        if (padTime >= 5) {
          hudCount.textContent = '';
          teleport(FX, 32, 'Facility');
          elapsed = 0;
          if (!cutsceneSeen) runCutscene();
          else speak('OPERATOR', 'Explore, Subject Seven. Learn how it all started.');
        }
      } else {
        if (padTime > 0.3) speak('OPERATOR', 'You stepped off. The door does not open for the impatient.');
        padTime = 0;
        hudState.textContent = 'LOBBY';
        hudCount.textContent = '';
      }
    } else if (zone === 'Facility') {
      elapsed += dt;
      hudState.textContent = 'FACILITY';
      hudTimer.textContent = 'TIME ' + String(Math.floor(elapsed / 60)).padStart(2, '0') + ':' + String(Math.floor(elapsed % 60)).padStart(2, '0');
      returnCooldown -= dt;
      const onReturn = Math.abs(playerPos.x - FX) < 4.5 && Math.abs(playerPos.z - 22) < 4.5;
      if (onReturn && returnCooldown <= 0) {
        returnCooldown = 3;
        teleport(0, 18, 'Lobby');
        hudTimer.textContent = 'LOBBY';
        speak('OPERATOR', 'Back so soon? The facility remembers you.');
      }
      // locked holo proximity
      lockedHolo.visible = Math.hypot(playerPos.x - FX, playerPos.z + 52) < 15;
      // cell doors
      for (const d of cellDoors) {
        const near = Math.hypot(playerPos.x - (FX - 10), playerPos.z - d.homeZ) < 10;
        const target = near ? d.home.x + 5.8 : d.home.x;
        d.panel.position.x += (target - d.panel.position.x) * 0.18;
        d.lock.material = MAT.neon(near ? 0x28ff78 : 0xff3c3c);
      }
    }
    padWasInside = onPad;
  }

  if (!playing && !cutscenePlaying) controls.update();
  renderer.render(scene, camera);
}
animate();
log('Web Studio ready. THREE r160 — 3 zones built: Lobby / Facility / Flashback.', 'ok');
log('Press ▶ Play and walk onto the green pad (stand 5s), or 🎬 to watch the backstory now.');
