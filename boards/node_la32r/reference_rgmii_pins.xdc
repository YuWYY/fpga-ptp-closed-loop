# Reference Ethernet pins extracted from the current LoongArch SoC board project.
# Target used by that project: xc7a200tfbg484-2.
# This file does not contain complete RGMII input/output timing constraints.

set_property PACKAGE_PIN A20 [get_ports {rgmii_rxd[0]}]
set_property PACKAGE_PIN B21 [get_ports {rgmii_rxd[1]}]
set_property PACKAGE_PIN A21 [get_ports {rgmii_rxd[2]}]
set_property PACKAGE_PIN E21 [get_ports {rgmii_rxd[3]}]
set_property PACKAGE_PIN D21 [get_ports {rgmii_txd[0]}]
set_property PACKAGE_PIN G21 [get_ports {rgmii_txd[1]}]
set_property PACKAGE_PIN G22 [get_ports {rgmii_txd[2]}]
set_property PACKAGE_PIN G15 [get_ports {rgmii_txd[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {rgmii_rxd[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {rgmii_txd[*]}]

set_property PACKAGE_PIN C18 [get_ports rgmii_rxc]
set_property PACKAGE_PIN B20 [get_ports rgmii_rx_ctl]
set_property PACKAGE_PIN F20 [get_ports rgmii_tx_ctl]
set_property PACKAGE_PIN C19 [get_ports rgmii_txc]
set_property PACKAGE_PIN J14 [get_ports phy_mdc]
set_property PACKAGE_PIN G16 [get_ports phy_mdio]
set_property PACKAGE_PIN H14 [get_ports phy_rst_n]

set_property IOSTANDARD LVCMOS33 [get_ports {rgmii_rxc rgmii_rx_ctl rgmii_txc rgmii_tx_ctl phy_mdc phy_mdio phy_rst_n}]
set_property DRIVE 12 [get_ports {rgmii_txd[*]}]
set_property DRIVE 12 [get_ports {rgmii_txc rgmii_tx_ctl phy_mdc phy_mdio phy_rst_n}]
set_property SLEW FAST [get_ports {rgmii_txd[*]}]
set_property SLEW FAST [get_ports {rgmii_txc rgmii_tx_ctl phy_mdc phy_mdio phy_rst_n}]

