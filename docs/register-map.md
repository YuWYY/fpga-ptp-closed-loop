# 节点寄存器映射

当前软件基地址为 `0xBF50_0000`，表中地址均为相对偏移。RTL和软件的最终权威来源分别是 `net_acq_csr.v` 与 `net_acq_regs.h`。

## 采集与基础状态

| 偏移 | 名称 | 用途 |
| --- | --- | --- |
| `0x000` | `CTRL` | 采集使能、软复位和控制脉冲 |
| `0x004` | `MODE` | 锯齿、三角、方波或常数数据模式 |
| `0x008` | `SAMPLE_PERIOD` | 采样周期 |
| `0x00C` | `SAMPLES_PER_PKT` | 每包样本数 |
| `0x010` | `CHANNEL_ID` | 通道编号 |
| `0x014`–`0x024` | 状态/包计数/时间戳/FIFO | 采集链路状态 |
| `0x028`–`0x044` | `DBG_*` | 前端调试计数和最近错误 |

## 以太网配置

| 偏移 | 名称 | 用途 |
| --- | --- | --- |
| `0x080`–`0x084` | `ETH_CTRL/STATUS` | 以太网配置提交与状态 |
| `0x088`–`0x094` | 本地/目标MAC | 48位MAC低高字 |
| `0x098`–`0x09C` | 本地/目标IPv4 | 32位IPv4地址 |
| `0x0A0` | `UDP_PORTS` | UDP源端口和目标端口 |
| `0x0A4` | `IPV4_CFG` | TTL等IPv4字段 |
| `0x0A8`–`0x0BC` | 发送计数与特性 | 包、字节、丢弃和错误信息 |

## PTP与ToD

| 偏移 | 名称 | 用途 |
| --- | --- | --- |
| `0x0C0` | `PTP_CFG` | PTP使能和domain配置 |
| `0x0C4`–`0x0CC` | ClockIdentity/portNumber | 本地PTP端口身份 |
| `0x0D0`–`0x0D4` | `PTP_TXSTAMP` | 最近一次发送硬件时间戳 |
| `0x0D8`–`0x0DC` | `PTP_STATUS/CTRL` | 状态、发送触发和ToD命令 |
| `0x0E0`–`0x0EC` | ToD set/step/freq | 时间设置、相位步进、频率调整参数 |
| `0x0F0`–`0x0F4` | `PTP_CUR_TIME` | 当前系统域ToD快照 |
| `0x0F8`–`0x0FC` | TX配置/特性 | PTP发送标志和硬件能力 |

`PTP_CTRL` 中使用单拍命令触发 `TOD_SET`、`TOD_STEP`、`TOD_FREQ` 和PTP发送。当前bit2实际表示中止发送/清除未完成项，旧名 `TXSTAMP_POP` 只是软件兼容别名。

## PTP RX邮箱

| 偏移 | 名称 | 用途 |
| --- | --- | --- |
| `0x100` | `PTP_RX_MBOX_STATUS` | valid、overflow、messageType和sequenceId |
| `0x104`–`0x108` | `PTP_RX_RXTS` | 报文接收硬件时间戳 |
| `0x10C`–`0x114` | `PTP_RX_MSGTS` | 报文携带的PTP时间值 |
| `0x118`–`0x120` | `PTP_RX_REQPORT` | requestingPortIdentity |
| `0x124` | `PTP_RX_MBOX_CTRL` | POP当前记录 |

## 可观测性、调度和地址分离

| 范围 | 内容 |
| --- | --- |
| `0x140`–`0x174` | 帧仲裁、反压、PTP触发和PTP RX接收/丢弃计数 |
| `0x180`–`0x1C4` | TSN-lite base time、周期、窗口、提前量及调度统计 |
| `0x1EC`–`0x1F8` | PTP peer MAC/IP及地址分离使能 |

当前版本启用地址分离后，`ptp_peer_mac/ip`既是Delay_Req发送目标，也用于PTP RX主机侧匹配；它没有单独的 `ptp_rx_src_mac` 寄存器。

