module top () ; 

logic clk ; 

initial begin
    clk = 0 ; 
    forever begin
        #2 clk = ~ clk ; 
    end
end

fifo_if fifoif (clk) ; 
FIFO DUT (fifoif) ; 
Test_bench tb (fifoif) ; 
Monitor monitor (fifoif) ; 

always_comb begin 
    if (!fifoif.rst_n) begin 
        Data_out_rst : assert final(fifoif.data_out == 0) ; 
        Writ_ack_rst : assert final ( fifoif.wr_ack == 0 ) ; 
        Full_rst : assert final ( fifoif.full == 0) ; 
        Almost_full_rst : assert final (fifoif.almostfull == 0) ; 
        Empty_rst : assert final (fifoif.empty == 1) ; 
        Overflow_rst : assert final (fifoif.overflow == 0 ) ; 
        Underflow_rst : assert final ( fifoif.underflow == 0 ) ; 
        Almostempty_rst : assert final ( fifoif.almostempty == 0) ; 
end 
end 

endmodule