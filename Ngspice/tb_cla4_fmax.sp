* CLA4 fmax for 0000+0000+0 to 1111+0000+1.
.include TSMC_180nm.txt
.include cla4_cells.inc

.param T=500p w=25p adv=200p tr=30p
.csparam period={T}
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Va a 0 PULSE(0 1.8 {6.6*T} {tr} {tr} {3*T-tr} {10*T})
Vcin cin 0 PULSE(0 1.8 {6.6*T} {tr} {tr} {3*T-tr} {10*T})

Xdut a a a a 0 0 0 0 cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_reg
.save v(s0) v(s1) v(s2) v(s3) v(cout)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
set num_threads=1
let start_ps = period/1p
set trial_ps = $&start_ps
set pass_ps = 0
set fail_ps = 0
while $trial_ps >= 300 and $trial_ps <= 1200
  let seconds = $trial_ps * 1p
  alterparam T = $&seconds
  reset
  let stop = 9*period
  tran 5p $&stop 0 5p
  linearize
  let before = floor(7.75*period/5p+0.5)
  let after = floor(8.75*period/5p+0.5)
  let word = (v(s0) gt 0.9)+2*(v(s1) gt 0.9)+4*(v(s2) gt 0.9)+8*(v(s3) gt 0.9)+16*(v(cout) gt 0.9)
  if word[before] eq 0 and word[after] eq 16
    echo period_ps=$trial_ps PASS
    set pass_ps = $trial_ps
    let next_ps = $trial_ps - 10
  else
    echo period_ps=$trial_ps FAIL
    set fail_ps = $trial_ps
    let next_ps = $trial_ps + 10
  end
  set trial_ps = $&next_ps
  destroy all
  if $pass_ps > 0 and ($pass_ps - $fail_ps) eq 10
    let fmax_ghz = 1000 / $pass_ps
    echo fastest_pass_ps=$pass_ps adjacent_fail_ps=$fail_ps fmax_GHz=$&fmax_ghz
    quit
  end
end
echo FAIL: clock limit outside sweep range
quit 1
.endc
.end
