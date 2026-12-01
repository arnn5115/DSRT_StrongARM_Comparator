v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -90 -50 -90 -10 {lab=VON}
N 90 -50 90 -10 {lab=VOP}
N 90 50 90 90 {lab=#net1}
N -90 50 -90 90 {lab=#net2}
N 40 -80 40 20 {lab=VON}
N -40 -80 -40 20 {lab=VOP}
N -90 -40 40 -40 {lab=VON}
N 240 -50 240 -30 {lab=VOP}
N 90 -20 240 -20 {lab=VOP}
N -240 -50 -240 -40 {lab=VON}
N -240 -40 -90 -40 {lab=VON}
N -300 -80 -280 -80 {lab=CLK}
N 280 -80 300 -80 {lab=CLK}
N 340 -50 340 70 {lab=#net1}
N 90 70 340 70 {lab=#net1}
N -340 70 -90 70 {lab=#net2}
N -340 -50 -340 70 {lab=#net2}
N -340 -130 -240 -130 {lab=VDD}
N -240 -130 -90 -130 {lab=VDD}
N -90 -130 90 -130 {lab=VDD}
N 90 -130 240 -130 {lab=VDD}
N 240 -130 340 -130 {lab=VDD}
N -90 150 -90 160 {lab=#net3}
N -90 160 90 160 {lab=#net3}
N 90 150 90 160 {lab=#net3}
N 0 160 0 180 {lab=#net3}
N -240 -80 -170 -80 {lab=VDD}
N -170 -110 -170 -80 {lab=VDD}
N -160 -80 -90 -80 {lab=VDD}
N -160 -110 -160 -80 {lab=VDD}
N 90 -80 160 -80 {lab=VDD}
N 160 -110 160 -80 {lab=VDD}
N 170 -80 240 -80 {lab=VDD}
N 170 -110 170 -80 {lab=VDD}
N 340 -80 410 -80 {lab=VDD}
N 410 -110 410 -80 {lab=VDD}
N 340 -130 410 -130 {lab=VDD}
N -410 -80 -340 -80 {lab=VDD}
N -410 -110 -410 -80 {lab=VDD}
N -410 -130 -340 -130 {lab=VDD}
N -340 -130 -340 -110 {lab=VDD}
N -240 -130 -240 -110 {lab=VDD}
N -90 -130 -90 -110 {lab=VDD}
N 90 -130 90 -110 {lab=VDD}
N 240 -130 240 -110 {lab=VDD}
N 340 -130 340 -110 {lab=VDD}
N 410 -130 410 -110 {lab=VDD}
N -410 -130 -410 -110 {lab=VDD}
N -170 -130 -170 -110 {lab=VDD}
N -160 -130 -160 -110 {lab=VDD}
N 160 -130 160 -110 {lab=VDD}
N 170 -130 170 -110 {lab=VDD}
N 240 -30 240 -20 {lab=VOP}
N -100 -20 -90 -20 {lab=VON}
N 90 -40 100 -40 {lab=VOP}
N 0 -150 0 -130 {lab=VDD}
N -0 240 -0 260 {lab=VSS}
N 290 -80 290 -0 {lab=CLK}
N -290 -80 -290 -0 {lab=CLK}
N 90 20 190 20 {lab=VSS}
N 190 20 190 250 {lab=VSS}
N 0 250 190 250 {lab=VSS}
N -190 20 -90 20 {lab=VSS}
N -190 20 -190 250 {lab=VSS}
N -190 250 -0 250 {lab=VSS}
N -90 120 -0 120 {lab=VSS}
N 0 120 90 120 {lab=VSS}
N 10 120 10 250 {lab=VSS}
N 0 210 10 210 {lab=VSS}
N -10 -150 -0 -150 {lab=VDD}
N -10 270 -0 270 {lab=VSS}
N -0 260 0 270 {lab=VSS}
N -50 -80 -40 -80 {lab=VOP}
N -50 20 -40 20 {lab=VOP}
N 40 -80 50 -80 {lab=VON}
N 40 20 50 20 {lab=VON}
N -40 -20 90 -20 {lab=VOP}
N -370 210 -40 210 {lab=CLK}
N -290 -0 -290 210 {lab=CLK}
N 290 -0 290 300 {lab=CLK}
N -290 300 290 300 {lab=CLK}
N -290 210 -290 300 {lab=CLK}
C {sky130_fd_pr/nfet_01v8.sym} -110 120 0 0 {name=M1
W=4
L=0.2
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 110 120 0 1 {name=M2
W=4
L=0.2
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} -70 20 0 1 {name=M3
W=2
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 70 20 0 0 {name=M4
W=2
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} -70 -80 0 1 {name=M5
W=4
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 70 -80 0 0 {name=M6
W=4
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} -260 -80 0 0 {name=S3
W=1
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 260 -80 0 1 {name=S4
W=1
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 320 -80 0 0 {name=S2
W=0.42
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} -320 -80 0 1 {name=S1
W=0.42
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} -20 210 0 0 {name=MTail
W=6
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {ipin.sym} -130 120 0 0 {name=p1 lab=VIP}
C {ipin.sym} 130 120 0 1 {name=p2 lab=VIN}
C {opin.sym} -100 -20 0 1 {name=p3 lab=VON}
C {opin.sym} 100 -40 0 0 {name=p4 lab=VOP}
C {iopin.sym} -10 -150 0 1 {name=p5 lab=VDD}
C {iopin.sym} -10 270 0 1 {name=p6 lab=VSS}
C {ipin.sym} -370 210 0 0 {name=p7 lab=CLK}
C {code.sym} -610 -100 0 0 {name=script only_toplevel=false value="
.lib /foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice ss
.temp 125
.param vdd=1.8 vcm=0.9 tclk=1n

* supplies, clock, inputs
Vdd vdd 0 'vdd'
Vvss vss 0 0
Vclk clk vss PULSE(0 'vdd' 1n 50p 50p 'tclk*0.5-50p' 'tclk')
Vvip vip 0 DC 'vcm'
Vvin vin 0 DC 'vcm'

* output load
Cop vop vss 5f
Con von vss 5f

.control
  echo ---- VIP above VIN: VON falls
  foreach dv 0.001 0.005 0.02 0.1
    let vp = 0.9 + ($dv)/2
    let vm = 0.9 - ($dv)/2
    alter vvip dc = $&vp
    alter vvin dc = $&vm
    tran 10p 5n
    meas tran tdel trig v(clk) val=0.9 rise=3 targ v(von) val=0.9 fall=3
    meas tran vlow min v(von) from=3.05n to=3.45n
    meas tran vpre find v(von) at=3.98n
    echo dVin = +$dv V   delay = $&tdel s   vlow = $&vlow V   vpre = $&vpre V
  end

  echo ---- VIN above VIP: VOP falls
  foreach dv 0.001 0.005 0.02 0.1
    let vp = 0.9 - ($dv)/2
    let vm = 0.9 + ($dv)/2
    alter vvip dc = $&vp
    alter vvin dc = $&vm
    tran 10p 5n
    meas tran tdel trig v(clk) val=0.9 rise=3 targ v(vop) val=0.9 fall=3
    meas tran vlow min v(vop) from=3.05n to=3.45n
    meas tran vpre find v(vop) at=3.98n
    echo dVin = -$dv V   delay = $&tdel s   vlow = $&vlow V   vpre = $&vpre V
  end
.endc
"}
