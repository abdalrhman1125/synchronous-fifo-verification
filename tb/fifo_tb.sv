import shared_pkg :: * ; 
import fifo_trans :: * ;
module Test_bench (fifo_if.test fifoif )  ; 

fifo_trans trans = new () ; 

initial begin 
#0 ;
fifoif.wr_en = 1'b0 ; 
fifoif.rd_en = 1'b0 ; 
fifoif.rst_n = 1'b0 ; 
-> randomized ;  
@ (negedge fifoif.clk) ; 
repeat (1000) begin 
   assert ( trans.randomize () ) ; 
    fifoif.data_in = trans.data_in ; 
    fifoif.rst_n = trans.rst_n ; 
    fifoif.wr_en = trans.wr_en ; 
    fifoif.rd_en = trans.rd_en ; 
      ->randomized ; 
     @ (negedge fifoif.clk) ; 
end
test_finished = 1 ; 
-> randomized ; 
end

endmodule 