import fifo_trans ::* ; 
import fifo_sb ::* ; 
import shared_pkg :: * ; 
import fifo_cov ::* ; 
module Monitor (fifo_if.monitor fifoif) ;

fifo_trans trans = new () ; 
fifo_sb sb = new () ; 
fifo_cov cov = new () ; 
initial begin
forever begin
     wait (randomized.triggered) ; 
   @ (negedge fifoif.clk) ; 
    trans.rst_n = fifoif.rst_n ; 
    trans.data_in = fifoif.data_in ; 
    trans.wr_en = fifoif.wr_en ; 
    trans.rd_en = fifoif.rd_en ; 
    trans.data_out = fifoif.data_out ;
    trans.wr_ack = fifoif.wr_ack ; 
    trans.overflow= fifoif.overflow;     
    trans.full = fifoif.full ; 
    trans.empty = fifoif.empty ; 
    trans.almostfull = fifoif.almostfull ; 
    trans.almostempty= fifoif.almostempty ; 
    trans.underflow = fifoif.underflow ; 
    fork 
        begin
            cov.sample_data (trans) ; 
        end

        begin
            sb.check_data (trans) ; 
        end
    join 
    if (test_finished) begin 
        $display (" CORRECT COUNTER = %d  || ERROR COUNTER = %d" , correct_counter ,
         error_counter ) ;  
        $stop ; 
    end
end
end
endmodule 