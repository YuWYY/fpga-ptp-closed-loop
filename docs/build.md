# 构建与集成

## 工具版本

- 参考验证环境：AMD/Xilinx Vivado 2025.1；
- 节点目标器件：`xc7a200tfbg484-2`（原LoongArch SoC工程）；
- 参考主节点目标器件：`xc7a35tfgg484-2`；
- 节点固件：LoongArch32r GCC 8.3环境及原工程BSP/picolibc。

节点仿真输出写入仓库的 `build/`。主节点包含Clocking Wizard IP，脚本会先把XCI导入新工程，并把工程写入系统临时目录，避免Windows下非ASCII仓库路径影响IP生成。

## 节点AXI仿真

在仓库根目录执行：

```powershell
vivado -mode batch -source scripts/run_node_axi_sim.tcl
```

脚本创建临时仿真工程，加入 `rtl/node` 的45个Verilog文件和 `tb_net_acq_axi_slave.v`，顶层设置为 `tb_net_acq_axi_slave`，运行到testbench主动结束。

`tb_top_phy.v` 被保留用于展示板级测试环境，但当前没有配套PHY/MDIO行为模型，不能作为自动回归入口。

## 参考主节点

只创建工程：

```powershell
vivado -mode batch -source scripts/create_master_project.tcl
```

创建工程并运行综合：

```powershell
vivado -mode batch -source scripts/create_master_project.tcl -tclargs --synth
```

脚本加入18个主节点RTL、两个Clocking Wizard XCI和 `ptp_master.xdc`，顶层设置为 `observer_top`。综合成功仅证明源码和IP可以展开、综合，不代表实现时序已经收敛。

## 节点SoC集成

节点IP的AXI入口是 `net_acq_wrapper`，完整板级入口是 `top_phy`。集成者需要自行提供：

- AXI4-Lite主机和地址译码，当前软件基地址为 `0xBF50_0000`；
- 系统、以太网发送和RGMII接收时钟及对应复位；
- `rgmii_rx_pll` 或功能等价的接收时钟生成模块；
- 与目标PHY、PCB走线和时钟偏移匹配的RGMII时序约束；
- 节点固件所需BSP、启动代码、链接脚本和交叉工具链。

`boards/node_la32r/reference_rgmii_pins.xdc` 只保留原实验板的以太网管脚、电气标准和驱动配置。它不是完整时序约束，也不能直接用于其他板卡。

## 固件

保留的Makefile仍按原目录关系引用 `../../bsp`、交叉编译器和picolibc。为了避免复制第三方SoC/工具链，本仓库不改写该Makefile，也不承诺在独立克隆中直接完成固件链接。建议将 `firmware/node/test_v17` 作为应用层参考，放回兼容的 `la32r_soc/sdk/software/examples/` 环境构建。
