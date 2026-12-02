* Part II(a): registered Cin0 to the S7 output-register input, SIMD mode 0.
.include TSMC_180nm.txt
.include cla8_post.inc
.include cla8_direct_post.inc

.param T=960p w=75p adv=200p tr=30p
.csparam period={T}
Vdd vdd 0 1.8
Vone one 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Vcin cin 0 PULSE(0 1.8 {3.6*T} {tr} {tr} {T-tr} {10*T})
Xbase one one one one one one one one 0 0 0 0 0 0 0 0 cin clk phi
+ b0 b1 b2 b3 b4 b5 b6 b7 bc4 bc8 vdd 0 cla8_direct_pex
Xsimd one one one one one one one one 0 0 0 0 0 0 0 0 cin 0 clk phi
+ s0 s1 s2 s3 s4 s5 s6 s7 sc4 sc8 vdd 0 cla8_pex
.save v(xbase.l_c0) v(xbase.h_m3) v(xsimd.l_c0) v(xsimd.h_m3)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
let stop = 5*period
tran 1p $&stop 0 1p
let launch = 4*period
let delay_base = -1
let delay_simd = -1
meas tran delay_base trig v(xbase.l_c0) val=0.9 rise=1 td=$&launch targ v(xbase.h_m3) val=0.9 fall=1 td=$&launch
meas tran delay_simd trig v(xsimd.l_c0) val=0.9 rise=1 td=$&launch targ v(xsimd.h_m3) val=0.9 fall=1 td=$&launch
if delay_base <= 0 or delay_simd <= 0
  echo FAIL: missing C0-to-S7 transition
  quit 1
end
let baseline_tpd_ps = delay_base*1e12
let simd_tpd_ps = delay_simd*1e12
let delay_penalty_ps = simd_tpd_ps-baseline_tpd_ps
let delay_penalty_pct = 100*delay_penalty_ps/baseline_tpd_ps
print baseline_tpd_ps simd_tpd_ps delay_penalty_ps delay_penalty_pct
quit
.endc
.end
