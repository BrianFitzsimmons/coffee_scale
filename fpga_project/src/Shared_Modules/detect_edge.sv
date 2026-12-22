module detect_edge (
   input [0:0] clk_i,
   input [0:0] reset_i,
   input [0:0] button_i,
   // Goes high for 1 cycle, after a positive edge
   output logic [0:0] button_o,
   // Goes high for 1 cycle, after a negative edge
   output logic [0:0] unbutton_o
   );

   logic [0:0] prev_state;

   always_ff @(posedge clk_i) begin
      if (reset_i) begin
         prev_state <= 1'b0;
         button_o <= 1'b0;
         unbutton_o <= 1'b0;
      end

      else begin
         button_o <= (~prev_state & button_i);
         unbutton_o <= (prev_state & ~button_i);

         prev_state <= button_i;
      end
   end
   
endmodule
