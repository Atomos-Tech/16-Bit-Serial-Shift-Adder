`timescale 1ns/1ps
module serial_adder_tb;
    parameter N = 16;
    reg clk, reset, start;
    reg [N-1:0] A, B;
    wire [N:0] SUM;
    wire done;

    serial_adder #(N) uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .A(A),
        .B(B),
        .SUM(SUM),
        .done(done)
    );

    always #5 clk = ~clk;

    task run_test(input [N-1:0] a, input [N-1:0] b);
        reg [N:0] expected;
        begin
            expected = a + b;
            A = a; B = b;
            reset = 1; start = 0;
            @(posedge clk);
            reset = 0;
            start = 1;
            @(posedge clk);
            start = 0;
            wait(done);
            #1;
            $display("Test: %0d + %0d = %0d", a, b, expected);
            $display("  A        = %6d (0x%0h)", a, a);
            $display("  B        = %6d (0x%0h)", b, b);
            $display("  Expected = %6d (0x%0h)", expected, expected);
            $display("  Actual   = %6d (0x%0h)", SUM, SUM);
            if (SUM == expected) $display("  Status: PASS\n");
            else $display("  Status: FAIL\n");
            repeat (2) @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("serial_adder.vcd");
        $dumpvars(0, serial_adder_tb);
        clk = 0;
        reset = 1; #10; reset = 0;
        run_test(16'd15,    16'd10);
        run_test(16'd255,   16'd1);
        run_test(16'd1000,  16'd2000);
        run_test(16'd65535, 16'd65535);
        run_test(16'd0,     16'd0);
        run_test(16'd12345, 16'd54321);
        $finish;
    end
endmodule
