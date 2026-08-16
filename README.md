# FPGA PTP Closed-Loop Synchronization

[中文说明](README.zh-CN.md)

> Experimental research prototype. This repository preserves the current tested project snapshot; it is not a complete IEEE 1588 Grandmaster implementation or a timing-closed production design.

This repository contains a dual-FPGA Precision Time Protocol (PTP) synchronization system:

- a reusable AXI-controlled acquisition and PTP slave node IP;
- the matching LoongArch node firmware and closed-loop servo example;
- a pure-RTL reference master/observer endpoint used to generate and answer the PTP exchange.

The design combines Ethernet hardware timestamps with software four-timestamp pairing and ToD/frequency correction. It also keeps ordinary UDP acquisition traffic and PTP traffic on one physical Ethernet transmit path through frame-level arbitration.

## System overview

```mermaid
flowchart LR
    M["Reference master FPGA<br/>hardware ToD"]
    N["Node FPGA IP<br/>RX/TX hardware timestamps"]
    S["LoongArch firmware<br/>pairing, delay/offset, servo"]

    M -->|"Sync / Follow_Up: t1; node captures t2"| N
    N -->|"Delay_Req: node captures t3"| M
    M -->|"Delay_Resp: returns t4"| N
    N -->|"PTP RX mailbox and TX timestamp CSR"| S
    S -->|"set_time / step / freq_adj"| N
```

The four timestamps are used as follows:

```text
d1 = t2 - t1
d2 = t4 - t3
mean_path_delay = (d1 + d2) / 2
offset = (d1 - d2) / 2 - offset_cal
```

## Components

| Path | Role |
| --- | --- |
| `rtl/node` | AXI CSR, acquisition pipeline, UDP/IPv4 transmit path, PTP RX/TX, ToD, CDC and RGMII board layer |
| `firmware/node/test_v17` | Register HAL, PTP message pairing, quality gates, filtering, servo control and diagnostics |
| `rtl/master` | Pure-RTL Sync/Follow_Up generator, Delay_Req receiver, Delay_Resp generator, t1/t4 capture, ToD and UART telemetry |
| `sim/node` | AXI-level node regression and PHY-level testbench snapshot |
| `boards/master_artix7` | Artix-7 master constraints and Clocking Wizard configuration files |

## Default direct-link profile

| Parameter | Reference master | Node |
| --- | --- | --- |
| MAC address | `00:0A:35:01:FE:AA` | `00:0A:35:01:FE:C0` |
| IPv4 address | `192.168.0.5` | `192.168.0.14` |
| PTP domain | `0` | `0` |
| PTP port number | `1` | `1` |

The master sends a two-step Sync/Follow_Up exchange every 25,000,000 cycles of its 125 MHz transmit clock, or 200 ms. The current node firmware sends ordinary acquisition UDP data to `192.168.0.3`, destination MAC `04:CB:01:DA:AA:DA`, UDP destination port `6000`; these values are compile-time defaults and must be adapted to the target lab network.

## Quick start

### Node AXI simulation

Vivado 2025.1 is the reference tool version. From the repository root:

```powershell
vivado -mode batch -source scripts/run_node_axi_sim.tcl
```

The AXI regression exercises acquisition traffic, PTP transmit timestamping, RX filtering/mailbox delivery and frame-level PTP/data arbitration.

### Reference master project

Create the Artix-7 project and optionally run synthesis:

```powershell
vivado -mode batch -source scripts/create_master_project.tcl
vivado -mode batch -source scripts/create_master_project.tcl -tclargs --synth
```

The node simulation project is written below `build/`. The master project is created below the system temporary directory so Vivado IP generation also works when the repository path contains non-ASCII characters.

### Node firmware

The firmware snapshot depends on the LoongArch32r BSP, startup code, picolibc and cross-toolchain from the original `la32r_soc` environment. Those third-party dependencies are not vendored here, so `firmware/node/test_v17` is an integration example rather than a standalone host build.

## Documentation

- [Architecture](docs/architecture.md)
- [Clock-domain crossing](docs/cdc.md)
- [Current register map](docs/register-map.md)
- [Network profile](docs/network-profile.md)
- [Build and integration](docs/build.md)
- [Release validation](docs/validation.md)
- [Known limitations](docs/known-limitations.md)

## Snapshot integrity

`SOURCE_MANIFEST.sha256` covers the imported RTL, firmware, testbenches, constraints and XCI files. Verify it with:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/verify_source_manifest.ps1
```

The imported RTL/C files were copied byte-for-byte. Repository documentation and helper scripts were added separately and do not alter the source behavior.

## License

Original Verilog and C source authored for this project is released under the [Apache License 2.0](LICENSE). Generated AMD/Xilinx IP configuration files and external LoongArch BSP/toolchain components remain subject to their respective terms; see [NOTICE](NOTICE).
