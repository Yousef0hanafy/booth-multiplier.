// Booth's algorithm reference model (mirrors verilog/booth_datapath.v + booth_controller.v)
// A is N+1 bits wide (guard bit), Q and M are N bits. Values are kept as unsigned bit patterns.
function boothSteps(m, q, N) {
  const maskN = (1 << N) - 1, maskA = (1 << (N + 1)) - 1;
  const M = m & maskN, Mext = ((m & maskN) | ((m < 0 ? 1 : 0) << N)) & maskA;
  let A = 0, Q = q & maskN, Q1 = 0, count = N;
  const rows = [{ phase: 'load', state: 'LOAD', count, A, Q, Q1, M }];
  while (count > 0) {
    const pair = ((Q & 1) << 1) | Q1;
    if (pair === 2) { A = (A - Mext) & maskA; rows.push({ phase: 'sub', state: 'SUB', count, A, Q, Q1, M, pair }); }
    else if (pair === 1) { A = (A + Mext) & maskA; rows.push({ phase: 'add', state: 'ADD', count, A, Q, Q1, M, pair }); }
    // arithmetic shift right [A | Q | Q1]
    const sign = (A >> N) & 1;
    Q1 = Q & 1;
    Q = ((Q >> 1) | ((A & 1) << (N - 1))) & maskN;
    A = ((A >> 1) | (sign << N)) & maskA;
    count--;
    rows.push({ phase: 'shift', state: 'SHIFT', count, A, Q, Q1, M, pair });
  }
  const raw = ((A & maskN) * (1 << N)) + Q;            // {A[N-1:0], Q}
  const product = raw >= 2 ** (2 * N - 1) ? raw - 2 ** (2 * N) : raw;
  rows.push({ phase: 'done', state: 'DONE', count, A, Q, Q1, M, product });
  return { rows, product, raw };
}
if (typeof module !== 'undefined') module.exports = { boothSteps };

// Clock-accurate model: one entry per clock cycle, exactly like the Verilog FSM.
// Each entry holds the state during that cycle and the register values AFTER its clock edge.
function boothCycles(m, q, N) {
  const maskN = (1 << N) - 1, maskA = (1 << (N + 1)) - 1;
  const Mext = ((m & maskN) | ((m < 0 ? 1 : 0) << N)) & maskA;
  let A = 0, Q = 0, Q1 = 0, M = 0, count = 0, step = 0;
  const out = [], push = (state, extra = {}) => out.push({ state, A, Q, Q1, M, count, step, ...extra });
  push('IDLE', { note: 'start' });
  A = 0; Q = q & maskN; Q1 = 0; M = m & maskN; count = N; push('LOAD');
  while (true) {
    const pair = ((Q & 1) << 1) | Q1;
    if (count === 0) { push('CHECK', { pair, zero: true }); break; }
    step++;
    push('CHECK', { pair });
    if (pair === 2) { A = (A - Mext) & maskA; push('SUB', { pair }); }
    else if (pair === 1) { A = (A + Mext) & maskA; push('ADD', { pair }); }
    const sign = (A >> N) & 1;
    Q1 = Q & 1; Q = ((Q >> 1) | ((A & 1) << (N - 1))) & maskN; A = ((A >> 1) | (sign << N)) & maskA; count--;
    push('SHIFT', { pair });
  }
  const raw = ((A & maskN) * (1 << N)) + Q;
  const product = raw >= 2 ** (2 * N - 1) ? raw - 2 ** (2 * N) : raw;
  push('DONE', { product });
  return { cycles: out, product };
}
if (typeof module !== 'undefined') module.exports.boothCycles = boothCycles;
