`timescale 1ps/1ps
`default_nettype none
`ifndef SIM
(* blackbox *)
`endif
module RM_IHPSG13_1P_512x32_c2_bm_bist (
    input  wire        A_CLK,
    input  wire        A_MEN,
    input  wire        A_WEN,
    input  wire        A_REN,
    input  wire  [8:0] A_ADDR,
    input  wire [31:0] A_DIN,
    input  wire        A_DLY,
    output wire [31:0] A_DOUT,
    input  wire [31:0] A_BM,

    input  wire [31:0] A_BIST_DIN,
    input  wire [31:0] A_BIST_BM,
    input  wire  [8:0] A_BIST_ADDR,
    input  wire        A_BIST_MEN,
    input  wire        A_BIST_REN,
    input  wire        A_BIST_WEN,
    input  wire        A_BIST_CLK,
    input  wire        A_BIST_EN
);
    `ifdef SIM
    SRAM_1P_behavioral_bm_bist #(
        .P_DATA_WIDTH(32),
        .P_ADDR_WIDTH(9)
    ) i_SRAM_1P_behavioral_bm_bist (
        .A_CLK(A_CLK),
        .A_MEN(A_MEN),
        .A_WEN(A_WEN),
        .A_REN(A_REN),
        .A_ADDR(A_ADDR),
        .A_DLY(A_DLY),
        .A_DIN(A_DIN),
        .A_DOUT(A_DOUT), 
        .A_BM(A_BM), 
        .A_BIST_CLK(A_BIST_CLK),
        .A_BIST_EN(A_BIST_EN),
        .A_BIST_MEN(A_BIST_MEN),
        .A_BIST_WEN(A_BIST_WEN),
        .A_BIST_REN(A_BIST_REN),
        .A_BIST_ADDR(A_BIST_ADDR),
        .A_BIST_DIN(A_BIST_DIN), 
        .A_BIST_BM(A_BIST_BM)
        );
    `endif
endmodule
