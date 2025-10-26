`timescale 1ns / 1ps

module async_fifo #(
    parameter DATA_WIDTH=8,
    parameter DEPTH=16
)(
    input wire wr_clk, //write clk
    input wire rd_clk, //read clk
    input wire rst_n, //active low reset
    input wire wr_en, //write enable
    input wire rd_en, //read enable
    input wire [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout,
    output wire full,
    output wire empty
);

    localparam ADDR_WIDTH= $clog2(DEPTH);
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    
    //pointers (binary and gray)
    reg [ADDR_WIDTH:0] wr_ptr_bin,rd_ptr_bin;
    reg [ADDR_WIDTH:0] wr_ptr_gray,rd_ptr_gray;
    reg [ADDR_WIDTH:0] wr_ptr_gray_sync1,wr_ptr_gray_sync2;
    reg [ADDR_WIDTH:0] rd_ptr_gray_sync1,rd_ptr_gray_sync2;
    
    //write pointer binary->gray
    wire [ADDR_WIDTH:0] wr_ptr_gray_next=(wr_ptr_bin>>1)^wr_ptr_bin;
    wire [ADDR_WIDTH:0] rd_ptr_gray_next=(rd_ptr_bin>>1)^rd_ptr_bin;
    
    //synchronizers
    always@(posedge rd_clk or negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr_gray_sync1<=0;
            wr_ptr_gray_sync2<=0;
        end else begin
            wr_ptr_gray_sync1<=wr_ptr_gray;
            wr_ptr_gray_sync2<=wr_ptr_gray_sync1;
        end
    end
    
    always@(posedge wr_clk or negedge rst_n) begin
        if(!rst_n) begin
            rd_ptr_gray_sync1<=0;
            rd_ptr_gray_sync2<=0;
        end else begin
            rd_ptr_gray_sync1<=rd_ptr_gray;
            rd_ptr_gray_sync2<=rd_ptr_gray_sync1;
        end
    end

    //write pointer logic
    always@(posedge wr_clk or negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr_bin<=0;
            wr_ptr_gray<=0;
        end else if(wr_en&&!full) begin
            mem[wr_ptr_bin[ADDR_WIDTH-1:0]]<=din;
            wr_ptr_bin<=wr_ptr_bin+1'b1;
            wr_ptr_gray<=wr_ptr_gray_next;
        end
    end

    //read pointer logic
    always @(posedge rd_clk or negedge rst_n) begin
        if(!rst_n) begin
            rd_ptr_bin<=0;
            rd_ptr_gray<=0;
            dout<=0;
        end else if(rd_en&&!empty) begin
            dout<=mem[rd_ptr_bin[ADDR_WIDTH-1:0]];
            rd_ptr_bin<=rd_ptr_bin+1'b1;
            rd_ptr_gray<=rd_ptr_gray_next;
        end
    end

    assign full= (wr_ptr_gray_next=={~rd_ptr_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],rd_ptr_gray_sync2[ADDR_WIDTH-2:0]});
    assign empty= (rd_ptr_gray==wr_ptr_gray_sync2);
    
endmodule
