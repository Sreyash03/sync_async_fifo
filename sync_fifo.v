`timescale 1ns / 1ps

module sync_fifo #(
    parameter DATA_WIDTH=8,
    parameter DEPTH=16
)(
    input wire clk,
    input wire rst_n, //active low reset
    input wire wr_en, //write enable
    input wire rd_en, //read enable   
    input wire [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout,
    output wire full,
    output wire empty,
    output reg [$clog2(DEPTH):0] count
);

    localparam ADDR_WIDTH = $clog2(DEPTH);
    reg [DATA_WIDTH-1:0] mem[0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] wr_ptr,rd_ptr; //write and read pointers
    
    //write logic
    always@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr<=0;
        end 
        else if(wr_en && !full) begin
            mem[wr_ptr]<=din;
            wr_ptr<=wr_ptr+1'b1;
        end
    end
    
    //read logic
    always@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            rd_ptr<=0;
            dout<=0;
        end
        else if(rd_en && !empty) begin
            dout<=mem[rd_ptr];
            rd_ptr<=rd_ptr+1'b1;
        end
    end
    
    //counter
    always@(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            count<=0;
        end
        else begin
            case({wr_en&&!full,rd_en&&!empty})
                2'b10: count<=count+1;
                2'b01: count<=count-1;
                default: count<=count;
            endcase
        end
    end
    
    assign full=(count==DEPTH);
    assign empty=(count==0);
               
endmodule
