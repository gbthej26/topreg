#==============================================================
# JasperGold CDC Verification
# top_register_cdc
#==============================================================

clear -all


#==============================================================
# CDC RULE CATEGORIES
#==============================================================

config_rtlds -rule -enable \
    -category {CDC_CONFIGURATION CDC_SYNCHRONIZATION CDC_CONVERGENCE}

config_rtlds -rule -disable \
    -category {RST_SYNCHRONIZATION HIER_CONSISTENCY}


#==============================================================
# ANALYZE RTL
#==============================================================

analyze -sv top_register.sv
analyze -sv top_cdc_ndff.sv
analyze -sv top_cdc_pulse_sync.sv
analyze -sv top_asynff.sv
analyze -sv top_register_cdc.sv


#==============================================================
# ELABORATE
#==============================================================

elaborate -top top_register_cdc


#==============================================================
# CLOCKS
#==============================================================

clock sys_clk
clock pclk


#==============================================================
# RESET
#==============================================================

reset -expression {!presetn}



#==============================================================
# APB PORT CLOCK ASSOCIATION
# All APB signals belong to PCLK domain
#==============================================================

check_cdc -clock_domain -port paddr   -clock_signal pclk
check_cdc -clock_domain -port psel    -clock_signal pclk
check_cdc -clock_domain -port penable -clock_signal pclk
check_cdc -clock_domain -port pwrite  -clock_signal pclk
check_cdc -clock_domain -port pwdata  -clock_signal pclk

check_cdc -clock_domain -port prdata  -clock_signal pclk
check_cdc -clock_domain -port pready  -clock_signal pclk
check_cdc -clock_domain -port pslverr -clock_signal pclk


#==============================================================
# FIND CLOCK DOMAINS
#==============================================================

check_cdc -clock_domain -find


#==============================================================
# FIND CDC PAIRS
#==============================================================

check_cdc -pair -find


#==============================================================
# FIND CDC SCHEMES
#==============================================================

check_cdc -scheme -find


#==============================================================
# CDC GROUP ANALYSIS
#==============================================================

check_cdc -group -find


#==============================================================
# CDC PROTOCOL CHECK
#==============================================================

check_cdc -protocol_check -generate


#==============================================================
# METASTABILITY INJECTION
#==============================================================

check_cdc -metastability -inject


#==============================================================
# RESET CDC ANALYSIS
#==============================================================

check_cdc -reset -find
