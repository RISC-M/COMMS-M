`timescale 1ps/1ps
`default_nettype none
module ram_1024x32_1P_simple #(

) (
    input  wire  clk,
    input  wire  rst_n,

    input  wire  [9:0]  ADDR,
    input  wire         WEN,
    input  wire  [31:0] WDATA,
    input  wire         REN,
    output logic [31:0] RDATA
);

    logic [31:0] mem [0:1023];

    always_ff @(posedge clk) begin
        if (REN & WEN) begin
            mem[ADDR] <= WDATA;
            RDATA <= WDATA;
        end
        else if (REN)
            RDATA <= mem[ADDR];
        else if (WEN)
            mem[ADDR] <= WDATA;
    end

endmodule
