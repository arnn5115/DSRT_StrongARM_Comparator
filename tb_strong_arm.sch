v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {strong_arm_core.sym} 0 0 0 0 {name=x1}
C {lab_pin.sym} -150 -50 0 0 {name=p1 sig_type=std_logic lab=VIP

}
C {lab_pin.sym} -150 -30 0 0 {name=p2 sig_type=std_logic lab=VIN}
C {lab_pin.sym} -150 -10 0 0 {name=p3 sig_type=std_logic lab=CLK
}
C {lab_pin.sym} 150 -50 0 1 {name=p4 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 150 -30 0 1 {name=p5 sig_type=std_logic lab=VOP}
C {lab_pin.sym} 150 -10 0 1 {name=p6 sig_type=std_logic lab=VON}
C {lab_pin.sym} 150 10 0 1 {name=p7 sig_type=std_logic lab=Q}
C {lab_pin.sym} 150 30 0 1 {name=p8 sig_type=std_logic lab=QB}
C {lab_pin.sym} 150 50 0 1 {name=p9 sig_type=std_logic lab=VSS}
C {code.sym} -380 -40 0 0 {name=s1 only_toplevel=false value="
.lib /foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice tt_mm
.temp 27
.param vdd=1.8 vcm=0.9 tclk=1n
.param vrange=30m ncyc=200
.param tsw='ncyc*tclk'
.option reltol=1e-5 abstol=1e-15 vntol=1e-9
.ic v(q)=0 v(qb)=1.8

* supplies dan clock
Vsup vdd 0 'vdd'
Vvss vss 0 0
Vclk clk 0 PULSE(0 'vdd' 1n 50p 50p 'tclk*0.5-50p' 'tclk')

* node kontrol (diubah lewat alter di blok .control)
Vcmn  cmn  0 DC 'vcm'
Vvid  vid  0 DC 0
Vswen swen 0 DC 1
Vdir  dir  0 DC 1

* VIN tetap di common mode, VIP = vcm + vid + sweep
Evin vin 0 cmn 0 1
Bvip vip 0 V = v(cmn) + v(vid) + v(swen)*\{vrange\}*((time<\{tsw\}) ? (2*time/\{tsw\}-1) : (1-2*(time-\{tsw\})/\{tsw\}))

* beban output
Cq  q  0 5f
Cqb qb 0 5f

.control
  set noaskquit
  shell rm -f func.txt delay.txt energy.txt mc_pair.txt mc_log.txt

  * ---------- 1. Uji fungsional ----------
  alter vswen dc = 0
  foreach vcur -0.1 -0.01 -0.002 0.002 0.01 0.1
    alter vvid dc = $vcur
    tran 5p 6n
    meas tran qend find v(q) at=5.9n
    meas tran qbend find v(qb) at=5.9n
    echo vid=$vcur q=$&qend qb=$&qbend >> func.txt
    destroy all
  end

  * ---------- 2. Delay clk-ke-Q vs overdrive ----------
  foreach vcur 0.01 0.03 0.1 0.3
    alter vvid dc = $vcur
    tran 5p 4n
    meas tran tdq trig v(clk) val=0.9 rise=1 targ v(q) val=0.9 rise=1
    meas tran tdqb trig v(clk) val=0.9 rise=1 targ v(qb) val=0.9 fall=1
    echo vid=$vcur tdq=$&tdq tdqb=$&tdqb >> delay.txt
    destroy all
  end

  * ---------- 3. Energi per siklus ----------
  alter vvid dc = 0.05
  tran 5p 21n
  let pw = -i(vsup)*v(vdd)
  meas tran etot integ pw from=1n to=21n
  let epc = etot/20
  echo energi per siklus = $&epc J >> energy.txt
  destroy all

  * ---------- 4. Monte Carlo offset + hysteresis ----------
  setseed 7
  repeat 30
    mc_source
    alter vswen dc = 1
    alter vvid dc = 0
    tran 5p 400n
    wrdata run_mc.txt v(vip) v(vin) v(q)
    destroy all
    shell sh xing.sh
  end
.endc
"}
