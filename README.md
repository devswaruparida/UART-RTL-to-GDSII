# UART controller · RTL to GDSII

A full-duplex Verilog UART targeting a 50 MHz clock and 9600 baud. The transmitter and receiver use separate state machines so they can operate at the same time. The design was placed and routed using OpenLane 2.3.10 and OpenROAD with SKY130 standard cells.

| Routed design in OpenROAD | GDSII in KLayout |
|---|---|
| ![Routing and boundary pins](images/openroad.png) | ![UART block layout](images/klayout.png) |

## How it works

- [Baud generator](rtl/baudrate.v) generates one TX enable every 5,208 clocks and one RX sample enable every 325 clocks. At 50 MHz these give about 9,600.6 bits/s and 153,846 samples/s.
- [Transmitter](rtl/transmitter.v) accepts a byte when idle. Pulse tx_enable for one clock. The frame contains a low start bit, eight data bits sent least significant bit first, even parity and a high stop bit.
- [Receiver](rtl/receiver.v) samples the external input through two flip-flops. It checks the start bit after eight low samples and then samples every 16 ticks. It discards invalid frames and waits for the line to return high after a bad stop.
- [Top module](rtl/uart.v) uses active-high synchronous reset. Read rx_data_out when rx_ready is high. Pulse rx_ready_clear to clear ready and both error flags. There is no receive FIFO. Read the current result before the next frame completes.

## Verification

The [self-checking testbench](tb/uart_tb_5.v) passed [26 checks](reports/verification/loopback.txt) in Icarus Verilog. These cover 19 initial loopback transfers, a disabled receiver, corrupted parity, a bad stop bit, reset during transmission and valid transfers after each fault or reset.

A loopback data comparison alone missed a parity bug. The original receiver calculated parity from the decoded byte without checking the transmitted parity bit. The revised test flips just the parity bit and checks that the receiver flags the error while preserving the previous byte.

Run from the repository root with Icarus Verilog installed.

```bash
iverilog -g2012 -s uart_tb_5 -o /tmp/uart_tb_5 rtl/*.v tb/uart_tb_5.v
vvp /tmp/uart_tb_5
```

## Physical implementation

Run from the repository root inside the OpenLane 2 Nix environment with SKY130 available.

```bash
openlane config.json
openlane --last-run --flow openinklayout config.json
```

| Baseline result | Value |
|---|---:|
| Clock target | 50 MHz (20 ns) |
| Reported standard cells | 550 |
| Standard cell area | 4,287.86 µm² |
| Core utilisation | 44.07% |
| Worst setup / hold slack | +12.811 ns / +0.110 ns |
| Estimated total power | 0.516 mW |
| DRC and LVS | Passed |

[Detailed results and limitations](reports/baseline.md) · [Configuration](config.json)

Timing results use the flow's generic I/O constraints, including a synchronous delay on the asynchronous RX pin. The run demonstrates a routed block. CDC and interface timing signoff remain open.
