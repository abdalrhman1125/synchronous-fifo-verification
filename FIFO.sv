////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO (fifo_if.DUT fifoif );  
localparam max_fifo_addr = $clog2(fifoif.FIFO_DEPTH);

reg [fifoif.FIFO_WIDTH-1:0] mem [fifoif.FIFO_DEPTH-1:0];

logic [max_fifo_addr-1:0] wr_ptr, rd_ptr;
logic [max_fifo_addr:0] count; 

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		fifoif.wr_ack <= 0; 
		wr_ptr <= 0;   // fixed bug
		fifoif.overflow <= 0;  // fixed bug
	end
	else if (fifoif.wr_en && count < fifoif.FIFO_DEPTH ) begin    
		mem[wr_ptr] <= fifoif.data_in; 
		fifoif.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifoif.wr_ack <= 0; 
		if (fifoif.full & fifoif.wr_en)
			fifoif.overflow <= 1;
		else
			fifoif.overflow <= 0;
	end
end

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		rd_ptr <= 0;
		fifoif.data_out <= 0 ; // fixed bug
		fifoif.underflow <= 0 ;  // fixed bug 
	end
	else if (fifoif.rd_en && count != 0) begin
		fifoif.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else if (fifoif.rd_en && count == 0 ) begin   // fixed bug for sequential underflow output
		fifoif.underflow <= 1 ; 
	end
	else 
		fifoif.underflow <= 0 ;
end

always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
	if (!fifoif.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifoif.wr_en, fifoif.rd_en} == 2'b10) && !fifoif.full   ) 
			count <= count + 1;
		else if ( ({fifoif.wr_en, fifoif.rd_en} == 2'b01) && !fifoif.empty ) 
			count <= count - 1;
		else if ( ({fifoif.wr_en, fifoif.rd_en} == 2'b11) && fifoif.empty )  // fixed bug
			count <= count + 1 ; 
		else if ( ({fifoif.wr_en, fifoif.rd_en} == 2'b11) && fifoif.full )  // fixed bug
			count <= count - 1 ; 
	end
end

assign fifoif.full = (count === fifoif.FIFO_DEPTH)? 1 : 0;
assign fifoif.empty = (count === 0)? 1 : 0;
assign fifoif.almostfull = (count === fifoif.FIFO_DEPTH-1)? 1 : 0;  // bug fixed
assign fifoif.almostempty = (count === 1)? 1 : 0;

always_comb begin
	if (!fifoif.rst_n)  
		RESET :	assert final ( count == 0 && rd_ptr == 0 && wr_ptr == 0  ) ; 
	else begin 	
		if (count == 0)  Empty : assert final (fifoif.empty ) ; 
		if (count == fifoif.FIFO_DEPTH ) Full : assert final (fifoif.full) ;  
		if (count == fifoif.FIFO_DEPTH -1 ) Almost_full : assert final (fifoif.almostfull) ; 
		if (count == 1  ) Almost_empty : assert final (fifoif.almostempty) ; 
	end
	
end

property Write_ack_prop ;
	  @(posedge fifoif.clk) disable iff (!fifoif.rst_n )  (fifoif.wr_en && !fifoif.full ) |=> ( fifoif.wr_ack )   ; 
endproperty 

 property Overflow_Detect_prop ;
	  @ (posedge fifoif.clk) disable iff (!fifoif.rst_n ) (fifoif.wr_en && fifoif.full )  |=>  (fifoif.overflow)  ; 
endproperty

property Underflow_Detect_prop ;
	   @ (posedge fifoif.clk) disable iff (!fifoif.rst_n ) (fifoif.rd_en && fifoif.empty) |=>  (fifoif.underflow ) ; 
endproperty

property Write_ptr_wrap_prop ;
	 @ (posedge fifoif.clk) disable iff (!fifoif.rst_n ) (wr_ptr == 7 && fifoif.wr_en && count < fifoif.FIFO_DEPTH ) |=> ( (wr_ptr) == 0) ; 
endproperty

property Read_ptr_wrap_prop ;
	  @ (posedge fifoif.clk) disable iff (!fifoif.rst_n ) (rd_ptr == 7 && fifoif.rd_en && count != 0 ) |=> ((rd_ptr) == 0)   ; 
endproperty

property Ptr_threshold_prop ;
	 @ (posedge fifoif.clk)  ( wr_ptr < fifoif.FIFO_DEPTH && rd_ptr < fifoif.FIFO_DEPTH )  ;  
endproperty

Write_ack : assert property (Write_ack_prop) ; 
Overflow_Detect : assert property (Overflow_Detect_prop) ;
Underflow_Detect : assert property (Underflow_Detect_prop) ; 
Write_ptr_wrap : assert property (Write_ptr_wrap_prop) ; 
Read_ptr_wrap : assert property (Read_ptr_wrap_prop) ; 
Ptr_threshold : assert property  (Ptr_threshold_prop) ; 

Write_ack_cov : cover property (Write_ack_prop) ; 
Overflow_Detect_cov : cover property (Overflow_Detect_prop) ;
Underflow_Detect_cov : cover property (Underflow_Detect_prop) ; 
Write_ptr_wrap_cov : cover property (Write_ptr_wrap_prop) ; 
Read_ptr_wrap_cov : cover property (Read_ptr_wrap_prop) ; 
Ptr_threshold_cov : cover property  (Ptr_threshold_prop) ; 

endmodule