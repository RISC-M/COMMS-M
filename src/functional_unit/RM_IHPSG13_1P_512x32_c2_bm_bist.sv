`ifndef SIM
`timescale 1ps/1ps
`default_nettype none
(* blackbox *)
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

endmodule
`endif