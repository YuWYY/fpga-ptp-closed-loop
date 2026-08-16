# v0.1.0 发布验证记录

验证日期：2026-08-16。参考工具：Vivado 2025.1。

## 已通过

1. `SOURCE_MANIFEST.sha256`：79个导入文件全部通过SHA-256校验。
2. 节点RTL：45个Verilog文件完成编译、展开和行为仿真。
3. 节点AXI回归在 `40970 ns` 主动结束并输出 `Simulation finished successfully`。
4. 节点回归关键计数：数据帧34、PTP帧2、PTP RX accept 6、PTP RX drop 0。
5. 参考主节点：18个Verilog文件和两个Clocking Wizard XCI完成工程重建与综合，`synth_design Complete`，综合阶段0 errors。
6. 发布树扫描未发现私钥、访问令牌或密码字段，也没有超过5 MiB的单文件。

## 已观察到的警告

- `observer_tod_fabric.v` 存在“标识符在声明前使用”的综合警告；当前综合器仍成功展开该设计。
- 主节点综合报告未使用寄存器、未连接的调试ToD高位以及一条仅在实现阶段解析的约束警告。
- 从含中文的源码路径运行Vivado时，日志出现路径显示和protobuf UTF-8警告；项目和综合仍完成。主节点生成工程已放到ASCII系统临时路径以避免XCI输出失败。

## 未宣称通过

- 没有在新仓库重新运行主节点实现和bitstream生成。原工程已有bitstream，但其实现报告存在负时序裕量。
- 没有运行 `tb_top_phy.v`，因为当前仓库没有PHY/MDIO行为模型。
- 没有独立构建LoongArch节点固件；其BSP、启动代码、picolibc和交叉工具链未随仓库发布。
- 没有把现有C单测标记为全部通过，其中至少一个地址默认值测试已经与当前 `main.c` 不一致。
- 没有进行新一轮双板硬件、交换机/路由网络或IEEE 1588一致性测试。

