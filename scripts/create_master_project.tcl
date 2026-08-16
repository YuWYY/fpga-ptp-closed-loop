set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ..]]
if {[info exists ::env(TEMP)]} {
    set build_root [file normalize [file join $::env(TEMP) fpga-ptp-closed-loop master_artix7]]
} else {
    set build_root [file join $repo_root build master_artix7]
}
set project_dir [file join $build_root project]
set run_synth [expr {[lsearch -exact $argv "--synth"] >= 0}]

file mkdir $build_root
create_project ptp_master $project_dir -part xc7a35tfgg484-2 -force
set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]

set rtl_files [lsort [glob -nocomplain [file join $repo_root rtl master * *.v]]]
if {[llength $rtl_files] != 18} {
    error "Expected 18 master RTL files, found [llength $rtl_files]"
}
add_files -norecurse $rtl_files

set ip_files [list \
    [file join $repo_root boards master_artix7 ip clk_mmcm clk_mmcm.xci] \
    [file join $repo_root boards master_artix7 ip clk_eth_rx clk_eth_rx.xci]]
foreach ip_file $ip_files {
    import_ip -files $ip_file
}

set xdc_file [file join $repo_root boards master_artix7 constraints ptp_master.xdc]
add_files -fileset constrs_1 -norecurse $xdc_file

set_property top observer_top [current_fileset]
update_compile_order -fileset sources_1
generate_target all [get_ips]

if {$run_synth} {
    launch_runs synth_1 -jobs 8
    wait_on_run synth_1
    set run_status [get_property STATUS [get_runs synth_1]]
    puts "MASTER_SYNTH_STATUS=$run_status"
    if {![string match "*Complete*" $run_status]} {
        error "Master synthesis did not complete: $run_status"
    }
    open_run synth_1
    report_utilization -file [file join $build_root utilization_synth.rpt]
}

puts "MASTER_PROJECT_CREATED=$project_dir"
close_project
