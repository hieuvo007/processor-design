`timescale 1ns/1ps

// top-level ket noi processor, RAM, giai ma dia chi va thanh ghi LEDs
module system_top #(
    parameter INIT_MEM = "program.mem"
) (
    input  logic       Clock,
    input  logic       Resetn,
    input  logic       Run,
    output logic [8:0] LEDs,
    output logic       Done
);
    logic       run_s;
    logic [8:0] din_bus;
    logic [8:0] addr_bus;
    logic [8:0] dout_bus;
    logic       w_sig;
    logic       ram_we;
    logic       led_we;

    run_sync u_run_sync (
        .Clock    (Clock),
        .Resetn   (Resetn),
        .Run_in   (Run),
        .Run_sync (run_s)
    );

    processor u_proc (
        .Clock  (Clock),
        .Resetn (Resetn),
        .Run    (run_s),
        .DIN    (din_bus),
        .ADDR   (addr_bus),
        .DOUT   (dout_bus),
        .W      (w_sig),
        .Done   (Done)
    );

    addr_decoder u_dec (
        .addr_hi (addr_bus[8:7]),
        .W       (w_sig),
        .ram_we  (ram_we),
        .led_we  (led_we)
    );

    sync_sram #(
        .INIT_MEM (INIT_MEM)
    ) u_ram (
        .Clock (Clock),
        .en    (1'b1),
        .we    (ram_we),
        .addr  (addr_bus[6:0]),
        .din   (dout_bus),
        .dout  (din_bus)
    );

    led_register u_leds (
        .Clock  (Clock),
        .Resetn (Resetn),
        .we     (led_we),
        .din    (dout_bus),
        .leds   (LEDs)
    );
endmodule