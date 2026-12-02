* Part II(b): ten-cycle rail power at the common passing clock limit.
.include TSMC_180nm.txt
.include cla8_post.inc
.include cla8_direct_post.inc

.param T=1200p w=75p adv=200p tr=30p
.csparam period={T}
Vbase vbase 0 1.8
Vwide vwide 0 1.8
Vsplit vsplit 0 1.8
Vmode mode 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Va a 0 PULSE(0 1.8 {3.6*T} {tr} {tr} {4*T-tr} {8*T})
Vb b 0 PULSE(0 1.8 {1.6*T} {tr} {tr} {2*T-tr} {4*T})
Vcin cin 0 PULSE(0 1.8 {0.6*T} {tr} {tr} {T-tr} {2*T})

Xbase a a a a a a a a b b b b b b b b cin clk phi
+ s0_base s1_base s2_base s3_base s4_base s5_base s6_base s7_base c4_base c8_base vbase 0 cla8_direct_pex
Xwide a a a a a a a a b b b b b b b b cin 0 clk phi
+ s0_wide s1_wide s2_wide s3_wide s4_wide s5_wide s6_wide s7_wide c4_wide c8_wide vwide 0 cla8_pex
Xsplit a a a a a a a a b b b b b b b b cin mode clk phi
+ s0_split s1_split s2_split s3_split s4_split s5_split s6_split s7_split c4_split c8_split vsplit 0 cla8_pex
.save v(a) v(b) v(cin) i(vbase) i(vwide) i(vsplit)
+ v(s0_base) v(s1_base) v(s2_base) v(s3_base) v(s4_base) v(s5_base) v(s6_base) v(s7_base) v(c4_base) v(c8_base)
+ v(s0_wide) v(s1_wide) v(s2_wide) v(s3_wide) v(s4_wide) v(s5_wide) v(s6_wide) v(s7_wide) v(c4_wide) v(c8_wide)
+ v(s0_split) v(s1_split) v(s2_split) v(s3_split) v(s4_split) v(s5_split) v(s6_split) v(s7_split) v(c4_split) v(c8_split)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
set num_threads=1
set fail_ps = 0
set pass_ps = 0
set trial_ps = 1200
while 1
  let seconds = $trial_ps * 1p
  alterparam T = $&seconds
  reset
  let stop = 20*period
  tran 10p $&stop 0 20p
  set transient_plot = $curplot
  linearize
  let errors = 0
  let k = 3
  while k < 18
    let ip = floor((k+0.3)*period/10p)
    let op = floor((k+1.75)*period/10p)
    let operands = (v(a)[ip] gt 0.9)+(v(b)[ip] gt 0.9)
    let low = 15*operands+(v(cin)[ip] gt 0.9)
    let c4 = floor(low/16)
    let expected_wide = low+240*operands+512*c4
    let expected_split = expected_wide-16*c4
    let dut_index = 0
    foreach dut base wide split
      let actual = (v(s0_{$dut})[op] gt 0.9)+2*(v(s1_{$dut})[op] gt 0.9)
      let actual = actual+4*(v(s2_{$dut})[op] gt 0.9)+8*(v(s3_{$dut})[op] gt 0.9)
      let actual = actual+16*(v(s4_{$dut})[op] gt 0.9)+32*(v(s5_{$dut})[op] gt 0.9)
      let actual = actual+64*(v(s6_{$dut})[op] gt 0.9)+128*(v(s7_{$dut})[op] gt 0.9)
      let actual = actual+256*(v(c8_{$dut})[op] gt 0.9)+512*(v(c4_{$dut})[op] gt 0.9)
      let expected = expected_wide
      if dut_index eq 2
        let expected = expected_split
      end
      if actual ne expected
        let errors = errors+1
      end
      let dut_index = dut_index+1
    end
    let k = k+1
  end
  echo period_ps=$trial_ps mismatches=$&errors
  if errors eq 0
    setplot $transient_plot
    let from_time = 8*period
    let to_time = 18*period
    meas tran i_base avg i(vbase) from=$&from_time to=$&to_time
    meas tran i_wide avg i(vwide) from=$&from_time to=$&to_time
    meas tran i_split avg i(vsplit) from=$&from_time to=$&to_time
    let p_base = -1800*i_base
    let p_wide = -1800*i_wide
    let p_split = -1800*i_split
    if p_base <= 0 or p_wide <= 0 or p_split <= 0
      echo FAIL: invalid rail power
      quit 1
    end
    set pass_ps = $trial_ps
    set baseline_mw = $&p_base
    set simd0_mw = $&p_wide
    set simd1_mw = $&p_split
  else
    set fail_ps = $trial_ps
  end
  destroy all
  if $pass_ps eq 0
    echo FAIL: increase the starting clock period
    quit 1
  end
  if ($pass_ps - $fail_ps) eq 10
    break
  end
  if $fail_ps eq 0
    set trial_ps = 800
    if $pass_ps eq 800
      echo FAIL: decrease the lower clock-period bound
      quit 1
    end
  else
    let next = 10*floor(($pass_ps + $fail_ps)/20)
    set trial_ps = $&next
  end
end
let fmax_ghz = 1000 / $pass_ps
let power_penalty_pct = 100*($simd0_mw - $baseline_mw)/$baseline_mw
echo period_ps=$pass_ps fmax_GHz=$&fmax_ghz
echo baseline_mW=$baseline_mw simd0_mW=$simd0_mw simd1_mW=$simd1_mw
print power_penalty_pct
quit
.endc
.end
