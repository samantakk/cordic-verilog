module cordic_top (
    input clk, reset,
    input [7:0] angle_in,
    output [11:0] sin_out, cos_out,
    output done
);

    reg signed [15:0] x, y, z;
    wire signed [15:0] x_new, y_new, z_new;
    wire dir;
    reg [3:0] i;
    reg signed [15:0] atan_table[0:7];

    initial begin
        atan_table[0] = 128;
        atan_table[1] = 75;
        atan_table[2] = 40;
        atan_table[3] = 20;
        atan_table[4] = 10;
        atan_table[5] = 5;
        atan_table[6] = 2;
        atan_table[7] = 1;
    end

    assign dir  = (z >= 0);
    assign done = (i == 8);

    set_data data(x, y, z, i, atan_table[i], dir, x_new, y_new, z_new);

    always @(posedge clk) begin
        if (reset) begin
            i <= 0;
            x <= 2487;
            y <= 0;
            z <= {8'b0, angle_in};
        end
        else if (i < 8) begin
            x <= x_new;
            y <= y_new;
            z <= z_new;
            i <= i + 1;
        end
    end

    assign cos_out = (x > 12'd4095) ? 12'd4095 : x[11:0];
    assign sin_out = (y > 12'd4095) ? 12'd4095 : y[11:0];

endmodule

module set_data (
    input signed [15:0] x_in, y_in, z_in,
    input [3:0] i,
    input signed [15:0] atan_val,
    input dir,
    output reg signed [15:0] x_out, y_out, z_out
);

always @(*) begin
    if (dir) begin
        x_out = x_in - (y_in >>> i);    //Using signed shift
        y_out = y_in + (x_in >>> i);
        z_out = z_in - atan_val;
    end else begin
        x_out = x_in + (y_in >>> i);
        y_out = y_in - (x_in >>> i);
        z_out = z_in + atan_val;
    end
end

endmodule
