`timescale 1ns/1ps

module my_mem (mem_if.dut_mp mem_port);

    logic [8:0] mem_array [logic [15:0]];

    always @(posedge mem_port.clk) begin
        if (mem_port.write)
            mem_array[mem_port.address] = {^mem_port.data_in, mem_port.data_in};
        else if (mem_port.read)
            mem_port.data_out = mem_array[mem_port.address];
    end

endmodule
