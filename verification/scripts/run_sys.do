quit -sim

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# compile RTL va testbench
vlog -sv basic_components.sv
vlog -sv register_file.sv
vlog -sv datapath.sv
vlog -sv control_unit_lab05.sv
vlog -sv processor.sv
vlog -sv led_reg.sv
vlog -sv SRAM.sv
vlog -sv sys_primitives.sv
vlog -sv system_top.sv
vlog -sv tb_system.sv

vsim -voptargs="+acc" work.tb_system

# nhom tin hieu dieu khien va dong bo
add wave -group Control -radix binary /tb_system/Clock
add wave -group Control -radix binary /tb_system/Resetn
add wave -group Control -radix binary /tb_system/Run
add wave -group Control -radix binary /tb_system/dut/u_run_sync/Run_sync
add wave -group Control -radix binary /tb_system/Done
add wave -group Control -radix binary /tb_system/dut/u_proc/W
add wave -group Control -radix binary /tb_system/dut/u_dec/ram_we
add wave -group Control -radix binary /tb_system/dut/u_dec/led_we

# lenh va du lieu doc tu RAM
add wave -group Instruction -radix octal /tb_system/dut/u_proc/DIN
add wave -group Instruction -radix octal /tb_system/dut/u_proc/u_dp/IR

# trang thai FSM
add wave -group FSM -radix unsigned /tb_system/dut/u_proc/u_cu/state

# dia chi, bus va LEDs
add wave -group Bus_IO -radix hex /tb_system/dut/u_proc/ADDR
add wave -group Bus_IO -radix hex /tb_system/dut/u_proc/DOUT
add wave -group Bus_IO -radix hex /tb_system/dut/u_proc/u_dp/BusWires
add wave -group Bus_IO -radix hex /tb_system/LEDs

# thanh ghi R0..R7, A, G
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R0
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R1
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R2
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R3
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R4
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R5
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R6
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/R7
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/A
add wave -group Regs -radix hex /tb_system/dut/u_proc/u_dp/G

run -all
wave zoom full
