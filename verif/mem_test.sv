`timescale 1ns/1ps
program mem_test (mem_if.tb_mp mp);
    import mem_pkg::*;

    localparam int NUM_TRANS = 10;

    Transaction gen_q[$];       
    Transaction check_q[$];     
    logic [8:0] mon_q[$];       

   
    task automatic gen_task(int n);
        repeat (n) begin
            Transaction t = new();
            gen_q.push_back(t);
        end
    endtask

 
    task automatic drive_task();
        Transaction t;
        Transaction local_q[$];     

        @(mp.cb);
        mp.cb.write   <= '0;
        mp.cb.read    <= '0;
        mp.cb.data_in <= '0;
        mp.cb.address <= '0;

        
        while (gen_q.size() > 0) begin
            t = gen_q.pop_front();
            @(mp.cb);
            mp.cb.write   <= 1;
            mp.cb.read    <= '0;
            mp.cb.address <= t.address;
            mp.cb.data_in <= t.data_in;
            local_q.push_back(t);   
        end

        @(mp.cb);
        mp.cb.write <= '0;
        mp.cb.read  <= '0;

        while (local_q.size() > 0) begin
            t = local_q.pop_front();
            @(mp.cb);
            mp.cb.read    <= 1;
            mp.cb.write   <= '0;
            mp.cb.address <= t.address;
            check_q.push_back(t);   
        end

        @(mp.cb);
        mp.cb.read  <= '0;
        mp.cb.write <= '0;
    endtask

   
    task automatic monitor_task(int n);
        logic [8:0] captured;

        repeat (n + 4) @(mp.cb);

        repeat (n) begin
            @(mp.cb);
            captured = mp.cb.data_out;
            mon_q.push_back(captured);
        end
    endtask

    task automatic checker_task(int n);
        Transaction t;
        logic [8:0] actual;

        repeat (n) begin
            wait (check_q.size() > 0 && mon_q.size() > 0);
            t      = check_q.pop_front();
            actual = mon_q.pop_front();
            t.data_out = actual;
            t.check();
            t.print_data_out();
        end

        Transaction::print_error();

        if (Transaction::error == 0)
            $display("TEST PASSED: all %0d transactions verified correctly ", n);
        else
            $display("TEST FAILED: %0d mismatch(es) detected", Transaction::error);

        #10;
        $finish;
    endtask

   
    initial begin
        $fsdbDumpfile("waves.fsdb");
        $fsdbDumpvars(0, top);

        gen_task(NUM_TRANS);

        fork
            drive_task();
            monitor_task(NUM_TRANS);
            checker_task(NUM_TRANS);
        join
    end

endprogram

