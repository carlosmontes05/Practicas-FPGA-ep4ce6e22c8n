// NOR Bit a Bit 
module NOR4B(
  input[3:0] A,
  input[3:0] B,
  output[3:0] Y
);
  
  assign Y=~(A|B);
endmodule
