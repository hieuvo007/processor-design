module processor_lab06 (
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

    // Integer control signals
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

    // Floating-point control signals
    logic AF_in;
    logic GF_in;
    logic GoutF;
    logic AddSubF;

    // Control Unit
    control_unit_lab06 cu (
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

        .AF_in    (AF_in),
        .GF_in    (GF_in),
        .GoutF    (GoutF),
        .AddSubF  (AddSubF),

        .Done     (Done)
    );

    // Datapath with floating-point extension
    datapath_fpu dp (
        .Clock    (Clock),
        .Resetn   (Resetn),
        .DIN      (DIN),

        .IR_in    (IRin),
        .R_in     (Rin),
        .R_out    (Rout),
        .DIN_out  (DINout),
        .A_in     (Ain),
        .G_in     (Gin),
        .AddSub   (AddSub),

        .incr_PC  (incr_PC),
        .ADDR_in  (ADDR_in),
        .DOUT_in  (DOUT_in),
        .W_D      (W_D),

        .AF_in    (AF_in),
        .GF_in    (GF_in),
        .AddSubF  (AddSubF),

        // Preserve original two-bit result selection
        .G_out    ({Gout, GoutF}),

        .IR       (IR),
        .BusWires (BusWires),
        .ADDR     (ADDR),
        .DOUT     (DOUT),
        .W        (W),
        .G_zero   (G_zero)
    );

endmodule
