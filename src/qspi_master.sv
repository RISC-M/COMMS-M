`timescale 1ps/1ps
`default_nettype none
module qspi_master #(
    parameter DUMMY_CYCLES = 2
) (
    input wire clk,
    input wire rst_n,

    input  wire  [3:0]  data_in,
    output logic [3:0]  data_out,
    output logic        data_out_en,

    output logic        serial_clk,
    output logic        chip_select,
    input  wire         s_int_sync,       // In clk clock domain, must not be asynchronous

    output logic [7:0] read_data,
    output logic       read_valid,

    input  wire  [7:0] write_data,
    input  wire        write_valid,
    input  wire        write_last,
    output wire        write_acc,

    input  wire [OPCODE_WIDTH-1:0] opcode,
    input  wire                    initiate_read,
    input  wire                    initiate_write
);
    localparam OPCODE_WIDTH = 8;

    typedef enum logic [2:0] { 
        IDLE    = 3'd0,
        OP_R    = 3'd1,
        DUMMY_R = 3'd2,
        READ    = 3'd3,
        OP_W    = 3'd4,
        DUMMY_W = 3'd5,
        WRITE   = 3'd6
    } state_t;

    
    logic [15:0] read_bytes;

    logic [16:0] state_timer;
    logic [16:0] read_cycles;

    state_t current_state, next_state;

    sm_timer #(
        .TIMER_WIDTH(17),
        .STATE_WIDTH(3)
    ) sm_timer_inst (
        .clk(clk),
        .rst_n(rst_n),

        .current_state(current_state),
        .next_state(next_state),
        .transition_valid(1),

        .state_time(state_timer)
    );


    always_comb begin : next_state_comb
        case (current_state)
        IDLE : begin
            if (initiate_read | s_int_sync)
                next_state = OP_R;
            else if (initiate_write)
                next_state = OP_W;
            else
                next_state = IDLE;
        end

        OP_R : begin
            if (state_timer == 0)
                next_state = OP_R;
            else
                next_state = DUMMY_R;
        end

        DUMMY_R : begin
            if (state_timer == DUMMY_CYCLES - 1)
                next_state = READ;
            else
                next_state = DUMMY_R;
        end

        READ : begin
            if (state_timer == 0 || state_timer == 1)
                next_state = READ;
            else if (state_timer == read_cycles + 1)
                next_state = IDLE;
            else
                next_state = READ;
        end
        
        OP_W : begin
            if (state_timer == 0) begin
                next_state = OP_W;
            end
            else begin
                next_state = DUMMY_W;
            end
        end

        DUMMY_W : begin
            if (state_timer == DUMMY_CYCLES - 1)
                next_state = WRITE;
            else
                next_state = DUMMY_W;
        end

        WRITE : begin
            if (write_last && state_timer[0])
                next_state = IDLE;
            else
                next_state = WRITE;
        end

        default: begin
            next_state = IDLE;
        end
        endcase
    end

    always_ff @( posedge clk or negedge rst_n )
    if (!rst_n)
        current_state <= IDLE;
    else
        current_state <= next_state;

    always_comb begin
        serial_clk = !chip_select ? clk : 0; // only output clock when selecting chip
    end

    always_ff @( negedge clk or negedge rst_n )
    if (!rst_n) begin
        data_out_en <= 0;
        chip_select <= 1;
    end
    else begin
        case (current_state)
        IDLE : begin
            chip_select <= 1;
        end
        OP_R : begin
            data_out_en <= 1;
            chip_select <= 0;
            data_out <= state_timer == 0 ? opcode[7:4] : opcode[3:0];
        end
        DUMMY_R : begin
            data_out_en <= 0;
        end
        OP_W : begin
            data_out_en <= 1;
            chip_select <= 0;
            data_out <= state_timer == 0 ? opcode[7:4] : opcode[3:0];
        end
        WRITE : begin
            data_out <= state_timer[0] == 0 ? write_data[7:4] : write_data[3:0];
        end

        default: begin end
        endcase
    end

    always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
        read_bytes <= 0;
        read_data <= 0;
        read_valid <= 0;
    end
    else begin
        case (current_state)
        READ : begin
            if (state_timer < 4)
                read_bytes <= {read_bytes[11:0], data_in};
            else begin
                read_data <= {read_data[3:0], data_in};
                read_valid <= state_timer[0];
            end
        end

        default: begin end
        endcase
    end

    assign read_cycles = read_bytes << 1;
endmodule