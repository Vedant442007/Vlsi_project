* CLA8 worst-case carry delay in both SIMD modes.
.include TSMC_180nm.txt
.include cla4_cells.inc
.include cla8_cells.inc

.param T=820p w=50p adv=200p tr=30p split=0
.csparam period={T}
Vdd vdd 0 1.8
Vone one 0 1.8
Vmode mode 0 {1.8*split}
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
Vcin cin 0 PULSE(0 1.8 {3.6*T} {tr} {tr} {T-tr} {10*T})
* The split upper lane launches a carry at bit 4 through B4.
Vb4 b4 0 PULSE(0 {1.8*split} {3.6*T} {tr} {tr} {T-tr} {10*T})
Xdut one one one one one one one one 0 0 0 0 b4 0 0 0 cin mode clk phi
+ s0 s1 s2 s3 s4 s5 s6 s7 c4o c8 vdd 0 cla8_simd
.save v(clk) v(xdut.xl.c0) v(xdut.xh.g0) v(xdut.xh.p0)
+ v(xdut.xl.m0) v(xdut.xl.m1) v(xdut.xl.m2) v(xdut.xl.m3) v(xdut.xl.c4)
+ v(xdut.xh.m0) v(xdut.xh.m1) v(xdut.xh.m2) v(xdut.xh.m3) v(xdut.xh.c4)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
foreach split 0 1
  alterparam split = $split
  reset
  let stop = 5*period
  tran 1p $&stop 0 1p
  let start = 4*period
  let clock_edge = -1
  let c0_edge = -1
  let g4_edge = -1
  let p4_edge = -1
  meas tran clock_edge when v(clk)=0.9 rise=1 td=$&start
  meas tran c0_edge when v(xdut.xl.c0)=0.9 rise=1 td=$&start
  if $split eq 1
    meas tran g4_edge when v(xdut.xh.g0)=0.9 rise=1 td=$&start
    meas tran p4_edge when v(xdut.xh.p0)=0.9 fall=1 td=$&start
  end
  let worst_tpd = 0
  let worst_clock_delay = 0
  foreach lane 0 1
    set block = xl
    if $lane eq 1
      set block = xh
    end
    let bit = 0
    foreach endpoint m0 m1 m2 m3 c4
      set edge = fall
      if bit eq 4
        set edge = rise
      end
      let launch = c0_edge
      if $split eq 1 and $lane eq 1
        let launch = g4_edge
        if bit eq 0
          let launch = p4_edge
        end
      end
      let arrival = -1
      meas tran arrival when v(xdut.{$block}.{$endpoint})=0.9 $edge=1 td=$&clock_edge
      if clock_edge < 0 or launch < clock_edge or arrival < launch
        echo FAIL mode=$split endpoint={$block}.{$endpoint}
        quit 1
      end
      let tpd = arrival-launch
      let clock_delay = arrival-clock_edge
      if tpd > worst_tpd
        let worst_tpd = tpd
        set slow_node = {$block}.{$endpoint}
      end
      if clock_delay > worst_clock_delay
        let worst_clock_delay = clock_delay
      end
      let bit = bit+1
    end
  end
  let worst_tpd_ps = worst_tpd*1e12
  let clk_to_slowest_ps = worst_clock_delay*1e12
  set mode{$split}_endpoint = $slow_node
  set mode{$split}_tpd_ps = $&worst_tpd_ps
  set mode{$split}_clk_ps = $&clk_to_slowest_ps
  destroy $curplot
end
echo CLA8 delay summary
echo SIMD mode 0: worst_endpoint=$mode0_endpoint tpd_ps=$mode0_tpd_ps clk_to_slowest_ps=$mode0_clk_ps
echo SIMD mode 1: worst_endpoint=$mode1_endpoint tpd_ps=$mode1_tpd_ps clk_to_slowest_ps=$mode1_clk_ps
quit
.endc
.end
