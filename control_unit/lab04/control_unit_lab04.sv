module control_unit_lab04 (
    input  logic       Clock,
    input  logic       Resetn,
    input  logic       Run,
    input  logic [8:0] IR,

    output logic       IRin,
    output logic       DINout,
    output logic       Ain,
    output logic       Gin,
    output logic       AddSub,
    output logic       Gout,
    output logic       Done,
    output logic [7:0] Rin,
    output logic [7:0] Rout
);

    localparam T0 = 2'd0,
               T1 = 2'd1,
               T2 = 2'd2,
               T3 = 2'd3;

    localparam MV  = 3'd0,
               MVI = 3'd1,
               ADD = 3'd2,
               SUB = 3'd3;

    logic [1:0] state, next_state;
    logic [2:0] opcode;
    logic [7:0] rx, ry;

    assign opcode = IR[8:6];
    assign rx = 8'b00000001 << IR[5:3];
    assign ry = 8'b00000001 << IR[2:0];

    // State register
    always_ff @(posedge Clock or negedge Resetn) begin
        if (!Resetn)
            state <= T0;
        else
            state <= next_state;
    end

    // Control signals and next-state logic
    always_comb begin

        IRin   = 1'b0;
        DINout = 1'b0;
        Ain    = 1'b0;
        Gin    = 1'b0;
        AddSub = 1'b0;
        Gout   = 1'b0;
        Done   = 1'b0;

        Rin    = 8'b0;
        Rout   = 8'b0;

        next_state = T0;

        case (state)

            T0: begin
                IRin = 1'b1;

                if (Run)
                    next_state = T1;
            end

            T1: begin
                case (opcode)

                    MV: begin
                        Rout = ry;
                        Rin  = rx;
                        Done = 1'b1;
                    end

                    MVI: begin
                        DINout = 1'b1;
                        Rin    = rx;
                        Done   = 1'b1;
                    end

                    ADD, SUB: begin
                        Rout = rx;
                        Ain  = 1'b1;

                        next_state = T2;
                    end

                    default: begin
                        Done = 1'b1;
                    end

                endcase
            end

            T2: begin
                Rout   = ry;
                AddSub = (opcode == SUB);
                Gin    = 1'b1;

                next_state = T3;
            end

            T3: begin
                Gout = 1'b1;
                Rin  = rx;
                Done = 1'b1;
            end

            default: begin
                next_state = T0;
            end

        endcase
    end

endmodule
