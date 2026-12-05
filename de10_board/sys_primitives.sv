`timescale 1ns/1ps

// dong bo tin hieu Run bat dong bo bang 2 tang FF
module run_sync (
    input  logic Clock,
    input  logic Resetn,
    input  logic Run_in,
    output logic Run_sync
);
    logic run_q1;

    dff_rstn u_ff1 (
        .clk    (Clock),
        .resetn (Resetn),
        .d      (Run_in),
        .q      (run_q1)
    );

    dff_rstn u_ff2 (
        .clk    (Clock),
        .resetn (Resetn),
        .d      (run_q1),
        .q      (Run_sync)
    );
endmodule

// giai ma A8, A7 theo Figure 2: 00 -> RAM, 01 -> LEDs
module addr_decoder (
    input  logic [1:0] addr_hi, // [1]=A8, [0]=A7
    input  logic       W,
    output logic       ram_we,
    output logic       led_we
);
    logic n_a7;
    logic sel_ram, sel_led;

    // wr_en cho RAM = ~(A8 | A7) & W
    nor u_nor_ram (sel_ram, addr_hi[1], addr_hi[0]);
    and u_and_ram (ram_we, W, sel_ram);

    // enable cho LEDs = ~(A8 | ~A7) & W
    not u_not_a7  (n_a7, addr_hi[0]);
    nor u_nor_led (sel_led, addr_hi[1], n_a7);
    and u_and_led (led_we, W, sel_led);
endmodule