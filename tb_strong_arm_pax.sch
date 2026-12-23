v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {strong_arm_core.sym} 0 10 0 0 {name=x1}
C {lab_pin.sym} -130 130 0 0 {name=p1 sig_type=std_logic lab=VIP

}
C {lab_pin.sym} 130 130 0 1 {name=p2 sig_type=std_logic lab=VIN}
C {lab_pin.sym} -370 220 0 0 {name=p3 sig_type=std_logic lab=CLK
}
C {lab_pin.sym} -10 -150 0 0 {name=p4 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 100 -30 0 1 {name=p5 sig_type=std_logic lab=VOP}
C {lab_pin.sym} -100 -10 0 0 {name=p6 sig_type=std_logic lab=VON}
C {lab_pin.sym} 870 40 0 1 {name=p7 sig_type=std_logic lab=Q}
C {lab_pin.sym} 700 40 0 0 {name=p8 sig_type=std_logic lab=QB}
C {lab_pin.sym} -10 270 0 0 {name=p9 sig_type=std_logic lab=VSS}
C {code.sym} -380 -40 0 0 {name=s1 only_toplevel=false value="
* StrongARM post-layout testbench, frequency sweep
.lib /foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /foss/designs/strong_arm/strong_arm_core_pex.spice

.param vdd=1.8 vcm=0.9 dv=30m per=1n
.temp 27

Vdd vdd 0 \{vdd\}
* 50% duty, evaluate while CLK is high
Vclk clk 0 PULSE(0 \{vdd\} \{per/2\} 20p 20p \{per/2-20p\} \{per\})

* +dv for the first 5 cycles, -dv for the last 5 (flip while CLK is low)
Vip vip 0 PWL(0 \{vcm+dv/2\} \{5.25*per\} \{vcm+dv/2\} \{5.25*per+20p\} \{vcm-dv/2\})
Vin vin 0 PWL(0 \{vcm-dv/2\} \{5.25*per\} \{vcm-dv/2\} \{5.25*per+20p\} \{vcm+dv/2\})

XDUT VIN CLK VDD 0 QB VIP VON VOP Q strong_arm_core_manual2

Cvop vop 0 5f
Cvon von 0 5f
Cq   q   0 5f
Cqb  qb  0 5f

.control
foreach p 1.0e-9 1.3333e-9 1.6e-9
  alterparam per = $p
  reset
  let per = $p
  let tstop = 10*per
  tran 2p $&tstop
  echo "=== period = $p s ==="
  meas tran tdel_pos trig v(clk) val=0.9 rise=3 targ v(von) val=0.9 fall=3
  meas tran tdel_neg trig v(clk) val=0.9 rise=8 targ v(vop) val=0.9 fall=3
  let t1 = 2.5*per
  let t2 = 3.5*per
  meas tran qtot integ i(vdd) from=$&t1 to=$&t2
  let edyn = -qtot*1.8
  print edyn
end

* plot of the last run (625 MHz)
plot v(clk) v(vip)-v(vin)
plot v(vop) v(von)
plot v(q) v(qb)
.endc
.end}
