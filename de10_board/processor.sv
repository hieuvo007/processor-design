`timescale 1ns/1ps

module processor (
    input  logic       Clock,
    input  logic       Resetn,
    input  logic       Run,
    input  logic [8:0] DIN,
    output logic [8:0] ADDR,
    output logic [8:0] DOUT,
    output logic       W,
    output logic       Done
);
    // WIRE CONNECT CONTROL UNIT AND DATAPATH
    logic [8:0] IR;
    logic [8:0] BusWires;
    logic       G_zero;
    logic       IRin;
    logic [7:0] Rin;
    logic [7:0] Rout;
    logic       DINout;
    logic       Ain;
    logic       Gin;
    logic       Gout;
    logic       AddSub;
    logic       incr_PC;
    logic       ADDR_in;
    logic       DOUT_in;
    logic       W_D;

    // CONTROL UNIT
    control_unit_lab05 u_cu (
        .Clock   (Clock),
        .Resetn  (Resetn),
        .Run     (Run),
        .IR      (IR),
        .G_zero  (G_zero),
        .IRin    (IRin),
        .Rin     (Rin),
        .Rout    (Rout),
        .DINout  (DINout),
        .Ain     (Ain),
        .Gin     (Gin),
        .Gout    (Gout),
        .AddSub  (AddSub),
        .incr_PC (incr_PC),
        .ADDR_in (ADDR_in),
        .DOUT_in (DOUT_in),
        .W_D     (W_D),
        .Done    (Done)
    );

    // DATAPATH
    datapath u_dp (
        .Clock    (Clock),
        .Resetn   (Resetn),
        .DIN      (DIN),
        .IRin     (IRin),
        .Rin      (Rin),
        .Rout     (Rout),
        .DINout   (DINout),
        .Ain      (Ain),
        .Gin      (Gin),
        .Gout     (Gout),
        .AddSub   (AddSub),
        .incr_PC  (incr_PC),
        .ADDR_in  (ADDR_in),
        .DOUT_in  (DOUT_in),
        .W_D      (W_D),
        .IR       (IR),
        .BusWires (BusWires),
        .ADDR     (ADDR),
        .DOUT     (DOUT),
        .W        (W),
        .G_zero   (G_zero)
    );
endmodule