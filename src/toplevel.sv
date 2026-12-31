/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none
`timescale 1ps/1ps
module toplevel (
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n,     // reset_n - low to reset
    
    input  wire  [3:0] qspi_data_in,
    output logic [3:0] qspi_data_out,
    output logic       qspi_data_out_en,

    output logic       qspi_serial_clk,
    output logic       qspi_chip_select,
    input  wire        qspi_slave_interrupt
);

    logic        core_enable;
    logic [31:0] config_write_data;
    logic        config_write_imem0;
    logic        config_write_imem1;
    logic        config_write_dmem0;
    logic        config_write_dmem1;

    config_sm config_sm_inst (
        .clk(clk),
        .rst_n(rst_n),

        .data_in(qspi_data_in),
        .data_out(qspi_data_out),
        .data_out_en(qspi_data_out_en),

        .serial_clk(qspi_serial_clk),
        .chip_select(qspi_chip_select),
        .s_int(qspi_slave_interrupt),

        .config_write_data(config_write_data),
        .config_write_imem0(config_write_imem0),
        .config_write_imem1(config_write_imem1),
        .config_write_dmem0(config_write_dmem0),
        .config_write_dmem1(config_write_dmem1),
        
        .core_enable(core_enable)
    );

    core core_inst_0 (
        .clk(clk),
        .rst_n(rst_n),

        .config_write_data(config_write_data),
        .config_write_imem(config_write_imem0),
        .config_write_dmem(config_write_dmem0),

        .enable(core_enable)
    );

endmodule
