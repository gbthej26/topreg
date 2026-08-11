#==========================================================
# CLEAR PREVIOUS DESIGN
#==========================================================

clear -all

set_elaborate_single_run_mode off


#==========================================================
# ENABLE CDC RULES
#==========================================================

config_rtlds -rule -enable \
-category {CDC_CONFIGURATION CDC_SYNCHRONIZATION CDC_CONVERGENCE}

config_rtlds -rule -disable \
-category {RST_SYNCHRONIZATION HIER_CONSISTENCY}


#==========================================================
# ANALYZE RTL
#==========================================================

analyze -sv top_register.sv
analyze -sv top_cdc_ndff.sv
analyze -sv top_cdc_pulse_sync.sv
analyze -sv top_asynff.sv
analyze -sv top_register_cdc.sv


#==========================================================
# ELABORATE
#==========================================================

elaborate -top top_register_cdc


#==========================================================
# CLOCKS
#==========================================================

clock sys_clk
clock pclk


#==========================================================
# RESET
#==========================================================

reset -expression {!presetn}


#==========================================================
# INITIALIZE CDC
#==========================================================

check_cdc -init


#==========================================================
# ASYNCHRONOUS FIFO SCHEME
#==========================================================
#
# FIFO MODULE:
#       async_fifo
#
# WRITE SIDE:
#       wr_clk  = sys_clk
#
# READ SIDE:
#       rd_clk  = pclk
#
# FIFO 1:
#       u_addr_error_fifo
#       DATA_WIDTH = 34
#
# FIFO 2:
#       u_instr_error_pc_fifo
#       DATA_WIDTH = 32
#
#==========================================================

check_cdc -scheme -add FIFO \
-module async_fifo \
-map {
    {Rdata  rd_data}
    {Rempty empty}
    {Rinc   rd_en}
    {Rptr   rd_ptr_gray}
    {Wdata  wr_data}
    {Wfull  full}
    {Winc   wr_en}
    {Wptr   wr_ptr_gray}
}


#==========================================================
# GRAY CODE
#==========================================================
#
# ADDRESS ERROR FIFO
#==========================================================

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.rd_ptr_gray}}


#==========================================================
# INSTRUCTION ERROR PC FIFO
#==========================================================

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.rd_ptr_gray}}


#==========================================================
# APB INPUTS -> PCLK DOMAIN
#==========================================================

check_cdc -clock_domain \
-port paddr \
-clock_signal pclk

check_cdc -clock_domain \
-port psel \
-clock_signal pclk

check_cdc -clock_domain \
-port penable \
-clock_signal pclk

check_cdc -clock_domain \
-port pwrite \
-clock_signal pclk

check_cdc -clock_domain \
-port pwdata \
-clock_signal pclk

#==========================================================
# APB OUTPUTS <- PCLK
#==========================================================

check_cdc -clock_domain -port prdata \
-clock_signal pclk

check_cdc -clock_domain -port pready \
-clock_signal pclk

check_cdc -clock_domain -port pslverr \
-clock_signal pclk


#==========================================================
# SYS_CLK DOMAIN INPUTS
#==========================================================

check_cdc -clock_domain \
-port ptw_timeout_event \
-clock_signal sys_clk

check_cdc -clock_domain \
-port instr_page_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port mem_page_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port instr_permission_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port read_permission_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port write_permission_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port mem_addr_decode_error \
-clock_signal sys_clk

check_cdc -clock_domain \
-port mem_addr_read_slverr \
-clock_signal sys_clk

check_cdc -clock_domain \
-port mem_addr_write_slverr \
-clock_signal sys_clk

check_cdc -clock_domain \
-port instr_mem_addr_decode_error \
-clock_signal sys_clk

check_cdc -clock_domain \
-port addr_error \
-clock_signal sys_clk

check_cdc -clock_domain \
-port captured_instr_error_pc \
-clock_signal sys_clk


#==========================================================
# FIND CLOCK DOMAINS
#==========================================================

check_cdc -clock_domain -find


#==========================================================
# FIND CDC PAIRS
#==========================================================

check_cdc -pair -find


#==========================================================
# FIND CDC SCHEMES
#==========================================================

check_cdc -scheme -find


#==========================================================
# FIND CDC GROUPS
#==========================================================

check_cdc -group -find


#==========================================================
# PROTOCOL CHECK
#==========================================================

check_cdc -protocol_check -generate


#==========================================================
# METASTABILITY ANALYSIS
#==========================================================

check_cdc -metastability -inject


#==========================================================
# RESET CDC CHECK
#==========================================================

check_cdc -reset -find
