.include TSMC_180nm.txt
.include cla4_cells.inc

.param T=2.0n
.param w=0.025n
.param adv=0.2n
.param tr=30p
.param tin=0.6
.param var=2
Vdd  vdd 0 DC 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Va   a   0 PULSE(0 1.8 {tin*T} {tr} {tr} {T-tr} {2*T})
Vb   b   0 DC 0
Vb0  b0  0 PULSE(0 1.8 {tin*T+3*T} {tr} {tr} {4*T-tr} {8*T})
Vcin cin 0 PULSE(0 1.8 {tin*T+7*T} {tr} {tr} {8*T-tr} {16*T})
Xdut a a a a b0 b b b cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_reg var={var}

.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
set ncyc = 32
set wbest = none

echo ==== sweep 1: precharge window w at T = 2.0 ns ====
foreach wv 0.15n 0.10n 0.075n 0.05n 0.025n 0n -0.025n -0.05n
  alterparam T=2.0n
  alterparam w=$wv
  reset
  let Tc = 2.0n
  let ts = 5p
  let tst = ($ncyc + 4)*Tc
  tran $&ts $&tst 0 10p
  linearize
  let k = 2
  let errs = 0
  while k < $ncyc + 2
    let tp = floor((k + 0.3)*Tc/ts)
    let to = floor((k + 1.75)*Tc/ts)
    let va = 15*(v(a)[tp] gt 0.9)
    let vb = (v(b0)[tp] gt 0.9)
    let vc = (v(cin)[tp] gt 0.9)
    let vs = (v(s0)[to] gt 0.9) + 2*(v(s1)[to] gt 0.9) + 4*(v(s2)[to] gt 0.9) + 8*(v(s3)[to] gt 0.9) + 16*(v(cout)[to] gt 0.9)
    let expct = va + vb + vc
    if expct ne vs
      let errs = errs + 1
      echo    mismatch cycle $&k : A=$&va B=$&vb Cin=$&vc expected $&expct got $&vs
    end
    let k = k + 1
  end
  echo w = $wv   mismatches = $&errs
  if errs eq 0
    set wbest = $wv
  end
  destroy all
end
echo smallest passing precharge window = $wbest
quit
.endc
.end
