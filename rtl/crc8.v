`timescale 1ns/1ps
module crc8 (
    input        clk,
    input        rst_n,
    input        init,
    input        wr,
    input  [7:0] data,
    output [7:0] crc
);

    reg [7:0] crc_r;

    function [7:0] crc8_next;
        input [7:0] crc_in;
        input [7:0] data_in;
        reg  [7:0] t;
        integer i;
        begin
            t = crc_in ^ data_in;
            for (i = 0; i < 8; i = i + 1) begin
                if (t[7])
                    t = {t[6:0], 1'b0} ^ 8'h07;
                else
                    t = {t[6:0], 1'b0};
            end
            crc8_next = t;
        end
    endfunction

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_r <= 8'h00;
        else if (init)
            crc_r <= 8'h00;
        else if (wr)
            crc_r <= crc8_next(crc_r, data);
    end

    assign crc = crc_r;

endmodule