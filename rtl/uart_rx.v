module uart_rx #(parameter CLKS_PER_BIT = 5208) (
    input wire clk,
    input wire rx_line,
    output reg[7:0] rx_data,
    output reg rx_done,
    output reg rx_error
);
    localparam IDLE    = 3'd0;
    localparam START   = 3'd1;
    localparam DATA    = 3'd2;
    localparam STOP    = 3'd3;
    localparam ERROR   = 3'd4;

    reg [2:0] state = IDLE;
    reg [$clog2(CLKS_PER_BIT)-1:0] clk_cnt = 0;
    reg [2:0] bit_idx = 0;
    reg [7:0] rx_buf  = 0;
    always @(posedge clk) begin
        case (state)
            IDLE: begin
                rx_error <= 0;
                rx_done <= 0;
                clk_cnt <= 0;
                bit_idx <= 0;
                if (~rx_line) begin
                    state <= START;
                end
            end
            START: begin
                // your code
                if (clk_cnt < ((CLKS_PER_BIT-1)/2)) clk_cnt <= clk_cnt + 1;
                else begin
                    if (~rx_line) state <= DATA;
                    else state <= IDLE;
                    clk_cnt <= 0;
                end
            end
            DATA: begin
                if (clk_cnt < (CLKS_PER_BIT-1)) clk_cnt <= clk_cnt + 1;
                else begin
                    rx_buf[bit_idx] <= rx_line;
                    clk_cnt <= 0;
                    if (bit_idx < 7) bit_idx <= bit_idx + 1;
                    else state <= STOP;
                end
            end
            STOP: begin
                if (clk_cnt < (CLKS_PER_BIT-1)) clk_cnt <= clk_cnt + 1;
                else begin
                    if (~rx_line) state <= ERROR;
                    else begin
                        rx_data <= rx_buf;
                        clk_cnt <= 0;
                        rx_done <= 1'b1;
                        state <= IDLE;
                    end
                end
            end 
            ERROR: begin
                if (rx_line) begin
                    rx_error <= 0;
                    state <= IDLE;
                end
                else rx_error <= 1;      
            end            
        endcase
    end
endmodule