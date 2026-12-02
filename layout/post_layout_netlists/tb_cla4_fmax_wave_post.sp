* Directed carry-propagation waveform at the documented clock limit.
* A = 0xF, B = 0. Cin rises and falls with both operands fixed.
.include TSMC_180nm.txt
.include cla4_post.inc

.param T=630p w=50p adv=200p tr=30p
Vdd vdd 0 1.8
Va one 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Vcin cin 0 PWL(0 0 {3.6*T} 0 {3.6*T+tr} 1.8 {6.6*T} 1.8 {6.6*T+tr} 0)
Xdut one one one one 0 0 0 0 cin clk phi
+ s0 s1 s2 s3 cout vdd 0 cla4_pex

.save v(clk) v(cin) v(s0) v(s1) v(s2) v(s3) v(cout)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6
.tran 1p {9*T} 0 1p

.control
set num_threads=1
run
set curplottitle = Vedant-Bhosale-2025102031-I-CLA4-post

* Word = {Cout, sum} or {C4, C8, sum}. Check the registered outputs at three settled points.
let encoded = 1*(v(s0) gt 0.9) + 2*(v(s1) gt 0.9) + 4*(v(s2) gt 0.9) + 8*(v(s3) gt 0.9) + 16*(v(cout) gt 0.9)
meas tran word_before find encoded at=2362.5p
meas tran word_high find encoded at=3622.5p
meas tran word_after find encoded at=5512.5p
if abs(word_before-15) > 0.1 or abs(word_high-16) > 0.1 or abs(word_after-15) > 0.1
  echo FAIL: Unexpected registered output word.
  quit 1
end
echo PASS: Registered outputs matched 15 16 15.

if $?batchmode
  quit
else
  set color0=white color1=black color2=blue color3=red color4=darkgreen
  set color5=purple color6=darkorange color7=deepskyblue color8=magenta
  set xbrushwidth=3
  let t_ns = time*1e9
  * Offset successive voltage traces by 2.4 V for readability.
  let clk_trace = v(clk) + 9.6
  let cin_trace = v(cin) + 7.2
  let s0_trace = v(s0) + 4.8
  let s3_trace = v(s3) + 2.4
  let cout_trace = v(cout) + 0
  plot clk_trace cin_trace s0_trace s3_trace cout_trace vs t_ns xlimit 2.0475 5.6070 ylimit -0.25 11.65 xlabel "Time (ns)" ylabel "Voltage with offsets (V)" title "Vedant-Bhosale-2025102031-I-CLA4-post"
end
.endc
.end
