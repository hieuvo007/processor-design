`timescale 1ns/1ps
module led_register (
    input  logic       Clock,
    input  logic       Resetn,
    input  logic       we,
    input  logic [8:0] din,
    output logic [8:0] leds
);
    regn #(.N(9)) u_led_reg (
        .R      (din),
        .Rin    (we),
        .Clock  (Clock),
        .Resetn (Resetn),
        .Q      (leds)
    );
endmodule