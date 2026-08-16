# FPGA PTP 闭环时间同步系统

[English](README.md)

> 本仓库是实验研究原型，保存当前工程版本。它不是完整的 IEEE 1588 Grandmaster，也不代表主节点已经达到量产设计所要求的时序收敛状态。

本仓库公开一套双 FPGA PTP 时间同步系统，包含：

- 可复用、由 AXI 寄存器控制的网络采集与 PTP 从节点 IP；
- 与节点配套的 LoongArch C 程序、四时间戳配对和闭环伺服实现；
- 用于产生 PTP 报文并回应节点的纯 RTL 参考主节点。

系统在以太网收发边界记录硬件时间戳，由软件完成 `t1/t2/t3/t4` 配对、链路延时和时间偏移计算，再把 `set_time / step / freq_adj` 命令写回节点 ToD 时钟。普通 UDP 采集帧与 PTP 帧经过按帧仲裁，共用一个物理以太网发送接口。

## 系统结构

```mermaid
flowchart LR
    M["参考主节点 FPGA<br/>硬件 ToD"]
    N["节点 FPGA IP<br/>收发硬件时间戳"]
    S["LoongArch 软件<br/>配对、计算与伺服"]

    M -->|"Sync / Follow_Up 提供 t1；节点记录 t2"| N
    N -->|"Delay_Req；节点记录 t3"| M
    M -->|"Delay_Resp 返回 t4"| N
    N -->|"PTP RX 邮箱和 TX 时间戳寄存器"| S
    S -->|"set_time / step / freq_adj"| N
```

四时间戳计算关系为：

```text
d1 = t2 - t1
d2 = t4 - t3
mean_path_delay = (d1 + d2) / 2
offset = (d1 - d2) / 2 - offset_cal
```

## 目录说明

| 路径 | 内容 |
| --- | --- |
| `rtl/node` | AXI CSR、采集链路、UDP/IPv4 发送、PTP 收发、ToD、跨时钟域和 RGMII 板级模块 |
| `firmware/node/test_v17` | 寄存器 HAL、PTP 报文配对、质量门控、滤波、伺服控制和串口诊断 |
| `rtl/master` | Sync/Follow_Up、Delay_Req 接收、Delay_Resp、t1/t4 时间戳、ToD 和 UART 状态输出 |
| `sim/node` | 节点 AXI 回归仿真以及 PHY 层 testbench 快照 |
| `boards/master_artix7` | 主节点 Artix-7 管脚约束和 Clocking Wizard 配置 |

## 默认直连参数

| 参数 | 参考主节点 | 节点 |
| --- | --- | --- |
| MAC 地址 | `00:0A:35:01:FE:AA` | `00:0A:35:01:FE:C0` |
| IPv4 地址 | `192.168.0.5` | `192.168.0.14` |
| PTP domain | `0` | `0` |
| PTP portNumber | `1` | `1` |

主节点以125 MHz发送时钟计数25,000,000个周期产生一次两步时钟 `Sync/Follow_Up`，默认周期为200 ms。当前节点软件的普通采集数据默认发往 `192.168.0.3`、MAC `04:CB:01:DA:AA:DA`、UDP端口 `6000`，接入其他网络前需要修改这些编译期参数。

## 快速使用

参考工具版本为 Vivado 2025.1。运行节点 AXI 仿真：

```powershell
vivado -mode batch -source scripts/run_node_axi_sim.tcl
```

创建主节点工程，或创建后执行综合：

```powershell
vivado -mode batch -source scripts/create_master_project.tcl
vivado -mode batch -source scripts/create_master_project.tcl -tclargs --synth
```

节点仿真工程生成在已被Git忽略的 `build/` 目录。主节点工程生成在系统临时目录，避免仓库路径含中文时Vivado IP生成器处理路径失败。

节点 C 程序依赖原 `la32r_soc` 工程中的 LoongArch32r BSP、启动文件、picolibc 和交叉编译器。本仓库没有复制这些第三方依赖，因此 `test_v17` 是节点集成参考程序，不是可以在普通 PC 上直接独立编译的应用。

## 进一步说明

- [系统架构](docs/architecture.md)
- [跨时钟域设计](docs/cdc.md)
- [当前寄存器映射](docs/register-map.md)
- [网络参数](docs/network-profile.md)
- [构建和集成](docs/build.md)
- [发布验证记录](docs/validation.md)
- [已知限制](docs/known-limitations.md)

`SOURCE_MANIFEST.sha256` 记录导入源码的 SHA-256。可运行：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/verify_source_manifest.ps1
```

导入的 RTL/C 保持逐字节不变，新增 README、说明和辅助脚本不会改变原设计逻辑。

## 许可证

本项目自主编写的 Verilog/C 源码使用 [Apache License 2.0](LICENSE)。AMD/Xilinx IP 配置文件以及外部 LoongArch BSP、工具链仍遵循各自条款，详情见 [NOTICE](NOTICE)。
