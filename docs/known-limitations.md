# 已知限制

本页描述 `v0.1.0` 当前快照的真实边界，不代表后续版本承诺。

1. 节点没有独立的 `ptp_rx_src_mac` 配置。启用PTP地址分离后，`ptp_peer_mac`同时用于Delay_Req目标地址和PTP RX源MAC匹配，经过会改写二层源MAC的设备时可能无法接收。
2. 当前 `test_v17` 中没有 `PTP_DELAY_REQ_DECIMATION` 或等价的八分频节流状态，Delay_Req发送策略仍是本快照原有实现。
3. 主节点已有bitstream生成记录，但现有实现报告为 `WNS=-2.861 ns`、`TNS=-210.266 ns`、140个失败端点，不能声称时序收敛。
4. 主节点XDC主要是管脚约束，缺少完整RGMII输入/输出延时约束；板级实现需要根据PHY和PCB重新约束并签核。
5. 主节点没有独立testbench。本仓库只能对其执行工程重建、语法、展开和综合检查，不能声称协议回归完备。
6. `sim/node/tb_top_phy.v` 需要PHY/MDIO链路行为模型；当前快照可能一直等待 `rx_enable`，没有超时保护。
7. `unit_test_eth_addr_split.c` 中的预期PTP peer默认值与当前 `main.c` 不一致，不能把现有全部C单测描述为通过。
8. 节点固件依赖外部LoongArch32r BSP、启动代码、picolibc和交叉工具链，本仓库没有包含完整SoC或工具链。
9. 参考主节点只实现本项目使用的Sync、Follow_Up、Delay_Req和Delay_Resp流程，不包括BMCA、Announce、管理消息、Transparent Clock或外部UTC/PPS驯服。
10. 现有实验数据只能证明相应板卡、网络拓扑和软件配置下的结果，不能直接推广为IEEE 1588一致性认证或任意网络条件下的性能保证。

