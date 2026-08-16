# 系统架构

## 1. 双 FPGA 分工

系统由参考主节点 FPGA 和 DUT 节点组成。参考主节点维护自己的硬件 ToD，周期发送两步时钟 `Sync / Follow_Up`，并在发送边界记录 `t1`。节点在收到 `Sync` 时记录接收时间戳 `t2`，由软件触发发送 `Delay_Req`，并在真正送出网口时记录 `t3`。参考主节点接收 `Delay_Req` 时记录 `t4`，随后通过 `Delay_Resp` 把 `t4` 和 requestingPortIdentity 返回节点。

节点 C 程序从 RX mailbox 和 TX timestamp CSR 取得四个时间戳，完成报文类型、sequenceId 和端口身份配对，然后计算链路延时及本地时间偏移。通过质量门控的数据进入滤波与伺服控制，最终生成 `set_time`、`step` 或 `freq_adj` 命令，写回节点硬件 ToD。

## 2. 节点 RTL

节点顶层集成入口是 `rtl/node/axi_csr/net_acq_wrapper.v`。内部按照功能分成：

- `axi_csr`：AXI4-Lite寄存器、配置提交、状态回读和跨时钟域控制；
- `core`：采样、FIFO、数据打包和时间戳写入；
- `eth`：UDP/IPv4封装、异步帧FIFO、TSN-lite调度和按帧仲裁；
- `ptp`：ToD、PTP发送、硬件收发时间戳、RX过滤与邮箱；
- `board`：RGMII收发、MAC字节流转换和PHY MDIO初始化。

普通采集帧和PTP帧进入 `tx_arbiter`。仲裁器只在帧边界选择输入，一旦选中某一帧，就保持选择直到该路 `tlast` 完成，因此不会在一帧中间被另一类业务打断。仲裁输出的 `m_tdata/m_tvalid/m_tlast` 是当前被选择的完整以太网帧字节流，并最终进入同一个MAC/RGMII发送后端。

## 3. 参考主节点 RTL

参考主节点顶层是 `rtl/master/top/observer_top.v`，主要模块包括：

- `observer_ptp_master_tx`：产生 `Sync / Follow_Up` 并输出对应序列号；
- `observer_ptp_delay_req_rx`：解析节点 `Delay_Req`，捕获请求端口身份；
- `observer_ptp_delay_req_cdc`：用请求/应答握手把接收记录送到发送时钟域；
- `observer_ptp_delay_resp_tx`：生成携带 `t4` 的 `Delay_Resp`；
- `observer_tod_fabric`：维护发送域ToD并向接收域发布稳定快照；
- `observer_tx_mux`：以 `Delay_Resp > Sync/Follow_Up > debug` 的优先级按帧仲裁；
- `observer_telemetry_formatter`：通过UART输出时钟、PTP和收发诊断状态。

该端点只实现本项目闭环所需的紧凑PTP消息流程，不包含BMCA、Announce、管理消息、完整状态机或外部UTC/PPS驯服。

## 4. 软件伺服

软件使用：

```text
d1 = t2 - t1
d2 = t4 - t3
mean_path_delay = (d1 + d2) / 2
offset_raw = (d1 - d2) / 2
offset = offset_raw - offset_cal
```

上述公式假设主到从、从到主路径近似对称。`offset_cal` 用于扣除实验系统的固定偏差。当前 `test_v17` 还包括延时范围、延时斜率、偏移阈值、连续锁定次数和频率漂移等质量门控；不合格周期不会直接驱动ToD。

