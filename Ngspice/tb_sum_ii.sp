* Isolated CLA4 bit-0 sum selector, S = P XOR C.
.include TSMC_180nm.txt
.include cla4_cells.inc
.temp 27

Vdd vdd 0 1.8
Vp p 0 1.8
Vpb pb 0 0
Vc c 0 PWL(0 0 1n 0 1.03n 1.8 3n 1.8 3.03n 0)
Xdut p pb c s vdd 0 sum_ii wn=6 wp=6 wtn=4 wtp=4
Cs s 0 5f

.tran 2p 4n 0 2p

.control
run
let observed = v(s) gt 0.9
meas tran before_pulse find observed at=0.8n
meas tran during_pulse find observed at=2n
meas tran after_pulse find observed at=3.8n
if abs(before_pulse - 1) > 0.1 or abs(during_pulse - 0) > 0.1 or abs(after_pulse - 1) > 0.1
  echo FAIL: Sum did not select P for C=0 and Pbar for C=1.
  quit 1
end
echo PASS: S followed 1, 0, 1 with P=1 while C pulsed high.

if $?batchmode
  quit
end
set color0=white color1=black color2=blue color3=darkgreen color4=purple color5=red
set xbrushwidth=2
let t_ns = time*1e9
let p_trace = v(p) + 7.2
let pbar_trace = v(pb) + 4.8
let c_trace = v(c) + 2.4
let sum_trace = v(s)
plot p_trace pbar_trace c_trace sum_trace vs t_ns xlimit 0 4 ylimit -0.25 9.35 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "Sum selector: S = P XOR C"
.endc
.end
