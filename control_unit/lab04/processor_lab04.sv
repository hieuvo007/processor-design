module processor_lab04 (
    input  logic [8:0] DIN,
    input  logic       Resetn,
    input  logic       Clock,
    input  logic       Run,

    output logic       Done,
    output logic [8:0] BusWires
);

    logic [8:0] IR;
    logic [7:0] Rin, Rout;

    logic IRin;
    logic DINout;
    logic Ain;
    logic Gin;
    logic AddSub;
    logic Gout;

    // Control Unit
    control_unit_lab04 cu (
        .Clock   (Clock),
        .Resetn  (Resetn),
        .Run     (Run),
        .IR      (IR),

        .IRin    (IRin),
        .Rin     (Rin),
        .Rout    (Rout),
        .DINout  (DINout),
        .Ain     (Ain),
        .Gin     (Gin),
        .Gout    (Gout),
        .AddSub  (AddSub),
        .Done    (Done)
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

        // Unused control signals in Lab 4
        .incr_PC  (1'b0),
        .ADDR_in  (1'b0),
        .DOUT_in  (1'b0),
        .W_D      (1'b0),

        .IR       (IR),
        .BusWires (BusWires),

        // Unused outputs in Lab 4
        .ADDR     (),
        .DOUT     (),
        .W        (),
        .G_zero   ()
    );

endmodule
