IVERILOG := iverilog
VVP      := vvp
SVFLAGS  := -g2012

CORE_SRCS := \
	rtl/pc_reg.sv \
	rtl/imem.sv \
	rtl/reg_file.sv \
	rtl/alu.sv \
	rtl/imm_gen.sv \
	rtl/control_unit.sv \
	rtl/dmem.sv \
	rtl/pipe_regs.sv \
	rtl/hazard_unit.sv \
	rtl/rv32i_core.sv

.PHONY: all hex test clean

all: hex test

hex:
	python3 sw/rv32i_encode.py
	python3 sw/rv32i_encode.py tb/prog_loop.s -o tb/prog_loop.hex

test: tb/tb_imem.vvp tb/tb_hazard_unit.vvp tb/tb_rv32i_core.vvp tb/tb_branch_jump.vvp tb/tb_hazards.vvp
	$(VVP) tb/tb_imem.vvp +HEX_FILE=tb/prog_basic.hex
	$(VVP) tb/tb_hazard_unit.vvp
	$(VVP) tb/tb_rv32i_core.vvp +HEX_FILE=tb/prog_basic.hex
	$(VVP) tb/tb_branch_jump.vvp +HEX_FILE=tb/prog_ctrl.hex
	$(VVP) tb/tb_hazards.vvp +HEX_FILE=tb/prog_hazards.hex

tb/tb_imem.vvp: rtl/imem.sv tb/tb_imem.sv
	$(IVERILOG) $(SVFLAGS) -o $@ rtl/imem.sv tb/tb_imem.sv

tb/tb_hazard_unit.vvp: rtl/hazard_unit.sv tb/tb_hazard_unit.sv
	$(IVERILOG) $(SVFLAGS) -o $@ rtl/hazard_unit.sv tb/tb_hazard_unit.sv

tb/tb_rv32i_core.vvp: $(CORE_SRCS) tb/tb_rv32i_core.sv
	$(IVERILOG) $(SVFLAGS) -o $@ $(CORE_SRCS) tb/tb_rv32i_core.sv

tb/tb_branch_jump.vvp: $(CORE_SRCS) tb/tb_branch_jump.sv
	$(IVERILOG) $(SVFLAGS) -o $@ $(CORE_SRCS) tb/tb_branch_jump.sv

tb/tb_hazards.vvp: $(CORE_SRCS) tb/tb_hazards.sv
	$(IVERILOG) $(SVFLAGS) -o $@ $(CORE_SRCS) tb/tb_hazards.sv

clean:
	rm -f tb/*.vvp *.vcd
