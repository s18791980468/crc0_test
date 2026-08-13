`timescale 1ns/1ps
module crc32 (
    input        clk,
    input        rst_n,
    input        init,
    input        wr,
    input  [7:0] data,
    output [31:0] crc
);

    reg [31:0] crc_r;

    function [31:0] crc32_next;
        input [31:0] crc_in;
        input [7:0]  data_in;
        reg  [31:0] t;
        integer i;
        begin
            t = crc_in ^ {24'h000000, data_in};
            for (i = 0; i < 8; i = i + 1) begin
                if (t[0])
                    t = {1'b0, t[31:1]} ^ 32'hEDB88320;
                else
                    t = {1'b0, t[31:1]};
            end
            crc32_next = t;
        end
    endfunction

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_r <= 32'hFFFFFFFF;
        else if (init)
            crc_r <= 32'hFFFFFFFF;
        else if (wr)
            crc_r <= crc32_next(crc_r, data);
    end

    assign crc = crc_r ^ 32'hFFFFFFFF;

endmodule