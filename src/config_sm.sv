`default_nettype none
module config_sm #(

) (
    input wire clk,
    input wire rst_n,

    input  wire  [3:0] data_in,
    output logic [3:0] data_out,
    output logic       data_out_en,
    
    output logic        serial_clk,
    output logic        chip_select,
    input  wire         s_int
);
    typedef enum logic [2:0] { 
        IDLE     = 3'd0,
        INST_C1  = 3'd1,
        DATA_C1  = 3'd2,
        PINS_C1  = 3'd3,
        INST_C2  = 3'd4,
        DATA_C2  = 3'd5,
        PINS_C2  = 3'd6
    } config_state_t;

    config_state_t current_state, next_state;
    logic is_configured;

    logic s_int_sync;

    logic [7:0] read_data;
    logic       read_data_v;

    logic [15:0] read_data_counter;
    logic        read_started;
    logic        read_complete;
    logic        first_read_cycle;

    ff_cdc #(.STAGES(2)) interrupt_cdc_inst (
        .clk(clk),
        .rst_n(rst_n),
        .sig(s_int),
        .value(s_int_sync)
    );

    qspi_master qspi_master_inst (
        .clk(clk),
        .rst_n(rst_n),

        .data_in(data_in),
        .data_out(data_out),
        .data_out_en(data_out_en),

        .serial_clk(serial_clk),
        .chip_select(chip_select),
        // need to determine how to forward this when not in config
        .s_int_sync(0), 

        .read_data(read_data),
        .read_valid(read_data_v),

        .write_data(),
        .write_valid(),
        .write_last(),
        .write_acc(),

        .opcode(8'b11000011),
        .initiate_read(),
        .initiate_write()
    );

    always_comb begin : next_state_comb
        case (current_state)
        IDLE : begin
            next_state = s_int_sync ? INST_C1 : IDLE;
        end

        INST_C1 : begin
            next_state = read_complete ? DATA_C1 : INST_C1;
        end

        DATA_C1 : begin
            next_state = read_complete ? PINS_C1 : DATA_C1;
        end

        PINS_C1 : begin
            next_state = read_complete ? INST_C2 : PINS_C1;
        end

        INST_C2 : begin
            next_state = read_complete ? DATA_C2 : INST_C2;
        end

        DATA_C2 : begin
            next_state = read_complete ? PINS_C2 : DATA_C2;
        end

        PINS_C2 : begin
            next_state = read_complete ? IDLE : PINS_C2;
        end

        default: begin
            next_state = IDLE;
        end
        endcase
    end
    
    always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
        current_state <= IDLE;
    end
    else begin
        current_state <= next_state;
    end

    always_ff @( posedge clk or negedge rst_n )
    if (!rst_n) begin
        read_data_counter <= 0;
        read_started <= 0;
        first_read_cycle <= 0;
    end
    else begin
        if (read_started & !read_complete) begin
            read_data_counter <= read_data_counter - 1;
        end
        else if (read_started & read_complete) begin
            read_data_counter <= 0;
            read_started <= 0;
            first_read_cycle <= 0;
        end
        else if (!read_started) begin
            read_data_counter <= read_data_v ? {read_data_counter[7:0], read_data} : read_data_counter;
            {read_started, first_read_cycle} <= read_data_v ? {first_read_cycle, read_data_v} : {read_started, first_read_cycle};
        end
    end

    always_comb begin : read_complete_comb
        read_complete = read_data_counter == 0;
    end
endmodule

