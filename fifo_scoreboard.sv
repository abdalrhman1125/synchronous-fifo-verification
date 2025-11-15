package fifo_sb ; 
import fifo_trans :: * ;
import shared_pkg :: * ; 
class fifo_sb ; 

parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
logic [FIFO_WIDTH - 1 : 0 ] data_out_ref ; 
logic [FIFO_WIDTH - 1 : 0 ] mem [$] ; 

function void refrence_model (input fifo_trans F_txnn ); 
    if (F_txnn.rst_n ) begin 
        if (F_txnn.wr_en && F_txnn.rd_en ) begin 
            if (mem.size() == 0 )
                mem.push_back (F_txnn.data_in) ; 
            else if (mem.size () == FIFO_DEPTH ) 
                data_out_ref = mem.pop_front () ; 
            else begin
                data_out_ref = mem.pop_front () ; 
                mem.push_back (F_txnn.data_in) ; 
            end
        end
        else begin
        if (F_txnn.rd_en && mem.size () != 0 ) 
            data_out_ref = mem.pop_front () ; 
        if (F_txnn.wr_en && mem.size () <FIFO_DEPTH ) 
             mem.push_back (F_txnn.data_in) ; 
        end
    end 
    else begin 
        mem.delete () ; 
        data_out_ref = 0 ; 
    end
endfunction

function void check_data (input fifo_trans F_txn ) ; 
    refrence_model (F_txn) ; 
    if ( data_out_ref !== F_txn.data_out ) begin 
        $display("ERROR IN DATA_OUT!! ==> output = %d || expected = %d 
        || WR_en = %d || RD_en = %d || RST = %d || time = %t " ,F_txn.data_out  ,data_out_ref
        , F_txn.wr_en , F_txn.rd_en , F_txn.rst_n , $time  );
        error_counter = error_counter + 1 ; 
    end
    else 
        correct_counter = correct_counter + 1  ;  
endfunction 

endclass 
endpackage 