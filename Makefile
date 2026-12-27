IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
SIMULATOR_OUTPUT := alu_tb.vvp
INTERACTIVE_OUTPUT := alu_interactive.vvp

.DEFAULT_GOAL := sim
.PHONY: sim interactive wave synth clean

sim: $(SIMULATOR_OUTPUT)
	$(VVP) $(SIMULATOR_OUTPUT)

interactive: $(INTERACTIVE_OUTPUT)
	$(VVP) $(INTERACTIVE_OUTPUT)

wave: $(SIMULATOR_OUTPUT)
	$(VVP) $(SIMULATOR_OUTPUT) +wave

synth:
	$(YOSYS) -s scripts/synth.ys

$(SIMULATOR_OUTPUT): alu.v alu_tb.v
	$(IVERILOG) -g2012 -Wall -o $(SIMULATOR_OUTPUT) alu.v alu_tb.v

$(INTERACTIVE_OUTPUT): alu.v alu_interactive_tb.v
	$(IVERILOG) -g2012 -Wall -o $(INTERACTIVE_OUTPUT) alu.v alu_interactive_tb.v

clean:
	$(RM) $(SIMULATOR_OUTPUT) $(INTERACTIVE_OUTPUT) alu_wave.vcd *.log
