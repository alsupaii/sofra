/*
 * Sofra tabak tüneli (three.js r186, yerel kopya: /js/vendor). Kaydırmaya bağlı 5 adım:
 * 1 dışarıdan bakış, 2 tünele dalış, 3 duvara dönüş, 4 duvardan tabak seçme, 5 geri çıkış.
 * Performans: dokular 256 px'e küçültülür, piksel oranı en çok 1,25, kenar yumuşatma yok; boşta kare yarıya iner; sekme gizliyse çizim durur.
 */
import * as THREE from "./vendor/three.module.js";

const root = document.querySelector(".tunnel");
const text = (k) => root.getAttribute("data-text-" + k) || "";
const reduce = matchMedia("(prefers-reduced-motion: reduce)").matches;
const recipes = await (await fetch("/tunel/veri", { headers: { Accept: "application/json" } })).json();

// ---------- Çizici ----------
const dpr = Math.min(devicePixelRatio || 1, 1.25);
const renderer = new THREE.WebGLRenderer({ antialias: false, powerPreference: "high-performance", preserveDrawingBuffer: true });
renderer.setPixelRatio(dpr);
renderer.setSize(innerWidth, innerHeight);
renderer.autoClear = false;
renderer.domElement.className = "tunnel__canvas";
document.body.prepend(renderer.domElement);

const BG = 0x05070a;
const scene = new THREE.Scene();
scene.fog = new THREE.Fog(BG, 8, 34);
const camera = new THREE.PerspectiveCamera(62, innerWidth / innerHeight, 0.1, 100);

// Hareket izi: her karede ekranı tamamen silmek yerine yarı saydam bir perdeyle örter. Hız artınca iz uzar.
const fadeScene = new THREE.Scene();
const fadeCam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
const fadeMat = new THREE.MeshBasicMaterial({ color: BG, transparent: true, opacity: 1, depthTest: false, depthWrite: false });
fadeScene.add(new THREE.Mesh(new THREE.PlaneGeometry(2, 2), fadeMat));

// ---------- Dokular: 256 px'e küçült (58 x 720 px yerine ~20 MB yerine ~15 MB az) ----------
function smallTexture(url) {
  const tex = new THREE.Texture();
  tex.colorSpace = THREE.SRGBColorSpace;
  const img = new Image();
  img.decoding = "async";
  img.onload = () => {
    const c = document.createElement("canvas");
    c.width = c.height = 256;
    c.getContext("2d").drawImage(img, 0, 0, 256, 256);
    tex.image = c;
    tex.needsUpdate = true;
  };
  img.src = url;
  return tex;
}
const fullCache = new Map();
function fullTexture(url) {
  if (!fullCache.has(url)) {
    const t = new THREE.TextureLoader().load(url);
    t.colorSpace = THREE.SRGBColorSpace;
    fullCache.set(url, t);
  }
  return fullCache.get(url);
}
const materials = recipes.map((r) => new THREE.MeshBasicMaterial({ map: smallTexture(r.photo), side: THREE.DoubleSide }));

// ---------- Tünel ----------
const R = 4, PER = 16, RINGS = 20, GAP = 1.7, SIZE = 1.42;
const L = RINGS * GAP;
const panelGeo = new THREE.PlaneGeometry(SIZE, SIZE);
const frameGeo = new THREE.PlaneGeometry(SIZE + 0.14, SIZE + 0.14);
const rings = [];
const panels = [];
let k = 0;
for (let i = 0; i < RINGS; i++) {
  const ring = new THREE.Group();
  ring.position.z = -i * GAP;
  ring.userData.dir = i % 2 ? 1 : -1;
  ring.rotation.z = (i * 0.37) % (Math.PI * 2);
  for (let j = 0; j < PER; j++) {
    const a = (j / PER) * Math.PI * 2;
    const holder = new THREE.Group();
    holder.position.set(Math.cos(a) * R, Math.sin(a) * R, 0);
    holder.up.set(0, 0, 1);
    holder.lookAt(0, 0, 0);
    const idx = k % recipes.length;
    const frame = new THREE.Mesh(frameGeo, new THREE.MeshBasicMaterial({ color: 0xf4b942, side: THREE.DoubleSide, transparent: true, opacity: 0 }));
    frame.position.z = -0.01;
    const panel = new THREE.Mesh(panelGeo, materials[idx]);
    panel.userData = { recipe: recipes[idx], idx, holder, frame, lift: 0, target: 0 };
    holder.add(frame, panel);
    ring.add(holder);
    panels.push(panel);
    k++;
  }
  scene.add(ring);
  rings.push(ring);
}

function glowTexture() {
  const c = document.createElement("canvas");
  c.width = c.height = 256;
  const g = c.getContext("2d");
  const grad = g.createRadialGradient(128, 128, 4, 128, 128, 128);
  grad.addColorStop(0, "rgba(255,226,150,1)");
  grad.addColorStop(0.35, "rgba(244,185,66,.85)");
  grad.addColorStop(0.7, "rgba(31,107,71,.35)");
  grad.addColorStop(1, "rgba(5,7,10,0)");
  g.fillStyle = grad;
  g.fillRect(0, 0, 256, 256);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}
const glow = new THREE.Mesh(new THREE.PlaneGeometry(R * 2.6, R * 2.6),
  new THREE.MeshBasicMaterial({ map: glowTexture(), transparent: true, depthWrite: false, fog: false, blending: THREE.AdditiveBlending }));
glow.position.z = -L - 1.5;
scene.add(glow);

// ---------- Kaydırma ----------
let target = 0, prog = 0, lastProg = 0, spin = 0;
const readScroll = () => { target = scrollY / Math.max(1, document.documentElement.scrollHeight - innerHeight); };
// Kart, kullanıcı gerçekten kaydırınca kapanır (160 px). Kaydırmanın kalan küçük hareketi kartı kapatmaz.
let pickScroll = 0;
addEventListener("scroll", () => { readScroll(); if (picked && !picked.returning && Math.abs(scrollY - pickScroll) > 160) release(); }, { passive: true });
readScroll();

const ease = (t) => t * t * (3 - 2 * t);
const seg = (p, a, b) => ease(THREE.MathUtils.clamp((p - a) / (b - a), 0, 1));
const lerp = THREE.MathUtils.lerp;
const WALL_Z = -L * 0.45;
function cameraAt(p) {
  const dive = seg(p, 0.10, 0.42);
  const turn = seg(p, 0.42, 0.56);
  const back = seg(p, 0.84, 1.0);
  const z = lerp(lerp(11, WALL_Z, dive), 13, back);
  return { x: lerp(0, -2.2, turn) * (1 - back), z, yaw: lerp(0, -1.05, turn) * (1 - back) };
}

// ---------- Seçme: tabak duvardan kopar, ekrana gelir, yanında tarif kartı açılır ----------
const card = document.querySelector("[data-tcard]");
const tip = document.querySelector("[data-ttip]");
let picked = null; // { panel, returning }
const tmpPos = new THREE.Vector3(), tmpQ = new THREE.Quaternion(), fwd = new THREE.Vector3(), right = new THREE.Vector3();

function showCard(r) {
  card.querySelector("[data-tcard-title]").textContent = r.title;
  card.querySelector("[data-tcard-meta]").textContent = text("minutes").replace("{0}", r.minutes).replace("{1}", r.servings);
  card.querySelector("[data-tcard-price]").textContent = r.price || text("noprice");
  const note = card.querySelector("[data-tcard-note]");
  note.hidden = !r.unpriced;
  note.textContent = r.unpriced ? text("unpriced").replace("{0}", r.unpriced) : "";
  card.querySelector("[data-tcard-link]").href = "/tarif/" + r.slug;
  card.querySelector("[data-tcard-form]").action = "/sepet/ekle/" + r.slug;
  card.querySelector("[data-tcard-kisi]").value = r.servings;
  card.hidden = false;
  requestAnimationFrame(() => card.classList.add("on"));
}
function pick(panel) {
  if (picked) release();
  const u = panel.userData;
  u.target = 0;
  u.frame.material.opacity = 0;
  scene.attach(panel); // dünya konumu korunur; artık halkayla dönmez
  panel.material = new THREE.MeshBasicMaterial({ map: fullTexture(u.recipe.photo), side: THREE.DoubleSide, fog: false });
  panel.renderOrder = 10;
  picked = { panel, returning: false };
  pickScroll = scrollY;
  showCard(u.recipe);
  markList(u.recipe.slug, true);
}
function release() {
  if (!picked) return;
  picked.returning = true;
  picked.panel.userData.holder.attach(picked.panel);
  card.classList.remove("on");
  setTimeout(() => { if (!card.classList.contains("on")) card.hidden = true; }, 250);
  markList(picked.panel.userData.recipe.slug, false);
}

// ---------- Liste (dokunmatik ve klavye için de seçim yolu) ----------
const list = document.querySelector("[data-tlist]");
const items = new Map();
recipes.forEach((r) => {
  const b = document.createElement("button");
  b.type = "button";
  b.textContent = r.title;
  b.addEventListener("click", () => {
    if (!wallOn) scrollTo({ top: WALL_P * (document.documentElement.scrollHeight - innerHeight), behavior: "auto" });
    // Bu tarifin kameraya en yakın panelini duvardan çek
    let best = null, bestD = Infinity;
    panels.forEach((p) => {
      if (p.userData.recipe.slug !== r.slug) return;
      p.getWorldPosition(tmpPos);
      const d = tmpPos.distanceToSquared(camera.position);
      if (d < bestD) { bestD = d; best = p; }
    });
    if (best) pick(best);
  });
  list.append(b);
  items.set(r.slug, b);
});
function markList(slug, on) { items.get(slug)?.classList.toggle("hot", on); }

// ---------- İşaretçi ----------
const ray = new THREE.Raycaster();
const mouse = new THREE.Vector2(-9, -9);
let mx = 0, my = 0, hovered = null, wallOn = false;
addEventListener("pointermove", (e) => {
  mouse.set((e.clientX / innerWidth) * 2 - 1, -(e.clientY / innerHeight) * 2 + 1);
  mx = e.clientX; my = e.clientY;
});
const WALL_P = 0.68;
renderer.domElement.addEventListener("click", (e) => {
  if (!wallOn) {
    // Duvar adımında değilse tıklama boşa gitmesin: duvara götür
    scrollTo({ top: WALL_P * (document.documentElement.scrollHeight - innerHeight), behavior: reduce ? "auto" : "smooth" });
    return;
  }
  mouse.set((e.clientX / innerWidth) * 2 - 1, -(e.clientY / innerHeight) * 2 + 1);
  ray.setFromCamera(mouse, camera);
  const hit = ray.intersectObjects(panels, false)[0]?.object;
  if (hit && (!picked || hit !== picked.panel)) pick(hit);
  else release();
});
card.querySelector("[data-tcard-close]").addEventListener("click", release);
addEventListener("keydown", (e) => { if (e.key === "Escape") release(); });

// ---------- Döngü ----------
const beats = [...document.querySelectorAll("[data-beat]")];
const bar = document.querySelector("[data-tbar]");
const timer = new THREE.Timer();
timer.connect(document);
let frameNo = 0;

function animate() {
  timer.update();
  const dt = Math.min(timer.getDelta(), 0.05);
  prog += (target - prog) * (reduce ? 1 : 0.075);
  const vel = (prog - lastProg) / Math.max(dt, 1e-3);
  lastProg = prog;
  const busy = Math.abs(target - prog) > 0.0004 || hovered || picked;
  frameNo++;
  if (!busy && frameNo % 2) return; // boşta 30 kare/sn: oyun ya da başka sekme açıkken ekran kartını yormaz

  const wall = seg(prog, 0.52, 0.6) * (1 - seg(prog, 0.8, 0.86));
  wallOn = wall > 0.9;
  spin = lerp(spin, (0.08 + Math.min(Math.abs(vel) * 2.2, 2.4)) * (1 - wall * 0.97), 0.08);
  if (!reduce) rings.forEach((r) => { r.rotation.z += r.userData.dir * spin * dt * (busy ? 1 : 2); });

  const c = cameraAt(prog);
  camera.position.set(c.x, 0, c.z);
  camera.rotation.set(0, c.yaw, 0);
  camera.fov = 62 + Math.min(Math.abs(vel) * 40, 18);
  camera.updateProjectionMatrix();

  // Üstüne gelme
  let hit = null;
  if (wallOn && !picked && matchMedia("(hover: hover)").matches) {
    ray.setFromCamera(mouse, camera);
    hit = ray.intersectObjects(panels, false)[0]?.object ?? null;
  }
  if (hit !== hovered) {
    if (hovered) { hovered.userData.target = 0; markList(hovered.userData.recipe.slug, false); }
    hovered = hit;
    if (hovered) { hovered.userData.target = 1; markList(hovered.userData.recipe.slug, true); }
    renderer.domElement.style.cursor = hovered ? "pointer" : "";
  }
  for (const p of panels) {
    const u = p.userData;
    if (picked && p === picked.panel) continue;
    if (u.lift > 0.001 || u.target) {
      u.lift += (u.target - u.lift) * 0.16;
      u.holder.position.setLength(R - u.lift * 1.35);
      u.holder.scale.setScalar(1 + u.lift * 0.32);
      u.frame.material.opacity = u.lift;
    }
  }
  if (hovered) {
    tip.innerHTML = "";
    tip.append(hovered.userData.recipe.title);
    const s = document.createElement("small");
    s.textContent = (hovered.userData.recipe.price ? hovered.userData.recipe.price + " · " : "") + text("open");
    tip.append(s);
    tip.style.transform = `translate(${mx + 18}px, ${my + 14}px)`;
  }
  tip.classList.toggle("on", !!hovered);

  // Seçilen tabak: kameranın önüne, biraz sola uçar (kart sağda). Bırakılınca yerine döner.
  if (picked) {
    const p = picked.panel;
    if (!picked.returning) {
      camera.getWorldDirection(fwd);
      right.crossVectors(fwd, camera.up).normalize();
      const side = innerWidth > 760 ? -0.62 : 0;
      tmpPos.copy(camera.position).addScaledVector(fwd, 2.25).addScaledVector(right, side);
      tmpQ.copy(camera.quaternion);
      p.position.lerp(tmpPos, 0.14);
      p.quaternion.slerp(tmpQ, 0.14);
    } else {
      p.position.lerp(tmpPos.set(0, 0, 0), 0.18);
      p.quaternion.slerp(tmpQ.identity(), 0.18);
      if (p.position.lengthSq() < 0.0004) {
        p.position.set(0, 0, 0);
        p.quaternion.identity();
        p.material.dispose();
        p.material = materials[p.userData.idx];
        p.renderOrder = 0;
        picked = null;
      }
    }
  }

  const active = prog < 0.08 ? 0 : prog < 0.4 ? 1 : prog < 0.82 ? 2 : prog > 0.93 ? 4 : -1;
  beats.forEach((b) => b.classList.toggle("on", Number(b.dataset.beat) === active && !(picked && !picked.returning)));
  list.classList.toggle("on", wall > 0.5);
  bar.style.transform = `scaleX(${prog.toFixed(4)})`;
  glow.material.opacity = 0.75 + Math.sin(performance.now() / 900) * 0.15;

  // Hareket izi: hızlıyken perde ince (iz uzun), dururken tam (temiz kare)
  fadeMat.opacity = reduce ? 1 : lerp(1, 0.32, Math.min(Math.abs(vel) * 1.6, 1));
  renderer.clearDepth();
  renderer.render(fadeScene, fadeCam);
  renderer.render(scene, camera);
}
renderer.setAnimationLoop(animate);

addEventListener("resize", () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
  fadeMat.opacity = 1;
  readScroll();
});
window.__tunel = { panels: panels.length, recipes: recipes.length };
