`timescale 1ns/1ps
module mmu_tb;
    reg clk=0, rst_n=0, en=1, req_valid=0;
    reg [31:0] req_va;
    wire rsp_valid;
    mmu DUT(.clk(clk), .rst_n(rst_n), .en(en), .req_valid(req_valid), .req_va(req_va), .rsp_valid(rsp_valid));
    always #5 clk = ~clk;
    initial begin
        $dumpfile("waveform.vcd"); $dumpvars(0, mmu_tb);
        #20 rst_n = 1;
        #10 req_va = 32'h00A12ABC; req_valid = 1;
        #10 req_valid = 0;
        wait(rsp_valid);
        $display("Translation Done!");
        #50 $finish;
    end
endmodule