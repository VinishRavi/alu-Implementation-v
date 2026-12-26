IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
SIMULATOR_OUTPUT := alu_tb.vvp

.DEFAULT_GOAL := sim
.PHONY: sim wave synth clean

sim: $(SIMULATOR_OUTPUT)
	$(VVP) $(SIMULATOR_OUTPUT)

wave: $(SIMULATOR_OUTPUT)
	$(VVP) $(SIMULATOR_OUTPUT) +wave

synth:
	$(YOSYS) -s scripts/synth.ys

$(SIMULATOR_OUTPUT): alu.v alu_tb.v
	$(IVERILOG) -g2012 -Wall -o $(SIMULATOR_OUTPUT) alu.v alu_tb.v

clean:
	$(RM) $(SIMULATOR_OUTPUT) alu_wave.vcd *.log
