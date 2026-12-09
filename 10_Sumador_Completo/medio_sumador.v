module medio_sumador(
    input wire a, b,
    output wire suma, acarreo
);
    assign suma = a ^ b;
    assign acarreo = a & b;
endmodule
