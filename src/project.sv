/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none
`timescale 1ps/1ps
module tt_um_commsm (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

    // Drive unused lines
    assign uo_out[7:2] = 0;
    assign uio_out[7:4] = 0;
    assign uio_oe[7:4] = 1;
    wire [6:0] _unused;
    assign _unused = ui_in[7:1];

    logic qspi_data_out_en;
    assign uio_oe[3:0] = {4{qspi_data_out_en}};
    
    toplevel toplevel_inst (
        .clk(clk),
        .ena(ena),
        .rst_n(rst_n),

        .qspi_data_in(uio_in[3:0]),
        .qspi_data_out(uio_out[3:0]),
        .qspi_data_out_en(qspi_data_out_en),

        .qspi_serial_clk(uo_out[0]),
        .qspi_chip_select(uo_out[1]),
        .qspi_slave_interrupt(ui_in[0])
    );

endmodule
