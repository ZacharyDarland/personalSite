// Corgi Park Interactive Simulation
// Animates three dogs (red sable corgi, white-head red sable corgi, white chihuahua)
// with sniffing, tag games, mouse chasing, speech bubbles, bouncy tennis ball,
// gliding frisbee, sneaky uncatchable rabbit, cozy dog bed with per-dog nap rules,
// and click-anywhere background treats.

const SHARED_LINES = [
  "woof",
  "bork!",
  "Please support my daddy ❤️",
  "arf arf",
  "*happy tail wags*",
  "pets please?",
];

const DOG_LINES = {
  "red-sable": [
    "henlo fren!",
    "zoomies time!",
    "is that cheese??",
    "best loaf in town",
    "bork bork bork!",
  ],
  "white-head": [
    "I am very handsome",
    "*dramatic sploot*",
    "gentleman corgi",
    "snack inspection",
    "belly rubs?",
  ],
  chihuahua: [
    "Yo quiero Taco Bell",
    "I run this yard",
    "trembling with power",
    "muy caliente",
    "am smol, fear me",
  ],
};

const RABBIT_BARKS = [
  "WOOF! BUNNY!",
  "BARK BARK BARK!",
  "GET THAT BUNNY!",
  "INTRUDER! WOOF!",
];

const SPOTTED_LINES = {
  "red-sable": "?! A BUNNY! WOOF!",
  "white-head": "GASP! A RABBIT!",
  chihuahua: "YO QUIERO BUNNY?!",
};

const NAP_LINES = {
  "red-sable": ["nap time... zzz", "cozy loaf mode"],
  "white-head": ["dibs on the bed!", "beauty sleep..."],
  chihuahua: ["do NOT disturb.", "this bed is mine."],
};

const TREAT_LINES = {
  "red-sable": ["OM NOM! treat!!", "best daddy ever ❤️", "*cronch cronch*"],
  "white-head": ["a gourmet biscuit!", "so polite, much yum", "*happy monch*"],
  chihuahua: ["¡delicioso!", "gimme more!!", "*tiny fierce cronch*"],
};

const BG_CLICK_IGNORE_SELECTOR = [
  "a",
  "button",
  "input",
  "textarea",
  "select",
  "option",
  "summary",
  "details",
  "label",
  "[role='button']",
  "[role='menuitem']",
  ".site-card",
  ".site-card-interactive",
  ".site-header",
  ".site-footer",
  "article",
  "form",
  "pre",
  "code",
].join(", ");

const state = {
  active: false,
  rafId: null,
  lastTime: 0,
  dogs: [],
  ball: { el: null, active: false, x: 0, y: 0, vx: 0, vy: 0, w: 32, h: 32, holder: null, holdUntil: 0 },
  frisbee: { el: null, active: false, x: 0, y: 0, vx: 0, vy: 0, w: 48, h: 20, holder: null, holdUntil: 0 },
  rabbit: {
    el: null,
    flipEl: null,
    active: false,
    phase: "sneaking", // "sneaking" | "fleeing"
    x: 0,
    y: 0,
    vx: 0,
    vy: 0,
    peekX: 0,
    w: 64,
    h: 48,
    facing: 1,
    maxSneakNoticeAt: 0,
  },
  bed: { el: null, active: false, x: 0, y: 0, w: 112, h: 76, occupant: null, vacatedAt: 0, expiresAt: 0 },
  treatsLayer: null,
  treats: [],
  mode: "idle", // "idle" | "tag" | "mouse" | "ball" | "frisbee" | "rabbit"
  modeUntil: 0,
  tagChaser: null,
  tagTarget: null,
  mouseX: 0,
  mouseY: 0,
  mouseLastMoved: 0,
  nextEventAt: 0,
  pointerBound: false,
  clickBound: false,
};

function rand(min, max) {
  return min + Math.random() * (max - min);
}

function clamp(v, min, max) {
  return Math.max(min, Math.min(max, v));
}

function pick(arr) {
  return arr[Math.floor(Math.random() * arr.length)];
}

function dist(ax, ay, bx, by) {
  return Math.hypot(bx - ax, by - ay);
}

function isBedCommitted(dog) {
  return dog.inBed || state.bed.occupant === dog;
}

// Chihuahua never leaves the bed; white-head corgi only leaves for a rabbit;
// red-sable corgi leaves for both the rabbit and toys.
function canLeaveBedFor(dog, reason) {
  if (dog.id === "chihuahua") return false;
  if (dog.id === "white-head") return reason === "rabbit";
  if (dog.id === "red-sable") return reason === "rabbit" || reason === "ball" || reason === "frisbee";
  return false;
}

function wakeDogFromBed(dog, now) {
  dog.inBed = false;
  dog.bedUntil = 0;
  dog.el.classList.remove("is-resting");
  if (state.bed.occupant === dog) {
    state.bed.occupant = null;
    state.bed.vacatedAt = now;
  }
}

function wakeDogsFor(reason, now) {
  for (const dog of state.dogs) {
    if (!isBedCommitted(dog)) continue;
    if (canLeaveBedFor(dog, reason)) {
      wakeDogFromBed(dog, now);
      if (reason !== "rabbit") {
        say(dog, reason === "ball" ? "Ooh, ball!" : "Frisbee!!", 1400, now);
      }
    }
  }
}

function say(dog, text, durationMs = 2400, now = performance.now()) {
  if (!dog.speechEl) return;
  dog.speechEl.textContent = text;
  dog.speechEl.classList.add("is-visible");
  dog.bubbleHideAt = now + durationMs;
}

function sayRandomLine(dog, now) {
  const pool = Math.random() < 0.45 ? SHARED_LINES : DOG_LINES[dog.id] || SHARED_LINES;
  say(dog, pick(pool), 2500, now);
}

function randomRoamTarget(dog) {
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const padX = 24;
  const topBound = 88;
  const bottomPad = 24;
  return {
    x: clamp(rand(padX, Math.max(padX + 20, vw - dog.w - padX)), padX, Math.max(padX, vw - dog.w - padX)),
    y: clamp(
      rand(topBound, Math.max(topBound + 20, vh - dog.h - bottomPad)),
      topBound,
      Math.max(topBound, vh - dog.h - bottomPad)
    ),
  };
}

function onPointerMove(e) {
  state.mouseX = e.clientX;
  state.mouseY = e.clientY;
  state.mouseLastMoved = performance.now();
}

function createTreatElement(x, y, rotDeg) {
  const el = document.createElement("div");
  el.className = "park-treat";
  el.style.setProperty("--tx", `${x.toFixed(1)}px`);
  el.style.setProperty("--ty", `${y.toFixed(1)}px`);
  el.style.setProperty("--trot", `${rotDeg.toFixed(1)}deg`);
  el.innerHTML = `<svg viewBox="0 0 32 20" class="w-full h-full">
    <circle cx="6" cy="6.5" r="4" fill="#d97706" stroke="#78350f" stroke-width="1.2"/>
    <circle cx="6" cy="13.5" r="4" fill="#d97706" stroke="#78350f" stroke-width="1.2"/>
    <circle cx="26" cy="6.5" r="4" fill="#d97706" stroke="#78350f" stroke-width="1.2"/>
    <circle cx="26" cy="13.5" r="4" fill="#d97706" stroke="#78350f" stroke-width="1.2"/>
    <rect x="6" y="6.2" width="20" height="7.6" rx="2.5" fill="#f59e0b" stroke="#78350f" stroke-width="1.1"/>
    <ellipse cx="16" cy="8.5" rx="6.5" ry="1.4" fill="#fde68a" opacity="0.65"/>
  </svg>`;
  return el;
}

function removeTreat(treat) {
  const idx = state.treats.indexOf(treat);
  if (idx !== -1) state.treats.splice(idx, 1);
  if (treat.el && treat.el.parentNode) {
    treat.el.parentNode.removeChild(treat.el);
  }
}

function onBackgroundClick(e) {
  if (!state.active || !state.treatsLayer || e.defaultPrevented || e.button !== 0) return;
  if (window.getSelection && window.getSelection().toString().trim().length > 0) return;
  const target = e.target;
  if (!(target instanceof Element)) return;
  if (target.closest(BG_CLICK_IGNORE_SELECTOR)) return;

  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const x = clamp(e.clientX, 34, Math.max(34, vw - 34));
  const y = clamp(e.clientY, 76, Math.max(76, vh - 34));
  const rotDeg = rand(-28, 28);

  if (state.treats.length >= 8) {
    removeTreat(state.treats[0]);
  }

  const el = createTreatElement(x, y, rotDeg);
  state.treatsLayer.appendChild(el);
  state.treats.push({ el, x, y, createdAt: performance.now() });
}

function setupEntities() {
  const dogEls = document.querySelectorAll("[data-wander-dog]");
  const vw = window.innerWidth;
  const vh = window.innerHeight;

  state.dogs = Array.from(dogEls).map((el, idx) => {
    const id = el.getAttribute("data-dog-id") || `dog-${idx}`;
    const kind = el.getAttribute("data-dog-kind") || "corgi";
    const w = kind === "chihuahua" ? 73 : 104;
    const h = kind === "chihuahua" ? 57 : 73;
    const x = clamp(rand(30, Math.max(40, vw - w - 30)), 20, Math.max(20, vw - w - 20));
    const y = clamp(rand(95, Math.max(110, vh - h - 30)), 80, Math.max(80, vh - h - 20));
    const dog = {
      el,
      flipEl: el.querySelector(".wander-dog-flip"),
      speechEl: el.querySelector("[data-dog-speech]"),
      id,
      kind,
      w,
      h,
      x,
      y,
      tx: x,
      ty: y,
      facing: 1,
      pauseUntil: 0,
      bubbleHideAt: 0,
      walking: false,
      running: false,
      inBed: false,
      bedUntil: 0,
      nextSniffAt: performance.now() + rand(1500, 4500),
      nextBarkAt: 0,
    };
    const t = randomRoamTarget(dog);
    dog.tx = t.x;
    dog.ty = t.y;
    dog.el.classList.remove("is-resting", "is-walking", "is-running");
    if (dog.speechEl) {
      dog.speechEl.classList.remove("is-visible");
      dog.speechEl.textContent = "";
    }
    return dog;
  });

  state.ball.el = document.querySelector("[data-park-prop='ball']");
  state.ball.active = false;
  state.ball.holder = null;
  if (state.ball.el) state.ball.el.classList.remove("prop-visible");

  state.frisbee.el = document.querySelector("[data-park-prop='frisbee']");
  state.frisbee.active = false;
  state.frisbee.holder = null;
  if (state.frisbee.el) state.frisbee.el.classList.remove("prop-visible");

  state.rabbit.el = document.querySelector("[data-park-prop='rabbit']");
  state.rabbit.flipEl = state.rabbit.el ? state.rabbit.el.querySelector(".prop-flip") : null;
  state.rabbit.active = false;
  state.rabbit.phase = "sneaking";
  if (state.rabbit.el) state.rabbit.el.classList.remove("prop-visible", "is-sneaking");

  state.bed.el = document.querySelector("[data-park-prop='bed']");
  state.bed.active = false;
  state.bed.occupant = null;
  if (state.bed.el) state.bed.el.classList.remove("prop-visible");

  state.treatsLayer = document.querySelector("[data-treats-layer]");
  clearTreats();
}

function clearTreats() {
  for (const treat of state.treats) {
    if (treat.el && treat.el.parentNode) {
      treat.el.parentNode.removeChild(treat.el);
    }
  }
  state.treats = [];
}

function spawnBed(now) {
  if (!state.bed.el || state.bed.active || state.dogs.length === 0) return false;
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const candidates = state.dogs.filter((d) => !isBedCommitted(d));
  const sleeper = candidates.length > 0 ? pick(candidates) : pick(state.dogs);

  const b = state.bed;
  b.x = clamp(rand(110, Math.max(120, vw - b.w - 110)), 40, Math.max(40, vw - b.w - 40));
  b.y = clamp(rand(135, Math.max(150, vh - b.h - 90)), 95, Math.max(95, vh - b.h - 45));
  b.occupant = sleeper;
  b.vacatedAt = 0;
  b.expiresAt = now + 18000;
  b.active = true;
  b.el.style.transform = `translate3d(${b.x.toFixed(1)}px, ${b.y.toFixed(1)}px, 0)`;
  b.el.classList.add("prop-visible");

  if (state.mode === "tag" && (state.tagChaser === sleeper || state.tagTarget === sleeper)) {
    state.mode = "idle";
  }
  say(sleeper, "*yawn* bed!", 1400, now);
  return true;
}

function spawnBall(now) {
  if (!state.ball.el) return;
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const fromLeft = Math.random() < 0.5;
  state.ball.x = fromLeft ? -36 : vw + 10;
  state.ball.y = rand(110, Math.max(150, vh * 0.45));
  state.ball.vx = (fromLeft ? 1 : -1) * rand(210, 290);
  state.ball.vy = rand(-60, 40);
  state.ball.holder = null;
  state.ball.holdUntil = 0;
  state.ball.active = true;
  state.ball.el.classList.add("prop-visible");
  state.mode = "ball";
  state.modeUntil = now + 11000;
  wakeDogsFor("ball", now);
}

function spawnFrisbee(now) {
  if (!state.frisbee.el) return;
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const fromLeft = Math.random() < 0.5;
  state.frisbee.x = fromLeft ? -52 : vw + 10;
  state.frisbee.y = rand(120, Math.max(160, vh - 140));
  state.frisbee.vx = (fromLeft ? 1 : -1) * rand(230, 310);
  state.frisbee.vy = rand(-55, 55);
  state.frisbee.holder = null;
  state.frisbee.holdUntil = 0;
  state.frisbee.active = true;
  state.frisbee.el.classList.add("prop-visible");
  state.mode = "frisbee";
  state.modeUntil = now + 10000;
  wakeDogsFor("frisbee", now);
}

function spawnRabbit(now) {
  if (!state.rabbit.el || state.rabbit.active) return false;
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const fromLeft = Math.random() < 0.5;
  const r = state.rabbit;
  r.x = fromLeft ? -r.w + 8 : vw - 8;
  r.y = clamp(rand(115, Math.max(150, vh - 120)), 90, Math.max(90, vh - 105));
  r.peekX = fromLeft
    ? rand(68, Math.min(210, vw * 0.25))
    : rand(Math.max(vw - 260, vw * 0.72), vw - r.w - 68);
  r.vx = fromLeft ? 74 : -74;
  r.vy = rand(-12, 12);
  r.facing = fromLeft ? 1 : -1;
  r.phase = "sneaking";
  r.maxSneakNoticeAt = now + rand(7500, 10500);
  r.active = true;
  r.el.classList.add("prop-visible", "is-sneaking");
  return true;
}

function triggerRabbitChase(spotter, now) {
  const r = state.rabbit;
  r.phase = "fleeing";
  r.el.classList.remove("is-sneaking");

  const rcx = r.x + r.w / 2;
  const dcx = spotter.x + spotter.w / 2;
  const fleeRight = rcx >= dcx;
  r.vx = (fleeRight ? 1 : -1) * rand(385, 455);
  r.vy = rand(-85, 85);
  r.facing = r.vx >= 0 ? 1 : -1;

  state.mode = "rabbit";
  state.modeUntil = now + 10000;

  say(spotter, SPOTTED_LINES[spotter.id] || "?! A BUNNY!", 1800, now);
  wakeDogsFor("rabbit", now);

  const redSable = state.dogs.find((d) => d.id === "red-sable");
  if (redSable && !isBedCommitted(redSable)) {
    redSable.nextBarkAt = now + 220;
  }
}

function startTag(now) {
  const awake = state.dogs.filter((d) => !isBedCommitted(d));
  if (awake.length < 2) return false;
  const idxA = Math.floor(Math.random() * awake.length);
  let idxB = Math.floor(Math.random() * awake.length);
  if (idxB === idxA) idxB = (idxA + 1) % awake.length;
  state.tagChaser = awake[idxA];
  state.tagTarget = awake[idxB];
  state.mode = "tag";
  state.modeUntil = now + rand(6000, 9500);
  say(state.tagChaser, "tag, you're it!", 1800, now);
  return true;
}

function startMouseChase(now) {
  state.mode = "mouse";
  state.modeUntil = now + rand(5000, 8000);
  const awake = state.dogs.filter((d) => !isBedCommitted(d));
  if (awake.length > 0 && Math.random() < 0.65) {
    say(pick(awake), "watcha pointing at?", 1800, now);
  }
}

function triggerNextEvent(now) {
  if (
    state.ball.active ||
    state.frisbee.active ||
    (state.rabbit.active && state.rabbit.phase === "fleeing")
  ) {
    return;
  }

  // Weight playing with each other (tag: 5) noticeably higher than toys (ball: 1, frisbee: 1).
  const choices = [];
  const awakeCount = state.dogs.filter((d) => !isBedCommitted(d)).length;
  if (awakeCount >= 2) {
    for (let i = 0; i < 5; i += 1) choices.push("tag");
  }
  if (!state.bed.active) {
    choices.push("bed", "bed");
  }
  if (!state.rabbit.active) {
    choices.push("rabbit", "rabbit");
  }
  if (now - state.mouseLastMoved < 10000) {
    choices.push("mouse", "mouse");
  }
  choices.push("ball", "frisbee");

  const next = pick(choices);
  if (next === "ball") spawnBall(now);
  else if (next === "frisbee") spawnFrisbee(now);
  else if (next === "rabbit") {
    if (!spawnRabbit(now) && !startTag(now)) state.mode = "idle";
  } else if (next === "bed") {
    if (!spawnBed(now) && !startTag(now)) state.mode = "idle";
  } else if (next === "tag") {
    if (!startTag(now)) state.mode = "idle";
  } else if (next === "mouse") {
    startMouseChase(now);
  }

  state.nextEventAt = now + rand(6500, 11500);
}

function updateBed(now) {
  const b = state.bed;
  if (!b.active || !b.el) return;
  b.el.style.transform = `translate3d(${b.x.toFixed(1)}px, ${b.y.toFixed(1)}px, 0)`;

  if (!b.occupant) {
    if ((b.vacatedAt && now - b.vacatedAt > 1600) || now >= b.expiresAt) {
      b.active = false;
      b.el.classList.remove("prop-visible");
    }
  } else if (now >= b.expiresAt && !b.occupant.inBed) {
    b.occupant = null;
    b.active = false;
    b.el.classList.remove("prop-visible");
  }
}

function updateBall(dt, now) {
  const b = state.ball;
  if (!b.active || !b.el) return;
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const floorY = vh - b.h - 24;

  if (b.holder) {
    b.x = b.holder.x + (b.holder.facing > 0 ? b.holder.w * 0.72 : -b.w * 0.4);
    b.y = b.holder.y + b.holder.h * 0.52;
    if (now >= b.holdUntil) {
      const dir = b.holder.facing || (Math.random() < 0.5 ? 1 : -1);
      b.vx = dir * rand(280, 420);
      b.vy = -rand(260, 400);
      b.holder = null;
    }
  } else {
    b.vy += 680 * dt;
    b.x += b.vx * dt;
    b.y += b.vy * dt;

    if (b.y >= floorY) {
      b.y = floorY;
      b.vy = -Math.abs(b.vy) * 0.76;
      b.vx *= 0.94;
      if (Math.abs(b.vy) < 55) b.vy = -120;
    }
    if (b.y < 70) {
      b.y = 70;
      b.vy = Math.abs(b.vy) * 0.7;
    }

    for (const dog of state.dogs) {
      if (isBedCommitted(dog)) continue;
      const dcx = dog.x + dog.w / 2;
      const dcy = dog.y + dog.h / 2;
      if (dist(dcx, dcy, b.x + b.w / 2, b.y + b.h / 2) < 44 && Math.random() < 0.45) {
        if (Math.random() < 0.35) {
          b.holder = dog;
          b.holdUntil = now + rand(450, 950);
        } else {
          const throwDir = Math.random() < 0.5 ? 1 : -1;
          b.vx = throwDir * rand(300, 430);
          b.vy = -rand(280, 420);
        }
        if (Math.random() < 0.45) say(dog, "boing! ball!", 1500, now);
        break;
      }
    }
  }

  if (b.x < -70 || b.x > vw + 70 || now > state.modeUntil + 5000) {
    b.active = false;
    b.holder = null;
    b.el.classList.remove("prop-visible");
    if (state.mode === "ball") state.mode = "idle";
    return;
  }

  b.el.style.transform = `translate3d(${b.x.toFixed(1)}px, ${b.y.toFixed(1)}px, 0)`;
}

function updateFrisbee(dt, now) {
  const f = state.frisbee;
  if (!f.active || !f.el) return;
  const vw = window.innerWidth;
  const vh = window.innerHeight;

  if (f.holder) {
    f.x = f.holder.x + (f.holder.facing > 0 ? f.holder.w * 0.65 : -f.w * 0.5);
    f.y = f.holder.y + f.holder.h * 0.46;
    if (now >= f.holdUntil) {
      const others = state.dogs.filter((d) => d !== f.holder && !isBedCommitted(d));
      const target = others.length > 0 ? pick(others) : null;
      if (target) {
        const angle = Math.atan2(target.y - f.y, target.x - f.x);
        const spd = rand(300, 400);
        f.vx = Math.cos(angle) * spd;
        f.vy = Math.sin(angle) * spd;
      } else {
        f.vx = (f.holder.facing || 1) * 340;
        f.vy = rand(-50, 50);
      }
      f.holder = null;
    }
  } else {
    f.x += f.vx * dt;
    f.y = clamp(f.y + f.vy * dt, 90, Math.max(120, vh - 80));

    for (const dog of state.dogs) {
      if (isBedCommitted(dog)) continue;
      const dcx = dog.x + dog.w / 2;
      const dcy = dog.y + dog.h / 2;
      if (dist(dcx, dcy, f.x + f.w / 2, f.y + f.h / 2) < 46 && now > f.holdUntil + 650) {
        f.holder = dog;
        f.holdUntil = now + rand(400, 850);
        if (Math.random() < 0.5) say(dog, "caught it!", 1400, now);
        break;
      }
    }
  }

  if (f.x < -85 || f.x > vw + 85 || now > state.modeUntil + 4000) {
    f.active = false;
    f.holder = null;
    f.el.classList.remove("prop-visible");
    if (state.mode === "frisbee") state.mode = "idle";
    return;
  }

  f.el.style.transform = `translate3d(${f.x.toFixed(1)}px, ${f.y.toFixed(1)}px, 0)`;
}

function updateRabbit(dt, now) {
  const r = state.rabbit;
  if (!r.active || !r.el) return;
  const vw = window.innerWidth;
  const vh = window.innerHeight;

  if (r.phase === "sneaking") {
    const dxPeek = r.peekX - r.x;
    if (Math.abs(dxPeek) > 10) {
      r.vx = Math.sign(dxPeek) * 72;
      r.x += r.vx * dt;
      r.y = clamp(r.y + r.vy * dt, 90, Math.max(95, vh - 105));
      r.facing = r.vx >= 0 ? 1 : -1;
    } else {
      r.vx = 0;
      r.vy = 0;
      if (Math.random() < 0.015) r.facing *= -1;
    }

    r.el.style.transform = `translate3d(${r.x.toFixed(1)}px, ${r.y.toFixed(1)}px, 0)`;
    if (r.flipEl) r.flipEl.style.transform = `scaleX(${r.facing})`;

    const visibleOnScreen = r.x > 16 && r.x < vw - r.w - 16;
    if (visibleOnScreen) {
      const rcx = r.x + r.w / 2;
      const rcy = r.y + r.h / 2;
      let spotter = null;
      for (const dog of state.dogs) {
        if (isBedCommitted(dog)) continue;
        const dcx = dog.x + dog.w / 2;
        const dcy = dog.y + dog.h / 2;
        const d = dist(dcx, dcy, rcx, rcy);
        const facingRabbit = (dog.facing > 0 && rcx >= dcx - 28) || (dog.facing < 0 && rcx <= dcx + 28);
        if (d < 220 || (facingRabbit && d < 390) || now >= r.maxSneakNoticeAt) {
          spotter = dog;
          break;
        }
      }
      if (spotter) {
        triggerRabbitChase(spotter, now);
      }
    }
    return;
  }

  // Fleeing phase: boost away whenever any dog closes in so they never catch it
  let evadeBoost = 1;
  for (const dog of state.dogs) {
    if (isBedCommitted(dog)) continue;
    const d = dist(dog.x + dog.w / 2, dog.y + dog.h / 2, r.x + r.w / 2, r.y + r.h / 2);
    if (d < 165) {
      evadeBoost = 1.4;
      if (r.x > 120 && r.x < vw - 160 && Math.abs(r.x - dog.x) < 120) {
        r.vx = (r.x >= dog.x ? 1 : -1) * Math.max(Math.abs(r.vx), 410);
      }
    }
  }

  r.x += r.vx * evadeBoost * dt;
  r.y += r.vy * dt;

  if (r.y < 75) {
    r.y = 75;
    r.vy = Math.abs(r.vy) + 30;
  } else if (r.y > vh - r.h - 40) {
    r.y = vh - r.h - 40;
    r.vy = -(Math.abs(r.vy) + 30);
  }

  r.facing = r.vx >= 0 ? 1 : -1;

  if (r.x < -r.w - 30 || r.x > vw + 30) {
    r.active = false;
    r.phase = "sneaking";
    r.el.classList.remove("prop-visible", "is-sneaking");
    if (state.mode === "rabbit") {
      state.mode = "idle";
      state.nextEventAt = now + rand(2200, 4200);
    }
    return;
  }

  r.el.style.transform = `translate3d(${r.x.toFixed(1)}px, ${r.y.toFixed(1)}px, 0)`;
  if (r.flipEl) r.flipEl.style.transform = `scaleX(${r.facing})`;
}

function findNearestTreat(dog) {
  if (state.treats.length === 0) return null;
  const dcx = dog.x + dog.w / 2;
  const dcy = dog.y + dog.h / 2;
  let best = null;
  let bestD = Infinity;
  for (const treat of state.treats) {
    const d = dist(dcx, dcy, treat.x, treat.y);
    if (d < bestD) {
      bestD = d;
      best = treat;
    }
  }
  return { treat: best, distance: bestD };
}

function updateDogs(dt, now) {
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const rabbitFleeing = state.rabbit.active && state.rabbit.phase === "fleeing";

  if (state.mode !== "idle" && now > state.modeUntil && !state.ball.active && !state.frisbee.active && !rabbitFleeing) {
    state.mode = "idle";
  }

  for (const dog of state.dogs) {
    if (dog.speechEl && dog.bubbleHideAt && now > dog.bubbleHideAt) {
      dog.speechEl.classList.remove("is-visible");
      dog.bubbleHideAt = 0;
    }

    // 1. Resting / walking to Dog Bed
    if (state.bed.active && state.bed.occupant === dog) {
      const bedCenterX = state.bed.x + state.bed.w / 2 - dog.w / 2;
      const bedCenterY = state.bed.y + state.bed.h / 2 - dog.h / 2 - 8;

      if (!dog.inBed) {
        const dx = bedCenterX - dog.x;
        const dy = bedCenterY - dog.y;
        const d = Math.hypot(dx, dy);
        if (d < 10) {
          dog.x = bedCenterX;
          dog.y = bedCenterY;
          dog.inBed = true;
          dog.walking = false;
          dog.running = false;
          const napDuration = rand(9500, 15500);
          dog.bedUntil = now + napDuration;
          state.bed.expiresAt = Math.max(state.bed.expiresAt, dog.bedUntil + 1800);
          dog.el.classList.add("is-resting");
          say(dog, pick(NAP_LINES[dog.id] || SHARED_LINES), 2200, now);
        } else {
          const walkSpeed = dog.kind === "chihuahua" ? 86 : 94;
          const step = Math.min(d, walkSpeed * dt);
          dog.x += (dx / d) * step;
          dog.y += (dy / d) * step;
          if (Math.abs(dx) > 4) dog.facing = dx >= 0 ? 1 : -1;
          dog.walking = true;
          dog.running = false;
        }
      } else {
        dog.x = bedCenterX;
        dog.y = bedCenterY;
        dog.walking = false;
        dog.running = false;
        if (now >= dog.bedUntil) {
          wakeDogFromBed(dog, now);
          dog.pauseUntil = now + 700;
          say(dog, "*big stretch!*", 1500, now);
        }
      }

      dog.el.classList.toggle("is-walking", dog.walking);
      dog.el.classList.toggle("is-running", dog.running);
      dog.el.style.transform = `translate3d(${dog.x.toFixed(1)}px, ${dog.y.toFixed(1)}px, 0)`;
      if (dog.flipEl) dog.flipEl.style.transform = `scaleX(${dog.facing})`;
      continue;
    }

    let speed = dog.kind === "chihuahua" ? 80 : 88;
    let shouldRun = false;

    // 2. Priority target selection for awake dogs
    if (rabbitFleeing) {
      dog.tx = clamp(state.rabbit.x + (state.rabbit.facing > 0 ? -24 : 24), 10, vw - dog.w - 10);
      dog.ty = clamp(state.rabbit.y - 10, 80, vh - dog.h - 20);
      speed = dog.kind === "chihuahua" ? 210 : 245;
      shouldRun = true;
      dog.pauseUntil = 0;

      if (dog.id === "red-sable" && now >= dog.nextBarkAt) {
        say(dog, pick(RABBIT_BARKS), 1100, now);
        dog.nextBarkAt = now + rand(1100, 1800);
      }
    } else if (state.ball.active && state.ball.holder !== dog) {
      dog.tx = clamp(state.ball.x - dog.w * 0.4, 10, vw - dog.w - 10);
      dog.ty = clamp(state.ball.y - dog.h * 0.4, 80, vh - dog.h - 20);
      speed = dog.kind === "chihuahua" ? 195 : 225;
      shouldRun = true;
      dog.pauseUntil = 0;
    } else if (state.frisbee.active && state.frisbee.holder !== dog) {
      dog.tx = clamp(state.frisbee.x - dog.w * 0.35, 10, vw - dog.w - 10);
      dog.ty = clamp(state.frisbee.y - dog.h * 0.4, 80, vh - dog.h - 20);
      speed = dog.kind === "chihuahua" ? 190 : 220;
      shouldRun = true;
      dog.pauseUntil = 0;
    } else if (state.treats.length > 0 && now >= dog.pauseUntil) {
      const found = findNearestTreat(dog);
      if (found) {
        if (found.distance < 34) {
          removeTreat(found.treat);
          say(dog, pick(TREAT_LINES[dog.id] || SHARED_LINES), 1900, now);
          dog.pauseUntil = now + 450;
          dog.walking = false;
          dog.running = false;
        } else {
          dog.tx = clamp(found.treat.x - dog.w / 2, 10, vw - dog.w - 10);
          dog.ty = clamp(found.treat.y - dog.h * 0.65, 80, vh - dog.h - 20);
          speed = dog.kind === "chihuahua" ? 190 : 215;
          shouldRun = true;
        }
      }
    } else if (state.mode === "tag" && state.dogs.length >= 2) {
      if (dog === state.tagChaser && state.tagTarget && !isBedCommitted(state.tagTarget)) {
        dog.tx = state.tagTarget.x;
        dog.ty = state.tagTarget.y;
        speed = dog.kind === "chihuahua" ? 185 : 205;
        shouldRun = true;
        dog.pauseUntil = 0;
        if (dist(dog.x, dog.y, state.tagTarget.x, state.tagTarget.y) < 42) {
          const prevTarget = state.tagTarget;
          state.tagTarget = state.tagChaser;
          state.tagChaser = prevTarget;
          say(state.tagChaser, "haha gotcha!", 1500, now);
        }
      } else {
        if (dist(dog.x, dog.y, dog.tx, dog.ty) < 28) {
          const t = randomRoamTarget(dog);
          dog.tx = t.x;
          dog.ty = t.y;
        }
        speed = dog.kind === "chihuahua" ? 180 : 198;
        shouldRun = true;
        dog.pauseUntil = 0;
      }
    } else if (state.mode === "mouse" && now - state.mouseLastMoved < 9000) {
      const angle = (state.dogs.indexOf(dog) * 2.1) + (now * 0.0005);
      const offsetR = 38 + state.dogs.indexOf(dog) * 18;
      dog.tx = clamp(state.mouseX - dog.w / 2 + Math.cos(angle) * offsetR, 12, vw - dog.w - 12);
      dog.ty = clamp(state.mouseY - dog.h / 2 + Math.sin(angle) * offsetR, 82, vh - dog.h - 20);
      const d = dist(dog.x, dog.y, dog.tx, dog.ty);
      if (d > 26) {
        speed = d > 170 ? 190 : 120;
        shouldRun = d > 170;
        dog.pauseUntil = 0;
      }
    }

    if (now < dog.pauseUntil) {
      dog.walking = false;
      dog.running = false;
    } else {
      const dx = dog.tx - dog.x;
      const dy = dog.ty - dog.y;
      const d = Math.hypot(dx, dy);

      if (d < 10) {
        if (state.mode === "idle" && state.treats.length === 0) {
          dog.pauseUntil = now + rand(1500, 4200);
          const nextT = randomRoamTarget(dog);
          dog.tx = nextT.x;
          dog.ty = nextT.y;
          if (Math.random() < 0.65 && (!dog.bubbleHideAt || now > dog.bubbleHideAt)) {
            sayRandomLine(dog, now);
          }
        }
        dog.walking = false;
        dog.running = false;
      } else {
        const step = Math.min(d, speed * dt);
        dog.x += (dx / d) * step;
        dog.y += (dy / d) * step;
        if (Math.abs(dx) > 4) dog.facing = dx >= 0 ? 1 : -1;
        dog.walking = !shouldRun;
        dog.running = shouldRun;
      }
    }

    if (state.mode === "idle" && now >= dog.nextSniffAt && Math.random() < 0.015) {
      dog.pauseUntil = now + rand(900, 2000);
      dog.nextSniffAt = now + rand(4500, 9000);
    }

    dog.el.classList.toggle("is-walking", dog.walking);
    dog.el.classList.toggle("is-running", dog.running);
    dog.el.style.transform = `translate3d(${dog.x.toFixed(1)}px, ${dog.y.toFixed(1)}px, 0)`;
    if (dog.flipEl) {
      dog.flipEl.style.transform = `scaleX(${dog.facing})`;
    }
  }
}

function tick(now) {
  if (!state.active) return;
  const dt = Math.min(0.05, Math.max(0.001, (now - state.lastTime) / 1000));
  state.lastTime = now;

  if (now >= state.nextEventAt) {
    triggerNextEvent(now);
  }

  updateBed(now);
  updateBall(dt, now);
  updateFrisbee(dt, now);
  updateRabbit(dt, now);
  updateDogs(dt, now);

  state.rafId = requestAnimationFrame(tick);
}

function start() {
  if (state.active) return;
  setupEntities();
  if (state.dogs.length === 0) return;

  state.active = true;
  state.mode = "idle";
  state.lastTime = performance.now();
  state.nextEventAt = state.lastTime + 1800;

  if (!state.pointerBound) {
    window.addEventListener("pointermove", onPointerMove, { passive: true });
    state.pointerBound = true;
  }
  if (!state.clickBound) {
    document.addEventListener("click", onBackgroundClick);
    state.clickBound = true;
  }

  state.rafId = requestAnimationFrame(tick);
}

export function stopCorgiPark() {
  state.active = false;
  if (state.rafId !== null) {
    cancelAnimationFrame(state.rafId);
    state.rafId = null;
  }
  if (state.pointerBound) {
    window.removeEventListener("pointermove", onPointerMove);
    state.pointerBound = false;
  }
  if (state.clickBound) {
    document.removeEventListener("click", onBackgroundClick);
    state.clickBound = false;
  }
  for (const dog of state.dogs) {
    dog.inBed = false;
    dog.bedUntil = 0;
    dog.el.classList.remove("is-resting", "is-walking", "is-running");
  }
  if (state.bed.el) {
    state.bed.active = false;
    state.bed.occupant = null;
    state.bed.el.classList.remove("prop-visible");
  }
  if (state.rabbit.el) {
    state.rabbit.active = false;
    state.rabbit.phase = "sneaking";
    state.rabbit.el.classList.remove("prop-visible", "is-sneaking");
  }
  clearTreats();
  state.dogs = [];
}

export function syncCorgiPark() {
  const theme = document.documentElement.dataset.theme;
  if (theme === "corgi") {
    if (!state.active) {
      start();
    } else {
      const currentFirst = document.querySelector("[data-wander-dog]");
      if (!currentFirst || !state.dogs[0] || currentFirst !== state.dogs[0].el) {
        stopCorgiPark();
        start();
      }
    }
  } else if (state.active) {
    stopCorgiPark();
  }
}
