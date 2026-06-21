module mem_bram(input clk, req, [31:0] addr, output reg rdy, output reg [31:0] rdata);
    reg [31:0] mem [0:1023];
    always @(posedge clk) begin
        rdy <= 0;
        if (req) begin rdata <= mem[addr[11:2]]; rdy <= 1; end
    end
endmodule