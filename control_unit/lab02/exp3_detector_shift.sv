module shift4(
    input wire clk, reset_n, sample,
    output reg [3:0] q
);

    always @(posedge clk)
        if (!reset_n)
            q <= 0;
        else
            q <= {q[2:0], sample};

endmodule


module detector_shift(
    input wire clk, reset_n, w,
    output wire [3:0] ones, zeros,
    output wire z
);

    shift4 count_ones (
        .clk     (clk),
        .reset_n (reset_n),
        .sample  (w),
        .q       (ones)
    );

    shift4 count_zeros (
        .clk     (clk),
        .reset_n (reset_n),
        .sample  (~w),
        .q       (zeros)
    );

    assign z = (&ones) | (&zeros);

endmodule
