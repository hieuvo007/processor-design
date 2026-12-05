`timescale 1ns/1ps
module sync_sram #(
    parameter INIT_MEM = "program.mem"
) (
    input  logic       Clock,
    input  logic       en,
    input  logic       we,
    input  logic [6:0] addr,
    input  logic [8:0] din,
    output logic [8:0] dout
);
    (* ram_init_file = "program_board.mif" *) logic [8:0] mem [0:127];
    
	// synthesis translate_off
    
	initial begin
        for (int i = 0; i < 128; i++) begin
            mem[i] = 9'b0;
        end
        if (INIT_MEM != "") begin
            $readmemb(INIT_MEM, mem);
        end
    end
    
	// synthesis translate_on

    always @(posedge Clock) begin
        if (en) begin
            if (we) begin
                mem[addr] <= din;
            end else begin
                dout <= mem[addr];
            end
        end
    end
endmodule