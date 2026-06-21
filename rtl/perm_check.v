module perm_check(
    input wire priv, acc_load, acc_store, acc_ifetch,
    input wire pV, pR, pW, pX, pU,
    output wire allow, pfault, xfault
);
    wire domain_ok = (priv == 0) ? (pU == 1) : 1'b1;
    assign allow = pV && ((acc_load && pR) || (acc_store && pW) || (acc_ifetch && pX)) && domain_ok;
    assign pfault = !pV;
    assign xfault = pV && !allow;
endmodule