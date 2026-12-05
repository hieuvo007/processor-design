module control_unit_lab05 (
    input  logic       Clock,
    input  logic       Resetn,
    input  logic       Run,
    input  logic [8:0] IR,
    input  logic       G_zero,

    output logic       IRin,
    output logic [7:0] Rin,
    output logic [7:0] Rout,
    output logic       DINout,
    output logic       Ain,
    output logic       Gin,
    output logic       Gout,
    output logic       AddSub,
    output logic       incr_PC,
    output logic       ADDR_in,
    output logic       DOUT_in,
    output logic       W_D,
    output logic       Done
);

    // FSM states
    localparam FETCH_ADDR   = 4'd0,
               FETCH_WAIT   = 4'd1,
               FETCH_IR     = 4'd2,
               EXEC         = 4'd3,
               ALU_CALC     = 4'd4,
               ALU_WRITE    = 4'd5,
               READ_WAIT    = 4'd6,
               READ_WRITE   = 4'd7,
               STORE_DATA   = 4'd8,
               STORE_COMMIT = 4'd9;

    // Instruction opcodes
    localparam MV       = 3'b000,
               MVI      = 3'b001,
               ADD      = 3'b010,
               SUB      = 3'b011,
               LD       = 3'b100,
               ST       = 3'b101,
               MVNZ     = 3'b110,
               RESERVED = 3'b111;

    logic [3:0] state, next_state;
    logic [2:0] opcode;
    logic [7:0] rx, ry;

    assign opcode = IR[8:6];

    assign rx = 8'b00000001 << IR[5:3];
    assign ry = 8'b00000001 << IR[2:0];

    // State register
    always_ff @(posedge Clock or negedge Resetn) begin
        if (!Resetn)
            state <= FETCH_ADDR;
        else
            state <= next_state;
    end

    // Next-state logic and control signals
    always_comb begin

        IRin    = 1'b0;
        Rin     = 8'b0;
        Rout    = 8'b0;
        DINout  = 1'b0;
        Ain     = 1'b0;
        Gin     = 1'b0;
        Gout    = 1'b0;
        AddSub  = 1'b0;
        incr_PC = 1'b0;
        ADDR_in = 1'b0;
        DOUT_in = 1'b0;
        W_D     = 1'b0;
        Done    = 1'b0;

        next_state = FETCH_ADDR;

        case (state)

            // ADDR <- PC
            FETCH_ADDR: begin
                if (Run) begin
                    Rout    = 8'b10000000;
                    ADDR_in = 1'b1;

                    next_state = FETCH_WAIT;
                end
            end

            // Wait for synchronous memory read
            FETCH_WAIT: begin
                incr_PC = 1'b1;

                next_state = FETCH_IR;
            end

            // IR <- DIN
            FETCH_IR: begin
                IRin = 1'b1;

                next_state = EXEC;
            end

            // Decode and execute instruction
            EXEC: begin

                case (opcode)

                    MV, MVNZ: begin
                        if ((opcode == MV) || !G_zero) begin
                            Rout = ry;
                            Rin  = rx;
                        end

                        Done = 1'b1;
                    end

                    MVI: begin
                        Rout    = 8'b10000000;
                        ADDR_in = 1'b1;

                        next_state = READ_WAIT;
                    end

                    ADD, SUB: begin
                        Rout = rx;
                        Ain  = 1'b1;

                        next_state = ALU_CALC;
                    end

                    LD, ST: begin
                        Rout    = ry;
                        ADDR_in = 1'b1;

                        if (opcode == LD)
                            next_state = READ_WAIT;
                        else
                            next_state = STORE_DATA;
                    end

                    RESERVED: begin
                        Done = 1'b1;
                    end

                    default: next_state = FETCH_ADDR;

                endcase
            end

            // G <- A +/- Ry
            ALU_CALC: begin
                Rout   = ry;
                AddSub = (opcode == SUB);
                Gin    = 1'b1;

                next_state = ALU_WRITE;
            end

            // Rx <- G
            ALU_WRITE: begin
                Gout = 1'b1;
                Rin  = rx;
                Done = 1'b1;
            end

            // Wait for synchronous memory read
            READ_WAIT: begin

                if (opcode == MVI)
                    incr_PC = 1'b1;

                next_state = READ_WRITE;
            end

            // Rx <- DIN
            READ_WRITE: begin
                DINout = 1'b1;
                Rin    = rx;
                Done   = 1'b1;
            end

            // DOUT <- Rx, W <- 1
            STORE_DATA: begin
                Rout    = rx;
                DOUT_in = 1'b1;
                W_D     = 1'b1;

                next_state = STORE_COMMIT;
            end

            // Memory samples registered W, ADDR and DOUT
            STORE_COMMIT: begin
                Done = 1'b1;
            end

            default: next_state = FETCH_ADDR;

        endcase
    end

endmodule
