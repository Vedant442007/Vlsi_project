* Directed carry-propagation waveform at the documented clock limit.
* A = 0xFF, B = 0. Cin rises and falls with both operands fixed.
.include TSMC_180nm.txt
.include cla4_cells.inc
.include cla8_cells.inc

.param T=820p w=50p adv=200p tr=30p
Vdd vdd 0 1.8
Va one 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Vcin cin 0 PWL(0 0 {3.6*T} 0 {3.6*T+tr} 1.8 {6.6*T} 1.8 {6.6*T+tr} 0)
Vmode mode 0 1.8
Xdut one one one one one one one one 0 0 0 0 0 0 0 0 cin mode clk phi
+ s0 s1 s2 s3 s4 s5 s6 s7 c4 c8 vdd 0 cla8_simd

.save v(clk) v(cin) v(s0) v(s1) v(s2) v(s3) v(s4) v(s5) v(s6) v(s7) v(c8) v(c4)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6
.tran 1p {9*T} 0 1p

.control
set num_threads=1
run
set curplottitle = Vedant-Bhosale-2025102031-II-CLA8-pre-mode1

* Word = {Cout, sum} or {C4, C8, sum}. Check the registered outputs at three settled points.
let encoded = 1*(v(s0) gt 0.9) + 2*(v(s1) gt 0.9) + 4*(v(s2) gt 0.9) + 8*(v(s3) gt 0.9) + 16*(v(s4) gt 0.9) + 32*(v(s5) gt 0.9) + 64*(v(s6) gt 0.9) + 128*(v(s7) gt 0.9) + 256*(v(c8) gt 0.9) + 512*(v(c4) gt 0.9)
meas tran word_before find encoded at=3075p
meas tran word_high find encoded at=4715p
meas tran word_after find encoded at=7175p
if abs(word_before-255) > 0.1 or abs(word_high-752) > 0.1 or abs(word_after-255) > 0.1
  echo FAIL: Unexpected registered output word.
  quit 1
end
echo PASS: Registered outputs matched 255 752 255.

if $?batchmode
  quit
else
  set color0=white color1=black color2=blue color3=red color4=darkgreen
  set color5=purple color6=darkorange color7=deepskyblue color8=magenta
  set xbrushwidth=3
  let t_ns = time*1e9
  * Offset successive voltage traces by 2.4 V for readability.
  let clk_trace = v(clk) + 14.4
  let cin_trace = v(cin) + 12
  let s0_trace = v(s0) + 9.6
  let s4_trace = v(s4) + 7.2
  let s7_trace = v(s7) + 4.8
  let c4_trace = v(c4) + 2.4
  let c8_trace = v(c8) + 0
  plot clk_trace cin_trace s0_trace s4_trace s7_trace c4_trace c8_trace vs t_ns xlimit 2.6650 7.2980 ylimit -0.25 16.45 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "Vedant-Bhosale-2025102031-II-CLA8-pre-mode1"
end
.endc
.end
