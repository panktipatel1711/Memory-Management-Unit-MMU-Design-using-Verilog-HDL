`timescale 1ns/1ps
module tlb #(parameter VAW=32, PAW=32, ASIDW=8, SETS=16, WAYS=4)(
    input wire clk, rst_n, en,
    input wire [VAW-13:0] vpn, input wire [ASIDW-1:0] asid,
    output reg hit, output reg [PAW-13:0] ppn,
    output reg perm_r, perm_w, perm_x, perm_u, valid,
    input wire refill, input wire [VAW-13:0] rf_vpn, input wire [ASIDW-1:0] rf_asid,
    input wire [PAW-13:0] rf_ppn, input wire rf_r, rf_w, rf_x, rf_u, rf_v
);
    localparam IDXW = 4;
    wire [IDXW-1:0] idx = vpn[IDXW-1:0];
    reg [15:0] tag_array [0:SETS-1][0:WAYS-1];
    reg [ASIDW-1:0] asid_array[0:SETS-1][0:WAYS-1];
    reg vbit_array[0:SETS-1][0:WAYS-1];
    reg [PAW-13:0] ppn_array [0:SETS-1][0:WAYS-1];
    reg r_array[0:SETS-1][0:WAYS-1], w_array[0:SETS-1][0:WAYS-1], x_array[0:SETS-1][0:WAYS-1], u_array[0:SETS-1][0:WAYS-1];
    reg [2:0] plru_tree [0:SETS-1];
    integer w, s;
    always @(*) begin
        hit = 0; ppn = 0; {perm_r,perm_w,perm_x,perm_u,valid} = 5'b0;
        for (w=0; w<WAYS; w=w+1) begin
            if (vbit_array[idx][w] && tag_array[idx][w] == vpn[19:4] && asid_array[idx][w] == asid) begin
                hit = 1; ppn = ppn_array[idx][w]; perm_r = r_array[idx][w]; perm_w = w_array[idx][w];
                perm_x = x_array[idx][w]; perm_u = u_array[idx][w]; valid = 1;
            end
        end
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (s=0; s<SETS; s=s+1) begin
                plru_tree[s] <= 0;
                for (w=0; w<WAYS; w=w+1) vbit_array[s][w] <= 0;
            end
        end else if (en) begin
            if (hit) begin
                // PLRU Update Logic here
            end
            if (refill) begin
                // Victim selection and refill logic here
                tag_array[rf_vpn[3:0]][0] <= rf_vpn[19:4];
                vbit_array[rf_vpn[3:0]][0] <= rf_v;
                ppn_array[rf_vpn[3:0]][0] <= rf_ppn;
                {r_array[rf_vpn[3:0]][0], w_array[rf_vpn[3:0]][0], x_array[rf_vpn[3:0]][0], u_array[rf_vpn[3:0]][0]} <= {rf_r, rf_w, rf_x, rf_u};
            end
        end
    end
endmodule