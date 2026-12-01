# StrongARM Comparator (SKY130)

Komparator StrongARM + buffer inverter + SR latch NAND, dirancang di xschem dengan PDK sky130A.

## Kebutuhan
- [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS) dengan PDK **sky130A** (`sak-pdk sky130A`)

## Cara simulasi
```bash
xschem strong_arm_buf.sch      # tes fungsi & delay (ubah corner/.temp/tclk di blok script)
xschem strong_arm_buf_mc.sch   # Monte Carlo offset, hasil di mc_vos.txt
```
Klik **Netlist**, lalu **Simulate**.

## Hasil (tclk = 1.6 ns / 625 MHz, input ±0.5 mV, nf = 2)
| Corner | tcq_rise | tcq_fall |
|---|---|---|
| ff, -40 °C | 249 ps | 288 ps |
| tt, 27 °C | 374 ps | 430 ps |
| ss, 125 °C | 519 ps | 604 ps |

Offset input (Monte Carlo tt_mm, 27 °C, 30 sampel): rata-rata 0.7 mV, σ = 7.3 mV (3σ ≈ 22 mV).
