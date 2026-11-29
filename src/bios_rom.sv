module bios_rom #(
	parameter init_file  = "bios_init.mif",
	parameter ADDR_WIDTH = 9
) (
	input [ADDR_WIDTH-1:0] read_addr,
	input read_clk,
	output reg [31:0] inst_out
);

	logic [31:0] rom[0:2**ADDR_WIDTH-1];

	initial begin
		$readmemb(init_file, rom);
	end

	always @ (posedge read_clk)
	begin
		inst_out <= rom[read_addr];
	end

endmodule