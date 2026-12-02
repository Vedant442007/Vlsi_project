* CLA4 functional check over all 512 input combinations.
* Functional verification only: all 512 A,B,Cin combinations
.include TSMC_180nm.txt
.include cla4_cells.inc

.param T=500p w=25p adv=200p tr=30p tin=0.6
.csparam period={T}

Vdd  vdd 0 DC 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Va0  a0  0 PULSE(0 1.8 {tin*T}        {tr} {tr} {1*T-tr}   {2*T})
Va1  a1  0 PULSE(0 1.8 {tin*T+1*T}    {tr} {tr} {2*T-tr}   {4*T})
Va2  a2  0 PULSE(0 1.8 {tin*T+3*T}    {tr} {tr} {4*T-tr}   {8*T})
Va3  a3  0 PULSE(0 1.8 {tin*T+7*T}    {tr} {tr} {8*T-tr}   {16*T})
Vb0  b0  0 PULSE(0 1.8 {tin*T+15*T}   {tr} {tr} {16*T-tr}  {32*T})
Vb1  b1  0 PULSE(0 1.8 {tin*T+31*T}   {tr} {tr} {32*T-tr}  {64*T})
Vb2  b2  0 PULSE(0 1.8 {tin*T+63*T}   {tr} {tr} {64*T-tr}  {128*T})
Vb3  b3  0 PULSE(0 1.8 {tin*T+127*T}  {tr} {tr} {128*T-tr} {256*T})
Vcin cin 0 PULSE(0 1.8 {tin*T+255*T}  {tr} {tr} {256*T-tr} {512*T})
Xdut a0 a1 a2 a3 b0 b1 b2 b3 cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_reg
.save v(a0) v(a1) v(a2) v(a3) v(b0) v(b1) v(b2) v(b3) v(cin)
+ v(s0) v(s1) v(s2) v(s3) v(cout)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
set num_threads=1
let stop = 516*period
tran 10p $&stop 0 20p
linearize
let errors = 0
let k = 2
while k < 514
  let tp = floor((k+0.3)*period/10p)
  let to = floor((k+1.75)*period/10p)
  let va = (v(a0)[tp] gt 0.9) + 2*(v(a1)[tp] gt 0.9) + 4*(v(a2)[tp] gt 0.9) + 8*(v(a3)[tp] gt 0.9)
  let vb = (v(b0)[tp] gt 0.9) + 2*(v(b1)[tp] gt 0.9) + 4*(v(b2)[tp] gt 0.9) + 8*(v(b3)[tp] gt 0.9)
  let vc = (v(cin)[tp] gt 0.9)
  let vs = (v(s0)[to] gt 0.9) + 2*(v(s1)[to] gt 0.9) + 4*(v(s2)[to] gt 0.9) + 8*(v(s3)[to] gt 0.9) + 16*(v(cout)[to] gt 0.9)
  let code = k-512*floor(k/512)
  let expected = va+vb+vc
  if code ne (va+16*vb+256*vc) or vs ne expected
    let errors = errors+1
    echo Cycle $&k A=$&va B=$&vb Cin=$&vc expected=$&expected actual=$&vs
  end
  let k = k+1
end
echo Checked 512 vectors, mismatches = $&errors
if errors > 0
  echo FAIL
  quit 1
end
echo PASS
quit
.endc
.end
