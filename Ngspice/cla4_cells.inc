.param lam=0.09u
.param dl=0.45u

.subckt inv in out vdd gnd wn=4 wp=8 l=2
MP out in vdd vdd CMOSP W={wp*lam} L={l*lam} AS={wp*lam*dl} AD={wp*lam*dl} PS={2*(wp*lam+dl)} PD={2*(wp*lam+dl)}
MN out in gnd gnd CMOSN W={wn*lam} L={l*lam} AS={wn*lam*dl} AD={wn*lam*dl} PS={2*(wn*lam+dl)} PD={2*(wn*lam+dl)}
.ends inv

.subckt tg in out c cb vdd gnd wn=4 wp=8
MN in c  out gnd CMOSN W={wn*lam} L={2*lam} AS={wn*lam*dl} AD={wn*lam*dl} PS={2*(wn*lam+dl)} PD={2*(wn*lam+dl)}
MP in cb out vdd CMOSP W={wp*lam} L={2*lam} AS={wp*lam*dl} AD={wp*lam*dl} PS={2*(wp*lam+dl)} PD={2*(wp*lam+dl)}
.ends tg

.subckt tspc_core d clk qbi vdd gnd w1p=6 w1n=4 w2p=4 w2n=6 w3p=10 w3nt=6 w3nb=6
MP1 na d vdd vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MP2 x clk na vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MN1 x d gnd gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MP3 y clk vdd vdd CMOSP W={w2p*lam} L={2*lam} AS={w2p*lam*dl} AD={w2p*lam*dl} PS={2*(w2p*lam+dl)} PD={2*(w2p*lam+dl)}
MN2 y x nb gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MN3 nb clk gnd gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MP4 qbi y vdd vdd CMOSP W={w3p*lam} L={2*lam} AS={w3p*lam*dl} AD={w3p*lam*dl} PS={2*(w3p*lam+dl)} PD={2*(w3p*lam+dl)}
MN4 qbi clk nc gnd CMOSN W={w3nt*lam} L={2*lam} AS={w3nt*lam*dl} AD={w3nt*lam*dl} PS={2*(w3nt*lam+dl)} PD={2*(w3nt*lam+dl)}
MN5 nc y gnd gnd CMOSN W={w3nb*lam} L={2*lam} AS={w3nb*lam*dl} AD={w3nb*lam*dl} PS={2*(w3nb*lam+dl)} PD={2*(w3nb*lam+dl)}
.ends tspc_core

.subckt dff_in d clk q qb vdd gnd wqn=8 wqp=16 w1p=6 w1n=4 w2p=4 w2n=6 w3p=10 w3nt=6 w3nb=6
Xc  d clk qbi vdd gnd tspc_core w1p={w1p} w1n={w1n} w2p={w2p} w2n={w2n} w3p={w3p} w3nt={w3nt} w3nb={w3nb}
Xis qbi q  vdd gnd inv wn={wqn} wp={wqp}
Xiq q   qb vdd gnd inv wn={wqn} wp={wqp}
.ends dff_in

.subckt dff_out d clk q vdd gnd wqn=4 wqp=8 w1p=12 w1n=4 w2p=4 w2n=6 w3p=4 w3nt=4 w3nb=4
Xc  d clk qbi vdd gnd tspc_core w1p={w1p} w1n={w1n} w2p={w2p} w2n={w2n} w3p={w3p} w3nt={w3nt} w3nb={w3nb}
Xio qbi q vdd gnd inv wn={wqn} wp={wqp}
.ends dff_out

.subckt sum_ii p pb c s vdd gnd wn=8 wp=8 wtn=4 wtp=6
MPI s c p  vdd CMOSP W={wp*lam}  L={2*lam} AS={wp*lam*dl}  AD={wp*lam*dl}  PS={2*(wp*lam+dl)}  PD={2*(wp*lam+dl)}
MNI s c pb gnd CMOSN W={wn*lam}  L={2*lam} AS={wn*lam*dl}  AD={wn*lam*dl}  PS={2*(wn*lam+dl)}  PD={2*(wn*lam+dl)}
MNT c pb s gnd CMOSN W={wtn*lam} L={2*lam} AS={wtn*lam*dl} AD={wtn*lam*dl} PS={2*(wtn*lam+dl)} PD={2*(wtn*lam+dl)}
MPT c p  s vdd CMOSP W={wtp*lam} L={2*lam} AS={wtp*lam*dl} AD={wtp*lam*dl} PS={2*(wtp*lam+dl)} PD={2*(wtp*lam+dl)}
.ends sum_ii


.subckt modl2g p0 p1 gg0 gg1 c0 phi c1 c2 vdd gnd
+ wfoot=69 wc0=57 wp0=52 wp1=40 wpre=16 wpn0=6 wpf=12 wkp=4 lkp=6 win=4 wip=24 wgh0=23 wgh1=17
MPC1 x1 phi vdd vdd CMOSP W={wpre*lam} L={2*lam} AS={wpre*lam*dl} AD={wpre*lam*dl} PS={2*(wpre*lam+dl)} PD={2*(wpre*lam+dl)}
MPN0 n0 phi vdd vdd CMOSP W={wpn0*lam} L={2*lam} AS={wpn0*lam*dl} AD={wpn0*lam*dl} PS={2*(wpn0*lam+dl)} PD={2*(wpn0*lam+dl)}
MPF f phi vdd vdd CMOSP W={wpf*lam} L={2*lam} AS={wpf*lam*dl} AD={wpf*lam*dl} PS={2*(wpf*lam+dl)} PD={2*(wpf*lam+dl)}
MPC2 x2 phi vdd vdd CMOSP W={wpre*lam} L={2*lam} AS={wpre*lam*dl} AD={wpre*lam*dl} PS={2*(wpre*lam+dl)} PD={2*(wpre*lam+dl)}
MNP1 x2 p1 x1 gnd CMOSN W={wp1*lam} L={2*lam} AS={wp1*lam*dl} AD={wp1*lam*dl} PS={2*(wp1*lam+dl)} PD={2*(wp1*lam+dl)}
MNP0 x1 p0 n0 gnd CMOSN W={wp0*lam} L={2*lam} AS={wp0*lam*dl} AD={wp0*lam*dl} PS={2*(wp0*lam+dl)} PD={2*(wp0*lam+dl)}
MNC0 n0 c0 f gnd CMOSN W={wc0*lam} L={2*lam} AS={wc0*lam*dl} AD={wc0*lam*dl} PS={2*(wc0*lam+dl)} PD={2*(wc0*lam+dl)}
MNF f phi gnd gnd CMOSN W={wfoot*lam} L={2*lam} AS={wfoot*lam*dl} AD={wfoot*lam*dl} PS={2*(wfoot*lam+dl)} PD={2*(wfoot*lam+dl)}
MNG1 x2 gg1 f gnd CMOSN W={wgh1*lam} L={2*lam} AS={wgh1*lam*dl} AD={wgh1*lam*dl} PS={2*(wgh1*lam+dl)} PD={2*(wgh1*lam+dl)}
MNG0 x1 gg0 f gnd CMOSN W={wgh0*lam} L={2*lam} AS={wgh0*lam*dl} AD={wgh0*lam*dl} PS={2*(wgh0*lam+dl)} PD={2*(wgh0*lam+dl)}
Xi1 x1 c1 vdd gnd inv wn={win} wp={wip}
MPK1 x1 c1 vdd vdd CMOSP W={wkp*lam} L={lkp*lam} AS={wkp*lam*dl} AD={wkp*lam*dl} PS={2*(wkp*lam+dl)} PD={2*(wkp*lam+dl)}
Xi2 x2 c2 vdd gnd inv wn={win} wp={wip}
MPK2 x2 c2 vdd vdd CMOSP W={wkp*lam} L={lkp*lam} AS={wkp*lam*dl} AD={wkp*lam*dl} PS={2*(wkp*lam+dl)} PD={2*(wkp*lam+dl)}
.ends modl2g
.subckt domg_c3 p0 p1 p2 gg0 gg1 gg2 c0 phi c3 vdd gnd
+ wfoot=110 wc0=53 wp0=53 wp1=32 wp2=16 wpre=16 wpre2=6 wpf=12 wkp=4 lkp=6 win=4 wip=24 wgh0=25 wgh1=8 wgh2=5
MPC x phi vdd vdd CMOSP W={wpre*lam} L={2*lam} AS={wpre*lam*dl} AD={wpre*lam*dl} PS={2*(wpre*lam+dl)} PD={2*(wpre*lam+dl)}
MPN0 m0 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MPF f phi vdd vdd CMOSP W={wpf*lam} L={2*lam} AS={wpf*lam*dl} AD={wpf*lam*dl} PS={2*(wpf*lam+dl)} PD={2*(wpf*lam+dl)}
MPN1 m1 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MPN2 m2 phi vdd vdd CMOSP W={wpre2*lam} L={2*lam} AS={wpre2*lam*dl} AD={wpre2*lam*dl} PS={2*(wpre2*lam+dl)} PD={2*(wpre2*lam+dl)}
MNP2 x p2 m2 gnd CMOSN W={wp2*lam} L={2*lam} AS={wp2*lam*dl} AD={wp2*lam*dl} PS={2*(wp2*lam+dl)} PD={2*(wp2*lam+dl)}
MNP1 m2 p1 m1 gnd CMOSN W={wp1*lam} L={2*lam} AS={wp1*lam*dl} AD={wp1*lam*dl} PS={2*(wp1*lam+dl)} PD={2*(wp1*lam+dl)}
MNP0 m1 p0 m0 gnd CMOSN W={wp0*lam} L={2*lam} AS={wp0*lam*dl} AD={wp0*lam*dl} PS={2*(wp0*lam+dl)} PD={2*(wp0*lam+dl)}
MNC0 m0 c0 f gnd CMOSN W={wc0*lam} L={2*lam} AS={wc0*lam*dl} AD={wc0*lam*dl} PS={2*(wc0*lam+dl)} PD={2*(wc0*lam+dl)}
MNF f phi gnd gnd CMOSN W={wfoot*lam} L={2*lam} AS={wfoot*lam*dl} AD={wfoot*lam*dl} PS={2*(wfoot*lam+dl)} PD={2*(wfoot*lam+dl)}
MNG2 x gg2 f gnd CMOSN W={wgh2*lam} L={2*lam} AS={wgh2*lam*dl} AD={wgh2*lam*dl} PS={2*(wgh2*lam+dl)} PD={2*(wgh2*lam+dl)}
MNG1 m2 gg1 f gnd CMOSN W={wgh1*lam} L={2*lam} AS={wgh1*lam*dl} AD={wgh1*lam*dl} PS={2*(wgh1*lam+dl)} PD={2*(wgh1*lam+dl)}
MNG0 m1 gg0 f gnd CMOSN W={wgh0*lam} L={2*lam} AS={wgh0*lam*dl} AD={wgh0*lam*dl} PS={2*(wgh0*lam+dl)} PD={2*(wgh0*lam+dl)}
Xi x c3 vdd gnd inv wn={win} wp={wip}
MPK x c3 vdd vdd CMOSP W={wkp*lam} L={lkp*lam} AS={wkp*lam*dl} AD={wkp*lam*dl} PS={2*(wkp*lam+dl)} PD={2*(wkp*lam+dl)}
.ends domg_c3
.subckt domg_c4 p0 p1 p2 p3 gg0 gg1 gg2 gg3 c0 phi c4 vdd gnd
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
.ends domg_c4


.subckt tspc_p a ab b bb clk p pb vdd gnd w1p=12 w1n=8 w2p=4 w2n=10 w3p=24 w3nt=12 w3nb=12 wqn=24 wqp=48 wbn=12 wbp=12
MPA u1 a vdd vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPB na b u1 vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPAB u2 ab vdd vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPBB na bb u2 vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPC x clk na vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MNA x a d1 gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MNBB d1 bb gnd gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MNAB x ab d2 gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MNB d2 b gnd gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MP3 y clk vdd vdd CMOSP W={w2p*lam} L={2*lam} AS={w2p*lam*dl} AD={w2p*lam*dl} PS={2*(w2p*lam+dl)} PD={2*(w2p*lam+dl)}
MN2 y x nb gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MN3 nb clk gnd gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MP4 qbi y vdd vdd CMOSP W={w3p*lam} L={2*lam} AS={w3p*lam*dl} AD={w3p*lam*dl} PS={2*(w3p*lam+dl)} PD={2*(w3p*lam+dl)}
MN4 qbi clk nc gnd CMOSN W={w3nt*lam} L={2*lam} AS={w3nt*lam*dl} AD={w3nt*lam*dl} PS={2*(w3nt*lam+dl)} PD={2*(w3nt*lam+dl)}
MN5 nc y gnd gnd CMOSN W={w3nb*lam} L={2*lam} AS={w3nb*lam*dl} AD={w3nb*lam*dl} PS={2*(w3nb*lam+dl)} PD={2*(w3nb*lam+dl)}
Xq qbi p vdd gnd inv wn={wqn} wp={wqp}
Xqb p pb vdd gnd inv wn={wbn} wp={wbp}
.ends tspc_p


.subckt tspc_g a b clk g vdd gnd w1p=8 w1n=8 w2p=4 w2n=8 w3p=16 w3nt=8 w3nb=8 wqn=12 wqp=24
MPA na a vdd vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPB na b vdd vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MPC x clk na vdd CMOSP W={w1p*lam} L={2*lam} AS={w1p*lam*dl} AD={w1p*lam*dl} PS={2*(w1p*lam+dl)} PD={2*(w1p*lam+dl)}
MNA x a d1 gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MNB d1 b gnd gnd CMOSN W={w1n*lam} L={2*lam} AS={w1n*lam*dl} AD={w1n*lam*dl} PS={2*(w1n*lam+dl)} PD={2*(w1n*lam+dl)}
MP3 y clk vdd vdd CMOSP W={w2p*lam} L={2*lam} AS={w2p*lam*dl} AD={w2p*lam*dl} PS={2*(w2p*lam+dl)} PD={2*(w2p*lam+dl)}
MN2 y x nb gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MN3 nb clk gnd gnd CMOSN W={w2n*lam} L={2*lam} AS={w2n*lam*dl} AD={w2n*lam*dl} PS={2*(w2n*lam+dl)} PD={2*(w2n*lam+dl)}
MP4 qbi y vdd vdd CMOSP W={w3p*lam} L={2*lam} AS={w3p*lam*dl} AD={w3p*lam*dl} PS={2*(w3p*lam+dl)} PD={2*(w3p*lam+dl)}
MN4 qbi clk nc gnd CMOSN W={w3nt*lam} L={2*lam} AS={w3nt*lam*dl} AD={w3nt*lam*dl} PS={2*(w3nt*lam+dl)} PD={2*(w3nt*lam+dl)}
MN5 nc y gnd gnd CMOSN W={w3nb*lam} L={2*lam} AS={w3nb*lam*dl} AD={w3nb*lam*dl} PS={2*(w3nb*lam+dl)} PD={2*(w3nb*lam+dl)}
Xq qbi g vdd gnd inv wn={wqn} wp={wqp}
.ends tspc_g


.subckt cla4_reg a0 a1 a2 a3 b0 b1 b2 b3 cin clk phi s0 s1 s2 s3 cout vdd gnd var=2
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
.ends cla4_reg