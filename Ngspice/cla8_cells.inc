
.subckt domg_c4x p0 p1 p2 p3 gg0 gg1 gg2 gg3 c0 phi c4 x vdd gnd
+ wfoot=90 wc0=36 wp0=31 wp1=25 wp2=15 wp3=8 wpre=16 wpre2=6 wpf=12 wkp=4 lkp=6 win=4 wip=24 wgh0=16 wgh1=7 wgh2=5 wgh3=5
MPC x phi vdd vdd CMOSP W={wpre*lam} L={2*lam} AS={wpre*lam*dl} AD={wpre*lam*dl} PS={2*(wpre*lam+dl)} PD={2*(wpre*lam+dl)}
MPN0 m0 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MPF f phi vdd vdd CMOSP W={wpf*lam} L={2*lam} AS={wpf*lam*dl} AD={wpf*lam*dl} PS={2*(wpf*lam+dl)} PD={2*(wpf*lam+dl)}
MPN1 m1 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MPN2 m2 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MPN3 m3 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MNP3 x p3 m3 gnd CMOSN W={wp3*lam} L={2*lam} AS={wp3*lam*dl} AD={wp3*lam*dl} PS={2*(wp3*lam+dl)} PD={2*(wp3*lam+dl)}
MNP2 m3 p2 m2 gnd CMOSN W={wp2*lam} L={2*lam} AS={wp2*lam*dl} AD={wp2*lam*dl} PS={2*(wp2*lam+dl)} PD={2*(wp2*lam+dl)}
MNP1 m2 p1 m1 gnd CMOSN W={wp1*lam} L={2*lam} AS={wp1*lam*dl} AD={wp1*lam*dl} PS={2*(wp1*lam+dl)} PD={2*(wp1*lam+dl)}
MNP0 m1 p0 m0 gnd CMOSN W={wp0*lam} L={2*lam} AS={wp0*lam*dl} AD={wp0*lam*dl} PS={2*(wp0*lam+dl)} PD={2*(wp0*lam+dl)}
MNC0 m0 c0 f gnd CMOSN W={wc0*lam} L={2*lam} AS={wc0*lam*dl} AD={wc0*lam*dl} PS={2*(wc0*lam+dl)} PD={2*(wc0*lam+dl)}
MNF f phi gnd gnd CMOSN W={wfoot*lam} L={2*lam} AS={wfoot*lam*dl} AD={wfoot*lam*dl} PS={2*(wfoot*lam+dl)} PD={2*(wfoot*lam+dl)}
MNG3 x gg3 f gnd CMOSN W={wgh3*lam} L={2*lam} AS={wgh3*lam*dl} AD={wgh3*lam*dl} PS={2*(wgh3*lam+dl)} PD={2*(wgh3*lam+dl)}
MNG2 m3 gg2 f gnd CMOSN W={wgh2*lam} L={2*lam} AS={wgh2*lam*dl} AD={wgh2*lam*dl} PS={2*(wgh2*lam+dl)} PD={2*(wgh2*lam+dl)}
MNG1 m2 gg1 f gnd CMOSN W={wgh1*lam} L={2*lam} AS={wgh1*lam*dl} AD={wgh1*lam*dl} PS={2*(wgh1*lam+dl)} PD={2*(wgh1*lam+dl)}
MNG0 m1 gg0 f gnd CMOSN W={wgh0*lam} L={2*lam} AS={wgh0*lam*dl} AD={wgh0*lam*dl} PS={2*(wgh0*lam+dl)} PD={2*(wgh0*lam+dl)}
Xi x c4 vdd gnd inv wn={win} wp={wip}
MPK x c4 vdd vdd CMOSP W={wkp*lam} L={lkp*lam} AS={wkp*lam*dl} AD={wkp*lam*dl} PS={2*(wkp*lam+dl)} PD={2*(wkp*lam+dl)}
.ends domg_c4x


.subckt nor2hs a b y vdd gnd wpx=48 wpm=144 wnx=6 wnm=4
MPM n1 b vdd vdd CMOSP W={wpm*lam} L={2*lam} AS={wpm*lam*dl} AD={wpm*lam*dl} PS={2*(wpm*lam+dl)} PD={2*(wpm*lam+dl)}
MPX y  a n1  vdd CMOSP W={wpx*lam} L={2*lam} AS={wpx*lam*dl} AD={wpx*lam*dl} PS={2*(wpx*lam+dl)} PD={2*(wpx*lam+dl)}
MNX y  a gnd gnd CMOSN W={wnx*lam} L={2*lam} AS={wnx*lam*dl} AD={wnx*lam*dl} PS={2*(wnx*lam+dl)} PD={2*(wnx*lam+dl)}
MNM y  b gnd gnd CMOSN W={wnm*lam} L={2*lam} AS={wnm*lam*dl} AD={wnm*lam*dl} PS={2*(wnm*lam+dl)} PD={2*(wnm*lam+dl)}
.ends nor2hs

.subckt latch_lo d phib phii q vdd gnd
Xt1 d  xl phib phii vdd gnd tg
Xi1 xl xb vdd gnd inv wn=4 wp=8
Xi2 xb q  vdd gnd inv wn=8 wp=16
Xi3 xb xf vdd gnd inv wn=4 wp=4 l=4
Xt2 xf xl phii phib vdd gnd tg
.ends latch_lo

.subckt cla4_lo a0 a1 a2 a3 b0 b1 b2 b3 cin mode clk phi s0 s1 s2 s3 cout ch0 vdd gnd
+ wpx=48 wpm=144 wnx=6 wnm=4
Xphi1 phi phib vdd gnd inv wn=16 wp=32
Xphi2 phib phii vdd gnd inv wn=64 wp=128
Xia0 a0 a0b vdd gnd inv wn=4 wp=8
Xia1 a1 a1b vdd gnd inv wn=4 wp=8
Xia2 a2 a2b vdd gnd inv wn=4 wp=8
Xia3 a3 a3b vdd gnd inv wn=4 wp=8
Xib0 b0 b0b vdd gnd inv wn=4 wp=8
Xib1 b1 b1b vdd gnd inv wn=4 wp=8
Xib2 b2 b2b vdd gnd inv wn=4 wp=8
Xib3 b3 b3b vdd gnd inv wn=4 wp=8
Xrp0 a0 a0b b0 b0b clk p0 pb0 vdd gnd tspc_p 
Xrg0 a0 b0 clk g0 vdd gnd tspc_g 
Xrp1 a1 a1b b1 b1b clk p1 pb1 vdd gnd tspc_p 
Xrg1 a1 b1 clk g1 vdd gnd tspc_g 
Xrp2 a2 a2b b2 b2b clk p2 pb2 vdd gnd tspc_p wqn=16 wqp=32
Xrg2 a2 b2 clk g2 vdd gnd tspc_g 
Xrp3 a3 a3b b3 b3b clk p3 pb3 vdd gnd tspc_p wqn=16 wqp=32
Xrg3 a3 b3 clk g3 vdd gnd tspc_g 
Xrc cin clk c0 c0b vdd gnd dff_in wqn=24 wqp=48 w3p=24 w3nt=12 w3nb=12 w2n=10 w1p=8 w1n=6
Xcla p0 p1 g0 g1 c0 phii c1 c2 vdd gnd modl2g wpre=24 wpn0=12 wpf=20
Xd3 p0 p1 p2 g0 g1 g2 c0 phii c3 vdd gnd domg_c3 wpre=24 wpre2=12 wpf=20 wp2=24
Xd4 p0 p1 p2 p3 g0 g1 g2 g3 c0 phii c4 x4 vdd gnd domg_c4x wpre=24 wpre2=12 wpf=20 wp2=24 wp3=16
Xsm0 p0 pb0 c0 m0 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm1 p1 pb1 c1 m1 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm2 p2 pb2 c2 m2 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm3 p3 pb3 c3 m3 vdd gnd sum_ii wn=8 wp=8 wtn=4 wtp=6
Xfs0 m0 clk s0 vdd gnd dff_out wqn=6 wqp=12
Xfs1 m1 clk s1 vdd gnd dff_out wqn=6 wqp=12
Xfs2 m2 clk s2 vdd gnd dff_out wqn=6 wqp=12
Xfs3 m3 clk s3 vdd gnd dff_out wqn=6 wqp=12
Xld0 s0 ld0 vdd gnd inv wn=10 wp=20
Xld1 s1 ld1 vdd gnd inv wn=10 wp=20
Xld2 s2 ld2 vdd gnd inv wn=10 wp=20
Xld3 s3 ld3 vdd gnd inv wn=10 wp=20
Xfco c4 clk cout vdd gnd dff_out 
Xml mode phib phii modeq vdd gnd latch_lo
Xgc x4 modeq ch0 vdd gnd nor2hs wpx={wpx} wpm={wpm} wnx={wnx} wnm={wnm}
.ends cla4_lo

.subckt cla4_hi a0 a1 a2 a3 b0 b1 b2 b3 c0 clk phi s0 s1 s2 s3 cout vdd gnd
Xphi1 phi phib vdd gnd inv wn=16 wp=32
Xphi2 phib phii vdd gnd inv wn=64 wp=128
Xia0 a0 a0b vdd gnd inv wn=4 wp=8
Xia1 a1 a1b vdd gnd inv wn=4 wp=8
Xia2 a2 a2b vdd gnd inv wn=4 wp=8
Xia3 a3 a3b vdd gnd inv wn=4 wp=8
Xib0 b0 b0b vdd gnd inv wn=4 wp=8
Xib1 b1 b1b vdd gnd inv wn=4 wp=8
Xib2 b2 b2b vdd gnd inv wn=4 wp=8
Xib3 b3 b3b vdd gnd inv wn=4 wp=8
Xrp0 a0 a0b b0 b0b clk p0 pb0 vdd gnd tspc_p 
Xrg0 a0 b0 clk g0 vdd gnd tspc_g 
Xrp1 a1 a1b b1 b1b clk p1 pb1 vdd gnd tspc_p 
Xrg1 a1 b1 clk g1 vdd gnd tspc_g 
Xrp2 a2 a2b b2 b2b clk p2 pb2 vdd gnd tspc_p wqn=16 wqp=32
Xrg2 a2 b2 clk g2 vdd gnd tspc_g 
Xrp3 a3 a3b b3 b3b clk p3 pb3 vdd gnd tspc_p wqn=16 wqp=32
Xrg3 a3 b3 clk g3 vdd gnd tspc_g 
Xcla p0 p1 g0 g1 c0 phii c1 c2 vdd gnd modl2g wpre=24 wpn0=12 wpf=20
Xd3 p0 p1 p2 g0 g1 g2 c0 phii c3 vdd gnd domg_c3 wpre=24 wpre2=12 wpf=20 wp2=24
Xd4 p0 p1 p2 p3 g0 g1 g2 g3 c0 phii c4 vdd gnd domg_c4 wpre=24 wpre2=12 wpf=20 wp2=24 wp3=16
Xsm0 p0 pb0 c0 m0 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm1 p1 pb1 c1 m1 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm2 p2 pb2 c2 m2 vdd gnd sum_ii wn=6 wp=6 wtn=4 wtp=4
Xsm3 p3 pb3 c3 m3 vdd gnd sum_ii wn=8 wp=8 wtn=4 wtp=6
Xfs0 m0 clk s0 vdd gnd dff_out wqn=6 wqp=12
Xfs1 m1 clk s1 vdd gnd dff_out wqn=6 wqp=12
Xfs2 m2 clk s2 vdd gnd dff_out wqn=6 wqp=12
Xfs3 m3 clk s3 vdd gnd dff_out wqn=6 wqp=12
Xld0 s0 ld0 vdd gnd inv wn=10 wp=20
Xld1 s1 ld1 vdd gnd inv wn=10 wp=20
Xld2 s2 ld2 vdd gnd inv wn=10 wp=20
Xld3 s3 ld3 vdd gnd inv wn=10 wp=20
Xfco c4 clk cout vdd gnd dff_out 
.ends cla4_hi

.subckt cla8_simd a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin mode clk phi
+ s0 s1 s2 s3 s4 s5 s6 s7 c4o c8 vdd gnd
XL a0 a1 a2 a3 b0 b1 b2 b3 cin mode clk phi s0 s1 s2 s3 c4o ch0 vdd gnd cla4_lo
XH a4 a5 a6 a7 b4 b5 b6 b7 ch0 clk phi s4 s5 s6 s7 c8 vdd gnd cla4_hi
.ends cla8_simd
