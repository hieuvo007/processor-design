`timescale 1ns/1ps

// top-level gan chan cho kit Terasic DE10-Standard
module DE10_Standard (
    input  logic       CLOCK_50,
    input  logic [3:0] KEY,
    input  logic [9:0] SW,
    output logic [9:0] LEDR
);
    system_top #(
        .INIT_MEM ("")
    ) u_sys (
        .Clock  (CLOCK_50),
        .Resetn (KEY[0]),
        .Run    (SW[9]),
        .LEDs   (LEDR[8:0]),
        .Done   (LEDR[9])
    );
endmodule
