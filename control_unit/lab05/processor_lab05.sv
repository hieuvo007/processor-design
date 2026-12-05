module processor_lab05 (
    input  logic [8:0] DIN,
    input  logic       Resetn,
    input  logic       Clock,
    input  logic       Run,

    output logic       Done,
    output logic       W,
    output logic [8:0] BusWires,
    output logic [8:0] ADDR,
    output logic [8:0] DOUT
);

    logic [8:0] IR;
    logic [7:0] Rin, Rout;

    logic IRin;
    logic DINout;
    logic Ain;
    logic Gin;
    logic Gout;
    logic AddSub;

    logic incr_PC;
    logic ADDR_in;
    logic DOUT_in;
    logic W_D;
    logic G_zero;

    // Control Unit
    control_unit_lab05 cu (
        .Clock    (Clock),
        .Resetn   (Resetn),
        .Run      (Run),

        .IR       (IR),
        .G_zero   (G_zero),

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

        .Done     (Done)
    );

    // Shared Datapath
    datapath dp (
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
