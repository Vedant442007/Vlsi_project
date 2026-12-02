* CLA4 delay from C0 to C4 with A=1111 and B=0000.
.include TSMC_180nm.txt
.include cla4_cells.inc

.param T=500p w=25p adv=200p tr=30p
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Vcin cin 0 PULSE(0 1.8 {3.6*T} {tr} {tr} {3*T-tr} {10*T})

Xdut vdd vdd vdd vdd 0 0 0 0 cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_reg
.save v(xdut.c0) v(xdut.c4)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6
.csparam period={T}

.control
set num_threads=1
let stop = 5*period
tran 1p $&stop 0 1p
let start = 4*period
let tpd = -1
meas tran tpd trig v(xdut.c0) val=0.9 rise=1 td=$&start targ v(xdut.c4) val=0.9 rise=1 td=$&start
if tpd <= 0
  quit 1
end
let tpd_ps = tpd*1e12
print tpd_ps
quit
.endc
.end
