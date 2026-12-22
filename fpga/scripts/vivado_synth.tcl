#==============================================================================
# File: vivado_synth.tcl
# Description: Automated Vivado Batch Synthesis & Implementation Script
# Target: Xilinx Vivado (FPGA Deployment)
# Run: vivado -mode batch -source fpga/scripts/vivado_synth.tcl
#==============================================================================

# 1. Configuration & Target Part Definition
set part_name "xc7a35tcpg236-1" ;# Basys 3 / Artix-7 (or xc6slx9-2tqg144 for Spartan-6 in ISE)
set output_dir "./fpga_build"

file mkdir $output_dir

# 2. Read Verilog-2001 RTL Sources
read_verilog {
    rtl/core/alu.v
    rtl/core/branch_unit.v
    rtl/core/register_file.v
    rtl/core/imm_gen.v
    rtl/core/control_unit.v
    rtl/core/hazard_unit.v
    rtl/core/fetch_stage.v
    rtl/core/if_id_reg.v
    rtl/core/decode_stage.v
    rtl/core/id_ex_reg.v
    rtl/core/execute_stage.v
    rtl/core/ex_mem_reg.v
    rtl/core/memory_stage.v
    rtl/core/mem_wb_reg.v
    rtl/core/writeback_stage.v
    rtl/core/rv32i_core.v
    rtl/memory/instruction_mem.v
    rtl/memory/data_mem.v
    rtl/core/rv32i_top.v
    rtl/fpga/clk_divider.v
    rtl/fpga/debouncer.v
    rtl/fpga/seven_seg_controller.v
    rtl/fpga/spartan6_top.v
}

# 3. Read Physical & Timing Constraints
read_xdc fpga/basys3_vivado.xdc

# 4. Run Synthesis
synth_design -top spartan6_top -part $part_name -flatten_hierarchy rebuilt
write_checkpoint -force $output_dir/post_synth.dcp
report_utilization -file $output_dir/post_synth_utilization.rpt
report_timing_summary -file $output_dir/post_synth_timing.rpt

# 5. Run Optimization & Placement
opt_design
place_design
write_checkpoint -force $output_dir/post_place.dcp
report_clock_utilization -file $output_dir/post_place_clock_util.rpt

# 6. Run Routing
route_design
write_checkpoint -force $output_dir/post_route.dcp
report_route_status -file $output_dir/post_route_status.rpt
report_timing_summary -max_paths 10 -file $output_dir/post_route_timing.rpt
report_power -file $output_dir/post_route_power.rpt
report_utilization -file $output_dir/post_route_utilization.rpt

# 7. Generate Bitstream
write_bitstream -force $output_dir/rv32i_spartan6_top.bit

puts "======================================================================"
puts "Vivado FPGA Implementation Completed Successfully!"
puts "Bitstream generated at: $output_dir/rv32i_spartan6_top.bit"
puts "Utilization & Timing reports available in: $output_dir"
puts "======================================================================"
