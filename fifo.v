module fifo (
    input clk,
    input rst,
    input wr_en,
    input rd_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg full,
    output reg empty
);
    reg [7:0] mem [0:7];   // 8-depth FIFO memory
    reg [2:0] wr_ptr;      // 3-bit write pointer
    reg [2:0] rd_ptr;      // 3-bit read pointer
    reg [3:0] count;       // track number of elements

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr   <= 3'd0;
            rd_ptr   <= 3'd0;
            count    <= 4'd0;
            data_out <= 8'd0;
            full     <= 1'b0;
            empty    <= 1'b1;
        end 
        else begin

            // Write operation
            if (wr_en && !full) begin
                mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
                count <= count + 1'b1;
            end

            // Read operation
            if (rd_en && !empty) begin
                data_out <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
                count <= count - 1'b1;
            end

            // Flag logic
            full  <= (count == 7);
            empty <= (count == 0);

        end
    end
    // Simple assertion: FIFO must be empty during reset
    always @(posedge clk) begin
        if (rst) begin
            if (empty !== 1'b1)
                $display("ERROR: FIFO not empty during reset at time %t", $time);
        end
    end

    // Assertion: No write allowed when FIFO is full
    always @(posedge clk) begin
        if (!rst && full && wr_en)
            $display("ERROR: Write attempted while FIFO full at time %t", $time);
    end

    // Assertion: No read allowed when FIFO is empty
    always @(posedge clk) begin
        if (!rst && empty && rd_en)
            $display("ERROR: Read attempted while FIFO empty at time %t", $time);
    end

endmodule
