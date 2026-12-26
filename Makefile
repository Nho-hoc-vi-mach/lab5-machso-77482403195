# Makefile lab5_SV - Flip-flop va thanh ghi.
# Chon bai bang BAI=<ten module>, vi du: make sim BAI=dff_en
BAIS = dff_en dff_arst shift3 counter_w shr_load shl_load2 accum mul_dp
BAI ?= dff_en

# File RTL cua tung bai (mac dinh: rtl/<BAI>.sv)
SRC_mul_dp = rtl/shr_load.sv rtl/shl_load2.sv rtl/accum.sv rtl/counter_w.sv rtl/mul_dp.sv
SRC := $(or $(SRC_$(BAI)),rtl/$(BAI).sv)
TB  := tb/tb_$(BAI).sv

.PHONY: help lint sim sim-icarus wave all clean

help:
	@echo "make lint BAI=<bai>        kiem tra RTL bang Verilator"
	@echo "make sim BAI=<bai>         mo phong tb_<bai> bang Verilator"
	@echo "make sim-icarus BAI=<bai>  mo phong bang Icarus Verilog"
	@echo "make wave BAI=<bai>        mo sim/<bai>.vcd bang GTKWave"
	@echo "make all                   chay mo phong ca 8 bai, in PASS/FAIL"
	@echo "make clean                 xoa thu muc sim"
	@echo "Cac bai: $(BAIS)"

lint:
	verilator --lint-only -Wall -Wno-fatal --top-module $(BAI) $(SRC)

sim:
	@mkdir -p sim
	verilator --binary --timing --trace -Wno-fatal -j 0 --top-module tb_$(BAI) -Mdir sim/obj_$(BAI) $(SRC) $(TB)
	./sim/obj_$(BAI)/Vtb_$(BAI)

sim-icarus:
	@mkdir -p sim
	iverilog -g2012 -s tb_$(BAI) -o sim/$(BAI).vvp $(SRC) $(TB)
	vvp -n sim/$(BAI).vvp

wave:
	gtkwave sim/$(BAI).vcd &

all:
	@for b in $(BAIS); do \
	  printf "%-10s " $$b; \
	  $(MAKE) --no-print-directory -s sim BAI=$$b 2>/dev/null | grep -E '^(PASS|FAIL)' || echo "FAIL: khong bien dich duoc"; \
	done

clean:
	rm -rf sim
