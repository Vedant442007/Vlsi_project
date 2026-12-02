* Isolated bit-0 TSPC propagate register, P = A XOR B.
.include TSMC_180nm.txt
.include cla4_cells.inc
.temp 27

Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 1n 30p 30p 970p 2n)
Va a 0 PWL(0 0 1.5n 0 1.53n 1.8 3.5n 1.8 3.53n 0)
Vb b 0 0
Xia a ab vdd 0 inv wn=4 wp=8
Xib b bb vdd 0 inv wn=4 wp=8
Xdut a ab b bb clk p pb vdd 0 tspc_p
Cp p 0 5f
Cpb pb 0 5f

.tran 2p 6n 1.3n 2p

.control
run
* A changes between captures. P must hold before CLK rises and Pbar must be complementary.
let observed = 2*(v(p) gt 0.9) + (v(pb) gt 0.9)
meas tran before_set find observed at=2.8n
meas tran after_set find observed at=3.4n
meas tran before_clear find observed at=4.8n
meas tran after_clear find observed at=5.4n
if abs(before_set - 1) > 0.1 or abs(after_set - 2) > 0.1 or abs(before_clear - 2) > 0.1 or abs(after_clear - 1) > 0.1
  echo FAIL: Propagate or complement did not match the captured XOR.
  quit 1
end
echo PASS: P captured 0, 1, 0 on rising CLK and Pbar was complementary.

if $?batchmode
  quit
end
set color0=white color1=black color2=blue color3=darkgreen color4=purple color5=red color6=darkorange
set xbrushwidth=2
let t_ns = time*1e9
let clk_trace = v(clk) + 9.6
let a_trace = v(a) + 7.2
let b_trace = v(b) + 4.8
let p_trace = v(p) + 2.4
let pbar_trace = v(pb)
plot clk_trace a_trace b_trace p_trace pbar_trace vs t_ns xlimit 1 6 ylimit -0.25 11.75 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "TSPC propagate: P = A XOR B"
.endc
.end
