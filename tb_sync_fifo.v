`timescale 1ns / 1ps

module tb_sync_fifo;
    parameter DATA_WIDTH=8;
    parameter DEPTH=8;
    reg clk;
    reg rst_n;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] din;
    wire [DATA_WIDTH-1:0] dout;
    wire full,empty;
    wire [$clog2(DEPTH):0] count;
    
    sync_fifo #(.DATA_WIDTH(DATA_WIDTH),.DEPTH(DEPTH)) uut (
        .clk(clk),.rst_n(rst_n),.wr_en(wr_en),.rd_en(rd_en),
        .din(din),.dout(dout),.full(full),.empty(empty),.count(count)
    );
    
    always #5 clk=~clk;
    
    integer i;
    initial begin
        clk=0;
        rst_n=0;
        wr_en=0;
        rd_en=0;
        din=0;
        #20 rst_n=1;
        
        //write data
        for(i=0;i<DEPTH;i=i+1) begin
            @(posedge clk);
            if(!full) begin
                wr_en=1;
                din=i;
            end
        end
        @(posedge clk);
        wr_en=0;
    
        //read data
        for(i=0;i<DEPTH;i=i+1) begin
            @(posedge clk);
            if(!empty) begin
                rd_en=1;
            end
        end
        @(posedge clk);
        rd_en=0;
        
        #20;
        $stop;
    end    
endmodule
