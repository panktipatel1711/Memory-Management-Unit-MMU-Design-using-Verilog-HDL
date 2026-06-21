`timescale 1ns/1ps

module perm_check (
    input wire priv, acc_load, acc_store, acc_ifetch, pV, pR, pW, pX, pU,
    output wire allow, pfault, xfault
);
    wire domain_ok = (priv == 1'b0) ? (pU == 1'b1) : 1'b1;
    assign allow   = pV && (acc_load ? pR : 1'b1) && (acc_store ? pW : 1'b1) && (acc_ifetch ? pX : 1'b1) && domain_ok;
    assign pfault  = !pV; 
    assign xfault  = pV && (!domain_ok || (acc_load && !pR) || (acc_store && !pW) || (acc_ifetch && !pX));
endmodule

module tlb (
    input wire clk, rst_n, en,
    input wire [19:0] vpn, input wire [7:0] asid,
    output reg hit, output reg [19:0] ppn,
    output reg perm_r, perm_w, perm_x, perm_u, valid,
    input wire refill, input wire [19:0] rf_vpn, input wire [7:0] rf_asid,
    input wire [19:0] rf_ppn, input wire rf_r, rf_w, rf_x, rf_u, rf_v
);
    reg [15:0] tag_array[0:3];
    reg [7:0]  asid_array[0:3];
    reg        vbit_array[0:3];
    reg [19:0] ppn_array[0:3];
    reg        r_a[0:3], w_a[0:3], x_a[0:3], u_a[0:3];
    integer i, j;

    always @(*) begin
        hit = 0; ppn = 0; {perm_r, perm_w, perm_x, perm_u, valid} = 5'b0;
        for (i = 0; i < 4; i = i + 1) begin
            if (vbit_array[vpn[3:0]][i] && (tag_array[vpn[3:0]][i] == vpn[19:4]) && (asid_array[vpn[3:0]][i] == asid)) begin
                hit = 1; ppn = ppn_array[vpn[3:0]][i]; perm_r = r_a[vpn[3:0]][i]; 
                perm_w = w_a[vpn[3:0]][i]; perm_x = x_a[vpn[3:0]][i]; perm_u = u_a[vpn[3:0]][i]; valid = 1;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 16; i = i + 1)
                for (j = 0; j < 4; j = j + 1) vbit_array[i][j] <= 0;
        end else if (en && refill) begin
            tag_array[rf_vpn[3:0]][0]  <= rf_vpn[19:4];
            asid_array[rf_vpn[3:0]][0] <= rf_asid;
            ppn_array[rf_vpn[3:0]][0]  <= rf_ppn;
            vbit_array[rf_vpn[3:0]][0] <= rf_v;
            {r_a[rf_vpn[3:0]][0], w_a[rf_vpn[3:0]][0], x_a[rf_vpn[3:0]][0], u_a[rf_vpn[3:0]][0]} <= {rf_r, rf_w, rf_x, rf_u};
        end
    end
endmodule

module ptw (
    input wire clk, rst_n, en, miss_req, [19:0] miss_vpn, [7:0] miss_asid, [19:0] base,
    output reg mem_req, [31:0] mem_addr, input wire mem_rdy, [31:0] mem_rdata, mem_err,
    output reg rf_vld, [19:0] rf_vpn, [7:0] rf_asid, [19:0] rf_ppn, rf_r, rf_w, rf_x, rf_u, rf_v
);
    reg [1:0] state;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin state <= 0; mem_req <= 0; rf_vld <= 0; end
        else if (en) begin
            case (state)
                0: if (miss_req) begin mem_req <= 1; mem_addr <= {base, 12'b0} + {miss_vpn, 2'b00}; state <= 1; end
                1: if (mem_rdy) begin 
                    mem_req <= 0; rf_vld <= 1; rf_vpn <= miss_vpn; rf_asid <= miss_asid;
                    rf_ppn <= mem_rdata; {rf_v, rf_r, rf_w, rf_x, rf_u} <= mem_rdata[11:7]; state <= 2; 
                   end
                2: begin rf_vld <= 0; state <= 0; end
                default: state <= 0;
            endcase
        end
    end
endmodule

module mmu (
    input wire clk, rst_n, en, translate_en, [19:0] satp_base, [7:0] asid,
    input wire req_vld, [31:0] req_va, [1:0] req_acc, priv,
    output reg rsp_vld, [31:0] rsp_pa, rsp_fault, rsp_xfault,
    output wire mem_req, [31:0] mem_addr, input wire mem_rdy, [31:0] mem_rdata, input wire mem_err
);
    wire hit, rf_vld, rf_r, rf_w, rf_x, rf_u, rf_v, p_allow, p_pf, p_xf;
    wire [19:0] t_ppn, rf_ppn, rf_vpn; wire [7:0] rf_asid; reg ptw_req;

    tlb u_tlb (.clk(clk), .rst_n(rst_n), .en(en), .vpn(req_va), .asid(asid), .hit(hit), .ppn(t_ppn), .valid(rf_v), .refill(rf_vld), .rf_vpn(rf_vpn), .rf_asid(rf_asid), .rf_ppn(rf_ppn), .rf_r(rf_r), .rf_w(rf_w), .rf_x(rf_x), .rf_u(rf_u), .rf_v(rf_v));
    ptw u_ptw (.clk(clk), .rst_n(rst_n), .en(en), .miss_req(ptw_req), .miss_vpn(req_va), .miss_asid(asid), .base(satp_base), .mem_req(mem_req), .mem_addr(mem_addr), .mem_rdy(mem_rdy), .mem_rdata(mem_rdata), .mem_err(mem_err), .rf_vld(rf_vld), .rf_vpn(rf_vpn), .rf_asid(rf_asid), .rf_ppn(rf_ppn), .rf_r(rf_r), .rf_w(rf_w), .rf_x(rf_x), .rf_u(rf_u), .rf_v(rf_v));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin rsp_vld <= 0; ptw_req <= 0; rsp_pa <= 0; end
        else if (en) begin
            if (req_vld) begin
                if (!translate_en) begin rsp_vld <= 1; rsp_pa <= req_va; end
                else if (hit) begin rsp_vld <= 1; rsp_pa <= {t_ppn, req_va[11:0]}; end
                else ptw_req <= 1;
            end else if (rf_vld) begin 
                ptw_req <= 0; rsp_vld <= 1; rsp_pa <= {rf_ppn, req_va[11:0]}; 
            end else rsp_vld <= 0;
        end
    end
endmodule