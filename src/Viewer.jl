# The browser consumes the same centers, bonds, palette and camera stops as render_frame.
const VIEWER = raw"""
const get = selector => document.querySelector(selector);
const hash = () => location.hash.slice(1);
viewer();

function viewer() {
  const model = JSON.parse(get('#structure').textContent);
  const canvas = get('#protein'), ctx = canvas.getContext('2d');
  const intro = get('#intro'), menu = get('.sections'), mode = get('#mode');
  const links = [...menu.querySelectorAll('a')];
  const panels = [...document.querySelectorAll('[data-node-page]')];
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  let active = -1, position = 0, target = 0, yaw = 0, pitch = 0, spin = 0, velocity = 0;
  let offsetX = 0, offsetY = 0, phase = 0, recenter = false;
  const rgb = model.palette.map(section => section.map(colors =>
    colors.map(hex => hex.slice(1).match(/../g).map(value => parseInt(value,16)))));
  let cols, rows, cell, depth, owners, hit, drag, frame = 0, previous = 0;
  let ascii = false, hover = 0;
  const clamp = (n, min, max) => Math.max(min, Math.min(n,max));
  const mix = (a,b,t) => a+(b-a)*t;
  const linkFor = k => links[k-1]?.hash || '#intro';

  function resize() {
    const w = canvas.clientWidth, h = canvas.clientHeight;
    cell = clamp(Math.min(w,h)/104, 4.4, 10);
    cols = Math.floor(w/cell);
    rows = Math.floor(h/(2*cell));
    const dpr = devicePixelRatio;
    canvas.width = Math.round(w*dpr);
    canvas.height = Math.round(h*dpr);
    ctx.scale(dpr,dpr);
    ctx.font = (cell*1.76) + 'px "IBM Plex Mono", monospace';
    ctx.textBaseline = 'middle';
    ctx.textAlign = 'center';
    depth = new Float64Array(8*cols*rows);
    owners = new Uint8Array(depth.length);
    hit = new Uint8Array(cols*rows);
    schedule();
  }

  function draw() {
    const i = Math.floor(position), j = Math.min(panels.length,i+1);
    const f = position-i, t = f*f*(3-2*f);
    const focus = Math.min(1,position);
    const progress = focus*focus*(3-2*focus);
    const palette = t === 0 ? model.palette[i] : rgb[i].map((colors,k) => colors.map((color,d) => {
      const next = rgb[j][k][d];
      return 'rgb('+color.map((v,c) => Math.round(mix(v,next[c],t))).join(',')+')';
    }));
    const a = model.cameras[i], b = model.cameras[j];
    const cy = Math.cos(mix(a[0],b[0],t)+yaw+spin), sy = Math.sin(mix(a[0],b[0],t)+yaw+spin);
    const cp = Math.cos(mix(a[1],b[1],t)+pitch), sp = Math.sin(mix(a[1],b[1],t)+pitch);
    const [cx,cy0,cz] = model.centers[i].map((n,k) => mix(n,model.centers[j][k],t));
    const w = cols*2, h = rows*4;
    // Move a single fixed grid between the overview and reading layouts.
    const width = canvas.clientWidth, height = canvas.clientHeight;
    const portrait = width<=760 && !(height<=520 && width>height);
    const left = portrait ? 0 : .54*progress;
    const top = mix(portrait ? .19 : .18,portrait ? .06 : .10,progress);
    const bottom = mix(portrait ? .15 : .08,portrait ? .63 : .10,progress);
    // Use an even number of cells at each stop for terminal parity.
    const span = (w,h) => 2*Math.floor(Math.min(w,h)/(2*cell));
    const start = span(width, height*(portrait ? .66 : .74));
    const end = span(width*(portrait ? 1 : .46), height*(portrait ? .31 : .80));
    const scale = mix(start,end,progress)*1.1*mix(a[2],b[2],t)/model.radius;
    offsetX = (width*(1+left)-cols*cell)/2;
    offsetY = (height*(1+top-bottom)-rows*cell*2)/2;
    canvas.style.clipPath = 'inset('+top*100+'% 0 '+bottom*100+'% '+left*100+'%)';
    function project([x,y,z]) {
      x -= cx; y -= cy0; z -= cz;
      const u = cy*x+sy*z, v = cy*z-sy*x;
      return [w/2+u*scale,h/2-(cp*y-sp*v)*scale,sp*y+cp*v];
    }
    const pts = model.points.map(project);
    depth.fill(-Infinity);
    owners.fill(0);
    hit.fill(0);
    for (const n of model.bonds) {
      const a = pts[n], b = pts[n+1];
      const dx = b[0]-a[0], dy = b[1]-a[1], dz = b[2]-a[2];
      const count = Math.max(1,Math.ceil(2*Math.max(Math.abs(dx),Math.abs(dy))));
      for (let k=0; k<=count; k++) {
        const t = k/count, x = Math.floor(a[0]+dx*t), y = Math.floor(a[1]+dy*t);
        const z = a[2]+dz*t, thickness = z>=-.15*model.radius ? 1 : 0;
        for (let u=x; u<=x+thickness; u++) for (let v=y; v<=y+thickness; v++) {
          if (u<0 || u>=w || v<0 || v>=h) continue;
          const index = v*w+u;
          if (z>depth[index]) {
            depth[index] = z;
            owners[index] = model.domains[n+(t>=.5 ? 1 : 0)];
          }
        }
      }
    }
    ctx.clearRect(0,0,canvas.clientWidth,canvas.clientHeight);
    const paint = (x,y,glyph,owner,level) => {
      hit[y*cols+x] = owner === model.palette[0].length ? 2 : owner;
      ctx.fillStyle = palette[owner-1][level];
      ctx.fillText(glyph,offsetX+(x+.5)*cell,offsetY+(y+.5)*cell*2);
    };
    for (let y=0; y<rows; y++) for (let x=0; x<cols; x++) {
      let mask=0, z=-Infinity, owner=0;
      for (let d=0; d<8; d++) {
        const index = (4*y+(d>>1))*w+2*x+(d&1);
        if (!owners[index]) continue;
        mask |= model.dots[d];
        if (depth[index]>z) { z=depth[index]; owner=owners[index]; }
      }
      if (!mask) continue;
      const level = clamp(Math.floor(4+z*6/model.radius),0,8);
      const glyph = ascii ? model.ramp[level] : String.fromCharCode(0x2800+mask);
      paint(x,y,glyph,owner,hover===owner && !active ? 8 : level);
    }
    const showMarker = k => k===0 || k===2;
    const markerAlpha = mix(Number(showMarker(i)),Number(showMarker(j)),t);
    if (markerAlpha>0) {
      ctx.globalAlpha = markerAlpha;
      const [u,v] = project(model.marker), x = Math.floor(u/2), y = Math.floor(v/4);
      if (x>=0 && x<cols && y>=0 && y<rows) paint(x,y,ascii?'*':'✳',model.palette[0].length,8);
      ctx.globalAlpha = 1;
    }
  }

  function schedule() {
    if (!frame) frame = requestAnimationFrame(tick);
  }
  function tick(now) {
    frame = 0;
    const dt = Math.min(50,now-previous);
    previous = now;
    const snap = motion.matches;
    // Critically damped motion retains velocity through direction changes.
    const decay = Math.exp(-dt/125);
    const delta = position-target, rate = velocity+delta/125;
    position = clamp(target+(delta+rate*dt)*decay,0,panels.length);
    velocity = (velocity-rate*dt/125)*decay;
    if (snap || (Math.abs(position-target)<.001 && Math.abs(velocity)<.00001)) {
      position=target;
      velocity=0;
    }
    const idle = !active && !snap && !drag && !hover && position===0;
    if (idle) {
      phase += dt/4800;
      spin = .13*Math.sin(phase);
    }
    if (recenter && !drag) {
      spin *= decay;
      yaw *= decay;
      pitch *= decay;
      if (Math.abs(spin)+Math.abs(yaw)+Math.abs(pitch)<.0001) {
        spin = yaw = pitch = 0;
        recenter = false;
      }
    }
    draw();
    if (idle || position!==target || velocity!==0 || recenter) schedule();
  }
  function select(k) {
    if (k === active) return;
    active = k;
    hover = 0;
    recenter = !motion.matches && k!==0;
    if (motion.matches) yaw = pitch = spin = 0;
    intro.dataset.active = k;
    get('.overview').hidden = !k;
    get('.explore').hidden = !!k;
    get('h1').inert = !!k;
    get('output').textContent = model.hud[k];
    panels.forEach((panel,i) => {
      panel.hidden = i+1!==k;
      panel.inert = panel.hidden;
      links[i].setAttribute('aria-current',i+1===k?'location':'false');
      if (i+1===k) panel.scrollTop=0;
    });
    schedule();
  }
  function route() {
    const id = hash().replace(/^github$/, 'contributions').replace(/^(projects\/[a-z0-9-]+)\/detail$/,'$1');
    if (id!==hash()) history.replaceState(null,'','#'+id);
    const item = document.getElementById(id);
    const panel = item?.closest('[data-node-page]');
    const k = panels.indexOf(panel)+1;
    target = k;
    if (active < 0) position = k;
    select(k);
    window.scrollTo(0,k*innerHeight);
    menu.open = false;
    if (panel) {
      const details = item.matches('details') ? item : item.closest('details') || item.querySelector('details');
      if (details && item!==panel && item.id!=='projects') details.open=true;
      panel.scrollTop = 0;
      if (item!==panel && item.id!=='projects') {
        panel.scrollTop = item.getBoundingClientRect().top-panel.getBoundingClientRect().top-12;
      }
      (item.matches('details') ? item.querySelector('summary') : item).focus({preventScroll:true});
    } else if (document.activeElement !== document.body) {
      menu.querySelector('summary').focus({preventScroll:true});
    }
    schedule();
  }
  function jump(id) {
    if (location.hash !== id) history.pushState(null,'',id);
    route();
  }
  intro.classList.add('interactive');
  mode.hidden = false;
  history.scrollRestoration = 'manual';
  route();
  resize();
  new ResizeObserver(resize).observe(canvas);
  document.fonts.ready.then(schedule);
  motion.addEventListener('change',() => {
    spin=0;
    recenter=false;
    schedule();
  });
  let step = innerHeight;
  window.addEventListener('resize',() => {
    if (step!==innerHeight) {
      step=innerHeight;
      window.scrollTo(0,active*step);
    }
  });
  window.addEventListener('scroll',() => {
    target = clamp(scrollY/innerHeight,0,panels.length);
    const k = Math.round(target);
    if (active !== k) {
      select(k);
      history.replaceState(null,'',linkFor(k));
    }
    schedule();
  },{passive:true});
  window.addEventListener('popstate',route);
  window.addEventListener('hashchange',route);
  intro.addEventListener('click',event => {
    const link = event.target.closest('a[href^="#"]');
    if (!link || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    jump(link.hash);
  });
  document.addEventListener('pointerdown',event => {
    if (!menu.contains(event.target)) menu.open=false;
  });
  document.addEventListener('keydown',event => {
    if (event.key==='Escape') {
      if (menu.open) { menu.open=false; menu.querySelector('summary').focus(); }
      else if (active) jump('#intro');
      return;
    }
    if (event.altKey || event.ctrlKey || event.metaKey || menu.open ||
        event.target.matches('input,textarea,select,[contenteditable]')) return;
    const step = {ArrowDown:1,ArrowUp:-1}[event.key];
    if (!step) return;
    const panel = panels[active-1];
    if (panel && (step>0 ? panel.scrollTop+panel.clientHeight<panel.scrollHeight-1 : panel.scrollTop>0)) {
      event.preventDefault();
      panel.scrollBy(0,step*48);
      return;
    }
    event.preventDefault();
    jump(linkFor(clamp(active+step,0,panels.length)));
  });
  mode.onclick = () => {
    ascii = !ascii;
    mode.textContent = ascii?'ASCII':'Braille';
    schedule();
  };
  function pick(event) {
    const x = Math.floor((event.offsetX-offsetX)/cell), y = Math.floor((event.offsetY-offsetY)/(cell*2));
    for (let r=0; r<=2; r++) for (let dy=-r; dy<=r; dy++) for (let dx=-r; dx<=r; dx++) {
      if (x+dx<0 || x+dx>=cols) continue;
      const id = hit[(y+dy)*cols+x+dx];
      if (id) return id;
    }
    return 0;
  }
  canvas.onpointerdown = event => {
    if (event.button!==0) return;
    canvas.setPointerCapture(event.pointerId);
    recenter=false;
    drag = {x:event.clientX,y:event.clientY,yaw,pitch,moved:false};
  };
  canvas.onpointermove = event => {
    if (drag) {
      const dx = event.clientX-drag.x, dy = event.clientY-drag.y;
      if (Math.hypot(dx,dy)>4) drag.moved=true;
      if (drag.moved) {
        yaw = drag.yaw+dx*.008;
        pitch = clamp(drag.pitch+dy*.008,-1.45,1.45);
      }
    } else {
      const next = pick(event);
      if (next===hover) return;
      hover = next;
      canvas.style.cursor = hover?'pointer':'grab';
    }
    schedule();
  };
  canvas.onpointerup = event => {
    if (drag && !drag.moved) {
      const k = pick(event);
      if (k) jump(linkFor(k));
    }
    drag=null;
    schedule();
  };
  canvas.onpointercancel = () => { drag=null; hover=0; schedule(); };
  canvas.onpointerleave = () => { hover=0; schedule(); };
}
"""
