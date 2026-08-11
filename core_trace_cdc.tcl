clear -all
set_elaborate_single_run_mode off

config_rtlds -rule  -enable -category {CDC_CONFIGURATION CDC_SYNCHRONIZATION CDC_CONVERGENCE} 
config_rtlds -rule  -disable -category {RST_SYNCHRONIZATION HIER_CONSISTENCY} 
analyze -sv -f {/home/sgeuser82/Desktop/sudheer/Trace_Unit/august_01_sfo_sf1_sf2/RTL/compile.f} ; 
elaborate -top {top_core_trace}
#get_clock_info -gui
clock it_clk -factor 1 -phase 1
clock core_clk_i -factor 1 -phase 1
clock pclk_i -factor 1 -phase 1
reset -expression {!(it_rst_n)} {!(core_rst_ni)} {!(presetn_i)};
check_cdc -init

check_cdc -scheme -add FIFO -module async_fifo_read -map {{Rdata read_data} {Rempty emty} {Rinc rd_en} {Rptr read_ptr} {Wdata write_data} {Wfull full} {Winc wr_en} {Wptr write_ptr}}

check_cdc -signal_config -add_gray_code {{ i_asyncfifo.write_gray_ptr }}
check_cdc -signal_config -add_gray_code {{ i_asyncfifo.read_gray_ptr }}


check_cdc -clock_domain -find
check_cdc -pair -find
check_cdc -scheme -find
check_cdc -group -find
check_cdc -protocol_check -generate
check_cdc -metastability -inject
check_cdc -reset -find
