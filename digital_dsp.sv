module digital_dsp (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] sample_in,
    input  logic [1:0] gain_sel,
    output logic [9:0] sample_out
);
    logic [9:0] scaled;

    always_comb begin
        case (gain_sel)
            2'd0: scaled = {2'b0, sample_in};         // 1x
            2'd1: scaled = {1'b0, sample_in, 1'b0};   // 2x
            2'd2: scaled = {sample_in, 2'b0};         // 4x
            default: scaled = {2'b0, sample_in};
        endcase
    end

/* verilator lint_off CMPCONST */
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sample_out <= 10'd0;
        else if (scaled > 10'd1023)
            sample_out <= 10'd1023; // Saturate
        else
            sample_out <= scaled[9:0];
    end
endmodule
