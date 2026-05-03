`timescale 1ns/1ps

interface mem_if(input logic clk);

    logic        write;
    logic        read;
    logic [7:0]  data_in;
    logic [15:0] address;
    logic [8:0]  data_out;

    clocking cb @(posedge clk);
        default input #1step output #1;
        output write, read, data_in, address;
        input  data_out;
    endclocking

    property no_rw_conflict;
        @(posedge clk) not (write && read);
    endproperty

    assert property (no_rw_conflict)
        else $error("[%0t ns] INTERFACE VIOLATION: simultaneous read & write detected!", $time);

    modport dut_mp (
        input  clk,
        input  write,
        input  read,
        input  data_in,
        input  address,
        output data_out
    );

    modport tb_mp (
        clocking cb,
        input clk
    );

endinterface

