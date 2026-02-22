`timescale 1ns/1ps

module fifo_tb;

    reg clk;
    reg clk_en;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [7:0] data_in;

    wire [7:0] data_out;
    wire full;
    wire empty;

    // Instantiate FIFO
    fifo uut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock generation (10ns period)
    always #5 if (clk_en) clk = ~clk;

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        // Initialize
        clk = 0;
        clk_en = 1;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 8'd0;

        // Release reset after 20ns
        #23 rst = 0;

        // Write some data
        #10 wr_en = 1; data_in = 8'd10;
        #10 data_in = 8'd20;
        #10 data_in = 8'd30;
        #10 wr_en = 0;

        // Read data
        #10 rd_en = 1;
        #30 rd_en = 0;

        // Reset during operation
        #10 rst = 1;
        #10 rst = 0;

        // ---- Clock Stop Test ----
     
        #20 clk_en = 0;   // Stop clock
        #30 clk_en = 1;   // Restart clock

        // ---- Random Stress Test ----
        repeat (20) begin
            @(posedge clk);
            wr_en  = $random % 2;
            rd_en  = $random % 2;
            data_in = $random;
        end

        wr_en = 0;
        rd_en = 0;

        // ---- X Propagation Test ----
        @(posedge clk);
        data_in = 8'bxxxxxxxx;
        wr_en = 1;
        rd_en = 0;

        @(posedge clk);
        wr_en = 0;

        // Apply reset to recover
        #5 rst = 1;
        @(posedge clk);
        rst = 0;

        #50 $finish;
    end

endmodule
