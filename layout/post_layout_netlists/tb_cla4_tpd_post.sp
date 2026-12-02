* CLA4 post-layout timing for carry-in and operand transitions.
.include TSMC_180nm.txt
.include cla4_post.inc
.param T=630p w=50p adv=200p tr=30p
.param operand=15 switch_operand=0
.param modbit0={floor(operand/1)-2*floor(operand/2)}
.param modbit1={floor(operand/2)-2*floor(operand/4)}
.param modbit2={floor(operand/4)-2*floor(operand/8)}
.param modbit3={floor(operand/8)-2*floor(operand/16)}
.csparam period={T}
.csparam stop={9*T}
Vdd vdd 0 1.8
Vclk clk 0 PULSE(0 1.8 0 {tr} {tr} {T/2-tr} {T})
Vphi phi 0 PULSE(1.8 0 {T-adv-tr} {tr} {tr} {adv+w} {T})
.if (switch_operand == 0)
Vcin cin 0 PWL(0 0 {3.6*T} 0 {3.6*T+tr} 1.8 {6.6*T} 1.8 {6.6*T+tr} 0)
Va0 a0 0 {1.8*modbit0}
Va1 a1 0 {1.8*modbit1}
Va2 a2 0 {1.8*modbit2}
Va3 a3 0 {1.8*modbit3}
Xdut a0 a1 a2 a3 0 0 0 0 cin clk phi s0 s1 s2 s3 cout vdd 0 cla4_pex
.else
Valow alow 0 PULSE(1.8 0 {6.6*T} {tr} {tr} {3*T-tr} {10*T})
Va3 a3 0 PULSE(0 1.8 {6.6*T} {tr} {tr} {3*T-tr} {10*T})
Xdut alow alow alow a3 0 0 0 vdd 0 clk phi s0 s1 s2 s3 cout vdd 0 cla4_pex
.endif
.save v(clk) v(xdut.c0) v(xdut.m0) v(xdut.a_451_141h) v(xdut.a_451_510h) v(xdut.m3) v(xdut.c4) v(s3)
.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6

.control
set num_threads=1
set critical_ps = 0
set carry_clk_ps = 0
foreach operand 0 1 3 7 15
  alterparam operand = $operand
  reset
  let finish = stop
  tran 1p $&finish 0 1p
  let c0 = v(xdut.c0)
  let m0 = v(xdut.m0)
  let m1 = v(xdut.a_451_141h)
  let m2 = v(xdut.a_451_510h)
  let m3 = v(xdut.m3)
  let c4 = v(xdut.c4)

  * Higher bits reset on precharge. Only M0 follows the falling C0.
  foreach cycle 4 7
    let start = $cycle*period
    set launch_edge = rise
    if $cycle eq 7
      set launch_edge = fall
    end
    let launch = -1
    meas tran launch when c0=0.9 $launch_edge=1 td=$&start
    let clk_edge = -1
    meas tran clk_edge when v(clk)=0.9 rise=1 td=$&start
    if launch < clk_edge or clk_edge < 0 or launch >= (clk_edge+period)
      echo FAIL: missing C0 launch
      quit 1
    end
    let bit = 0
    foreach node m0 m1 m2 m3 c4
      let from_bit = floor($operand/(2^bit))-2*floor($operand/(2^(bit+1)))
      let to_bit = floor(($operand+1)/(2^bit))-2*floor(($operand+1)/(2^(bit+1)))
      if from_bit ne to_bit and ($cycle eq 4 or bit eq 0)
        set edge = fall
        if ($cycle eq 4 and to_bit eq 1) or ($cycle eq 7 and from_bit eq 1)
          set edge = rise
        end
        let arrival = -1
        meas tran arrival when $node=0.9 $edge=1 td=$&launch
        if arrival < launch or arrival >= (clk_edge+period)
          echo FAIL: missing $node crossing for A=$operand C0=$launch_edge
          quit 1
        end
        let tpd_ps = (arrival-launch)*1e12
        let clk_to_endpoint_ps = (arrival-clk_edge)*1e12
        echo A=$operand B=0 C0=$launch_edge endpoint=$node edge=$edge tpd_ps=$&tpd_ps
        if clk_to_endpoint_ps > $carry_clk_ps
          set carry_clk_ps = $&clk_to_endpoint_ps
          set carry_clk_node = $node
          set carry_clk_a = $operand
        end
        if tpd_ps > $critical_ps
          set critical_ps = $&tpd_ps
          set critical_node = $node
          set critical_a = $operand
          set critical_c0_edge = $launch_edge
          set critical_end_edge = $edge
        end
      end
      let bit = bit+1
    end
  end
  destroy $curplot
end
echo Slowest C0 path: C0 $critical_c0_edge to $critical_node $critical_end_edge at A=$critical_a B=0
echo critical_c0_tpd_ps=$critical_ps
echo carry_clk_to_d_ps=$carry_clk_ps endpoint=$carry_clk_node A=$carry_clk_a

alterparam switch_operand = 1
reset
let finish = stop
tran 1p $&finish 0 1p
let start = 7*period
let clk_edge = -1
meas tran clk_edge when v(clk)=0.9 rise=1 td=$&start
if clk_edge < 0
  echo FAIL: missing operand launch
  quit 1
end
let capture = clk_edge+period
let sample = 8.75*period
echo Operand transition: 0111+1000+0 to 1000+1000+0
let operand_clk_ps = 0
let bit = 0
foreach node m0 a_451_141h a_451_510h m3 c4
  set edge = fall
  if bit eq 4
    set edge = rise
  end
  let arrival = -1
  meas tran arrival when v(xdut.{$node})=0.9 $edge=1 td=$&clk_edge
  if arrival < clk_edge or arrival >= capture
    echo FAIL: $node missed the capture edge
    quit 1
  end
  let clk_to_d_ps = (arrival-clk_edge)*1e12
  if clk_to_d_ps > operand_clk_ps
    let operand_clk_ps = clk_to_d_ps
    set operand_clk_node = $node
  end
  let bit = bit+1
end
let captured_s3 = 1.8
meas tran captured_s3 find v(s3) at=$&sample
if captured_s3 >= 0.9
  echo FAIL: S3 did not capture low
  quit 1
end
echo operand_clk_to_d_ps=$&operand_clk_ps endpoint=$operand_clk_node
if operand_clk_ps > $carry_clk_ps
  echo Longest launch clock to register D: operand transition to $operand_clk_node, $&operand_clk_ps ps
else
  echo Longest launch clock to register D: carry-in transition to $carry_clk_node, $carry_clk_ps ps
end
quit
.endc
.end
