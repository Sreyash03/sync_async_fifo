`timescale 1ns / 1ps

module tb_async_fifo;
    parameter DATA_WIDTH=8;
    parameter DEPTH=16;

    reg wr_clk,rd_clk;
    reg rst_n;
    reg wr_en,rd_en;
    reg [DATA_WIDTH-1:0] din;
    wire [DATA_WIDTH-1:0] dout;
    wire full, empty;

    async_fifo #(.DATA_WIDTH(DATA_WIDTH),.DEPTH(DEPTH)) uut(
        .wr_clk(wr_clk),.rd_clk(rd_clk),.rst_n(rst_n),.wr_en(wr_en),
        .rd_en(rd_en),.din(din),.dout(dout),.full(full),.empty(empty)
    );

    //two different clocks
    always #4 wr_clk=~wr_clk;
    always #7 rd_clk=~rd_clk;

    integer i;
    initial begin
        wr_clk = 0;
        rd_clk = 0;
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din = 0;
        #30 rst_n = 1;

        // Write data
        for(i=0;i<DEPTH;i=i+1) begin
            @(posedge wr_clk);
            if(!full) begin
                wr_en=1;
                din=i;
            end
        end
        @(posedge wr_clk);
        wr_en=0;

        // Read data at slower clock
        for(i=0;i<DEPTH;i=i+1) begin
            @(posedge rd_clk);
            if(!empty) 
                rd_en = 1;
        end
        @(posedge rd_clk);
        rd_en = 0;

        #100;
        $stop;
    end

endmodule
