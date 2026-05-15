`timescale 1ns / 1ps

module cordic_top_tb;

    reg clk;
    reg reset;
    reg [7:0] angle_in;

    wire [11:0] sin_out;
    wire [11:0] cos_out;
    wire done;

    integer sin_exp, cos_exp;
    integer sin_err, cos_err;
    real sin_acc, cos_acc;
    real deg;

    // DUT
    cordic_top uut (
        .clk(clk),
        .reset(reset),
        .angle_in(angle_in),
        .sin_out(sin_out),
        .cos_out(cos_out),
        .done(done)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test task
    task test_angle;
        input [7:0] ang;
        begin

            // Reset DUT
            reset = 1;
            angle_in = ang;

            #20;
            reset = 0;

            // Wait until computation completes
            wait(done);

            // Convert angle to degrees
            deg = (ang * 90.0) / 256.0;

            // Expected values
            sin_exp = $rtoi($sin(deg * 3.14159265 / 180.0) * 4095);
            cos_exp = $rtoi($cos(deg * 3.14159265 / 180.0) * 4095);

            // Absolute error
            sin_err = (sin_out > sin_exp) ? (sin_out - sin_exp) : (sin_exp - sin_out);
            cos_err = (cos_out > cos_exp) ? (cos_out - cos_exp) : (cos_exp - cos_out);

            // Accuracy calculation
            if (sin_exp != 0)
                sin_acc = (1.0 - (sin_err * 1.0 / sin_exp)) * 100.0;
            else
                sin_acc = (sin_err == 0) ? 100.0 : 0.0;

            if (cos_exp != 0)
                cos_acc = (1.0 - (cos_err * 1.0 / cos_exp)) * 100.0;
            else
                cos_acc = (cos_err == 0) ? 100.0 : 0.0;

            // Print row
            $display("%3d | %6.2f | %7d | %7d | %3d | %6.2f || %7d | %7d | %3d | %6.2f",
                     ang,
                     deg,
                     sin_out,
                     sin_exp,
                     sin_err,
                     sin_acc,
                     cos_out,
                     cos_exp,
                     cos_err,
                     cos_acc);

            #20;
        end
    endtask

    integer i;

    initial begin

        // Waveform dump
        $dumpfile("cordic.vcd");
        $dumpvars(0, cordic_top_tb);

        // Header
        $display("==============================================================================================================");
        $display("Angle |  Deg  | sin_got | sin_exp | err | acc(%%) || cos_got | cos_exp | err | acc(%%)");
        $display("==============================================================================================================");

        // Test values
        test_angle(0);

        for (i = 16; i <= 255; i = i + 16)
            test_angle(i);

        $display("==============================================================================================================");

        #50;
        $finish;
    end

endmodule
