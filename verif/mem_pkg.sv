`timescale 1ns/1ps

package mem_pkg;

    class Transaction;
        logic [15:0] address;
        logic [7:0]  data_in;
        logic [8:0]  data_out;
        logic [8:0]  expected_data;  // parity + data_in, computed at construction

        static int error = 0;

        function new();
            address       = 16'($urandom);
            data_in       = 8'($urandom);
            expected_data = {^data_in, data_in};
        endfunction

        function void print_data_out();
            $display("[%0t ns] addr=0x%04h  data_out=%09b (0x%03h)",
                     $time, address, data_out, data_out);
        endfunction

        static function void print_error();
            $display("[%0t ns] Total error count = %0d", $time, error);
        endfunction

        function void check();
            if (expected_data !== data_out) begin
                $display("[%0t ns] MISMATCH: addr=0x%04h  expected=%09b  got=%09b",
                         $time, address, expected_data, data_out);
                error++;
            end else begin
                $display("[%0t ns] MATCH:    addr=0x%04h  data=%09b",
                         $time, address, data_out);
            end
        endfunction

        function Transaction copy();
            Transaction t = new();       
            t.address       = this.address;     
            t.data_in       = this.data_in;
            t.data_out      = this.data_out;
            t.expected_data = this.expected_data;
            return t;
        endfunction

    endclass

endpackage

