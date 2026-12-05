`timescale 1ns/1ps

module tb_system;
    logic       Clock;
    logic       Resetn;
    logic       Run;
    logic [8:0] LEDs;
    logic       Done;

    int err;

    system_top dut (
        .Clock  (Clock),
        .Resetn (Resetn),
        .Run    (Run),
        .LEDs   (LEDs),
        .Done   (Done)
    );

    // clock 50 MHz (chu ky 20 ns)
    initial Clock = 1'b0;
    always #10 Clock = ~Clock;

    // doi 1 lenh hoan thanh (co du margin cho 2 chu ky tre cua run_sync)
    task automatic wait_done(input int max_cyc);
        int cnt;
        cnt = 0;
        while (!Done && cnt < max_cyc) begin
            @(posedge Clock);
            #1;
            cnt++;
        end
        if (!Done) begin
            $display("FAIL: timeout waiting Done");
            err++;
        end else begin
            // cho canh len tiep theo de du lieu ghi xong vao reg/RAM/LEDs
            @(posedge Clock);
            #1;
        end
    endtask

    task automatic check_val(input string name, input logic [8:0] got, input logic [8:0] exp);
        if (got === exp) begin
            $display("PASS: %s = %0d (0x%03h)", name, got, got);
        end else begin
            $display("FAIL: %s = %0d (0x%03h), expected %0d (0x%03h)", name, got, got, exp, exp);
            err++;
        end
    endtask

    initial begin
        err    = 0;
        Resetn = 1'b0;
        Run    = 1'b0;

        // kiem tra reset
        repeat (2) @(posedge Clock);
        #1;
        check_val("Reset LEDs", LEDs, 9'd0);
        check_val("Reset R7",   dut.u_proc.u_dp.R7, 9'd0);

        // tha reset, giu Run = 0 -> PC phai dung yen
        @(negedge Clock);
        Resetn = 1'b1;
        repeat (4) @(posedge Clock);
        #1;
        check_val("Hold Run=0 R7", dut.u_proc.u_dp.R7, 9'd0);
        if (Done === 1'b0)
            $display("PASS: Hold Run=0 Done = 0");
        else begin
            $display("FAIL: Hold Run=0 Done = %b, expected 0", Done);
            err++;
        end

        // bat Run = 1 va kiem tra tung lenh
        @(negedge Clock);
        Run = 1'b1;

        // 00-01: mvi R1, #5
        wait_done(20);
        check_val("mvi R1,#5 -> R1", dut.u_proc.u_dp.R1, 9'd5);

        // 02-03: mvi R2, #3
        wait_done(20);
        check_val("mvi R2,#3 -> R2", dut.u_proc.u_dp.R2, 9'd3);

        // 04: mv R3, R1
        wait_done(20);
        check_val("mv R3,R1 -> R3", dut.u_proc.u_dp.R3, 9'd5);

        // 05: add R3, R2
        wait_done(20);
        check_val("add R3,R2 -> R3", dut.u_proc.u_dp.R3, 9'd8);
        check_val("add R3,R2 -> G",  dut.u_proc.u_dp.G,  9'd8);

        // 06: mvnz R4, R3 (G != 0)
        wait_done(20);
        check_val("mvnz (G!=0) -> R4", dut.u_proc.u_dp.R4, 9'd8);

        // 07: sub R1, R1
        wait_done(20);
        check_val("sub R1,R1 -> R1", dut.u_proc.u_dp.R1, 9'd0);
        check_val("sub R1,R1 -> G",  dut.u_proc.u_dp.G,  9'd0);

        // 08: mvnz R4, R2 (G == 0 -> giu nguyen R4)
        wait_done(20);
        check_val("mvnz (G==0) -> R4", dut.u_proc.u_dp.R4, 9'd8);

        // 09-0A: mvi R5, #0x40
        wait_done(20);
        check_val("mvi R5,#0x40 -> R5", dut.u_proc.u_dp.R5, 9'h040);

        // 0B: st R4, [R5]
        wait_done(20);
        check_val("st R4,[0x40] -> RAM[0x40]", dut.u_ram.mem[7'h40], 9'd8);

        // 0C: ld R6, [R5]
        wait_done(20);
        check_val("ld R6,[0x40] -> R6", dut.u_proc.u_dp.R6, 9'd8);

        // 0D-0E: mvi R5, #0x080
        wait_done(20);
        check_val("mvi R5,#0x080 -> R5", dut.u_proc.u_dp.R5, 9'h080);

        // 0F: st R6, [R5] -> LEDs = 8
        wait_done(20);
        check_val("st R6,[0x080] -> LEDs", LEDs, 9'd8);

        // 10-11: mvi R5, #0x100 (vung cam)
        wait_done(20);
        check_val("mvi R5,#0x100 -> R5", dut.u_proc.u_dp.R5, 9'h100);

        // 12: st R2, [R5] -> khong ghi vao LEDs hay RAM
        wait_done(20);
        check_val("st [0x100] -> LEDs", LEDs, 9'd8);
        check_val("st [0x100] -> RAM[0x00]", dut.u_ram.mem[7'h00], 9'b001001000);

        // 13: opcode 111 invalid -> bo qua an toan
        wait_done(20);
        check_val("invalid 111 -> R7", dut.u_proc.u_dp.R7, 9'h014);

        // 14-15: mvi R0, #1
        wait_done(20);
        check_val("mvi R0,#1 -> R0", dut.u_proc.u_dp.R0, 9'd1);

        // 16-17: mvi R5, #0x080
        wait_done(20);
        check_val("mvi R5,#0x080 -> R5", dut.u_proc.u_dp.R5, 9'h080);

        // 18: add R6, R0 -> R6 = 9
        wait_done(20);
        check_val("loop1 add -> R6", dut.u_proc.u_dp.R6, 9'd9);

        // 19: st R6, [R5] -> LEDs = 9
        wait_done(20);
        check_val("loop1 st -> LEDs", LEDs, 9'd9);

        // 1A-1B: mvi R7, #0x18
        wait_done(20);
        check_val("loop1 jump -> R7", dut.u_proc.u_dp.R7, 9'h018);

        // 18: add R6, R0 -> R6 = 10
        wait_done(20);
        check_val("loop2 add -> R6", dut.u_proc.u_dp.R6, 9'd10);

        // 19: st R6, [R5] -> LEDs = 10
        wait_done(20);
        check_val("loop2 st -> LEDs", LEDs, 9'd10);

        if (err == 0)
            $display("ALL PASS");
        else
            $display("TOTAL ERRORS = %0d", err);

        $stop;
    end
endmodule
