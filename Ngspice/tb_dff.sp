.include TSMC_180nm.txt
.include cla4_cells.inc

.param tr=30p
.param tclk=2n
.param td=1n
.param th=1n

Vdd  vdd 0 DC 1.8
Vclk clk 0 PWL(0 0 {tclk} 0 {tclk+tr} 1.8 {tclk+2n} 1.8 {tclk+2n+tr} 0 6n 0)

Vds  ds 0 PWL(0 0 {tclk-td} 0 {tclk-td+tr} 1.8 6n 1.8)
Xffs ds clk qs qbs vdd 0 dff_in
Xls  qs lqs vdd 0 inv wn=12 wp=24

Vdh  dh 0 PWL(0 0 0.5n 0 {0.5n+tr} 1.8 {tclk+th} 1.8 {tclk+th+tr} 0 6n 0)
Xffh dh clk qh qbh vdd 0 dff_in
Xlh  qh lqh vdd 0 inv wn=12 wp=24

.option method=gear reltol=1e-3 abstol=1e-12 vntol=1e-6
.ic v(xffs.qbi)=1.8 v(qs)=0 v(xffh.qbi)=1.8 v(qh)=0

.control
tran 2p 6n
meas tran tpcq trig v(clk) val=0.9 rise=1 targ v(qs) val=0.9 rise=1
let tcqlim = 1.1 * tpcq
set tpcq0 = $&tpcq
set tcqlim0 = $&tcqlim
echo tpcq = $tpcq0
destroy all

set tsu = none
foreach tdv 500p 400p 300p 200p 150p 100p 80p 60p 50p 40p 30p 20p 10p 0p -10p -20p -30p -40p
  alterparam td=$tdv
  reset
  tran 2p 6n
  meas tran qend find v(qs) at=5n
  if $&qend > 1.6
    meas tran tcq trig v(clk) val=0.9 rise=1 targ v(qs) val=0.9 rise=1
    if $&tcq < $tcqlim0
      set tsu = $tdv
      echo td=$tdv tcq=$&tcq PASS
    else
      echo td=$tdv tcq=$&tcq FAIL
    end
  else
    echo td=$tdv FAIL
  end
  destroy all
end

set thold = none
foreach thv 500p 400p 300p 200p 150p 120p 100p 80p 60p 50p 40p 30p 20p 10p 0p -10p -20p -30p -40p -50p -60p -80p -100p
  alterparam th=$thv
  reset
  tran 2p 6n
  meas tran qend find v(qh) at=5n
  if $&qend > 1.6
    meas tran tcq trig v(clk) val=0.9 rise=1 targ v(qh) val=0.9 rise=1
    if $&tcq < $tcqlim0
      set thold = $thv
      echo th=$thv tcq=$&tcq PASS
    else
      echo th=$thv tcq=$&tcq FAIL
    end
  else
    echo th=$thv FAIL
  end
  destroy all
end

echo Summary: tpcq = $tpcq0 | tsetup = $tsu | thold = $thold
.endc
.end