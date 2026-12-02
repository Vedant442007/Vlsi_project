* Average CLA4 rail power and PDP at the post-layout operating period.
.include TSMC_180nm.txt
.include cla4_post.inc

.param T=600p w=50p adv=200p tr=30p tin=0.6 timing=0
.csparam period={T}
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})

.if (timing == 0)
Va0  a0  0 PULSE(0 1.8 {tin*T}        {tr} {tr} {1*T-tr}   {2*T})
Va1  a1  0 PULSE(0 1.8 {tin*T+1*T}    {tr} {tr} {2*T-tr}   {4*T})
Va2  a2  0 PULSE(0 1.8 {tin*T+3*T}    {tr} {tr} {4*T-tr}   {8*T})
Va3  a3  0 PULSE(0 1.8 {tin*T+7*T}    {tr} {tr} {8*T-tr}   {16*T})
Vb0  b0  0 PULSE(0 1.8 {tin*T+15*T}   {tr} {tr} {16*T-tr}  {32*T})
Vb1  b1  0 PULSE(0 1.8 {tin*T+31*T}   {tr} {tr} {32*T-tr}  {64*T})
Vb2  b2  0 PULSE(0 1.8 {tin*T+63*T}   {tr} {tr} {64*T-tr}  {128*T})
Vb3  b3  0 PULSE(0 1.8 {tin*T+127*T}  {tr} {tr} {128*T-tr} {256*T})
Vcin cin 0 PULSE(0 1.8 {tin*T+255*T}  {tr} {tr} {256*T-tr} {512*T})
.else
* Sensitize the critical C0-to-C4 path with A=15 and B=0.
Va0 a0 0 1.8
Va1 a1 0 1.8
Va2 a2 0 1.8
Va3 a3 0 1.8
Vb0 b0 0 0
Vb1 b1 0 0
Vb2 b2 0 0
Vb3 b3 0 0
Vcin cin 0 PWL(0 0 {3.6*T} 0 {3.6*T+tr} 1.8 {6.6*T} 1.8 {6.6*T+tr} 0)
.endif

Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_pex
.save i(vdd) v(xdut.c0) v(xdut.c4)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
let start = 2*period
let finish = 514*period
tran 10p $&finish 0 20p
meas tran iavg avg i(vdd) from=$&start to=$&finish
let average_power_mw = -1800*iavg
set power_mw = $&average_power_mw

alterparam timing = 1
reset
let finish = 9*period
tran 1p $&finish 0 1p
let start = 4*period
let tpd = -1
meas tran tpd trig v(xdut.c0) val=0.9 rise=1 td=$&start targ v(xdut.c4) val=0.9 rise=1 td=$&start
if tpd <= 0 or tpd >= period
  echo FAIL: missing C0-to-C4 delay
  quit 1
end
let average_power_mw = $power_mw
let critical_tpd_ps = tpd*1e12
let pdp_pj = average_power_mw*critical_tpd_ps/1000
print average_power_mw critical_tpd_ps pdp_pj
quit
.endc
.end
