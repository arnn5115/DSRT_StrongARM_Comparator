#!/bin/bash
cd /headless/.xschem/simulations || { echo "folder simulasi tidak ditemukan"; exit 1; }
VRANGE=0.030   # samakan dengan .param vrange di testbench

if [ -s mc_log.txt ]; then
  echo "=== Monte Carlo offset ==="
  awk -v vr="$VRANGE" '
  function ok(x) { return (x+0==x && x!=0 && x<vr && x>-vr) }
  $1=="UP" { u=$2; hu=ok($2); next }
  $1=="DN" {
    if (hu && ok($2)) {
      o=(u+$2)/2; h=u-$2
      so+=o; sso+=o*o; sh+=h; ssh+=h*h; n++
      if (n==1 || o<omin) omin=o
      if (n==1 || o>omax) omax=o
      if (o>0.9*vr || o<-0.9*vr) near++
    } else bad++
    hu=0
  }
  END {
    if (n<2) { print "data valid kurang (n<2), cek mc_log.txt"; exit }
    mo=so/n; sdo=sqrt((sso-n*mo*mo)/(n-1))
    mh=sh/n; sdh=sqrt((ssh-n*mh*mh)/(n-1))
    se=sdo/sqrt(2*(n-1))
    printf "n valid      = %d  (dibuang: %d)\n", n, bad
    printf "Vos mean     = %.3g mV\n", mo*1e3
    printf "Vos sigma    = %.3g mV  (+/- %.2g mV, n-1)\n", sdo*1e3, se*1e3
    printf "Vos min/max  = %.3g / %.3g mV\n", omin*1e3, omax*1e3
    printf "Hyst mean    = %.3g mV  (sigma %.3g mV)\n", mh*1e3, sdh*1e3
    if (near>0) printf "PERINGATAN: %d sampel dekat batas sweep\n", near
  }' mc_log.txt
else
  echo "mc_log.txt kosong atau tidak ada, jalankan simulasi dulu"
fi

for f in func.txt delay.txt energy.txt; do
  if [ -s "$f" ]; then
    echo
    echo "=== $f ==="
    cat "$f"
  fi
done
