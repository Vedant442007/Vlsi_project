* Isolated bit-0 TSPC generate register, G = A AND B.
.include TSMC_180nm.txt
.include cla4_cells.inc
.temp 27

Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 1n 30p 30p 970p 2n)
Va a 0 1.8
Vb b 0 PWL(0 0 1.5n 0 1.53n 1.8 3.5n 1.8 3.53n 0)
Xdut a b clk g vdd 0 tspc_g
Cg g 0 5f

.tran 2p 6n 1.3n 2p

.control
run
* B changes between captures. G must hold until CLK rises.
let observed = v(g) gt 0.9
meas tran before_set find observed at=2.8n
meas tran after_set find observed at=3.4n
meas tran before_clear find observed at=4.8n
meas tran after_clear find observed at=5.4n
if abs(before_set - 0) > 0.1 or abs(after_set - 1) > 0.1 or abs(before_clear - 1) > 0.1 or abs(after_clear - 0) > 0.1
  echo FAIL: Generate did not match the captured AND.
  quit 1
end
echo PASS: G captured 0, 1, 0 on rising CLK.

if $?batchmode
  quit
end
set color0=white color1=black color2=blue color3=darkgreen color4=purple color5=red
set xbrushwidth=2
let t_ns = time*1e9
let clk_trace = v(clk) + 7.2
let a_trace = v(a) + 4.8
let b_trace = v(b) + 2.4
let g_trace = v(g)
plot clk_trace a_trace b_trace g_trace vs t_ns xlimit 1 6 ylimit -0.25 9.35 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "TSPC generate: G = A AND B"
.endc
.end
