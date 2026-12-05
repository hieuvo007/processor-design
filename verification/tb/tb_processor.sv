`timescale 1ns/1ps

module tb_processor;
    logic       Clock;
    logic       Resetn;
    logic       Run;
    logic [8:0] DIN;
    logic [8:0] ADDR;
    logic [8:0] DOUT;
    logic       W;
    logic       Done;

    // ram gia lap tre 1 clk de test rieng processor
    logic [8:0] mem [0:127];
    int err = 0;

    processor dut (
        .Clock  (Clock),
        .Resetn (Resetn),
        .Run    (Run),
        .DIN    (DIN),
        .ADDR   (ADDR),
        .DOUT   (DOUT),
        .W      (W),
        .Done   (Done)
    );

    // 50MHz clock
    initial Clock = 1'b0;
    always #10 Clock = ~Clock;

    always @(posedge Clock) begin
        if (W)
            mem[ADDR[6:0]] <= DOUT;
        else
            DIN <= mem[ADDR[6:0]];
    end

    // cho den khi xong 1 lenh
    task automatic wait_done();
        int cnt = 0;
        while (!Done) begin
            @(posedge Clock);
            #1;
            cnt++;
            if (cnt > 20) begin
                $display("ERROR: timeout waiting Done at %0t", $time);
                $stop;
            end
        end
        @(posedge Clock);
        #1;
    endtask

    task automatic check(input string tag, input logic [8:0] got, input logic [8:0] exp);
        if (got !== exp) begin
            err++;
            $display("FAIL [%0t] %s: got=%03h exp=%03h", $time, tag, got, exp);
        end else begin
            $display("PASS [%0t] %s = %03h", $time, tag, got);
        end
    endtask

    initial begin
        for (int i = 0; i < 128; i++) mem[i] = 9'd0;

        // test program: du 8 opcode + branch
        mem[7'h00] = 9'b001_001_000; // mvi R1, #5
        mem[7'h01] = 9'd5;
        mem[7'h02] = 9'b001_010_000; // mvi R2, #3
        mem[7'h03] = 9'd3;
        mem[7'h04] = 9'b000_011_001; // mv R3, R1
        mem[7'h05] = 9'b010_011_010; // add R3, R2
        mem[7'h06] = 9'b110_100_011; // mvnz R4, R3 (G!=0)
        mem[7'h07] = 9'b011_001_001; // sub R1, R1  (G=0)
        mem[7'h08] = 9'b110_100_010; // mvnz R4, R2 (G=0 -> skip)
        mem[7'h09] = 9'b001_101_000; // mvi R5, #0x40
        mem[7'h0A] = 9'h040;
        mem[7'h0B] = 9'b101_100_101; // st R4, [R5]
        mem[7'h0C] = 9'b100_110_101; // ld R6, [R5]
        mem[7'h0D] = 9'b111_000_000; // invalid opcode
        mem[7'h0E] = 9'b001_111_000; // mvi R7, #0x14 (jump)
        mem[7'h0F] = 9'h014;
        mem[7'h10] = 9'b001_000_000; // skip area
        mem[7'h11] = 9'h1FF;
        mem[7'h14] = 9'b001_000_000; // mvi R0, #42
        mem[7'h15] = 9'd42;

        // reset + check Run=0
        Resetn = 1'b0;
        Run    = 1'b0;
        DIN    = 9'd0;
        #25;
        Resetn = 1'b1;
        repeat (2) @(posedge Clock);
        #1;
        check("Run=0 R7", dut.u_dp.R7, 9'd0);

        Run = 1'b1;

        wait_done(); check("mvi R1", dut.u_dp.R1, 9'd5);
        wait_done(); check("mvi R2", dut.u_dp.R2, 9'd3);
        wait_done(); check("mv R3",  dut.u_dp.R3, 9'd5);
        wait_done(); check("add R3", dut.u_dp.R3, 9'd8);
        wait_done(); check("mvnz taken R4", dut.u_dp.R4, 9'd8);
        wait_done(); check("sub R1", dut.u_dp.R1, 9'd0);
        wait_done(); check("mvnz skip R4",  dut.u_dp.R4, 9'd8);
        wait_done(); check("mvi R5", dut.u_dp.R5, 9'h040);
        wait_done(); check("st mem[40]", mem[7'h40], 9'd8);
        wait_done(); check("ld R6", dut.u_dp.R6, 9'd8);
        wait_done(); check("invalid PC", dut.u_dp.R7, 9'h00E);
        wait_done(); check("jump PC", dut.u_dp.R7, 9'h014);
        wait_done(); check("after jump R0", dut.u_dp.R0, 9'd42);

        if (err == 0)
            $display("ALL PASS");
        else
            $display("TOTAL ERRORS = %0d", err);

        $stop;
    end
endmodule