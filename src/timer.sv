module timer(
    input logic clk, reset,
    input logic flag_runp,
    input logic flag_sys_mode,
    input logic io_stall,
    input logic [31:0] quantum,
    output logic quantum_intrp
);
    localparam logic USER_MODE = 1'b1;
    logic [31:0] count_reg;

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            count_reg <= 32'd0;
        else if (flag_runp)
            count_reg <= 32'd0;
        else if (flag_sys_mode == USER_MODE && !io_stall)
            count_reg <= count_reg + 32'd1;
    end

    assign quantum_intrp = (count_reg >= quantum-1) && (flag_sys_mode == USER_MODE) && !io_stall && (quantum != 32'd0);

endmodule