// Self-checking testbench for sync_fifo
`timescale 1ns/1ps

module tb_sync_fifo;
    localparam integer DATA_WIDTH = 8;
    localparam integer DEPTH      = 8;

    reg                   clk = 1'b0;
    reg                   rst_n = 1'b0;
    reg                   wr_en = 1'b0;
    reg                   rd_en = 1'b0;
    reg  [DATA_WIDTH-1:0] din = 8'h00;
    wire [DATA_WIDTH-1:0] dout;
    wire                  full, empty;
    wire [$clog2(DEPTH):0] count;

    always #5 clk = ~clk;

    sync_fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en),
        .din(din), .dout(dout), .full(full), .empty(empty), .count(count)
    );

    integer i;

    initial begin
        $dumpfile("tb_sync_fifo.vcd");
        $dumpvars(0, tb_sync_fifo);
        #25;
        rst_n = 1'b1;
        @(negedge clk);

        if (!empty || full) begin
            $display("FAIL: FIFO not empty after reset");
            $fatal(1);
        end

        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 1'b1;
            din   = i[7:0] + 8'h10;
        end
        @(negedge clk);
        wr_en = 1'b0;

        if (!full || count !== DEPTH) begin
            $display("FAIL: FIFO should be full, count=%0d", count);
            $fatal(1);
        end

        for (i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            rd_en = 1'b1;
            @(posedge clk);
            #1;
            if (dout !== (i[7:0] + 8'h10)) begin
                $display("FAIL: expected 0x%02h, got 0x%02h", i + 8'h10, dout);
                $fatal(1);
            end
        end
        @(negedge clk);
        rd_en = 1'b0;

        if (!empty || count !== 0) begin
            $display("FAIL: FIFO should be empty after drain");
            $fatal(1);
        end

        $display("ALL FIFO TESTS PASSED");
        $finish;
    end
endmodule
