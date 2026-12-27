// Words, sent by Dart
let T = {};

// Messages to Dart
const post = (text) =>
  window.Fwz ? window.Fwz.post(text) : window.webkit.messageHandlers.fwz.postMessage(text);
const say = (message) => post(JSON.stringify(message));
const waiting = {};
/** Sends `message`; gives Dart's answer of that `type`, or fails after 5 s. */
const ask = (message, type) =>
  new Promise((done, fail) => {
    waiting[type] = done;
    setTimeout(() => fail(new Error(`No ${type} from the app`)), 5000);
    say(message);
  });

// Files
const CANS = ['original', 'zero', 'sugarfree', 'winter', 'seablue', 'white', 'purple'].map(
  (id) => ({ id, label: `label-${id}.webp`, paint: `paint-${id}.webp` }),
);
const FILES = {
  pack: 'models.glb',
  course: 'course.webp',
  sky: 'sky.webp',
  road: 'road.webp',
  roadN: 'road-n.webp',
  white: 'white.webp',
  whiteN: 'white-n.webp',
  rock: 'rock.webp',
  parts: 'parts.png',
};
const MODES = Object.fromEntries(
  ['descent', 'daily', 'trial'].map((id) => [id, { pic: `mode-${id}.webp` }]),
);

// Template
const read = (path, values) => path.split('.').reduce((o, key) => o?.[key], values);
const fill = (text, values) =>
  text.replace(/\{\{ ([\w.]+) \}\}/g, (_, path) => read(path, values) ?? '');
const pathOf = (text) => /[\w.]+/.exec(text)[0];

/** Shows the page's template: `{{ path }}`, `sc-if`, `sc-for`, `ref`, `on…`. */
class Screens {
  refs = [];
  mount(template) {
    this.update = this.grow(template.content, this.renderVals(), template);
    this.settle();
  }
  setState(change) {
    Object.assign(this.state, change);
    this.update(this.renderVals());
    this.settle();
  }
  /** Elements are handed out once they are on the page, so they can take focus. */
  settle() {
    for (const give of this.refs.splice(0)) give();
  }

  /** Puts a copy of `content` before `place`; returns what renews its values. */
  grow(content, values, place) {
    const copy = content.cloneNode(true),
      renew = [];
    const keep = (text, write) => {
      let was;
      renew.push((v) => {
        const now = fill(text, v);
        if (now !== was) write((was = now));
      });
    };
    const walk = (node) => {
      if (node.nodeType === Node.TEXT_NODE) {
        if (node.data.includes('{{'))
          keep(node.data, (now) => {
            node.data = now;
          });
        return;
      }
      if (node.nodeType !== Node.ELEMENT_NODE) return;
      if (node.localName.startsWith('sc-')) return renew.push(this.block(node));
      for (const { name, value } of [...node.attributes]) {
        if (!value.includes('{{')) continue;
        if (name === 'ref' || name.startsWith('on')) node.removeAttribute(name);
        if (name === 'ref') this.refs.push(() => read(pathOf(value), values)?.(node));
        else if (name.startsWith('on'))
          node.addEventListener(name.slice(2), read(pathOf(value), values));
        else keep(value, (now) => node.setAttribute(name, now));
      }
      for (const child of [...node.childNodes]) walk(child);
    };
    for (const node of [...copy.childNodes]) walk(node);
    const all = (v) => {
      for (const f of renew) f(v);
    };
    all(values);
    place.before(copy);
    return all;
  }

  /** One `sc-if` or `sc-for`: its content is there as often as it is needed. */
  block(node) {
    const start = document.createComment(''),
      end = document.createComment(''),
      // Belongs to the template, so its pictures do not load yet
      inside = node.ownerDocument.createDocumentFragment();
    const list = node.getAttribute('list'),
      as = node.getAttribute('as'),
      path = pathOf(list ?? node.getAttribute('value'));
    inside.append(...node.childNodes);
    node.replaceWith(start, end);
    let copies = [];
    return (values) => {
      const found = read(path, values),
        each = list ? found.map((one) => ({ ...values, [as]: one })) : found ? [values] : [];
      if (each.length === copies.length) return copies.forEach((renew, i) => renew(each[i]));
      while (start.nextSibling !== end) start.nextSibling.remove();
      copies = each.map((v) => this.grow(inside, v, end));
    };
  }
}

// Sounds
const LOUD = {
  tap: 0.4,
  count: 0.6,
  go: 0.8,
  can: 0.34,
  hop: 0.45,
  land: 0.45,
  roll: 0.6,
  gate: 0.55,
  near: 0.6,
  pop: 0.85,
  redline: 1,
  smash: 0.7,
  dent: 0.95,
  crushed: 1,
  finish: 0.8,
};
// Seconds, without the 0.1 s of extra sound at both ends
const LOOPS = { wind: 6, snow: 3 };
const SCALE = [0, 2, 4, 7, 9];

class Sounds {
  buffers = {};
  loops = {};
  streak = 0;
  constructor(on) {
    this.on = on;
  }

  wake() {
    if (!this.on) return;
    if (!this.context) this.open().catch(console.error);
    this.context.resume();
  }
  async open() {
    const c = (this.context = new AudioContext());
    await Promise.all(
      [...Object.keys(LOUD), ...Object.keys(LOOPS)].map(async (name) => {
        this.buffers[name] = await c.decodeAudioData(
          await (await fetch(`s-${name}.dat`)).arrayBuffer(),
        );
      }),
    );
    for (const [name, length] of Object.entries(LOOPS)) {
      const volume = c.createGain(),
        source = Object.assign(c.createBufferSource(), {
          buffer: this.buffers[name],
          loop: true,
          loopStart: 0.1,
          loopEnd: 0.1 + length,
        });
      volume.gain.value = 0;
      source.connect(volume).connect(c.destination);
      source.start(0, 0.1);
      this.loops[name] = { volume: volume.gain, rate: source.playbackRate };
    }
  }
  play(name, rate = 1) {
    this.wake();
    const c = this.context,
      buffer = this.buffers[name];
    if (!this.on || !buffer) return;
    const volume = c.createGain(),
      source = Object.assign(c.createBufferSource(), { buffer });
    volume.gain.value = LOUD[name];
    source.playbackRate.value = rate;
    source.connect(volume).connect(c.destination);
    source.start();
  }
  event({ kind, text }, m) {
    if (kind === 'count') this.play(text === 'go' ? 'go' : 'count');
    else if (kind === 'can') this.collect();
    else if (kind === 'launch') this.play('hop', 0.8);
    else if (kind === 'trick') this.play('roll');
    else if (kind === 'pop') this.play(text);
    else if (kind === 'dent') this.play(m.dents > 2 ? 'crushed' : 'dent');
    else if (LOUD[kind]) this.play(kind);
  }
  /** Cans in a row climb a scale. */
  collect() {
    const now = performance.now();
    this.streak = now - this.lastCan < 900 ? Math.min(this.streak + 1, 9) : 0;
    this.lastCan = now;
    this.play('can', 2 ** ((SCALE[this.streak % 5] + 12 * Math.floor(this.streak / 5) - 12) / 12));
  }
  loop(name, volume, rate) {
    const l = this.loops[name];
    if (!l) return;
    l.volume.setTargetAtTime(volume, this.context.currentTime, 0.08);
    if (rate) l.rate.setTargetAtTime(rate, this.context.currentTime, 0.1);
  }
  /** Wind and snow follow the speed. */
  ride(m) {
    const now = performance.now();
    if (!this.on || now - this.heard < 90) return;
    this.heard = now;
    const pace = clamp(m.v / 75, 0, 1);
    this.loop('wind', 0.05 + 0.5 * pace ** 1.7 + (m.ground ? 0 : 0.12), 0.75 + 0.6 * pace);
    this.loop('snow', m.ground ? 0.42 * pace ** 0.8 : 0, 0.7 + 0.55 * pace);
  }
  hush() {
    this.loop('wind', 0);
    this.loop('snow', 0);
  }
  end(finished) {
    this.hush();
    if (finished) this.play('finish');
  }
  rest() {
    this.hush();
    this.context?.suspend();
  }
  turn(on) {
    this.on = on;
    if (on) this.play('tap');
    else this.rest();
  }
}

// Intro
/** The loading picture in index.html: what is loaded is the pressure in the
 *  can. It shakes harder and harder and bursts when everything is there. */
class Intro {
  box = document.querySelector('.intro');
  born = performance.now();
  part = 0.1;
  constructor() {
    this.full = new Promise((done) => {
      this.timer = setInterval(() => {
        // Creeps on between two steps, so that it never looks stuck
        if (this.part < 0.9) this.part += (0.9 - this.part) * 0.015;
        // On a fast phone the can would burst before anybody saw it shake
        const p = Math.min(this.part, (performance.now() - this.born) / 1500);
        this.draw(p);
        if (p < 1) return;
        clearInterval(this.timer);
        done();
      }, 60);
    });
  }
  draw(p) {
    const percent = Math.round(p * 100);
    this.box.style.setProperty('--p', p.toFixed(3));
    // The marks of the gauge in a run: 20 each, the red one 30
    this.box.dataset.now = p < 10 / 13 ? 1 + Math.floor(p * 6.5) : 8;
    this.box.querySelector('.press>b').textContent = `${percent} %`;
    this.box.setAttribute('aria-valuenow', percent);
  }
  /** Resolves when the foam covers the screen. */
  async burst(sounds) {
    this.part = 1;
    await this.full;
    await wait(260);
    sounds.play('redline');
    this.box.classList.add('burst');
    await wait(430);
  }
  /** The foam runs off the title. */
  async leave() {
    this.box.classList.add('over');
    await wait(650);
    this.box.hidden = true;
  }
  /** Nothing to play: only the can is left, behind the title. */
  fail() {
    clearInterval(this.timer);
    this.box.classList.add('failed');
  }
}

// Screens
const number = (n) => Math.round(n).toLocaleString('en-US'),
  clock = (t) => `${t.toFixed(1)} ${T.seconds}`,
  metres = (n) => `${number(n)} ${T.metres}`,
  clamp = (v, a, b) => Math.min(b, Math.max(a, v)),
  wait = (ms) => new Promise((r) => setTimeout(r, ms)),
  /** What is on the page now has been drawn. */
  painted = () => new Promise((r) => requestAnimationFrame(() => setTimeout(r)));
/** Moved, not scaled, and never under 2 %: a hair-thin box stalls Chrome. */
const bar = (v) => `translateX(${v < 0.02 ? -100 : (v * 100 - 100).toFixed(1)}%)`;
/** The empty stretch where the cans of the title stand. */
const rest = () => ({
  items: [],
  ramps: [],
  gaps: [],
  s: 64,
  y: 0,
  length: 1e9,
  level: () => false,
  gap() {},
});
const HUD = {
  score: '0',
  heat: '0',
  mult: 'x1',
  cans: '0',
  way: 'translateX(-100%)',
  far: '',
  coachOn: '0',
  coach: '',
  pad: '0',
  stick: 'translateX(0px)',
  dents: '0',
  now: '1',
  level: 'translateX(-100%)',
  speed: '0',
  pop: 'off',
  air: '0',
};

class Game extends Screens {
  constructor(start) {
    super();
    this.sounds = new Sounds(start.sound);
    this.state = {
      screen: 'intro',
      sheet: '',
      i: Math.max(
        0,
        CANS.findIndex((c) => c.id === start.can),
      ),
      mode: start.mode,
      best: start.best,
      sound: start.sound,
      wipe: false,
      over: {},
      touched: false,
      ready: false,
      failed: false,
      rehearse: false,
      w: 779,
      h: 360,
      safeL: 0,
      safeR: 0,
      turn: 'scale(1.0833)',
    };
    this.intro = new Intro();
    this.els = {};
    this.was = {};
    this.at = {};
    this.fingers = {};
    this.taught = {};
    this.news = [];
    this.spin = 0;
    this.view = { k: 1, left: 0, top: 0 };
    for (const n of [
      'score',
      'heat',
      'mult',
      'cans',
      'way',
      'far',
      'hintBox',
      'hint',
      'countBox',
      'count',
      'countText',
      'pad',
      'stick',
      'dents',
      'gauge',
      'level',
      'speed',
      'pop',
      'jump',
      'flash',
      'n0',
      'n1',
      'n2',
      't0',
      't1',
      't2',
    ])
      this.at[n] = (el) => {
        this.els[n] = el;
        this.was = {};
      };
    this.slots = [0, 1, 2].map((i) => ({
      on: '0',
      kind: 't',
      text: '',
      box: this.at['n' + i],
      word: this.at['t' + i],
    }));
    this.box = (el) => {
      this.root = el;
    };
    this.edges = (el) => {
      this.edge = el;
    };
    this.field = (el) => {
      this.canvas = el;
    };
    this.focusMe = (el) => {
      if (el && !el.dataset.met) {
        el.dataset.met = 1;
        el.focus({ preventScroll: true });
      }
    };
    this.frameTick = (now) => this.tick(now);
    this.sized = () => this.measure();
  }
  mounted() {
    this.calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.root.addEventListener(
      'click',
      (e) => {
        if (this.state.screen !== 'run' && e.target.closest('button:not(.turn)'))
          this.sounds.play('tap');
      },
      true,
    );
    this.watch = new ResizeObserver(this.sized);
    this.watch.observe(this.root);
    this.watch.observe(this.edge);
    this.measure();
    this.load();
  }

  // Layout
  /** Always horizontal: in an upright window the whole game lies on its side. */
  measure() {
    const r = this.root.getBoundingClientRect();
    if (!r.width || !r.height) return;
    const turned = r.height > r.width,
      W = turned ? r.height : r.width,
      H = turned ? r.width : r.height,
      k = Math.min(W / 700, H / 360);
    // Words and buttons keep clear of the camera hole
    const e = getComputedStyle(this.edge),
      [safeL, safeR] = (turned ? [e.height, e.paddingBottom] : [e.width, e.paddingRight]).map(
        (v) => (parseFloat(v) || 0) / k,
      );
    this.view = { k, turned, left: r.left, top: r.top, right: r.right };
    const now = [W, H, turned, safeL, safeR].join();
    if (now === this.was0) return;
    this.full = [W, H];
    this.was0 = now;
    this.setState({
      w: W / k,
      h: H / k,
      safeL,
      safeR,
      turn: turned ? `translate(${r.width}px, 0px) rotate(90deg) scale(${k})` : `scale(${k})`,
    });
    if (this.stage) {
      this.stage.resize(W, H);
      if (this.raf) return;
      if (this.state.screen === 'paused') this.stage.redraw();
      else this.wake();
    }
  }
  /** Where a finger is, in the game's own points. */
  place(e) {
    const { k, turned, left, top, right } = this.view;
    return turned
      ? [(e.clientY - top) / k, (right - e.clientX) / k]
      : [(e.clientX - left) / k, (e.clientY - top) / k];
  }

  // Loading
  async load() {
    const rehearsed = this.rehearse();
    let stage;
    try {
      this.sounds.wake();
      const by = (k) => Object.fromEntries(CANS.map((c) => [c.id, c[k]]));
      stage = new window.Stage(this.canvas, {
        calm: this.calm,
        ratio: Math.min(2, window.devicePixelRatio || 1),
        // Less than 4 GB in the phone; iPhones do not tell
        small: navigator.deviceMemory < 4,
      });
      stage.size = this.full || [844, 390];
      await stage.load(FILES, by('label'), by('paint'), (part) => {
        // The files come first and fast, the few steps after them take longest
        this.intro.part = Math.max(this.intro.part, 0.1 + 0.8 * part ** 2);
      });
      await stage.begin(rest(), 25, CANS[this.state.i].id);
    } catch (e) {
      console.error(e);
      if (stage) stage.dispose();
      await rehearsed;
      this.intro.fail();
      this.setState({ screen: 'title', failed: true, no3d: /WebGL context/.test(e.message) });
      return;
    }
    this.stage = stage;
    stage.resize(...this.full);
    this.show(0);
    await rehearsed;
    await this.intro.burst(this.sounds);
    this.setState({ ready: true, screen: 'title' });
    this.wake();
    await this.intro.leave();
    post('shown');
  }

  /** Draws every state of the dashboard once, nearly invisible: its first use
   *  costs up to a quarter of a second, too long in a run. */
  async rehearse() {
    this.setState({ rehearse: true, wipe: true });
    await wait(60);
    for (const i of [0, 1, 2, 3]) {
      const on = i < 3 ? 1 : 0;
      this.put('countBox', on, 'on');
      this.put('countText', ['3', T.go, '2', '3'][i]);
      this.put('count', i === 1 ? 1 : 0, 'go');
      this.put('count', i % 2, 'odd');
      this.put('hintBox', on, 'on');
      this.put('hint', T.hintSteer);
      this.put('flash', i % 2, 'on');
      this.put('pad', i % 2, 'on');
      this.put('pop', ['ready', 'red', 'on', 'off'][i], 'state');
      this.put('heat', i % 3, 'heat');
      this.put('gauge', [1, 3, 8, 1][i], 'now');
      this.put('dents', i, 'n');
      this.put('jump', i % 2, 'air');
      this.put('level', bar(i / 3), 'move');
      this.put('way', bar(i / 60), 'move');
      this.put('score', number(i * 12345));
      this.put('mult', 'x' + i);
      for (const k of [0, 1, 2]) {
        this.put('n' + k, on, 'on');
        this.put('n' + k, 'tbrn'[(i + k) % 4], 'kind');
        this.put('t' + k, T.roll);
      }
      await wait(110);
      await painted();
    }
    this.setState({ rehearse: false, wipe: false });
  }

  // Title
  choose(i) {
    this.setState({ i: (i + CANS.length) % CANS.length, touched: true });
    this.wake();
    clearTimeout(this.soon);
    say({ type: 'set', can: CANS[this.state.i].id });
    this.soon = setTimeout(() => {
      if (this.stage) this.stage.paint(CANS[this.state.i].id).catch(() => 0);
    }, 500);
  }
  show(dt) {
    this.stage.title(this.state.i, dt, {
      held: !!this.held,
      spin: this.spin,
      shift: (146 + (this.state.safeL - this.state.safeR) / 2) / this.state.w,
      stand: 64,
    });
    this.spin = 0;
  }
  grab(e) {
    const [x, y] = this.place(e);
    this.held = { x, y, way: 0 };
    this.hold(e);
    this.wake();
  }
  drag(e) {
    const h = this.held;
    if (!h) return;
    const [x] = this.place(e);
    this.spin += (x - h.x) / 48;
    h.way += Math.abs(x - h.x);
    h.x = x;
    this.wake();
  }
  drop(e) {
    const h = this.held;
    this.held = null;
    if (!h) return;
    if (h.way > 7) {
      this.tapped = Date.now();
      if (!this.state.touched) this.setState({ touched: true });
      return;
    }
    const i =
      this.stage && e.type === 'pointerup'
        ? this.stage.canAt((h.x / this.state.w) * 2 - 1, 1 - (h.y / this.state.h) * 2)
        : -1;
    if (i >= 0) {
      this.tapped = Date.now();
      this.sounds.play('tap');
      this.choose(i);
    }
  }
  hold(e) {
    try {
      e.currentTarget.setPointerCapture(e.pointerId);
    } catch {
      // Finger already gone
    }
  }

  // Run
  async start() {
    if (this.busy) return;
    if (this.state.failed) return location.reload();
    this.busy = true;
    this.sounds.wake();
    const { mode, i } = this.state;
    let sim;
    await this.swap(
      async () => {
        const { seed } = await ask({ type: 'begin', mode }, 'course');
        sim = ShakeWell.start(mode, seed);
        await this.stage.begin(sim, seed, CANS[i].id);
      },
      () => {
        this.sim = sim;
        this.fingers = {};
        this.thumb = 0;
        this.news = [];
        this.shown = 0;
        this.asked = false;
        return { screen: 'run', sheet: '' };
      },
    );
  }
  async menu() {
    if (this.busy) return;
    this.busy = true;
    await this.swap(
      () => this.stage.begin(rest(), 25, CANS[this.state.i].id),
      () => ({ screen: 'title', sheet: '' }),
    );
  }
  /** Three stripes cross the screen; behind them the picture changes. */
  async swap(build, then) {
    this.setState({ wipe: true });
    try {
      await wait(this.calm ? 0 : 400);
      await build();
      this.setState(then());
    } catch (e) {
      console.error(e);
      this.setState({ screen: 'title', sheet: '' });
    }
    this.busy = false;
    this.wake();
    await wait(480);
    this.setState({ wipe: false });
  }

  /** Draws from now on. Other screens than the run stop after 14 s untouched. */
  wake() {
    this.until = performance.now() + 14000;
    if (!this.raf) {
      this.last = 0;
      this.raf = requestAnimationFrame(this.frameTick);
    }
  }
  tick(now) {
    this.raf = 0;
    const { screen } = this.state,
      dt = Math.min(0.05, this.last ? (now - this.last) / 1000 : 1 / 60);
    this.last = now;
    if (!this.stage || screen === 'paused' || (screen !== 'run' && now > this.until)) return;
    if (screen === 'title') this.show(dt);
    else this.ride(dt, now);
    this.raf = requestAnimationFrame(this.frameTick);
  }
  ride(dt, now) {
    const m = this.sim;
    if (!m.over) m.steer(this.thumb || 0);
    m.advance(dt);
    for (const e of m.events) this.hear(e, now);
    m.events.length = 0;
    this.stage.frame(m, dt);
    if (this.state.screen !== 'run') return;
    this.sounds.ride(m);
    this.teach(m);
    this.dash(m, now);
    if (m.over) this.finish(m);
  }
  hear(e, now) {
    this.stage.event(e, this.sim);
    this.taught[e.kind] = true;
    this.sounds.event(e, this.sim);
    if (e.kind === 'count') {
      this.put('countText', T[e.text] ?? e.text);
      this.put('count', e.text === 'go' ? 1 : 0, 'go');
      this.put('count', (this.odd = 1 - (this.odd || 0)), 'odd');
      this.put('countBox', 1, 'on');
      this.countEnd = e.text === 'go' ? now + 520 : Infinity;
    }
    if (
      ['trick', 'gate', 'smash', 'near', 'pop', 'dent', 'flat'].includes(e.kind) ||
      (e.kind === 'land' && e.text)
    )
      this.news = [
        ...this.news,
        {
          text: e.points ? `${T[e.text]}  +${number(e.points)}` : T[e.text],
          kind:
            e.kind === 'dent'
              ? 'r'
              : e.kind === 'flat'
                ? 'n'
                : e.kind === 'trick' || e.kind === 'pop'
                  ? 't'
                  : 'b',
          end: now + 1700,
        },
      ].slice(-3);
    if (e.kind === 'dent') this.flashEnd = now + 160;
  }
  /** One hint at a time, each until it has been done once. */
  teach(m) {
    const t = this.taught,
      soon = (k, d) => m.items.some((o) => o.k === k && !o.done && o.s > m.s + 6 && o.s < m.s + d);
    if (Math.abs(m.x) > 2.2) t.steer = true;
    if (m.glide && m.gap(m.s)) t.glided = true;
    const text =
      m.wait || m.dying || m.over
        ? ''
        : !t.steer
          ? T.hintSteer
          : !t.hop && soon('low', 60)
            ? T.hintHop
            : !t.trick && !m.ground && m.y > 1.2 && !m.gaps.some((g) => g.b > m.s && g.a < m.s + 30)
              ? T.hintRoll
              : m.gaps.some((g) => g.b > m.s && g.a < m.s + 46) && !t.glided
                ? T.hintGlide
                : !t.pop && m.p >= 60 && m.s > 240
                  ? T.popTab
                  : '';
    if (text) this.put('hint', text);
    this.put('hintBox', text ? 1 : 0, 'on');
  }
  /** Writes one value of the dashboard, only when it changed. */
  put(name, value, way = 'text') {
    const id = name + way,
      el = this.els[name];
    if (!el || this.was[id] === value) return;
    this.was[id] = value;
    if (way === 'text') el.textContent = value;
    else if (way === 'move') el.style.transform = value;
    else el.dataset[way] = value;
  }
  dash(m, now) {
    const trial = m.length < 1e6,
      red = m.p >= 100;
    this.put('level', bar(Math.min(1, m.p / 130)), 'move');
    this.put('stick', `translateX(${(clamp(m.vx / 13.5, -1, 1) * 22).toFixed(1)}px)`, 'move');
    this.put('way', bar(trial ? Math.min(1, m.s / m.length) : (m.s % 500) / 500), 'move');
    this.put('mult', 'x' + m.mult);
    this.put('heat', red ? 2 : m.mult > 3 ? 1 : 0, 'heat');
    this.put('gauge', m.mult, 'now');
    this.put('cans', number(m.cans));
    this.put('dents', m.dents, 'n');
    this.put(
      'pop',
      m.boost > 0 ? 'on' : m.p < 33 || m.dying || m.wait ? 'off' : red ? 'red' : 'ready',
      'state',
    );
    this.put('jump', m.ground ? 0 : 1, 'air');
    this.put('pad', this.steering ? 1 : 0, 'on');
    this.put('flash', now < this.flashEnd ? 1 : 0, 'on');
    if (now > this.countEnd) this.put('countBox', 0, 'on');
    if (this.news.length && this.news[0].end < now)
      this.news = this.news.filter((n) => n.end >= now);
    for (let i = 0; i < 3; i++) {
      const n = this.news[i];
      this.put('n' + i, n ? 1 : 0, 'on');
      if (n) {
        this.put('n' + i, n.kind, 'kind');
        this.put('t' + i, n.text);
      }
    }
    if (now - this.shown < 110) return;
    this.shown = now;
    this.put('score', trial ? clock(m.t) : number(m.score));
    this.put('far', metres(trial ? Math.max(0, m.length - m.s) : m.s));
    this.put('speed', String(Math.round(m.v * 3.6)));
  }
  /** Dart counts the run from its record; the page's own numbers are only for
   *  the case that no answer comes. */
  async finish(m) {
    if (this.asked) return;
    this.asked = true;
    const own = JSON.parse(m.result()),
      answer = await ask({ type: 'run', record: own.record }, 'result').catch(() => null),
      r = answer?.run ?? own,
      trial = r.mode === 'trial',
      { medal } = answer ?? {};
    if (this.sim !== m || this.busy) return;
    this.sounds.end(r.finished);
    this.setState({
      screen: 'over',
      best: answer?.best ?? this.state.best,
      over: {
        title: r.finished ? T.finish : T.crushed,
        best: !!answer?.isBest,
        big: trial ? (r.finished ? clock(r.seconds) : metres(r.metres)) : number(r.score),
        line: r.finished
          ? medal
            ? T.lineMedal
            : T.lineSlow
          : trial
            ? T.lineNoTime
            : T.lineCrushed,
        medal: medal ? { gold: '#f0b400', silver: '#c5ced8', bronze: '#cd7f42' }[medal] : '',
        medalName: medal ? T[medal] : '',
        facts: [
          { name: T.distance, value: metres(r.metres) },
          { name: T.cans, value: number(r.cans) },
          { name: T.rolls, value: number(r.rolls) },
          { name: T.bestPop, value: r.bestPop ? `${r.bestPop} %` : T.none },
        ],
      },
    });
    this.wake();
  }
  /** The phone's back button, or the game was covered; true when used. */
  told({ type }) {
    const { screen, sheet } = this.state;
    if (type === 'pause') {
      if (screen === 'run') this.acts.pause();
      else this.sounds.rest();
      return true;
    }
    if (type !== 'back') return false;
    if (sheet) this.acts.shut();
    else if (screen === 'run') this.acts.pause();
    else if (screen === 'title' || screen === 'intro') return false;
    else this.menu();
    return true;
  }

  // Fingers
  /** The left half steers; the right half jumps, glides and rolls. */
  down(e) {
    const m = this.sim;
    if (this.state.screen !== 'run' || !m) return;
    const [x] = this.place(e),
      kind = x < this.state.w / 2 ? 'steer' : 'jump';
    this.hold(e);
    this.fingers[e.pointerId] = { kind, x, last: x, t: e.timeStamp };
    if (kind === 'jump') m.press();
    else this.steering = true;
  }
  move(e) {
    const f = this.fingers[e.pointerId],
      m = this.sim;
    if (!f || this.state.screen !== 'run') return;
    const [x] = this.place(e),
      v = (x - f.last) / Math.max(1, e.timeStamp - f.t);
    f.last = x;
    f.t = e.timeStamp;
    // The steering thumb moves a lot, so it needs more speed for a roll
    if (Math.abs(v) > (f.kind === 'steer' ? 1.4 : 0.5)) m.flick(v > 0);
    if (f.kind === 'steer') {
      const d = x - f.x;
      this.thumb = clamp(d / 50, -1, 1);
      if (Math.abs(d) > 62) f.x = x - Math.sign(d) * 62;
    }
  }
  up(e) {
    const f = this.fingers[e.pointerId];
    if (!f) return;
    delete this.fingers[e.pointerId];
    if (f.kind === 'steer') {
      this.thumb = 0;
      this.steering = false;
    } else if (this.sim) this.sim.release();
  }

  // Values of the template
  renderVals() {
    const s = this.state,
      run = s.screen !== 'title',
      c = CANS[s.i];
    this.acts ||= {
      prev: () => this.choose(this.state.i - 1),
      next: () => this.choose(this.state.i + 1),
      grab: (e) => this.grab(e),
      drag: (e) => this.drag(e),
      drop: (e) => this.drop(e),
      // Turn button without a finger
      look: () => {
        if (Date.now() - (this.tapped || 0) > 500) {
          this.spin += Math.PI / 2;
          this.wake();
        }
      },
      play: () => this.start(),
      again: () => this.start(),
      openHow: () => this.setState({ sheet: 'how' }),
      openModes: () => this.setState({ sheet: 'modes' }),
      shut: () => {
        this.setState({ sheet: '' });
        this.wake();
      },
      pause: () => {
        this.fingers = {};
        this.thumb = 0;
        this.steering = false;
        this.sounds.rest();
        this.setState({ screen: 'paused' });
      },
      resume: () => {
        this.sounds.wake();
        this.setState({ screen: 'run' });
        this.wake();
      },
      menu: () => this.menu(),
      down: (e) => this.down(e),
      move: (e) => this.move(e),
      up: (e) => this.up(e),
      quiet: (e) => e.preventDefault(),
      exit: () => post('close'),
      toggleSound: () => {
        const sound = !this.state.sound;
        this.setState({ sound });
        this.sounds.turn(sound);
        say({ type: 'set', sound });
      },
      pop: () => {
        this.popped = Date.now();
        if (this.sim) this.sim.pop();
      },
      popKey: () => {
        if (Date.now() - (this.popped || 0) > 600 && this.sim) this.sim.pop();
      },
    };
    return {
      ...this.acts,
      t: T,
      sound: s.sound,
      soundLabel: s.sound ? T.soundOff : T.soundOn,
      at: this.at,
      box: this.box,
      field: this.field,
      focusMe: this.focusMe,
      slots: this.slots,
      hud: HUD,
      w: s.w,
      h: s.h,
      turn: s.turn,
      edges: this.edges,
      safeL: s.safeL,
      safeR: s.safeR,
      fieldShown: s.ready ? 'visible' : 'hidden',
      fieldText: run ? T.seeRun : T.seeTitle,
      isTitle: s.screen === 'title',
      isRun: s.screen === 'run' || s.rehearse,
      rehearse: s.rehearse,
      seen: s.rehearse ? 0.01 : 1,
      isPaused: s.screen === 'paused',
      isOver: s.screen === 'over',
      sheetModes: s.screen === 'title' && s.sheet === 'modes',
      sheetHow: s.screen === 'title' && s.sheet === 'how',
      can: c,
      playLine: s.no3d ? T.no3d : s.failed ? T.failed : MODES[s.mode].name,
      hint: s.touched ? T.count.replace('{i}', s.i + 1).replace('{n}', CANS.length) : T.dragHint,
      turnLabel: T.canLabel.replace('{can}', c.name),
      wipe: s.wipe,
      over: s.over,
      modes: Object.entries(MODES).map(([k, m]) => {
        const on = s.mode === k,
          b = s.best[k];
        return {
          ...m,
          on,
          ref: on ? this.focusMe : undefined,
          best: b === undefined ? T.noRun : `${T.best} ${k === 'trial' ? clock(b) : number(b)}`,
          pick: () => {
            this.setState({ mode: k, sheet: '' });
            say({ type: 'set', mode: k });
            this.wake();
          },
          back: on ? '#fff' : '#0a2c54',
          ink: on ? '#00162b' : '#fff',
          edge: on ? '#ffcc00' : 'transparent',
        };
      }),
    };
  }
}

// Start
let game;
/** The app calls this: answers of Dart, `back` and `pause`. */
window.fwz = (message) => {
  const done = waiting[message.type];
  if (!done) return game ? game.told(message) : false;
  delete waiting[message.type];
  done(message);
  return true;
};
ask({ type: 'ready', rules: ShakeWell.version }, 'start').then(
  (start) => {
    T = start.texts;
    document.documentElement.lang = start.lang;
    for (const can of CANS) Object.assign(can, start.cans[can.id]);
    for (const id in MODES) Object.assign(MODES[id], start.modes[id]);
    game = new Game(start);
    game.mount(document.getElementById('game'));
    game.mounted();
  },
  () => post('close'),
);
