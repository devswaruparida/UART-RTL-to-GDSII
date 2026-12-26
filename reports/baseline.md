# UART physical design baseline

Run ID `RUN_2026-12-26_14-06-51`. Values transcribed from OpenLane final metrics and the run log. The simulation log is from a separate RTL rerun.

| Quantity | Value |
|---|---:|
| Die area | 13,421.50 µm² |
| Core area | 9,729.33 µm² |
| Reported standard cell area | 4,287.86 µm² |
| Target / final core utilisation | 40% / 44.07% |
| Placement density target | 50% |
| Sequential cells | 71 |
| Internal power | 345.22 µW |
| Switching power | 170.45 µW |
| Leakage power | 5.28 nW |

## Worst slack in ns at a 20 ns period

| Interconnect | Process | Temperature | Voltage | Setup | Hold |
|---|---|---:|---:|---:|---:|
| Nominal | TT | 25 °C | 1.80 V | 14.171 | 0.322 |
| Nominal | SS | 100 °C | 1.60 V | 12.847 | 0.860 |
| Nominal | FF | −40 °C | 1.95 V | 14.707 | 0.112 |
| Min | TT | 25 °C | 1.80 V | 14.201 | 0.315 |
| Min | SS | 100 °C | 1.60 V | 12.889 | 0.849 |
| Min | FF | −40 °C | 1.95 V | 14.727 | 0.110 |
| Max | TT | 25 °C | 1.80 V | 14.148 | 0.326 |
| Max | SS | 100 °C | 1.60 V | 12.811 | 0.870 |
| Max | FF | −40 °C | 1.95 V | 14.689 | 0.114 |

## Interpretation

- Reported setup and hold total negative slack were both zero. The smallest setup margin occurred at slow process and maximum interconnect. The smallest hold margin occurred at fast process and minimum interconnect.
- The table uses overall worst slack. Some register-to-register setup entries were Infinity and require investigation before claiming complete timing coverage.
- The flow used fallback SDC with 4 ns I/O delays and 0.25 ns clock uncertainty. The UART RX pin is asynchronous. No custom timing exception or CDC signoff was applied.
- Power is an estimate under tool activity assumptions. Actual application switching activity and silicon power were not measured.
- All 441 reported lint warnings were TIMESCALEMOD. Sampled messages concerned generated library modules missing timescales. DRC and LVS passed for this run.
