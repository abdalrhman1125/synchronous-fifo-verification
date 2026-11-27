package fifo_cov ; 
import fifo_trans ::* ;
class fifo_cov ; 

fifo_trans F_cvg_txn = new ()  ; 

covergroup Covport  ; 

Write_en_cov : coverpoint F_cvg_txn.wr_en   ; 
Read_en_cov : coverpoint F_cvg_txn.rd_en ; 
Write_ack_cov : coverpoint F_cvg_txn.wr_ack ; 
Full_cov  : coverpoint F_cvg_txn.full ; 
Overflow_cov : coverpoint F_cvg_txn.overflow ; 
Empty_cov : coverpoint F_cvg_txn.empty ; 
Almostfull_cov : coverpoint F_cvg_txn.almostempty ; 
Almostempty_cov : coverpoint F_cvg_txn.almostempty ; 
Underflow_cov : coverpoint F_cvg_txn.underflow ; 
         // CROSS COVERAGE 
Write_ack_cross : cross Write_en_cov , Read_en_cov ,Write_ack_cov {
    ignore_bins wr0_ack1 = binsof (Write_ack_cov) intersect {1} &&
                         binsof (Write_en_cov) intersect {0} ; 
} 
Full_cov_cross : cross Write_en_cov , Read_en_cov , Full_cov {
    ignore_bins read_only = binsof (Read_en_cov) intersect {1} &&   
                         binsof (Full_cov) intersect {1} ; 
}
Overflow_cov_cross : cross Write_en_cov , Read_en_cov , Overflow_cov {
    ignore_bins wr0_of1 = binsof (Write_en_cov) intersect {0} &&
                         binsof (Overflow_cov) intersect {1} ;
} 
Empty_cov_cross : cross Write_en_cov , Read_en_cov , Empty_cov ; 
Almostfull_cov_cross : cross Write_en_cov , Read_en_cov ,  Almostfull_cov ; 
Almostempty_cov_cross : cross Write_en_cov , Read_en_cov , Almostempty_cov ; 
Underflow_cov_cross : cross  Write_en_cov , Read_en_cov , Underflow_cov {
    ignore_bins rd0_uf1 = binsof (Read_en_cov) intersect {0} &&
                         binsof (Underflow_cov) intersect {1} ;
} 

endgroup 

function new () ;
    Covport = new ; 
endfunction 

function void sample_data ( input fifo_trans F_txn  ) ; 
    F_cvg_txn = F_txn  ;  
    Covport.sample ; 
endfunction

endclass 
endpackage 