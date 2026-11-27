vlib work
vlog -f src_files.list +cover -covercells
vsim -voptargs=+acc work.top -cover
run 0 
add wave /top/fifoif/*
add wave -position insertpoint  \
sim:/top/monitor/sb.data_out_ref
add wave -position insertpoint  \
sim:/shared_pkg::correct_counter \
sim:/shared_pkg::error_counter
add wave -position insertpoint  \
sim:/top/DUT/rd_ptr \
sim:/top/DUT/wr_ptr
add wave -position insertpoint  \
sim:/shared_pkg::randomized
coverage save fifo.ucdb -onexit -du work.FIFO
run -all