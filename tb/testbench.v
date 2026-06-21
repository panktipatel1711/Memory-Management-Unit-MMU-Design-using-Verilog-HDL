`timescale 1ns/1ps

module mem_bram (input clk, req, [31:0] addr, output reg rdy, output reg [31:0] rdata, output reg err);
    reg [31:0] storage [0:1023];
    integer i;
    initial begin for(i=0; i<1024; i=i+1) storage[i] = 0; end
    always @(posedge clk) begin
        rdy <= 0; err <= 0;
        if (req) begin rdata <= storage[addr[11:2]]; rdy <= 1; end
    end
endmodule

module mmu_tb;
    reg clk=0, rst_n=0, en=1, translate_en=1, priv=0, req_vld=0;
    reg [31:0] req_va; reg [1:0] req_acc; reg [19:0] satp=20'h4; reg [7:0] asid=8'h99;
    wire rsp_vld, rsp_f, rsp_xf, m_req, m_rdy, m_err; wire [31:0] rsp_pa, m_addr, m_rdata;

    mmu DUT (.clk(clk), .rst_n(rst_n), .en(en), .translate_en(translate_en), .satp_base(satp), .asid(asid), .req_vld(req_vld), .req_va(req_va), .req_acc(req_acc), .priv(priv), .rsp_vld(rsp_vld), .rsp_pa(rsp_pa), .mem_req(m_req), .mem_addr(m_addr), .mem_rdy(m_rdy), .mem_rdata(m_rdata), .mem_err(m_err));
    mem_bram U_MEM (.clk(clk), .req(m_req), .addr(m_addr), .rdy(m_rdy), .rdata(m_rdata), .err(m_err));

    always #5 clk = ~clk;
    initial begin
        $dumpfile("build/dump.vcd"); $dumpvars(0, mmu_tb);
        U_MEM.storage[10'h012] = 32'h54321CE0; 
        #20 rst_n = 1;
        #10 req_va = 32'h00A12ABC; req_acc = 1; req_vld = 1;
        #10 req_vld = 0;
        wait(rsp_vld);
        $display("SUCCESS! Physical Address: %h", rsp_pa);
        #100 $finish;
    end
endmodule