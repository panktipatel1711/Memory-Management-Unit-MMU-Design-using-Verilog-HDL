module ptw(
    input wire clk, rst_n, en, miss_req,
    input wire [19:0] miss_vpn, input wire [7:0] miss_asid,
    input wire [19:0] satp_base_ppn,
    output reg mem_req, output reg [31:0] mem_addr,
    input wire mem_rdy, input wire [31:0] mem_rdata, input wire mem_err,
    output reg rf_valid, output reg [19:0] rf_vpn, output reg [19:0] rf_ppn,
    output reg rf_r, rf_w, rf_x, rf_u, rf_v
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin mem_req <= 0; rf_valid <= 0; end
        else if (en && miss_req) begin
            mem_req <= 1;
            mem_addr <= {satp_base_ppn, 12'b0} + {miss_vpn, 2'b00};
            if (mem_rdy) begin
                mem_req <= 0; rf_valid <= 1;
                rf_vpn <= miss_vpn; rf_ppn <= mem_rdata[31:12];
                {rf_v, rf_r, rf_w, rf_x, rf_u} <= mem_rdata[11:7];
            end
        end else rf_valid <= 0;
    end
endmodule