/*
 * Cursor-driven WebGL2 Navier-Stokes fluid typography module.
 * Exposes window.FluidTypography.mount(element, options) -> { update, reset, dispose }.
 * Element-scoped: no global document queries, no page-level CSS rules.
 */
(function (global) {
  "use strict";

  const MAX_SEG = 32;

  /* ---------- shaders (preserved from fluid-typography.html) ---------- */
  const VERT = `#version 300 es
in vec2 p; out vec2 uv;
void main(){ uv = p*.5+.5; gl_Position = vec4(p,0,1); }`;

  const HEAD = `#version 300 es
precision highp float; precision highp sampler2D;
in vec2 uv; out vec4 o;
uniform vec2 texel, size; uniform float dt;
#define L(t) texture(t, uv - vec2(texel.x,0))
#define R(t) texture(t, uv + vec2(texel.x,0))
#define B(t) texture(t, uv - vec2(0,texel.y))
#define T(t) texture(t, uv + vec2(0,texel.y))
`;

  const FRAG = {
    // Capsule-shaped forcing: a narrow band around each recorded path segment.
    // The strongest segment wins, so overlapping joints never form hot spots.
    inject: `uniform sampler2D vel; uniform int count; uniform float radius;
  uniform vec4 seg[${MAX_SEG}]; uniform vec3 push[${MAX_SEG}];
  void main(){
    vec2 p = uv*size, sum = vec2(0); float total = 0., peak = 0.;
    for(int i=0;i<count;i++){
      vec2 a = seg[i].xy*size, ab = seg[i].zw*size - a;
      float h = clamp(dot(p-a,ab)/max(dot(ab,ab),.001),0.,1.);
      vec2 d = p-a-ab*h;
      float w = exp(-dot(d,d)/(radius*radius)) * push[i].z;
      sum += push[i].xy*w; total += w; peak = max(peak,w);
    }
    vec2 v = texture(vel,uv).xy;
    if(total > 1e-5) v = mix(v, sum/total, peak * min(1., dt*24.));
    o = vec4(v,0,1);
  }`,
    curl: `uniform sampler2D vel;
  void main(){ o = vec4(.5*(R(vel).y - L(vel).y - T(vel).x + B(vel).x),0,0,1); }`,
    vorticity: `uniform sampler2D vel, curl; uniform float swirl;
  void main(){
    float c = texture(curl,uv).x;
    vec2 n = .5*vec2(abs(R(curl).x)-abs(L(curl).x), abs(T(curl).x)-abs(B(curl).x));
    n /= length(n)+1e-4;
    o = vec4(texture(vel,uv).xy + swirl*c*vec2(n.y,-n.x)*dt, 0,1);
  }`,
    divergence: `uniform sampler2D vel;
  void main(){ o = vec4(.5*(R(vel).x - L(vel).x + T(vel).y - B(vel).y),0,0,1); }`,
    fade: `uniform sampler2D src;
  void main(){ o = texture(src,uv)*.8; }`,
    pressure: `uniform sampler2D prs, div;
  void main(){ o = vec4(.25*(L(prs).x+R(prs).x+B(prs).x+T(prs).x - texture(div,uv).x),0,0,1); }`,
    project: `uniform sampler2D prs, vel;
  void main(){ o = vec4(texture(vel,uv).xy - .5*vec2(R(prs).x-L(prs).x, T(prs).x-B(prs).x),0,1); }`,
    advect: `uniform sampler2D vel; uniform float decay;
  void main(){
    vec2 from = uv - texture(vel,uv).xy*dt/size;
    vec2 edge = smoothstep(vec2(0),texel*4.,uv) * smoothstep(vec2(0),texel*4.,1.-uv);
    o = vec4(texture(vel,from).xy * exp(-decay*dt) * edge.x*edge.y, 0,1);
  }`,
    // The offset field says where each pixel's ink came from. It is carried by the
    // current, so letters stretch and fold, then relaxes back to zero.
    carry: `uniform sampler2D vel, off; uniform float recovery, limit;
  void main(){
    vec2 move = texture(vel,uv).xy*dt;
    vec2 d = texture(off, uv - move/size).xy - move;
    d *= exp(-recovery*dt);
    float len = length(d);
    if(len > limit*.6) d *= (limit*.6 + limit*.4*tanh((len-limit*.6)/(limit*.4)))/len;
    o = vec4(d,0,1);
  }`,
    display: `uniform sampler2D ink, off;
  uniform vec3 textColor, highlightColor;
  void main(){
    vec2 d = texture(off,uv).xy;
    float a = texture(ink, uv + d/size).a;
    vec3 color = mix(textColor, highlightColor, smoothstep(3.,30.,length(d)));
    o = vec4(color*a, a);
  }`,
  };

  function parseColorToVec3(input, fallback) {
    if (!input || typeof input !== "string") return fallback;
    const s = input.trim();
    if (s.startsWith("#")) {
      let hex = s.slice(1);
      if (hex.length === 3) {
        hex = hex[0] + hex[0] + hex[1] + hex[1] + hex[2] + hex[2];
      }
      if (hex.length === 6) {
        const n = parseInt(hex, 16);
        if (!Number.isNaN(n)) {
          return [((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255];
        }
      }
    }
    const rgb = s.match(/rgba?\((\d+),\s*(\d+),\s*(\d+)/i);
    if (rgb) {
      return [
        Math.min(255, Number(rgb[1])) / 255,
        Math.min(255, Number(rgb[2])) / 255,
        Math.min(255, Number(rgb[3])) / 255,
      ];
    }
    return fallback;
  }

  function mount(hostEl, initialOptions) {
    if (!hostEl) return { update: function () {}, reset: function () {}, dispose: function () {} };

    const opts = Object.assign(
      {
        paragraphs: [],
        fontFamily: 'Inter, system-ui, sans-serif',
        fontSize: 15.5,
        fontWeight: 400,
        lineHeight: 1.62,
        paragraphSpacing: 1.15, // em
        textColor: "#A6AEBA",
        highlightColor: "#22D3EE",
        padX: 0,
        padY: 0,
        onResize: null,
        onWheel: null,
        onFallback: null,
      },
      initialOptions || {}
    );

    const coarse =
      typeof global.matchMedia === "function" &&
      global.matchMedia("(pointer: coarse)").matches;
    const CFG = {
      cell: coarse ? 6 : 4,
      radius: coarse ? 17 : 20,
      maxSpeed: 520,
      velocityDecay: 2.4,
      textRecovery: 1.15,
      maxOffset: 46,
      swirl: 9,
      pressureSteps: coarse ? 12 : 22,
      trailLife: 0.3,
    };

    let disposed = false;
    let glActive = false;
    let frame = 0;
    let previous = 0;
    let lastInput = 0;
    let isVisible = true;
    let isTabVisible = typeof document === "undefined" ? true : !document.hidden;
    let currentWidth = 0;
    let currentHeight = 0;

    // Clear host and build scoped DOM inside hostEl
    hostEl.innerHTML = "";
    hostEl.style.position = "relative";
    hostEl.style.width = "100%";
    hostEl.style.overflow = "visible";
    hostEl.style.touchAction = "pan-y";
    hostEl.style.userSelect = "none";
    hostEl.style.webkitUserSelect = "none";
    hostEl.style.boxSizing = "border-box";
    hostEl.style.background = "transparent";

    const stage = document.createElement("div");
    stage.style.position = "relative";
    stage.style.width = "100%";
    stage.style.boxSizing = "border-box";
    stage.style.touchAction = "pan-y";
    stage.style.padding = `${opts.padY}px ${opts.padX}px`;

    const textEl = document.createElement("div");
    textEl.style.position = "relative";
    textEl.style.zIndex = "1";
    textEl.style.margin = "0";
    textEl.style.padding = "0";
    textEl.style.pointerEvents = "none";

    const canvas = document.createElement("canvas");
    canvas.setAttribute("aria-hidden", "true");
    canvas.style.position = "absolute";
    canvas.style.inset = "0";
    canvas.style.width = "100%";
    canvas.style.height = "100%";
    canvas.style.display = "block";
    canvas.style.pointerEvents = "none";
    canvas.style.zIndex = "2";

    stage.appendChild(textEl);
    stage.appendChild(canvas);
    hostEl.appendChild(stage);

    function applyTextStyles() {
      textEl.style.fontFamily = opts.fontFamily;
      textEl.style.fontSize = `${opts.fontSize}px`;
      textEl.style.fontWeight = String(opts.fontWeight || 400);
      textEl.style.lineHeight = String(opts.lineHeight);
      textEl.style.color = glActive ? "transparent" : opts.textColor;
      stage.style.padding = `${opts.padY}px ${opts.padX}px`;
    }

    function renderParagraphDOM() {
      textEl.innerHTML = "";
      const list = Array.isArray(opts.paragraphs) ? opts.paragraphs : [];
      list.forEach((content, idx) => {
        const p = document.createElement("p");
        p.textContent = String(content);
        p.style.margin = idx === 0 ? "0" : `${opts.paragraphSpacing}em 0 0 0`;
        p.style.padding = "0";
        textEl.appendChild(p);
      });
      applyTextStyles();
    }

    function reportHeight() {
      if (disposed) return;
      const h = Math.ceil(stage.getBoundingClientRect().height);
      if (h > 0 && typeof opts.onResize === "function") {
        opts.onResize(h);
      }
    }

    renderParagraphDOM();

    const prefersReduced =
      typeof global.matchMedia === "function" &&
      global.matchMedia("(prefers-reduced-motion: reduce)").matches;

    const triggerFallback = (reason) => {
      glActive = false;
      canvas.hidden = true;
      textEl.style.color = opts.textColor;
      if (typeof opts.onFallback === "function") {
        opts.onFallback(reason);
      }
    };

    const gl = prefersReduced
      ? null
      : canvas.getContext("webgl2", {
          antialias: false,
          premultipliedAlpha: true,
          alpha: true,
        });

    if (prefersReduced || !gl || !gl.getExtension("EXT_color_buffer_float")) {
      triggerFallback(
        prefersReduced ? "reduced-motion" : "webgl2-or-float-unavailable"
      );
      reportHeight();

      const roFallback = new ResizeObserver(() => reportHeight());
      roFallback.observe(stage);
      const onFontsFallback = () => reportHeight();
      if (document.fonts && document.fonts.ready) {
        document.fonts.ready.then(() => {
          if (!disposed) onFontsFallback();
        });
      }

      return {
        update(next) {
          if (disposed || !next) return;
          Object.assign(opts, next);
          renderParagraphDOM();
          reportHeight();
        },
        reset() {},
        dispose() {
          disposed = true;
          roFallback.disconnect();
          hostEl.innerHTML = "";
        },
      };
    }

    let textColorVec = parseColorToVec3(opts.textColor, [0.65, 0.68, 0.73]);
    let highlightColorVec = parseColorToVec3(opts.highlightColor, [0.133, 0.827, 0.933]);

    const createdPrograms = [];
    const createdShaders = [];
    const createdBuffers = [];
    const createdTextures = [];
    const createdFramebuffers = [];

    function compileProgram(body) {
      const p = gl.createProgram();
      createdPrograms.push(p);
      for (const [type, src] of [
        [gl.VERTEX_SHADER, VERT],
        [gl.FRAGMENT_SHADER, HEAD + body],
      ]) {
        const s = gl.createShader(type);
        createdShaders.push(s);
        gl.shaderSource(s, src);
        gl.compileShader(s);
        if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) {
          throw new Error(gl.getShaderInfoLog(s) || "Shader compile error");
        }
        gl.attachShader(p, s);
      }
      gl.bindAttribLocation(p, 0, "p");
      gl.linkProgram(p);
      if (!gl.getProgramParameter(p, gl.LINK_STATUS)) {
        throw new Error(gl.getProgramInfoLog(p) || "Program link error");
      }
      const cache = {};
      return {
        p,
        loc: (n) => (n in cache ? cache[n] : (cache[n] = gl.getUniformLocation(p, n))),
      };
    }

    function createTex() {
      const t = gl.createTexture();
      createdTextures.push(t);
      gl.bindTexture(gl.TEXTURE_2D, t);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      return t;
    }

    function createTarget(w, h) {
      const tex = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, tex);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, w, h, 0, gl.RGBA, gl.HALF_FLOAT, null);
      const fbo = gl.createFramebuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, tex, 0);
      createdTextures.push(tex);
      createdFramebuffers.push(fbo);
      return { tex, fbo };
    }

    const createPair = (w, h) => ({
      a: createTarget(w, h),
      b: createTarget(w, h),
      swap() {
        const tmp = this.a;
        this.a = this.b;
        this.b = tmp;
      },
    });

    /* ---------- text rendering: copy the browser's own layout ---------- */
    const textCanvas = document.createElement("canvas");
    const textTex = createTex();

    function renderTextTexture(w, h, dpr) {
      if (w < 2 || h < 2) return;
      const x = textCanvas.getContext("2d");
      textCanvas.width = Math.max(1, Math.round(w * dpr));
      textCanvas.height = Math.max(1, Math.round(h * dpr));
      x.setTransform(dpr, 0, 0, dpr, 0, 0);
      x.clearRect(0, 0, w, h);

      const style = getComputedStyle(textEl);
      const box = stage.getBoundingClientRect();
      const range = document.createRange();
      x.font = `${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;
      x.fillStyle = "#fff";
      const m = x.measureText("Hg");
      const ascent = m.fontBoundingBoxAscent || parseFloat(style.fontSize) * 0.8;

      const ps = textEl.querySelectorAll("p");
      for (let i = 0; i < ps.length; i++) {
        const node = ps[i].firstChild;
        if (!node || !node.textContent) continue;
        const matches = node.textContent.matchAll(/\S+/g);
        for (const word of matches) {
          range.setStart(node, word.index);
          range.setEnd(node, word.index + word[0].length);
          const r = range.getBoundingClientRect();
          x.fillText(word[0], r.left - box.left, r.top - box.top + ascent);
        }
      }

      gl.bindTexture(gl.TEXTURE_2D, textTex);
      gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, textCanvas);
    }

    /* ---------- fluid simulation ---------- */
    let programs;
    let quadBuffer;
    let segData;
    let pushData;
    let targets = [];
    let vel, off, prs, curl, div;
    let gw = 2;
    let gh = 2;
    let simSize = [2, 2];

    try {
      programs = {};
      for (const name in FRAG) {
        programs[name] = compileProgram(FRAG[name]);
      }
      quadBuffer = gl.createBuffer();
      createdBuffers.push(quadBuffer);
      gl.bindBuffer(gl.ARRAY_BUFFER, quadBuffer);
      gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
      gl.enableVertexAttribArray(0);
      gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
      segData = new Float32Array(MAX_SEG * 4);
      pushData = new Float32Array(MAX_SEG * 3);
    } catch (err) {
      triggerFallback("shader-init-failed");
      reportHeight();
      return {
        update(next) {
          if (disposed || !next) return;
          Object.assign(opts, next);
          renderParagraphDOM();
          reportHeight();
        },
        reset() {},
        dispose() {
          disposed = true;
          hostEl.innerHTML = "";
        },
      };
    }

    function deleteTargets() {
      for (const t of targets) {
        gl.deleteTexture(t.tex);
        gl.deleteFramebuffer(t.fbo);
      }
      targets = [];
    }

    function resizeSim(w, h) {
      deleteTargets();
      simSize = [w, h];
      const scale = Math.max(CFG.cell, Math.max(w, h) / 384);
      gw = Math.max(2, Math.round(w / scale));
      gh = Math.max(2, Math.round(h / scale));
      vel = createPair(gw, gh);
      off = createPair(gw, gh);
      prs = createPair(gw, gh);
      curl = createTarget(gw, gh);
      div = createTarget(gw, gh);
      targets = [vel.a, vel.b, off.a, off.b, prs.a, prs.b, curl, div];
    }

    function clearSim() {
      gl.clearColor(0, 0, 0, 0);
      for (const t of targets) {
        gl.bindFramebuffer(gl.FRAMEBUFFER, t.fbo);
        gl.clear(gl.COLOR_BUFFER_BIT);
      }
    }

    function pass(name, out, textures, floats, dt) {
      const pr = programs[name];
      gl.useProgram(pr.p);
      let idx = 0;
      for (const key in textures) {
        gl.activeTexture(gl.TEXTURE0 + idx);
        gl.bindTexture(gl.TEXTURE_2D, textures[key]);
        gl.uniform1i(pr.loc(key), idx);
        idx++;
      }
      gl.activeTexture(gl.TEXTURE0);
      gl.uniform2f(pr.loc("texel"), 1 / gw, 1 / gh);
      gl.uniform2f(pr.loc("size"), simSize[0], simSize[1]);
      gl.uniform1f(pr.loc("dt"), dt || 0);
      if (floats) {
        for (const key in floats) {
          gl.uniform1f(pr.loc(key), floats[key]);
        }
      }
      gl.bindFramebuffer(gl.FRAMEBUFFER, out ? out.fbo : null);
      gl.viewport(0, 0, out ? gw : canvas.width, out ? gh : canvas.height);
      gl.drawArrays(gl.TRIANGLES, 0, 3);
    }

    function drawFrame() {
      const pr = programs.display;
      gl.useProgram(pr.p);
      gl.uniform3f(pr.loc("textColor"), textColorVec[0], textColorVec[1], textColorVec[2]);
      gl.uniform3f(
        pr.loc("highlightColor"),
        highlightColorVec[0],
        highlightColorVec[1],
        highlightColorVec[2]
      );
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.viewport(0, 0, canvas.width, canvas.height);
      gl.clearColor(0, 0, 0, 0);
      gl.clear(gl.COLOR_BUFFER_BIT);
      pass("display", null, { ink: textTex, off: off.a.tex }, null, 0);
    }

    function inject(history, now, dt) {
      if (!history.length) return;
      for (let i = 0; i < history.length; i++) {
        const s = history[i];
        const strength = CFG.maxSpeed * (1 - Math.exp(-s.speed / 900));
        const influence = Math.exp(-(now - s.time) / 100);
        segData.set([s.x0, s.y0, s.x1, s.y1], i * 4);
        pushData.set([s.dirX * strength, s.dirY * strength, influence], i * 3);
      }
      const pr = programs.inject;
      gl.useProgram(pr.p);
      gl.uniform4fv(pr.loc("seg"), segData);
      gl.uniform3fv(pr.loc("push"), pushData);
      gl.uniform1i(pr.loc("count"), history.length);
      pass("inject", vel.b, { vel: vel.a.tex }, { radius: CFG.radius }, dt);
      vel.swap();
    }

    function stepSim(history, now, dt) {
      inject(history, now, dt);
      pass("curl", curl, { vel: vel.a.tex });
      pass("vorticity", vel.b, { vel: vel.a.tex, curl: curl.tex }, { swirl: CFG.swirl }, dt);
      vel.swap();
      pass("divergence", div, { vel: vel.a.tex });
      pass("fade", prs.b, { src: prs.a.tex });
      prs.swap();
      for (let i = 0; i < CFG.pressureSteps; i++) {
        pass("pressure", prs.b, { prs: prs.a.tex, div: div.tex });
        prs.swap();
      }
      pass("project", vel.b, { prs: prs.a.tex, vel: vel.a.tex });
      vel.swap();
      pass("advect", vel.b, { vel: vel.a.tex }, { decay: CFG.velocityDecay }, dt);
      vel.swap();
      pass(
        "carry",
        off.b,
        { vel: vel.a.tex, off: off.a.tex },
        { recovery: CFG.textRecovery, limit: CFG.maxOffset },
        dt
      );
      off.swap();
    }

    /* ---------- pointer tracking ---------- */
    let history = [];
    let lastPt = null;

    const getPoint = (e) => {
      const r = stage.getBoundingClientRect();
      if (r.width === 0 || r.height === 0) return null;
      return {
        x: (e.clientX - r.left) / r.width,
        y: 1 - (e.clientY - r.top) / r.height,
        t: e.timeStamp,
        w: r.width,
        h: r.height,
      };
    };

    const stopLoop = () => {
      if (frame) {
        cancelAnimationFrame(frame);
        frame = 0;
      }
    };

    const loop = (now) => {
      if (disposed || !glActive || !isVisible || !isTabVisible) {
        frame = 0;
        return;
      }
      const perfNow = performance.now();
      const dt = Math.min((now - previous) / 1000 || 1 / 60, 1 / 30);
      previous = now;
      history = history.filter((s) => perfNow - s.time < CFG.trailLife * 1000);
      stepSim(history, perfNow, dt);
      const settled = perfNow - lastInput > 7000;
      if (settled) clearSim();
      drawFrame();
      frame = settled ? 0 : requestAnimationFrame(loop);
    };

    const wake = () => {
      if (disposed || !glActive || !isVisible || !isTabVisible) return;
      lastInput = performance.now();
      if (!frame) {
        previous = performance.now();
        frame = requestAnimationFrame(loop);
      }
    };

    const onPointerDown = (e) => {
      lastPt = getPoint(e);
    };
    const onPointerMove = (e) => {
      const p = getPoint(e);
      if (!p) return;
      const q = lastPt;
      lastPt = p;
      if (!q || p.t - q.t > 120) return;
      const dx = (p.x - q.x) * p.w;
      const dy = (p.y - q.y) * p.h;
      const dist = Math.hypot(dx, dy);
      if (dist < 0.5) return;
      const speed = (dist / Math.max(p.t - q.t, 8)) * 1000;
      history.push({
        x0: q.x,
        y0: q.y,
        x1: p.x,
        y1: p.y,
        dirX: dx / dist,
        dirY: dy / dist,
        speed,
        time: performance.now(),
      });
      if (history.length > MAX_SEG) history.shift();
      wake();
    };
    const onPointerStop = () => {
      lastPt = null;
    };
    const onWheel = (e) => {
      if (typeof opts.onWheel === "function") {
        opts.onWheel(e.deltaY, e.deltaX);
      }
    };
    const onVisibilityChange = () => {
      isTabVisible = !document.hidden;
      if (!isTabVisible) {
        stopLoop();
      } else if (performance.now() - lastInput <= 7000 && glActive && isVisible) {
        wake();
      }
    };
    const onContextLost = (e) => {
      e.preventDefault();
      stopLoop();
      triggerFallback("webgl-context-lost");
    };

    stage.addEventListener("pointerdown", onPointerDown, { passive: true });
    stage.addEventListener("pointermove", onPointerMove, { passive: true });
    stage.addEventListener("pointerleave", onPointerStop, { passive: true });
    stage.addEventListener("pointercancel", onPointerStop, { passive: true });
    stage.addEventListener("wheel", onWheel, { passive: true });
    document.addEventListener("visibilitychange", onVisibilityChange);
    canvas.addEventListener("webglcontextlost", onContextLost);

    const reset = () => {
      history = [];
      lastPt = null;
      if (targets.length) {
        clearSim();
        drawFrame();
      }
    };

    const resize = (force) => {
      if (disposed || !glActive) return;
      const rect = stage.getBoundingClientRect();
      const width = rect.width;
      const height = rect.height;
      if (width < 2 || height < 2) return;
      if (!force && Math.abs(width - currentWidth) < 0.5 && Math.abs(height - currentHeight) < 0.5) {
        return;
      }
      currentWidth = width;
      currentHeight = height;
      const dpr = Math.min(global.devicePixelRatio || 1, 2);
      canvas.width = Math.max(1, Math.round(width * dpr));
      canvas.height = Math.max(1, Math.round(height * dpr));
      renderTextTexture(width, height, dpr);
      resizeSim(width, height);
      reset();
      reportHeight();
    };

    const resizeObserver = new ResizeObserver(() => resize(false));
    const intersectionObserver = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          isVisible = entry.isIntersecting;
          if (!isVisible) {
            stopLoop();
          }
        }
      },
      { threshold: 0.01 }
    );

    const activate = () => {
      if (disposed) return;
      glActive = true;
      textEl.style.color = "transparent";
      resizeObserver.observe(stage);
      intersectionObserver.observe(hostEl);
      resize(true);
    };

    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(activate);
    } else {
      activate();
    }

    return {
      update(next) {
        if (disposed || !next) return;
        Object.assign(opts, next);
        textColorVec = parseColorToVec3(opts.textColor, textColorVec);
        highlightColorVec = parseColorToVec3(opts.highlightColor, highlightColorVec);
        renderParagraphDOM();
        if (glActive) {
          resize(true);
        } else {
          reportHeight();
        }
      },
      reset,
      dispose() {
        if (disposed) return;
        disposed = true;
        stopLoop();
        resizeObserver.disconnect();
        intersectionObserver.disconnect();
        stage.removeEventListener("pointerdown", onPointerDown);
        stage.removeEventListener("pointermove", onPointerMove);
        stage.removeEventListener("pointerleave", onPointerStop);
        stage.removeEventListener("pointercancel", onPointerStop);
        stage.removeEventListener("wheel", onWheel);
        document.removeEventListener("visibilitychange", onVisibilityChange);
        canvas.removeEventListener("webglcontextlost", onContextLost);

        try {
          deleteTargets();
          for (const t of createdTextures) gl.deleteTexture(t);
          for (const f of createdFramebuffers) gl.deleteFramebuffer(f);
          for (const b of createdBuffers) gl.deleteBuffer(b);
          for (const s of createdShaders) gl.deleteShader(s);
          for (const p of createdPrograms) gl.deleteProgram(p);
          const loseExt = gl.getExtension("WEBGL_lose_context");
          if (loseExt) loseExt.loseContext();
        } catch (_) {
          // Ignore errors if context is already gone.
        }
        hostEl.innerHTML = "";
      },
    };
  }

  global.FluidTypography = { mount: mount };
})(window);
