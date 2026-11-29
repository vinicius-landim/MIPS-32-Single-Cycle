module program_counter(
	input logic clk,
	input logic halt,
	input logic reset,
	input logic clk_manual,
	input logic io_stall,
	input logic flag_runp,
	input logic flag_endp,
	input logic flag_sysin,
	input logic flag_sysout,
	input logic flag_quantum_intrp,
	input logic flag_biosend,
	input logic [31:0] kernel_pc,
	input logic [31:0] excp_pc,
	input logic [31:0] pc_in,
	output logic [31:0] pc_out
);
	logic to_kernel;
	logic btn_sync1, btn_sync2, btn_prev;
	logic btn_pulse;

	assign to_kernel = flag_endp || flag_sysin || flag_sysout || flag_quantum_intrp;

	//sincroniza o botão no clock do processador e detecta a borda de subida.
	//btn_pulse fica em 1 por exatamente um ciclo de clk, a cada aperto.
	always_ff @(posedge clk or posedge reset) begin
		if (reset) begin
			btn_sync1 <= 1'b0;
			btn_sync2 <= 1'b0;
			btn_prev  <= 1'b0;
		end
		else begin
			btn_sync1 <= clk_manual;
			btn_sync2 <= btn_sync1;
			btn_prev  <= btn_sync2;
		end
	end
	assign btn_pulse = btn_sync2 & ~btn_prev;

	always_ff @(posedge clk or posedge reset) begin
		if (reset)
			pc_out <= 32'b0;
		else if (flag_biosend)
			pc_out <= 32'b0;
		else if (~halt && (~io_stall || btn_pulse))
			if (flag_runp)
				pc_out <= excp_pc;
			else if (to_kernel)
				pc_out <= kernel_pc;
			else
				pc_out <= pc_in;
	end

endmodule