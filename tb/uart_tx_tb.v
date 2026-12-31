module uart_tx_tb;
    reg clk = 0;
    reg tx_start = 0;
    reg [7:0] tx_data = 0;
    wire tx_line, tx_done;

    uart_tx #(.CLKS_PER_BIT(10)) dut (
        .clk(clk),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_line(tx_line),  
        .tx_done(tx_done)
    );

    always #5 clk = ~clk;          // fake clock, one tick = 10

    initial begin
        $dumpfile("wave.vcd");     // save the waveform
        $dumpvars(0, uart_tx_tb);
        #20;
        // 2. put "A" on tx_data, press go, wait one tick (#10), let go
        tx_data = "A";
        tx_start = 1;
        #10;
        tx_start = 0;
        #1500 $finish;
    end
endmodule