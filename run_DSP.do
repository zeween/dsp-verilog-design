vlib work      
vlog MUX.v DSP.v DSP_tb.v    
vsim -voptargs=+acc work.DSP_tb 
add wave *
run -all
#quit -sim