# Build web/index.html: inject the JS model, Verilog sources, test log and waveform
import json, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
t = (root/'web/template.html').read_text()
files = {n: (root/'verilog'/n).read_text() for n in ['booth_multiplier.v','booth_datapath.v','booth_controller.v','booth_tb.v']}
files['test_results.txt'] = (root/'sim/test_results.txt').read_text() + '\n' + (root/'sim/crosscheck_results.txt').read_text()
safe = lambda o: json.dumps(o).replace('</', '<\\/')
import re
core = re.sub(r"^if \(typeof module.*$", '', (root/'web/booth-core.js').read_text(), flags=re.M)
t = t.replace('/*CORE*/', core).replace('/*FILES*/', safe(files))
(root/'web/index.html').write_text(t)
print(len(t))
