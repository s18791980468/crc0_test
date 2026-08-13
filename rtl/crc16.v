`timescale 1ns/1ps
module crc16 (
    input         clk,
    input         rst_n,
    input         init,
    input         wr,
    input  [7:0]  data,
    output [15:0] crc
);

    reg [15:0] crc_r;

    function [15:0] crc16_next;
        input [15:0] crc_in;
        input [7:0]  data_in;
        reg  [15:0] t;
        integer i;
        begin
            t = crc_in ^ {data_in, 8'h00};
            for (i = 0; i < 8; i = i + 1) begin
                if (t[15])
                    t = {t[14:0], 1'b0} ^ 16'h1021;
                else
                    t = {t[14:0], 1'b0};
            end
            crc16_next = t;
        end
    endfunction

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_r <= 16'hFFFF;
        else if (init)
            crc_r <= 16'hFFFF;
        else if (wr)
            crc_r <= crc16_next(crc_r, data);
    end

    assign crc = crc_r;

endmodule