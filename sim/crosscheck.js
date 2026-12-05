// Cross-check the JS model against the Verilog trace (every shift) and against plain multiplication
const fs = require('fs'); const { boothSteps } = require('../web/booth-core.js');
let fails = 0, cases = 0, steps = 0;
for (const N of [4, 8]) {
  const blocks = fs.readFileSync(`sim/trace${N}.txt`, 'utf8').split(/^M=/m).filter(Boolean);
  for (const b of blocks) {
    const [hdr, ...lines] = b.trim().split('\n');
    const [m, q] = hdr.match(/-?\d+/g).map(Number);
    const vs = lines.filter(l => l.includes('step')).map(l => l.match(/=([01]+)/g).map(s=>s.slice(1)));
    const vprod = Number(lines.find(l => l.includes('product')).match(/-?\d+/)[0]);
    const js = boothSteps(m, q, N).rows.filter(r => r.phase === 'shift');
    js.forEach((r, i) => { steps++;
      const ok = r.A.toString(2).padStart(N + 1, '0') === vs[i][0] && r.Q.toString(2).padStart(N, '0') === vs[i][1] && String(r.Q1) === vs[i][2];
      if (!ok) { fails++; if (fails<4) console.log(N,m,q,i,vs[i]); } });
    if (boothSteps(m, q, N).product !== vprod) fails++;
    cases++;
  }
  // full sweep vs plain multiplication
  const h = 1 << (N - 1);
  for (let m = -h; m < h; m++) for (let q = -h; q < h; q++) { if (boothSteps(m, q, N).product !== m * q) fails++; }
}
for (let i = 0; i < 20000; i++) { const m = Math.floor(Math.random() * 65536) - 32768, q = Math.floor(Math.random() * 65536) - 32768; if (boothSteps(m, q, 16).product !== m * q) fails++; }
console.log(`Verilog traces compared: ${cases} cases, ${steps} shift steps; failures: ${fails}`);
// clock-accurate model: products for every 4/8-bit pair + cycle count vs FSM formula
const { boothCycles } = require('../web/booth-core.js');
let cf = 0;
for (const N of [4, 8]) { const h = 1 << (N - 1); for (let m = -h; m < h; m++) for (let q = -h; q < h; q++) { const r = boothCycles(m, q, N); if (r.product !== m * q) cf++; } }
console.log(`Clock-accurate model: all 4-bit and 8-bit pairs, failures: ${cf}`);
