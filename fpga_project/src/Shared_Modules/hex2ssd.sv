module hex2ssd
  (input logic [3:0] hex_i
  ,output logic [6:0] ssd_o
  );

  always_comb begin

    case (hex_i)
      4'h0 : ssd_o = 7'b0111111;
      4'h1 : ssd_o = 7'b0000110;
      4'h2 : ssd_o = 7'b1011011;
      4'h3 : ssd_o = 7'b1001111;
      4'h4 : ssd_o = 7'b1100110;
      4'h5 : ssd_o = 7'b1101101;
      4'h6 : ssd_o = 7'b1111101;
      4'h7 : ssd_o = 7'b0000111;
      4'h8 : ssd_o = 7'b1111111;
      4'h9 : ssd_o = 7'b1100111;
      4'hA : ssd_o = 7'b1110111;
      4'hB : ssd_o = 7'b1111100;
      4'hC : ssd_o = 7'b0111001;
      4'hD : ssd_o = 7'b1011110;
      4'hE : ssd_o = 7'b1111001;
      4'hF : ssd_o = 7'b1110001;
      default : ssd_o = 7'b0000000;
    endcase
  end

endmodule
