// `timescale 1ns/1ps

// module spi_controller_tb;
//    string vcd_file;

//    spi_controller_top DUT (
//                        .CLK(CLK),
//                        .LED1(LED1)
//                        );

//    initial begin
//       if (!$value$plusargs("vcd=%s", vcd_file))
//         vcd_file = "waves.vcd";

//       repeat (20) @(posedge CLK);
      
//       $dumpfile(vcd_file);
//       $dumpvars(0, spi_controller_tb);
//    end
// endmodule // spi_controller_tb
`timescale 1ns/1ps

module spi_controller_tb;

    logic CLK = 0;
   logic  reset;
    logic LED1;

    // Device Under Test
    spi_controller_top dut (
        .CLK(CLK),
        .reset(reset),
        .LED1(LED1)
    );

    // Clock: 12 MHz
    always #41.667 CLK = ~CLK;

    initial begin
        $dumpfile("sim/spi_controller_tb.vcd");
        $dumpvars(0, spi_controller_tb);
       reset = 1; #100;
       reset = 0; #10;
       
        // Ждём несколько тактов
        repeat (2400001) @(posedge CLK);

        $display("Simulation finished");
        $finish;
    end

endmodule
