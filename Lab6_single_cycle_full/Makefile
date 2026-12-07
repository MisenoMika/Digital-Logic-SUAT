TOP_NAME ?= tb_single_cycle_cpu
ROOT_DIR ?= $(shell pwd)
VINC_PATH += $(ROOT_DIR)/rtl/include

VERILATOR_QUIET += --quiet --quiet-build
VERILATOR_TRACE += --trace-fst --trace-params --trace-structs \
				   --timescale 1ns/1ps
VERILATOR_BASIC += -Wall --binary --build \
				   -Wno-fatal \
				   --timing -sv 
VERILATOR_INC += +incdir+$(VINC_PATH)

VERILATOR_FLAGS += $(VERILATOR_QUIET) $(VERILATOR_TRACE) $(VERILATOR_BASIC) \
				   $(VERILATOR_INC)


RTL_SRCS_DIR = $(ROOT_DIR)/rtl
RTL_SRCS += $(RTL_SRCS_DIR)/*_pkg.sv
RTL_SRCS += $(shell find $(RTL_SRCS_DIR) -name "*.v" -o -name "*.sv" -not -name "*_pkg.sv")

TEST_SRCS_DIR = $(ROOT_DIR)/test
TEST_SRCS += $(shell find $(TEST_SRCS_DIR) -name "*.v" -o -name "*.sv" 2>/dev/null)

BUILD_DIR = $(ROOT_DIR)/build
EXECUTABLE = $(BUILD_DIR)/V$(TOP_NAME)

NPROC ?= $(shell nproc)

.DEFAULT_GOAL := all

$(EXECUTABLE): $(RTL_SRCS) $(TEST_SRCS)
	@mkdir -p $(BUILD_DIR)
	@verilator $(VERILATOR_FLAGS) $(RTL_SRCS) $(TEST_SRCS) --top-module $(TOP_NAME) \
		-Mdir $(BUILD_DIR) -j $(NPROC) -CFLAGS "-O2"

.PHONY: all clean
all: $(EXECUTABLE)
	@echo "Running Test $(TOP_NAME)"
	$(EXECUTABLE)

lint: 
	@verilator --lint-only -Wall $(VERILATOR_TRACE) $(RTL_SRCS) $(TEST_SRCS) --top-module $(TOP_NAME)

clean:
	rm -rf $(BUILD_DIR)
