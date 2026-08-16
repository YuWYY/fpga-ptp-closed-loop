set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ..]]
set build_root [file join $repo_root build node_axi_sim]
set project_dir [file join $build_root project]

file mkdir $build_root
create_project node_axi_sim $project_dir -part xc7a200tfbg484-2 -force
set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]

set rtl_files [lsort [glob -nocomplain [file join $repo_root rtl node * *.v]]]
if {[llength $rtl_files] != 45} {
    error "Expected 45 node RTL files, found [llength $rtl_files]"
}
add_files -norecurse $rtl_files

set tb_file [file join $repo_root sim node tb_net_acq_axi_slave.v]
add_files -fileset sim_1 -norecurse $tb_file
set_property top tb_net_acq_axi_slave [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

launch_simulation
run all
close_sim
puts "NODE_AXI_SIM_COMPLETED"
close_project

