`default_nettype none
`timescale 1ns / 1ps

/* This testbench just instantiates the module and makes some convenient wires
   that can be driven / tested by the cocotb test.py.
*/
module tb ();

  // Dump the signals to a FST file. You can view it with gtkwave or surfer.
  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  // Wire up the inputs and outputs:
  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg [7:0] uio_in;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

  reg [3:0] qspi_data_in;
  wire [3:0] qspi_data_out;
  wire qspi_data_out_en;

  wire qspi_serial_clk;
  wire qspi_chip_select;
  reg qspi_slave_interrupt;


  assign uio_in[3:0] = qspi_data_in;
  assign qspi_data_out = uio_out[3:0];
  assign qspi_data_out_en = uio_oe[0];

  assign qspi_serial_clk = uo_out[0];
  assign qspi_chip_select = uo_out[1];

  assign ui_in[0] = qspi_slave_interrupt;

  assign {ui_in[7:1], uio_in[7:4]} = {11{1'b0}};

  // Replace tt_um_example with your module name:
  tt_um_commsm commsm_inst (
      .ui_in  (ui_in),    // Dedicated inputs
      .uo_out (uo_out),   // Dedicated outputs
      .uio_in (uio_in),   // IOs: Input path
      .uio_out(uio_out),  // IOs: Output path
      .uio_oe (uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
      .ena    (ena),      // enable - goes high when design is selected
      .clk    (clk),      // clock
      .rst_n  (rst_n)     // not reset
  );

endmodule
