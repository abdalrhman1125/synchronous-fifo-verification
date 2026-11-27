package fifo_trans ; 

class fifo_trans ; 
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;
    int RD_EN_ON_DIST ; 
    int WR_EN_ON_DIST ; 

    rand logic [FIFO_WIDTH-1:0] data_in;
    rand logic rst_n, wr_en, rd_en;
    logic [FIFO_WIDTH-1:0] data_out;
    logic wr_ack, overflow;
    logic full, empty, almostfull, almostempty, underflow;

    constraint rst { rst_n dist { 0 := 20 , 1 := 80   } ;   }

    constraint write_en {wr_en dist { 0 := 100 - WR_EN_ON_DIST , 1 := WR_EN_ON_DIST} ;} 

    constraint read_en { rd_en dist { 0 := 100 - RD_EN_ON_DIST ,  1:= RD_EN_ON_DIST } ;}  

    function  new (int read_en_dist = 30  , int write_en_dist = 70 );
        RD_EN_ON_DIST = read_en_dist ; 
        WR_EN_ON_DIST = write_en_dist ; 
    endfunction
endclass

endpackage 