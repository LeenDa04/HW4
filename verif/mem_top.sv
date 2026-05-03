`timescale 1ns/1ps

module top;

    logic clk;
    initial clk = 1'b0;
    always #50 clk = ~clk;

    mem_if dut_if (.clk(clk));

    my_mem arb (.mem_port(dut_if));
    mem_test test (.mp(dut_if.tb_mp));

endmodule

