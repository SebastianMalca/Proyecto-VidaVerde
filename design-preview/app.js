/* ============================================================
   VidaVerde · Mobile preview logic
   Datos simulados en vivo. La versión Flutter usa los mismos
   modelos y se conecta a Firebase Realtime Database.
   ============================================================ */

(() => {
  "use strict";

  /* ----------------------------- Icons ----------------------------- */

  const ICONS = {
    leaf: '<path d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z"/><path d="M2 21c0-3 1.85-5.36 5.08-6C9.5 14.52 12 13 13 12"/>',
    droplet: '<path d="M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5s-3.5-4-4-6.5c-.5 2.5-2 4.9-4 6.5C6 11.1 5 13 5 15a7 7 0 0 0 7 7z"/>',
    thermometer: '<path d="M14 4v10.54a4 4 0 1 1-4 0V4a2 2 0 0 1 4 0Z"/>',
    waves: '<path d="M2 6c.6.5 1.2 1 2.5 1C7 7 7 5 9.5 5c2.6 0 2.4 2 5 2 1.3 0 1.9-.5 2.5-1"/><path d="M2 12c.6.5 1.2 1 2.5 1C7 13 7 11 9.5 11c2.6 0 2.4 2 5 2 1.3 0 1.9-.5 2.5-1"/><path d="M2 18c.6.5 1.2 1 2.5 1C7 19 7 17 9.5 17c2.6 0 2.4 2 5 2 1.3 0 1.9-.5 2.5-1"/>',
    flask: '<path d="M10 2v7.31"/><path d="M14 9.3V1.99"/><path d="M8.5 2h7"/><path d="M14 9.3a6.5 6.5 0 1 1-4 0"/><path d="M5.52 16h12.96"/>',
    gauge: '<path d="m12 14 4-4"/><path d="M3.34 19a10 10 0 1 1 17.32 0"/>',
    bell: '<path d="M10.27 21a2 2 0 0 0 3.46 0"/><path d="M3.26 15.33A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.67C19.4 13.8 18 12.1 18 8a6 6 0 0 0-12 0c0 4.1-1.4 5.8-2.74 7.33Z"/>',
    home: '<path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><path d="M9 22V12h6v10"/>',
    grid: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
    chart: '<path d="M3 3v18h18"/><path d="m19 9-5 5-4-4-3 3"/>',
    settings: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1Z"/>',
    back: '<path d="m12 19-7-7 7-7"/><path d="M19 12H5"/>',
    chevron: '<path d="m9 18 6-6-6-6"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    'check-circle': '<circle cx="12" cy="12" r="9"/><path d="m8.5 12 2.5 2.5 4.5-5"/>',
    alert: '<path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/>',
    info: '<circle cx="12" cy="12" r="9"/><path d="M12 16v-4"/><path d="M12 8h.01"/>',
    wifi: '<path d="M5 12.55a11 11 0 0 1 14.08 0"/><path d="M1.42 9a16 16 0 0 1 21.16 0"/><path d="M8.53 16.11a6 6 0 0 1 6.95 0"/><path d="M12 20h.01"/>',
    refresh: '<path d="M21 12a9 9 0 1 1-2.64-6.36"/><path d="M21 3v6h-6"/>',
    clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    'map-pin': '<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>',
    lightbulb: '<path d="M9 18h6"/><path d="M10 22h4"/><path d="M15.09 14c.18-.98.65-1.74 1.41-2.5A4.65 4.65 0 0 0 18 8 6 6 0 0 0 6 8c0 1 .23 2.23 1.5 3.5A4.61 4.61 0 0 1 8.91 14"/>',
    flame: '<path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.07-2.14-.22-4.05 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.15.43-2.29 1-3a2.5 2.5 0 0 0 2.5 2.5z"/>',
    cpu: '<rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><path d="M9 2v2"/><path d="M15 2v2"/><path d="M9 20v2"/><path d="M15 20v2"/><path d="M2 9h2"/><path d="M2 15h2"/><path d="M20 9h2"/><path d="M20 15h2"/>',
    sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/>',
    'arrow-up': '<path d="M12 19V5"/><path d="m5 12 7-7 7 7"/>',
    'arrow-down': '<path d="M12 5v14"/><path d="m19 12-7 7-7-7"/>',
    x: '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>'
  };

  function ic(name, size = 20) {
    return `<svg viewBox="0 0 24 24" width="${size}" height="${size}" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[name] || ""}</svg>`;
  }

  const $ = (sel) => document.querySelector(sel);

  /* ----------------------------- Data model ----------------------------- */

  const SENSORS = {
    ph: {
      kind: "ph",
      name: "pH del agua",
      shortName: "pH",
      device: "PH-4502C",
      metric: "Alcalinidad o pH",
      icon: "droplet",
      accent: "#2f9d78",
      soft: "#e2f4ec",
      unit: "pH",
      decimals: 2,
      ideal: [6.5, 7.5],
      warn: [6.2, 8.0],
      displayRange: [6.0, 8.2],
      category: "water",
      placement: "Antes de colocarlo, retira la tapa transparente de la vara azul y desecha el agua que tiene adentro. Sumerge la sonda en el agua, sin mojar el conector.",
      tips: [
        "Calibra con soluciones buffer 4.0 y 7.0 cada 2 o 3 semanas.",
        "Enjuaga la sonda con agua limpia antes y después de cada medición.",
        "No dejes secar la punta al sol; guárdala húmeda."
      ]
    },
    temp: {
      kind: "temp",
      name: "Temperatura",
      shortName: "Temp.",
      device: "DHT11",
      metric: "Temperatura del ambiente",
      icon: "thermometer",
      accent: "#e8815c",
      soft: "#fceee7",
      unit: "°C",
      decimals: 1,
      ideal: [22, 28],
      warn: [20, 30],
      displayRange: [18, 32],
      category: "air",
      placement: "Colócalo en cualquier parte del circuito. NO es sumergible. Preferiblemente ubícalo en la pecera o en la cámara de cultivo, lejos de la luz directa.",
      tips: [
        "Evita exponerlo al sol directo: altera la lectura.",
        "No lo sumerjas ni lo rocíes directamente.",
        "Déjalo circular aire a su alrededor para medir el ambiente real."
      ]
    },
    hum: {
      kind: "hum",
      name: "Humedad",
      shortName: "Humedad",
      device: "DHT11",
      metric: "Humedad relativa",
      icon: "waves",
      accent: "#4f90c8",
      soft: "#e6f1fb",
      unit: "%",
      decimals: 0,
      ideal: [50, 70],
      warn: [40, 80],
      displayRange: [35, 85],
      category: "air",
      placement: "Comparte ubicación con el DHT11: en la pecera o cámara de cultivo, nunca sumergido. Busca una zona ventilada y representativa del ambiente.",
      tips: [
        "Una humedad muy alta puede favorecer hongos en las hojas.",
        "Ventila la cámara de cultivo si supera el 75 %.",
        "No coloques el sensor pegado a las paredes húmedas."
      ]
    },
    tds: {
      kind: "tds",
      name: "Sólidos disueltos",
      shortName: "TDS",
      device: "TDS Meter",
      metric: "Sólidos Disueltos Totales (TDS)",
      icon: "flask",
      accent: "#d9952f",
      soft: "#fdf3df",
      unit: "ppm",
      decimals: 0,
      ideal: [300, 600],
      warn: [200, 800],
      displayRange: [180, 850],
      category: "water",
      placement: "Colócalo en el criadero de peces. Es sumergible, pero NO sumerjas los cables: solo el sensor. Quítale la tapa negra antes de medir.",
      tips: [
        "Enjuaga la punta con agua destilada después de cada uso.",
        "Si el valor sube, revisa la acumulación de residuos y el cambio de agua.",
        "No confundas TDS con turbidez: mide sales y minerales disueltos."
      ]
    },
    level: {
      kind: "level",
      name: "Nivel del agua",
      shortName: "Nivel",
      device: "HC-SR04",
      metric: "Distancia ultrasónica al agua",
      icon: "gauge",
      accent: "#4f90c8",
      soft: "#e6f1fb",
      unit: "cm",
      decimals: 1,
      ideal: [10, 30],
      warn: [6, 34],
      displayRange: [4, 38],
      category: "level",
      placement: "Fíjalo en la parte más alta del recipiente de agua y asegúrate de que no se mueva. El cono debe apuntar directo a la superficie, sin obstáculos.",
      tips: [
        "Limpia el cono del sensor: el polvo o la condensación alteran la distancia.",
        "Evita objetos flotantes justo debajo del sensor.",
        "El aviso de rebalse se activa cuando el agua está a menos de 6 cm."
      ]
    }
  };

  const KINDS = Object.keys(SENSORS);

  const GROUPS = [
    { id: "ph", name: "pH del agua", kinds: ["ph"], icon: "droplet", accent: "#2f9d78", soft: "#e2f4ec" },
    { id: "dht", name: "Clima del cultivo", kinds: ["temp", "hum"], icon: "thermometer", accent: "#e8815c", soft: "#fceee7" },
    { id: "tds", name: "Sólidos disueltos", kinds: ["tds"], icon: "flask", accent: "#d9952f", soft: "#fdf3df" },
    { id: "level", name: "Nivel del tanque", kinds: ["level"], icon: "gauge", accent: "#4f90c8", soft: "#e6f1fb" }
  ];

  const TANK_HEIGHT_CM = 40;

  const BASE_VALUES = { ph: 7.12, temp: 24.6, hum: 63, tds: 486, level: 18.4 };
  const values = { ...BASE_VALUES };
  const updatedAt = { value: Date.now() };

  const state = {
    view: "home",
    filter: "all",
    period: "7d",
    historyKind: "ph",
    detailKind: null,
    detailPeriod: "24h",
    alertFilter: "all",
    careIndex: 0,
    online: true
  };

  const ALERTS = [
    {
      id: "a1",
      kind: "level",
      title: "Nivel de agua bajo",
      desc: "El HC-SR04 registró 33,8 cm al agua. Se repuso el tanque y la lectura volvió al rango ideal.",
      time: "Hoy, 08:12",
      resolved: true,
      unread: true
    },
    {
      id: "a2",
      kind: "ph",
      title: "pH ligeramente alto",
      desc: "La lectura llegó a 7,78 pH. Se ajustó con agua de reposición; ahora el sistema está estable.",
      time: "Ayer, 19:40",
      resolved: true,
      unread: false
    },
    {
      id: "a3",
      kind: "tds",
      title: "Sólidos disueltos elevados",
      desc: "El TDS marcó 812 ppm después de la alimentación. Se hizo un recambio parcial del 15 %.",
      time: "10 dic, 11:05",
      resolved: true,
      unread: false
    }
  ];

  const HIST_CFG = {
    ph: { daily: 0.13, weekly: 0.07, noise: 0.025 },
    temp: { daily: 1.1, weekly: 0.6, noise: 0.16 },
    hum: { daily: 4.5, weekly: 3.2, noise: 0.7 },
    tds: { daily: 32, weekly: 24, noise: 5 },
    level: { daily: 0.9, weekly: 0.7, noise: 0.12 }
  };

  const history = {};

  /* ----------------------------- Formatting ----------------------------- */

  function clamp(v, min, max) {
    return Math.min(max, Math.max(min, v));
  }

  function nf(value, decimals = 0) {
    return Number(value).toFixed(decimals).replace(".", ",");
  }

  function fmtValue(kind, value) {
    return nf(value, SENSORS[kind].decimals);
  }

  function fmtUnit(kind) {
    return SENSORS[kind].unit;
  }

  function fmtRange(kind) {
    const s = SENSORS[kind];
    return `${nf(s.ideal[0], s.decimals === 0 ? 0 : 1)} – ${nf(s.ideal[1], s.decimals === 0 ? 0 : 1)} ${s.unit}`;
  }

  function secondsSince() {
    return Math.max(1, Math.round((Date.now() - updatedAt.value) / 1000));
  }

  function clockTime(ts) {
    return new Date(ts).toLocaleTimeString("es-ES", { hour: "2-digit", minute: "2-digit" });
  }

  function shortDate(ts) {
    return new Date(ts).toLocaleDateString("es-ES", { day: "numeric", month: "short" }).replace(".", "");
  }

  /* ----------------------------- Status ----------------------------- */

  const STATUS_META = {
    ok: { label: "Óptimo", pill: "s-ok", dot: "dot-ok" },
    warn: { label: "Atención", pill: "s-warn", dot: "dot-warn" },
    crit: { label: "Crítico", pill: "s-crit", dot: "dot-crit" },
    off: { label: "Sin señal", pill: "s-off", dot: "dot-off" }
  };

  function statusOf(kind, value) {
    if (!state.online) return "off";
    const spec = SENSORS[kind];
    if (value >= spec.ideal[0] && value <= spec.ideal[1]) return "ok";
    if (value >= spec.warn[0] && value <= spec.warn[1]) return "warn";
    return "crit";
  }

  function worstStatus(kinds) {
    const rank = { ok: 0, warn: 1, crit: 2, off: 3 };
    return kinds.map((k) => statusOf(k, values[k])).sort((a, b) => rank[b] - rank[a])[0] || "ok";
  }

  function statusPill(key, withDot = true) {
    const m = STATUS_META[key];
    return `<span class="status-pill ${m.pill}">${withDot ? '<i class="dot"></i>' : ""}${m.label}</span>`;
  }

  function overallStatus() {
    const all = KINDS.map((k) => statusOf(k, values[k]));
    if (!state.online) return "off";
    if (all.includes("crit")) return "crit";
    if (all.includes("warn")) return "warn";
    return "ok";
  }

  function healthScore() {
    let total = 0;
    KINDS.forEach((kind) => {
      const spec = SENSORS[kind];
      const value = values[kind];
      const st = statusOf(kind, value);
      let score;
      if (st === "off") {
        score = 0;
      } else if (st === "ok") {
        const center = (spec.ideal[0] + spec.ideal[1]) / 2;
        const half = Math.max(0.0001, (spec.ideal[1] - spec.ideal[0]) / 2);
        score = 100 - Math.min(7, (Math.abs(value - center) / half) * 7);
      } else if (st === "warn") {
        score = 72;
      } else {
        score = 36;
      }
      total += score;
    });
    return Math.round(total / KINDS.length);
  }

  /* ----------------------------- History seed ----------------------------- */

  function seedHistory() {
    const now = Date.now();
    const step = 30 * 60 * 1000;
    const count = 30 * 48; // 30 días, cada 30 minutos
    KINDS.forEach((kind) => {
      const spec = SENSORS[kind];
      const cfg = HIST_CFG[kind];
      const base = BASE_VALUES[kind];
      const points = [];
      const mid = (spec.ideal[0] + spec.ideal[1]) / 2;

      for (let i = count; i >= 0; i -= 1) {
        const t = now - i * step;
        const daily = Math.sin((i / 48) * Math.PI * 2) * cfg.daily;
        const weekly = Math.sin((i / (48 * 7)) * Math.PI * 2 + 0.7) * cfg.weekly;
        const noise = (Math.random() - 0.5) * 2 * cfg.noise;
        let v = mid + (base - mid) * 0.75 + daily + weekly + noise;
        v = clamp(v, spec.warn[0] + 0.15 * (spec.warn[1] - spec.warn[0]), spec.warn[1] - 0.15 * (spec.warn[1] - spec.warn[0]));
        points.push({ t, v });
      }
      points[points.length - 1].v = values[kind];
      history[kind] = points;
    });
  }

  /* ----------------------------- Charts ----------------------------- */

  let gradientSeq = 0;

  function smoothPath(points) {
    if (!points.length) return "";
    if (points.length === 1) return `M ${points[0].x} ${points[0].y}`;
    let d = `M ${points[0].x.toFixed(2)} ${points[0].y.toFixed(2)}`;
    for (let i = 0; i < points.length - 1; i += 1) {
      const p0 = points[i - 1] || points[i];
      const p1 = points[i];
      const p2 = points[i + 1];
      const p3 = points[i + 2] || p2;
      const c1x = p1.x + (p2.x - p0.x) / 6;
      const c1y = p1.y + (p2.y - p0.y) / 6;
      const c2x = p2.x - (p3.x - p1.x) / 6;
      const c2y = p2.y - (p3.y - p1.y) / 6;
      d += ` C ${c1x.toFixed(2)} ${c1y.toFixed(2)}, ${c2x.toFixed(2)} ${c2y.toFixed(2)}, ${p2.x.toFixed(2)} ${p2.y.toFixed(2)}`;
    }
    return d;
  }

  function pointsFor(kind, period) {
    const span = period === "24h" ? 86400000 : period === "7d" ? 604800000 : 2592000000;
    const since = Date.now() - span;
    return history[kind].filter((p) => p.t >= since);
  }

  function downsample(points, max = 80) {
    if (points.length <= max) return points;
    const out = [];
    const step = (points.length - 1) / (max - 1);
    for (let i = 0; i < max; i += 1) {
      out.push(points[Math.round(i * step)]);
    }
    return out;
  }

  function sparkline(kind) {
    const spec = SENSORS[kind];
    const pts = downsample(pointsFor(kind, "24h").slice(-80), 36);
    if (pts.length < 2) return "";
    const W = 150;
    const H = 36;
    const pad = 3;
    const lo = Math.min(...pts.map((p) => p.v));
    const hi = Math.max(...pts.map((p) => p.v));
    const span = Math.max(0.0001, hi - lo);
    const coords = pts.map((p, i) => ({
      x: pad + (i / (pts.length - 1)) * (W - pad * 2),
      y: H - pad - ((p.v - lo) / span) * (H - pad * 2)
    }));
    const path = smoothPath(coords);
    const area = `${path} L ${W - pad} ${H} L ${pad} ${H} Z`;
    const id = `sg${(gradientSeq += 1)}`;
    return `<svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none" aria-hidden="true">
      <defs><linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="${spec.accent}" stop-opacity="0.26"/>
        <stop offset="100%" stop-color="${spec.accent}" stop-opacity="0"/>
      </linearGradient></defs>
      <path d="${area}" fill="url(#${id})"/>
      <path d="${path}" fill="none" stroke="${spec.accent}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"/>
    </svg>`;
  }

  function axisValue(kind, value) {
    const d = SENSORS[kind].decimals;
    return nf(value, d === 0 ? 0 : d === 1 ? 1 : 1);
  }

  function lineChart(kind, period) {
    const spec = SENSORS[kind];
    let pts = downsample(pointsFor(kind, period), 80);
    if (pts.length < 2) {
      return `<div style="height:170px;display:grid;place-items:center;color:var(--muted);font-size:10px;text-align:center;padding:0 30px;">Aún recopilando lecturas de este sensor.<br>El gráfico aparecerá cuando lleguen más datos.</div>`;
    }

    const W = 330;
    const H = 184;
    const m = { l: 37, r: 11, t: 13, b: 23 };
    const iw = W - m.l - m.r;
    const ih = H - m.t - m.b;
    const lo = Math.min(...pts.map((p) => p.v));
    const hi = Math.max(...pts.map((p) => p.v));
    const pad = Math.max((hi - lo) * 0.18, (spec.ideal[1] - spec.ideal[0]) * 0.12);
    const yLo = Math.min(spec.displayRange[0], lo - pad);
    const yHi = Math.max(spec.displayRange[1], hi + pad);
    const ySpan = Math.max(0.0001, yHi - yLo);

    const x = (i) => m.l + (i / (pts.length - 1)) * iw;
    const y = (v) => m.t + ih - ((v - yLo) / ySpan) * ih;
    const coords = pts.map((p, i) => ({ x: x(i), y: y(p.v) }));
    const path = smoothPath(coords);
    const area = `${path} L ${(m.l + iw).toFixed(2)} ${(m.t + ih).toFixed(2)} L ${m.l.toFixed(2)} ${(m.t + ih).toFixed(2)} Z`;
    const id = `lg${(gradientSeq += 1)}`;

    let grid = "";
    for (let i = 0; i <= 3; i += 1) {
      const value = yLo + (ySpan * i) / 3;
      const yy = y(value);
      grid += `<line x1="${m.l}" y1="${yy.toFixed(2)}" x2="${W - m.r}" y2="${yy.toFixed(2)}" stroke="#eef2ea" stroke-width="1"/>`;
      grid += `<text x="${m.l - 7}" y="${(yy + 3).toFixed(2)}" text-anchor="end" font-size="7.5" font-weight="600" fill="#9aaa9f">${axisValue(kind, value)}</text>`;
    }

    const idealTop = y(spec.ideal[1]);
    const idealBottom = y(spec.ideal[0]);
    const band = `<rect x="${m.l}" y="${idealTop.toFixed(2)}" width="${iw}" height="${Math.max(0, idealBottom - idealTop).toFixed(2)}" fill="${spec.accent}" opacity="0.07"/>`;

    const thresholdTop = y(spec.ideal[1]).toFixed(2);
    const thresholdBottom = y(spec.ideal[0]).toFixed(2);
    const thresholds = `
      <line x1="${m.l}" y1="${thresholdTop}" x2="${W - m.r}" y2="${thresholdTop}" stroke="${spec.accent}" stroke-width="0.8" stroke-dasharray="3 4" opacity="0.35"/>
      <line x1="${m.l}" y1="${thresholdBottom}" x2="${W - m.r}" y2="${thresholdBottom}" stroke="${spec.accent}" stroke-width="0.8" stroke-dasharray="3 4" opacity="0.35"/>`;

    const xTicks = [0, Math.floor((pts.length - 1) / 2), pts.length - 1].map((i) => {
      const p = pts[i];
      const label = period === "24h" ? clockTime(p.t) : shortDate(p.t);
      return `<text x="${x(i).toFixed(1)}" y="${H - 6}" text-anchor="${i === 0 ? "start" : i === pts.length - 1 ? "end" : "middle"}" font-size="7.5" font-weight="600" fill="#9aaa9f">${label}</text>`;
    }).join("");

    const last = coords[coords.length - 1];

    return `<svg viewBox="0 0 ${W} ${H}" role="img" aria-label="Tendencia de ${spec.name}">
      <defs>
        <linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${spec.accent}" stop-opacity="0.22"/>
          <stop offset="100%" stop-color="${spec.accent}" stop-opacity="0"/>
        </linearGradient>
      </defs>
      ${band}
      ${grid}
      ${thresholds}
      <path d="${area}" fill="url(#${id})"/>
      <path d="${path}" fill="none" stroke="${spec.accent}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
      <circle cx="${last.x.toFixed(2)}" cy="${last.y.toFixed(2)}" r="4.2" fill="#ffffff" stroke="${spec.accent}" stroke-width="2.4"/>
      ${xTicks}
    </svg>`;
  }

  function statsFor(kind, period) {
    let pts = pointsFor(kind, period);
    if (!pts.length) pts = [{ v: values[kind] }];
    const vals = pts.map((p) => p.v);
    return {
      min: Math.min(...vals),
      max: Math.max(...vals),
      avg: vals.reduce((a, b) => a + b, 0) / vals.length
    };
  }

  function statsHTML(kind, period) {
    const s = statsFor(kind, period);
    return `<div><span>Mínimo</span><strong>${fmtValue(kind, s.min)} ${fmtUnit(kind)}</strong></div>
      <div><span>Promedio</span><strong>${fmtValue(kind, s.avg)} ${fmtUnit(kind)}</strong></div>
      <div><span>Máximo</span><strong>${fmtValue(kind, s.max)} ${fmtUnit(kind)}</strong></div>`;
  }

  /* ----------------------------- Hero / home ----------------------------- */

  function trendFor(kind) {
    const target = Date.now() - 86400000;
    const past = history[kind].reduce((best, p) => (Math.abs(p.t - target) < Math.abs(best.t - target) ? p : best), history[kind][0]);
    const diff = values[kind] - past.v;
    const threshold = { ph: 0.04, temp: 0.2, hum: 0.8, tds: 8, level: 0.3 }[kind];
    if (Math.abs(diff) < threshold) return { text: "Estable", dir: "flat" };
    return {
      text: `${diff > 0 ? "+" : "−"}${fmtValue(kind, Math.abs(diff))}`,
      dir: diff > 0 ? "up" : "down"
    };
  }

  function renderHero() {
    const score = healthScore();
    const status = overallStatus();
    const meta = STATUS_META[status];
    const labels = {
      ok: "Sistema estable",
      warn: "Requiere atención",
      crit: "Revisión urgente",
      off: "Dispositivo sin señal"
    };

    $("#heroScore").textContent = score;
    $("#heroStatus").innerHTML = `<i class="pulse-dot"></i><span>${labels[status]}</span>`;
    const ring = $("#heroRing");
    ring.style.setProperty("--p", String(score));
    ring.style.setProperty("--ring-color", status === "ok" ? "#8ce8bb" : status === "warn" ? "#f0c675" : "#f39a8f");
    $("#heroUpdated").textContent = String(secondsSince());
    $("#notifBadge").style.display = ALERTS.some((a) => a.unread) ? "grid" : "none";
    $("#notifBadge").textContent = String(ALERTS.filter((a) => a.unread).length);
    void meta;
  }

  function groupCard(group) {
    const status = worstStatus(group.kinds);
    const primary = SENSORS[group.kinds[0]];
    let valueHTML = "";
    let rangeHTML = "";

    if (group.id === "dht") {
      const t = values.temp;
      const h = values.hum;
      valueHTML = `<div class="dual-values">
        <div><strong>${fmtValue("temp", t)}<small>°C</small></strong><span>Temp.</span></div>
        <i class="dual-sep"></i>
        <div><strong>${fmtValue("hum", h)}<small>%</small></strong><span>Humedad</span></div>
      </div>`;
      rangeHTML = `Ideal 22 – 28 °C · 50 – 70 %`;
    } else if (group.id === "level") {
      const pct = clamp(((TANK_HEIGHT_CM - values.level) / TANK_HEIGHT_CM) * 100, 0, 100);
      valueHTML = `<div class="card-value"><strong>${fmtValue("level", values.level)}</strong><span>cm</span></div>`;
      rangeHTML = `${Math.round(pct)} % del tanque · ideal 10 – 30 cm`;
    } else {
      valueHTML = `<div class="card-value"><strong>${fmtValue(primary.kind, values[primary.kind])}</strong><span>${primary.unit}</span></div>`;
      rangeHTML = `Ideal ${fmtRange(primary.kind)}`;
    }

    return `<button class="sensor-card" data-open-group="${group.id}" style="--accent:${group.accent};--soft:${group.soft}">
      <span class="card-top">
        <span class="sensor-icon">${ic(group.icon, 18)}</span>
        ${statusPill(status)}
      </span>
      <p class="sensor-name">${group.name}</p>
      ${valueHTML}
      <p class="card-range">${rangeHTML}</p>
      <span class="card-spark">${sparkline(primary.kind)}</span>
    </button>`;
  }

  function renderHomeCards() {
    $("#homeSensors").innerHTML = GROUPS.map(groupCard).join("");
  }

  /* ----------------------------- Sensors view ----------------------------- */

  function renderSensors() {
    const list = $("#sensorList");
    const items = KINDS.filter((k) => state.filter === "all" || SENSORS[k].category === state.filter);

    if (!items.length) {
      list.innerHTML = `<div class="alert-empty">No hay sensores en esta categoría.</div>`;
      return;
    }

    list.innerHTML = items.map((kind) => {
      const spec = SENSORS[kind];
      const st = statusOf(kind, values[kind]);
      const status = STATUS_META[st];
      return `<button class="sensor-row" data-open-kind="${kind}" style="--accent:${spec.accent};--soft:${spec.soft}">
        <span class="sensor-icon">${ic(spec.icon, 18)}</span>
        <span class="row-main">
          <h3>${spec.name}</h3>
          <p>${spec.device} · lectura en vivo</p>
        </span>
        <span class="row-value">
          <strong>${fmtValue(kind, values[kind])} <small style="font-size:9px;color:var(--muted)">${spec.unit}</small></strong>
          <span>${status.label}</span>
        </span>
        <i class="row-status ${status.dot}"></i>
      </button>`;
    }).join("");
  }

  /* ----------------------------- History view ----------------------------- */

  function eventsHTML(limit = 3) {
    return ALERTS.slice(0, limit).map((a) => {
      const spec = SENSORS[a.kind];
      return `<div class="event">
        <span class="event-icon ok">${ic(a.resolved ? "check-circle" : "alert", 16)}</span>
        <div class="event-copy">
          <strong>${a.title}</strong>
          <p>${a.desc}</p>
        </div>
        <span class="event-time">${a.time}</span>
      </div>`;
    }).join("");
  }

  function renderHistory() {
    const kind = state.historyKind;
    const spec = SENSORS[kind];
    const status = statusOf(kind, values[kind]);
    const statusMeta = STATUS_META[status];

    document.querySelectorAll("#historyKinds .metric-chip").forEach((b) => {
      b.classList.toggle("is-active", b.dataset.historyKind === kind);
    });
    document.querySelectorAll("#periodToggle button").forEach((b) => {
      b.classList.toggle("is-active", b.dataset.period === state.period);
    });

    $("#chartDevice").textContent = spec.device;
    $("#chartTitle").textContent = spec.name;
    const chartStatus = $("#chartStatus");
    chartStatus.className = `status-pill ${statusMeta.pill}`;
    chartStatus.innerHTML = `<i class="dot"></i>${statusMeta.label}`;
    $("#historyChart").innerHTML = lineChart(kind, state.period);
    $("#historyStats").innerHTML = statsHTML(kind, state.period);
    $("#historyEvents").innerHTML = eventsHTML(3);
  }

  function renderHistoryChips() {
    $("#historyKinds").innerHTML = KINDS.map((kind) => {
      const spec = SENSORS[kind];
      return `<button class="metric-chip ${kind === state.historyKind ? "is-active" : ""}" data-history-kind="${kind}">
        ${ic(spec.icon, 13)}${spec.shortName}
      </button>`;
    }).join("");
  }

  /* ----------------------------- Detail view ----------------------------- */

  function placementText(kind) {
    return SENSORS[kind].placement;
  }

  function recentReadingsHTML(kind) {
    const offsets = [0, 30 * 60000, 60 * 60000, 180 * 60000];
    return offsets.map((off, index) => {
      const target = Date.now() - off;
      let point = history[kind][history[kind].length - 1];
      if (off > 0) {
        point = history[kind].reduce((best, p) => (Math.abs(p.t - target) < Math.abs(best.t - target) ? p : best), history[kind][0]);
      }
      const label = index === 0 ? "Ahora" : clockTime(point.t);
      return `<div class="reading-row"><span>${label}</span><strong>${fmtValue(kind, point.v)} ${fmtUnit(kind)}</strong></div>`;
    }).join("");
  }

  function rangeVisual(kind) {
    const spec = SENSORS[kind];
    const [scaleMin, scaleMax] = spec.displayRange;
    const scale = scaleMax - scaleMin;
    const left = clamp(((spec.ideal[0] - scaleMin) / scale) * 100, 0, 100);
    const right = clamp(((spec.ideal[1] - scaleMin) / scale) * 100, 0, 100);
    const marker = clamp(((values[kind] - scaleMin) / scale) * 100, 1, 99);
    return `<div class="range-values"><span>${nf(scaleMin, spec.decimals === 2 ? 1 : 0)} ${spec.unit}</span><span>${nf(scaleMax, spec.decimals === 2 ? 1 : 0)} ${spec.unit}</span></div>
      <div class="range-track">
        <span class="range-ideal" style="left:${left}%;width:${Math.max(1, right - left)}%"></span>
        <span class="range-marker" style="left:${marker}%"></span>
      </div>
      <div class="range-labels"><span>Fuera de rango</span><span class="ideal">Ideal ${fmtRange(kind)}</span><span>Fuera de rango</span></div>`;
  }

  function detailHTML(kind) {
    const spec = SENSORS[kind];
    const st = statusOf(kind, values[kind]);
    const trend = trendFor(kind);
    const showTabs = kind === "temp" || kind === "hum";

    const tabs = showTabs
      ? `<div class="metric-tabs">
          <button class="${kind === "temp" ? "is-active" : ""}" data-detail-kind="temp">Temperatura</button>
          <button class="${kind === "hum" ? "is-active" : ""}" data-detail-kind="hum">Humedad</button>
        </div>`
      : "";

    return `<div class="detail-hero" style="--soft:${spec.soft};--accent:${spec.accent}">
      <div class="detail-hero-top">
        <span class="sensor-icon">${ic(spec.icon, 19)}</span>
        ${statusPill(st)}
      </div>
      <div class="detail-value"><strong>${fmtValue(kind, values[kind])}</strong><span>${spec.unit}</span></div>
      <p class="detail-sub">Ideal ${fmtRange(kind)}
        <span class="detail-change">${trend.dir === "up" ? ic("arrow-up", 9) : trend.dir === "down" ? ic("arrow-down", 9) : ""}${trend.text}</span>
      </p>
      ${tabs}
    </div>

    <div class="detail-section">
      <div class="detail-card">
        <div class="detail-card-head">
          <div><p>Tendencia</p><h3>Últimas lecturas</h3></div>
          <div class="mini-segmented" id="detailPeriod">
            <button data-period="24h" class="${state.detailPeriod === "24h" ? "is-active" : ""}">24 h</button>
            <button data-period="7d" class="${state.detailPeriod === "7d" ? "is-active" : ""}">7 d</button>
            <button data-period="30d" class="${state.detailPeriod === "30d" ? "is-active" : ""}">30 d</button>
          </div>
        </div>
        <div class="chart-wrap">${lineChart(kind, state.detailPeriod)}</div>
        <div class="chart-stats">${statsHTML(kind, state.detailPeriod)}</div>
      </div>
    </div>

    <div class="detail-section">
      <div class="detail-card">
        <div class="detail-card-head">
          <div><p>Rango ideal</p><h3>${fmtRange(kind)}</h3></div>
          ${statusPill(st)}
        </div>
        <div class="range-visual">${rangeVisual(kind)}</div>
      </div>
    </div>

    <div class="detail-section">
      <div class="placement-card">
        <span class="placement-icon">${ic("map-pin", 17)}</span>
        <div>
          <h3>Dónde colocarlo</h3>
          <p>${placementText(kind)}</p>
        </div>
      </div>
    </div>

    <div class="detail-section">
      <div class="detail-card">
        <div class="detail-card-head"><div><p>Buenas prácticas</p><h3>Cuidado del sensor</h3></div></div>
        <div class="tip-list">
          ${spec.tips.map((t) => `<div class="tip-item">${ic("check-circle", 13)}<span>${t}</span></div>`).join("")}
        </div>
      </div>
    </div>

    <div class="detail-section">
      <div class="detail-card">
        <div class="detail-card-head"><div><p>Registro</p><h3>Últimas lecturas</h3></div><span style="font-size:8px;color:var(--muted-2);font-weight:700">${spec.device}</span></div>
        <div class="recent-readings">${recentReadingsHTML(kind)}</div>
      </div>
    </div>

    <p class="version">Lecturas simuladas para la vista previa · Firebase se conecta en la app Flutter</p>`;
  }

  function renderDetail(keepScroll = false) {
    if (!state.detailKind) return;
    const spec = SENSORS[state.detailKind];
    const body = $("#detailBody");
    const scroll = keepScroll ? body.scrollTop : 0;
    $("#detailName").textContent = spec.name;
    $("#detailDevice").textContent = `${spec.device} · ${spec.metric}`;
    body.innerHTML = detailHTML(state.detailKind);
    body.scrollTop = scroll;
  }

  function openDetail(kind) {
    state.detailKind = kind;
    state.detailPeriod = "24h";
    renderDetail(false);
    const layer = $("#detailLayer");
    layer.classList.add("is-open");
    layer.setAttribute("aria-hidden", "false");
  }

  /* ----------------------------- Alerts ----------------------------- */

  function alertIcon(kind) {
    return SENSORS[kind]?.icon || "alert";
  }

  function renderAlerts() {
    const unread = ALERTS.filter((a) => a.unread).length;
    const visible = ALERTS.filter((a) => state.alertFilter !== "unread" || a.unread);
    const body = $("#alertsBody");
    body.innerHTML = `
      <div class="alert-summary">
        <span class="calm-icon">${ic("check-circle", 18)}</span>
        <div><strong>Todo en orden</strong><p>No hay alertas activas. ${ALERTS.length} eventos resueltos este mes.</p></div>
      </div>
      <div class="alert-filter">
        <button class="chip ${state.alertFilter === "all" ? "is-active" : ""}" data-alert-filter="all">Todas</button>
        <button class="chip ${state.alertFilter === "unread" ? "is-active" : ""}" data-alert-filter="unread">No leídas${unread ? ` · ${unread}` : ""}</button>
      </div>
      ${visible.length ? visible.map((a) => `<button class="alert-item ${a.unread ? "is-unread" : ""}" data-alert-id="${a.id}">
        <span class="event-icon ${a.resolved ? "ok" : ""}">${ic(alertIcon(a.kind), 17)}</span>
        <span class="event-copy" style="flex:1;min-width:0">
          <h3>${a.title}</h3>
          <p>${a.desc}</p>
          <time>${a.time} · ${a.resolved ? "Resuelto" : "Activo"}</time>
        </span>
        ${a.unread ? '<i style="width:7px;height:7px;border-radius:50%;background:#d9952f;flex:0 0 auto;margin-top:4px"></i>' : ""}
      </button>`).join("") : `<div class="alert-empty">No tienes alertas sin leer.</div>`}
      <p class="version">Las alertas se generan cuando una lectura sale del rango ideal.</p>`;
    const badge = $("#notifBadge");
    badge.textContent = String(unread);
    badge.style.display = unread ? "grid" : "none";
  }

  function openAlerts() {
    renderAlerts();
    const layer = $("#alertsLayer");
    layer.classList.add("is-open");
    layer.setAttribute("aria-hidden", "false");
    $("#alertsBody").scrollTop = 0;
  }

  function closeAlerts() {
    const layer = $("#alertsLayer");
    layer.classList.remove("is-open");
    layer.setAttribute("aria-hidden", "true");
  }

  function closeDetail() {
    const layer = $("#detailLayer");
    layer.classList.remove("is-open");
    layer.setAttribute("aria-hidden", "true");
  }

  function closeLayers() {
    closeDetail();
    closeAlerts();
  }

  /* ----------------------------- Navigation ----------------------------- */

  function setView(view) {
    state.view = view;
    document.querySelectorAll(".view").forEach((v) => {
      v.classList.toggle("is-active", v.dataset.view === view);
    });
    document.querySelectorAll(".tab").forEach((t) => {
      t.classList.toggle("is-active", t.dataset.go === view);
    });
    if (view === "history") renderHistory();
    if (view === "sensors") renderSensors();
  }

  let toastTimer = null;
  function toast(message) {
    const el = $("#toast");
    el.textContent = message;
    el.classList.add("is-visible");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.remove("is-visible"), 2200);
  }

  /* ----------------------------- Live tick ----------------------------- */

  const STEPS = { ph: 0.028, temp: 0.12, hum: 0.5, tds: 5, level: 0.15 };

  function tick(force = false) {
    const now = Date.now();
    KINDS.forEach((kind) => {
      const spec = SENSORS[kind];
      const base = BASE_VALUES[kind];
      const step = STEPS[kind];
      let next = values[kind] + (base - values[kind]) * 0.14 + (Math.random() - 0.5) * 2 * step;
      const idealSpan = spec.ideal[1] - spec.ideal[0];
      next = clamp(next, spec.ideal[0] + idealSpan * 0.06, spec.ideal[1] - idealSpan * 0.06);
      values[kind] = next;
      history[kind].push({ t: now, v: next });
    });

    const cutoff = now - 31 * 86400000;
    KINDS.forEach((kind) => {
      if (history[kind].length && history[kind][0].t < cutoff) {
        history[kind] = history[kind].filter((p) => p.t >= cutoff);
      }
    });

    updatedAt.value = now;
    renderHero();
    renderHomeCards();
    if (state.view === "sensors" || force) renderSensors();
    if (state.view === "history" || force) renderHistory();

    if (state.detailKind) {
      renderDetail(true);
    }
    if (force) toast("Lecturas actualizadas");
  }

  /* ----------------------------- Init & events ----------------------------- */

  function paintIcons() {
    const map = {
      brandIcon: ["leaf", 22],
      bellIcon: ["bell", 19],
      ringIcon: ["wifi", 21],
      wifiIcon: ["wifi", 11],
      refreshIcon: ["refresh", 10],
      chevSmall: ["chevron", 13],
      careIcon: ["lightbulb", 19],
      careArrow: ["chevron", 15],
      calmIcon: ["check", 16],
      tipIcon: ["info", 18],
      deviceIcon: ["cpu", 21],
      fbIcon: ["flame", 17],
      syncIcon: ["refresh", 17],
      alertIcon: ["bell", 17],
      levelIcon: ["waves", 17],
      summaryIcon: ["sun", 17],
      backIcon: ["back", 19],
      backIcon2: ["back", 19],
      infoIcon: ["info", 19],
      refreshSensorsIcon: ["refresh", 18],
      navHome: ["home", 20],
      navSensors: ["grid", 20],
      navHistory: ["chart", 20],
      navSettings: ["settings", 20]
    };
    Object.entries(map).forEach(([id, [name, size]]) => {
      const el = document.getElementById(id);
      if (el) el.innerHTML = ic(name, size);
    });
  }

  function updateClock() {
    const now = new Date();
    $("#clock").textContent = now.toLocaleTimeString("es-ES", { hour: "2-digit", minute: "2-digit" });
  }

  function bindEvents() {
    document.body.addEventListener("click", (event) => {
      const switchEl = event.target.closest("[data-switch]");
      if (switchEl) {
        switchEl.classList.toggle("is-on");
        toast(switchEl.classList.contains("is-on") ? "Ajuste activado" : "Ajuste desactivado");
        return;
      }

      const go = event.target.closest("[data-go]");
      if (go) {
        const dest = go.dataset.go;
        if (dest === "alerts") {
          openAlerts();
        } else {
          closeLayers();
          setView(dest);
        }
        return;
      }

      const groupBtn = event.target.closest("[data-open-group]");
      if (groupBtn) {
        const group = GROUPS.find((g) => g.id === groupBtn.dataset.openGroup);
        if (group) openDetail(group.kinds[0]);
        return;
      }

      const kindBtn = event.target.closest("[data-open-kind]");
      if (kindBtn) {
        openDetail(kindBtn.dataset.openKind);
        return;
      }

      const filter = event.target.closest("[data-filter]");
      if (filter) {
        state.filter = filter.dataset.filter;
        document.querySelectorAll("#filterChips .chip").forEach((c) => c.classList.toggle("is-active", c === filter));
        renderSensors();
        return;
      }

      const historyChip = event.target.closest("[data-history-kind]");
      if (historyChip) {
        state.historyKind = historyChip.dataset.historyKind;
        renderHistory();
        return;
      }

      const period = event.target.closest("[data-period]");
      if (period) {
        if (period.closest("#detailBody")) {
          state.detailPeriod = period.dataset.period;
          renderDetail(true);
        } else {
          state.period = period.dataset.period;
          renderHistory();
        }
        return;
      }

      const detailKind = event.target.closest("[data-detail-kind]");
      if (detailKind) {
        state.detailKind = detailKind.dataset.detailKind;
        renderDetail(true);
        return;
      }

      const alertItem = event.target.closest("[data-alert-id]");
      if (alertItem) {
        const alert = ALERTS.find((a) => a.id === alertItem.dataset.alertId);
        if (alert && alert.unread) {
          alert.unread = false;
          renderAlerts();
          renderHero();
          toast("Alerta marcada como leída");
        }
        return;
      }

      const alertFilter = event.target.closest("[data-alert-filter]");
      if (alertFilter) {
        state.alertFilter = alertFilter.dataset.alertFilter;
        renderAlerts();
        return;
      }
    });

    $("#bellBtn").addEventListener("click", openAlerts);
    $("#detailBack").addEventListener("click", closeDetail);
    $("#alertsBack").addEventListener("click", closeAlerts);
    $("#detailInfo").addEventListener("click", () => toast("Información del sensor y su ubicación recomendada"));
    $("#refreshSensors").addEventListener("click", () => tick(true));
    $("#careCard").addEventListener("click", () => openDetail("ph"));
    $("#markRead").addEventListener("click", () => {
      ALERTS.forEach((a) => { a.unread = false; });
      renderAlerts();
      renderHero();
      toast("Todas las alertas marcadas como leídas");
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape") closeLayers();
    });
  }

  function init() {
    paintIcons();
    seedHistory();
    renderHero();
    renderHomeCards();
    renderHistoryChips();
    renderSensors();
    renderHistory();
    renderAlerts();
    updateClock();
    bindEvents();
    setView("home");

    const params = new URLSearchParams(window.location.search);
    const view = params.get("view");
    if (["home", "sensors", "history", "settings"].includes(view)) setView(view);
    const sensor = params.get("sensor");
    if (sensor && SENSORS[sensor]) openDetail(sensor);
    if (params.get("alerts") === "1") openAlerts();

    setInterval(() => tick(false), 5000);
    setInterval(updateClock, 30000);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
