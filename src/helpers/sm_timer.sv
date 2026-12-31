`timescale 1ps/1ps
`default_nettype none
module sm_timer #(
    parameter TIMER_WIDTH = 16,
    parameter STATE_WIDTH = 2
) (
    input  wire  clk,
    input  wire  rst_n,

    input  wire  [STATE_WIDTH-1:0] current_state,
    input  wire  [STATE_WIDTH-1:0] next_state,
    input  wire                    transition_valid,

    output logic [TIMER_WIDTH-1:0] state_time
);

    always_ff @( posedge clk or negedge rst_n )
    if (!rst_n)
        state_time <= 0;
    else if (transition_valid) begin : state_time_ff
        if (current_state != next_state)
            state_time <= 0;
        else
            state_time <= state_time + 1;
    end

endmodule
