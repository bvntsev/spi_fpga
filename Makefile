#!/usr/bin/make -f

PROJ = spi_controller

SVC=iverilog # System verilog compiler
SY = yosys # SYnthesis
PaR = nextpnr-ice40 # Place and Route
PROG = iceprog # programmate ?

VCFLAGS = -g2012

builddir = ./build
rtldir = ./rtl
simdir = ./sim
constraintsdir = ./constraints

all: $(builddir)/$(PROJ).rpt $(builddir)/$(PROJ).bin

mkdir:
	mkdir -p $(builddir) $(rtldir) $(simdir) $(constraintsdir)

$(builddir)/$(PROJ).json: $(rtldir)/$(PROJ).sv
	$(SY) -ql $(PROJ).yslog -p 'synth_ice40 -top spi_controller_top -json $@' $<

$(builddir)/$(PROJ).asc: $(builddir)/$(PROJ).json # sg48?
	$(PaR) -ql $(PROJ).nplog --up5k --package sg48 --freq 12 --asc $@ --pcf $(constraintsdir)/icebreaker.pcf --json $<

$(builddir)/$(PROJ).bin: $(builddir)/$(PROJ).asc
	icepack $< $@

$(builddir)/$(PROJ).rpt: $(builddir)/$(PROJ).asc
	icetime -d up5k -c 12 -mtr $@ $<

$(simdir)/$(PROJ)_tb: $(simdir)/$(PROJ)_tb.sv $(rtldir)/$(PROJ).sv
	iverilog -g2012 -o $@ $^

$(simdir)/$(PROJ)_tb.vcd: $(simdir)/$(PROJ)_tb
	vvp $< +vcd=$@ # -N arg if it needed

$(simdir)/$(PROJ)_syn.sv: $(builddir)/$(PROJ).json
	yosys -p 'read_json $^; write_verilog $@'

$(simdir)/$(PROJ)_syntb: $(simdir)/$(PROJ)_tb.sv $(simdir)/$(PROJ)_syn.sv
	iverilog -o $@ $^ `yosys-config --datdir/ice40/cells_sim.sv`

$(simdir)/$(PROJ)_syntb.vcd: $(simdir)/$(PROJ)_syntb
	vvp $< +vcd=$@

signal_demonstration:
	gtkwave $(simdir)/$(PROJ)_tb.vcd

prog: $(builddir)/$(PROJ).bin
	iceprog $<

clean:
	rm -f $(builddir)/$(PROJ).yslog $(builddir)/$(PROJ).nplog 	$(builddir)/$(PROJ).json
	rm -f $(builddir)/$(PROJ).asc 	$(builddir)/$(PROJ).rpt 	$(builddir)/$(PROJ).bin
	rm -f $(simdir)/$(PROJ)_tb 	$(simdir)/$(PROJ)_tb.vcd  $(simdir)/$(PROJ)_syn.sv
	rm -f $(simdir)/$(PROJ)_syntb $(simdir)/$(PROJ)_syntb.vcd

.SECONDARY:
.PHONY: all prog clean signal_demonstration
