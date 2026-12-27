module spi_controller_top (
                           input logic  CLK,
                           input logic  reset,
                           output logic LED1
                           );
   logic [20:0] clkdiv = 0;
   logic        clkdiv_pulse = 0;

   always_ff @(posedge CLK) begin
      if (reset) begin
         clkdiv <= 0;
         clkdiv_pulse <= 0;
         LED1 <= 0;
      end
      else if (clkdiv == 1200000) begin
         clkdiv <= 0;
         clkdiv_pulse <= 1;
         LED1 <= !LED1;
      end else begin
         clkdiv <= clkdiv + 1;
         clkdiv_pulse <= 0;
      end
   end
endmodule // spi_controller_top
