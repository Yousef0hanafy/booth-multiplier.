# Extract the worked-example waveform from the Verilog VCD into JSON for the web page
import json, sys
want = {'clk':'booth_tb.clk','start':'booth_tb.start','state':'booth_tb.uut.state','A':'booth_tb.A','Q':'booth_tb.Q','Q_1':'booth_tb.Q_1','done':'booth_tb.done','product':'booth_tb.product'}
ids, scope, wid = {}, [], {}
data = {k: [] for k in want}; t = 0; on = True; stop = None
for line in open(sys.argv[1]):
    p = line.split()
    if not p: continue
    if p[0] == '$scope': scope.append(p[2])
    elif p[0] == '$upscope': scope.pop()
    elif p[0] == '$var':
        full = '.'.join(scope + [p[4]])
        for k, v in want.items():
            if v == full and p[3] not in ids: ids[p[3]] = k; wid[k] = int(p[2])
    elif p[0] == '$dumpoff': stop = t; break
    elif p[0].startswith('#'): t = int(p[0][1:])
    elif p[0][0] in '01xz' and len(p) == 1 and p[0][1:] in ids: data[ids[p[0][1:]]].append([t, p[0][0]])
    elif p[0][0] == 'b' and len(p) == 2 and p[1] in ids: data[ids[p[1]]].append([t, p[0][1:]])
json.dump({'end': stop or t, 'width': wid, 'sig': data}, open(sys.argv[2], 'w'))
print(stop, {k: len(v) for k, v in data.items()})
