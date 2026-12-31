module uart_rx #(parameter CLKS_PER_BIT = 5208) (
    input wire clk,
    input wire rx_line,
    output reg[7:0] rx_data,
    output reg rx_done
);
    localparam IDLE    = 2'd0;
    localparam START   = 2'd1;
    localparam DATA    = 2'd2;
    localparam STOP    = 2'd3;

    reg [1:0] state = IDLE;
    reg [$clog2(CLKS_PER_BIT)-1:0] clk_cnt = 0;
    reg [2:0] bit_idx = 0;
    reg [7:0] rx_buf  = 0;
    always @(posedge clk) begin
        case (state)
            IDLE: begin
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
                    rx_buf[bit_idx] <= rx_line
                    clk_cnt <= 0;
                    if (bit_idx < 7) bit_idx <= bit_idx + 1;
                end
            end
        endcase
    end
endmodule