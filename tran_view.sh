#!/bin/bash
# pakai: bash tran_view.sh [vid_mV=20] [tstop_ns=6] [png|ng]
#   NOMM=1 bash tran_view.sh 20 6   -> tanpa mismatch (tt, bukan tt_mm)
VID_MV=${1:-20}; TSTOP=${2:-6}; MODE=${3:-png}
SIM=/headless/.xschem/simulations
NET=$SIM/tb_strong_arm.spice
[ -f "$NET" ] || { echo "netlist tidak ada: klik Netlist di xschem dulu"; exit 1; }
cd "$SIM" || exit 1
VID=$(awk -v m="$VID_MV" 'BEGIN{printf "%.6g", m/1000}')

# buang .control lama dan .end terakhir
sed -E '/^[[:space:]]*\.control/I,/^[[:space:]]*\.endc/Id' "$NET" \
  | awk '!/^[[:space:]]*\.end[[:space:]]*$/' > tv.spice
[ "$NOMM" = "1" ] && sed -i 's/sky130.lib.spice tt_mm/sky130.lib.spice tt/' tv.spice

if [ "$MODE" = "ng" ]; then
cat >> tv.spice << EOT
.control
alter vswen dc = 0
alter vvid dc = $VID
tran 2p ${TSTOP}n
plot v(clk) v(vop) v(von)
plot v(x1.vopb) v(x1.vonb) v(x1.vop_buf) v(x1.von_buf)
plot v(q) v(qb)
.endc
.end
EOT
  ngspice tv.spice
  exit 0
fi

cat >> tv.spice << EOT
.control
set noaskquit
set filetype=ascii
alter vswen dc = 0
alter vvid dc = $VID
tran 2p ${TSTOP}n
write tran_view.raw
quit
.endc
.end
EOT

rm -f tran_view.raw
ngspice -b tv.spice > tv.log 2>&1
if [ ! -s tran_view.raw ]; then
  echo "simulasi gagal, error pertama:"
  grep -n -i -E "error|no such|unknown|singular" tv.log | head -10
  exit 1
fi
python3 /foss/designs/strong_arm/tran_view.py "$SIM/tran_view.raw" "$VID_MV"
