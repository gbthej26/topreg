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
#==========================================================
# FIFO 1
# ADDRESS ERROR FIFO
#
# Instance:
# u_addr_error_fifo
#
# SYS_CLK -> PCLK
#
# DATA WIDTH = 34
#==========================================================
#==========================================================

check_cdc -scheme -add fifo \
-map {
    {rdata  u_addr_error_fifo.rd_data}
    {wdata  u_addr_error_fifo.wr_data}
    {wptr   u_addr_error_fifo.wr_ptr_gray}
    {rptr   u_addr_error_fifo.rd_ptr_gray}
    {wfull  u_addr_error_fifo.full}
    {rempty u_addr_error_fifo.empty}
    {winc   u_addr_error_fifo.wr_en}
    {rinc   u_addr_error_fifo.rd_en}
}


#==========================================================
#==========================================================
# FIFO 2
# INSTRUCTION ERROR PC FIFO
#
# Instance:
# u_instr_error_pc_fifo
#
# SYS_CLK -> PCLK
#
# DATA WIDTH = 32
#==========================================================
#==========================================================

check_cdc -scheme -add fifo \
-map {
    {rdata  u_instr_error_pc_fifo.rd_data}
    {wdata  u_instr_error_pc_fifo.wr_data}
    {wptr   u_instr_error_pc_fifo.wr_ptr_gray}
    {rptr   u_instr_error_pc_fifo.rd_ptr_gray}
    {wfull  u_instr_error_pc_fifo.full}
    {rempty u_instr_error_pc_fifo.empty}
    {winc   u_instr_error_pc_fifo.wr_en}
    {rinc   u_instr_error_pc_fifo.rd_en}
}


#==========================================================
# GRAY CODE CONFIGURATION
#==========================================================

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.rd_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.rd_ptr_gray}}


#==========================================================
# APB INPUTS -> PCLK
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
# APB OUTPUTS -> PCLK
#==========================================================

check_cdc -clock_domain \
-port prdata \
-clock_signal pclk

check_cdc -clock_domain \
-port pready \
-clock_signal pclk

check_cdc -clock_domain \
-port pslverr \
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
# FIND CDC GROUPS / CONVERGENCE
#==========================================================

check_cdc -group -find


#==========================================================
# PROTOCOL CHECK
#==========================================================

check_cdc -protocol_check -generate


#==========================================================
# METASTABILITY
#==========================================================

check_cdc -metastability -inject


#==========================================================
# RESET CDC
#==========================================================

check_cdc -reset -find
