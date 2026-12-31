`timescale 1ps/1ps
`default_nettype none
module ff_cdc #(
    parameter STAGES = 2
) (
    input  wire  clk,
    input  wire  rst_n,
    input  wire  sig,
    output logic value
);
    logic [STAGES-1:0] stages; // TODO!: Somehow need to put these DFFs close for CDC

    always_ff @(posedge clk or negedge rst_n)
    if (!rst_n)
        {value, stages} <= 0;
    else
        {value, stages} <= {stages, sig};

endmodule