* Isolated CLA8 high-skew NOR, ch0 = NOT(X4 OR modeq).
.include TSMC_180nm.txt
.include cla4_cells.inc
.include cla8_cells.inc
.temp 27

Vdd vdd 0 1.8
* X4 starts high in precharge and falls for a carry in wide mode.
Vx4 x4 0 PWL(0 1.8 1n 1.8 1.03n 0 3n 0 3.03n 1.8)
Vmode modeq 0 0
Xdut x4 modeq ch0 vdd 0 nor2hs
Cch0 ch0 0 5f

.tran 2p 4n 0 2p

.control
run
let observed = v(ch0) gt 0.9
meas tran before_pulse find observed at=0.8n
meas tran during_pulse find observed at=2n
meas tran after_pulse find observed at=3.8n
if abs(before_pulse - 0) > 0.1 or abs(during_pulse - 1) > 0.1 or abs(after_pulse - 0) > 0.1
  echo FAIL: CLA8 NOR did not pass the carry in wide mode.
  quit 1
end
echo PASS: ch0 followed 0, 1, 0 with modeq=0 while X4 pulsed low.

if $?batchmode
  quit
end
set color0=white color1=black color2=blue color3=darkgreen color4=red
set xbrushwidth=2
let t_ns = time*1e9
let x4_trace = v(x4) + 4.8
let modeq_trace = v(modeq) + 2.4
let ch0_trace = v(ch0)
plot x4_trace modeq_trace ch0_trace vs t_ns xlimit 0 4 ylimit -0.25 6.95 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "CLA8 carry NOR: Wide mode"
.endc
.end
