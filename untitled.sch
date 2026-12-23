v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -50 -90 -30 -90 {lab=in}
N -50 -90 -50 -0 {lab=in}
N -50 0 -30 -0 {lab=in}
N -150 -50 -150 -30 {lab=in}
N -150 -50 -50 -50 {lab=in}
N -250 -150 -250 -30 {lab=#net1}
N -250 -150 10 -150 {lab=#net1}
N 10 -150 10 -120 {lab=#net1}
N 10 30 10 70 {lab=0}
N -250 70 10 70 {lab=0}
N -250 30 -250 70 {lab=0}
N -150 30 -150 70 {lab=0}
N 10 -60 10 -30 {lab=out}
N 10 -0 20 0 {lab=0}
N 20 -0 20 70 {lab=0}
N 10 70 20 70 {lab=0}
N 10 -40 90 -40 {lab=out}
N -150 70 -150 80 {lab=0}
N -160 -50 -150 -50 {lab=in}
C {sky130_fd_pr/nfet_01v8.sym} -10 0 0 0 {name=M1
W=8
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
C {sky130_fd_pr/pfet3_01v8.sym} -10 -90 0 0 {name=M2
W=24
L=0.15
body=VDD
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
C {vsource.sym} -150 0 0 0 {name=Vin value=0 savecurrent=false}
C {vsource.sym} -250 0 0 0 {name=VDD value=1.8 savecurrent=false}
C {lab_pin.sym} 90 -40 0 1 {name=p1 sig_type=std_logic lab=out}
C {gnd.sym} -150 80 0 0 {name=l1 lab=0}
C {code.sym} -440 -10 0 0 {name=TT_MODELS
only_toplevel=true
format="tcleval( @value )"
value=".lib /foss/pdks/ciel/sky130/versions/1689ac3f2dc763876eaf967227c7dfe831b031ae/sky130A/libs.tech/ngspice/sky130.lib.spice tt

.param mc_mm_switch=0
.param mc_pr_switch=1
"}
C {lab_pin.sym} -160 -50 0 0 {name=p2 sig_type=std_logic lab=in
}
C {code.sym} -440 -150 0 0 {name=spice only_toplevel=false value="
.option wnflag=0
.option savecurrents
.control
save all
dc Vin 0 1.8 0.01
plot in out
op
.endc
"}
