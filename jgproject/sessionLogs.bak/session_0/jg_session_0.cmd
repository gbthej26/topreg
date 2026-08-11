# ----------------------------------------
# JasperGold Version Info
# tool      : JasperGold 2019.12
# platform  : Linux 3.10.0-1160.66.1.el7.x86_64
# version   : 2019.12p002 64 bits
# build date: 2020.02.27 18:30:54 PST
# ----------------------------------------
# started   : 2026-08-12 00:01:00 IST
# hostname  : compute-srv4.eda.atme.in.eda.atme.in
# pid       : 62922
# arguments : '-label' 'session_0' '-console' '//127.0.0.1:36681' '-style' 'windows' '-data' 'AQAAADx/////AAAAAAAAA3oBAAAAEABMAE0AUgBFAE0ATwBWAEUAAAAAAAAB4A==' '-proj' '/home/vvtrainee43/Desktop/cdc2final/jgproject/sessionLogs/session_0' '-init' '-hidden' '/home/vvtrainee43/Desktop/cdc2final/jgproject/.tmp/.initCmds.tcl' 'clk_rst.tcl'
# ==========================================================
# TOP REGISTER CDC - JASPERGOLD TCL
# ==========================================================


# ==========================================================
# 1. CLEAR PREVIOUS DESIGN
# ==========================================================

clear -all

set_elaborate_single_run_mode off


# ==========================================================
# 2. ENABLE CDC RULES
# ==========================================================

config_rtlds -rule -enable \
-category {CDC_CONFIGURATION CDC_SYNCHRONIZATION CDC_CONVERGENCE}

config_rtlds -rule -disable \
-category {RST_SYNCHRONIZATION HIER_CONSISTENCY}


# ==========================================================
# 3. ANALYZE RTL
#
# IMPORTANT:
# async_fifo.sv MUST be analyzed because
# top_register_cdc instantiates async_fifo.
# ==========================================================

analyze -sv top_register.sv
analyze -sv top_cdc_ndff.sv
analyze -sv top_cdc_pulse_sync.sv
analyze -sv top_asynff.sv
analyze -sv top_register_cdc.sv


# ==========================================================
# 4. ELABORATE
# ==========================================================

elaborate -top top_register_cdc


# ==========================================================
# 5. CLOCKS
# ==========================================================

clock sys_clk
clock pclk


# ==========================================================
# 6. RESET
# ==========================================================

reset -expression {!presetn} {!(sys_rst_n)};


# ==========================================================
# 7. ASYNC FIFO SCHEME
#
# MUST BE CONFIGURED BEFORE CDC FIND/CHECK PHASES
# ==========================================================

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


# ==========================================================
# 8. GRAY CODE CONFIGURATION
#
# MUST BE DONE DURING SETUP DESIGN
# ==========================================================


# ----------------------------------------------------------
# ADDRESS ERROR FIFO
# ----------------------------------------------------------

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_addr_error_fifo.rd_ptr_gray}}


# ----------------------------------------------------------
# INSTRUCTION ERROR PC FIFO
# ----------------------------------------------------------

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.wr_ptr_gray}}

check_cdc -signal_config -add_gray_code \
{{u_instr_error_pc_fifo.rd_ptr_gray}}


# ==========================================================
# 9. INITIALIZE CDC
# ==========================================================

check_cdc -init


# ==========================================================
# 10. APB INPUT CLOCK DOMAIN
# ==========================================================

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


# ==========================================================
# 11. APB OUTPUT CLOCK DOMAIN
# ==========================================================

check_cdc -clock_domain \
-port prdata \
-clock_signal pclk

check_cdc -clock_domain \
-port pready \
-clock_signal pclk

check_cdc -clock_domain \
-port pslverr \
-clock_signal pclk


# ==========================================================
# 12. SYS_CLK DOMAIN INPUTS
# ==========================================================


# ----------------------------------------------------------
# MMU PULSE INPUTS
# ----------------------------------------------------------

check_cdc -clock_domain \
-port ptw_timeout_event \
-clock_signal sys_clk

check_cdc -clock_domain \
-port instr_page_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port mem_page_fault \
-clock_signal sys_clk


# ----------------------------------------------------------
# MMU PERMISSION INPUTS
# ----------------------------------------------------------

check_cdc -clock_domain \
-port instr_permission_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port read_permission_fault \
-clock_signal sys_clk

check_cdc -clock_domain \
-port write_permission_fault \
-clock_signal sys_clk


# ----------------------------------------------------------
# ADDRESS ERROR INPUTS
# ----------------------------------------------------------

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


# ==========================================================
# 13. FIND CLOCK DOMAINS
# ==========================================================

check_cdc -clock_domain -find


# ==========================================================
# 14. FIND CDC PAIRS
# ==========================================================

check_cdc -pair -find


# ==========================================================
# 15. FIND CDC SCHEMES
# ==========================================================

check_cdc -scheme -find


# ==========================================================
# 16. FIND CDC GROUPS
# ==========================================================

check_cdc -group -find


# ==========================================================
# 17. PROTOCOL CHECK
# ==========================================================

check_cdc -protocol_check -generate


# ==========================================================
# 18. METASTABILITY ANALYSIS
# ==========================================================

check_cdc -metastability -inject


# ==========================================================
# 19. RESET CDC CHECK
# ==========================================================

check_cdc -reset -find
