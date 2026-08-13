`timescale 1ns/1ps

module tb_crc;

    reg        clk;
    reg        rst_n;
    reg        init;
    reg        wr;
    reg  [7:0] data;

    wire [7:0]  crc8_o;
    wire [15:0] crc16_o;
    wire [31:0] crc32_o;

    reg  [7:0] mem [0:8];
    integer i;
    integer errors;

    crc8 u_crc8(
        .clk  (clk),
        .rst_n(rst_n),
        .init (init),
        .wr   (wr),
        .data (data),
        .crc  (crc8_o)
    );

    crc16 u_crc16(
        .clk  (clk),
        .rst_n(rst_n),
        .init (init),
        .wr   (wr),
        .data (data),
        .crc  (crc16_o)
    );

    crc32 u_crc32(
        .clk  (clk),
        .rst_n(rst_n),
        .init (init),
        .wr   (wr),
        .data (data),
        .crc  (crc32_o)
    );

    always #5 clk = ~clk;

    task check_all;
        input [7:0]  exp8;
        input [15:0] exp16;
        input [31:0] exp32;
        begin
            if (crc8_o !== exp8) begin
                errors = errors + 1;
                $display("crc8 mismatch: got %02h expect %02h @%0t ns", crc8_o, exp8, $time);
            end
            if (crc16_o !== exp16) begin
                errors = errors + 1;
                $display("crc16 mismatch: got %04h expect %04h @%0t ns", crc16_o, exp16, $time);
            end
            if (crc32_o !== exp32) begin
                errors = errors + 1;
                $display("crc32 mismatch: got %08h expect %08h @%0t ns", crc32_o, exp32, $time);
            end
        end
    endtask

    initial begin
        clk   = 1'b0;
        rst_n = 1'b0;
        init  = 1'b0;
        wr    = 1'b0;
        data  = 8'h00;
        errors = 0;

        mem[0] = 8'h31;
        mem[1] = 8'h32;
        mem[2] = 8'h33;
        mem[3] = 8'h34;
        mem[4] = 8'h35;
        mem[5] = 8'h36;
        mem[6] = 8'h37;
        mem[7] = 8'h38;
        mem[8] = 8'h39;

        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        #1;
        check_all(8'h00, 16'hFFFF, 32'h00000000);

        @(posedge clk);
        init = 1'b1;
        @(posedge clk);
        init = 1'b0;
        #1;
        check_all(8'h00, 16'hFFFF, 32'h00000000);

        for (i = 0; i < 9; i = i + 1) begin
            @(posedge clk);
            data = mem[i];
            wr = 1'b1;
            @(posedge clk);
            wr = 1'b0;
        end

        #1;
        check_all(8'hF4, 16'h29B1, 32'hCBF43926);

        @(posedge clk);
        #1;
        check_all(8'hF4, 16'h29B1, 32'hCBF43926);

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule