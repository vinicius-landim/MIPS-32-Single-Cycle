module system_registers #(
    parameter logic [31:0] DEFAULT_QUANTUM = 32'd0
)(
    input logic clk, reset,
    input logic [31:0] in_sysreg_data,
    input logic [31:0] in_kernel_pc,
    input logic [31:0] in_excp_pc,
    input logic [15:0] in_sysreg_addr,
    input logic flag_runp,
    input logic flag_endp,
    input logic flag_quantum_intrp,
    input logic flag_wsysreg,
    input logic flag_sysin, flag_sysout,
    input logic flag_biosend,
    output logic sys_mode,
    output logic bios_mode,
    output logic [31:0] out_dm_base,
    output logic [31:0] out_kernel_pc,
    output logic [31:0] out_excp_pc,
    output logic [31:0] out_quantum,
    output logic [31:0] out_sysreg_data
);
    localparam logic KERNEL_MODE = 1'b0,
                     USER_MODE = 1'b1;

    localparam logic [3:0] EXCP_NONE = 4'd0,
                           EXCP_ENDP = 4'd1,
                           EXCP_PREEMPTION = 4'd2,
                           EXCP_OUT = 4'd3,
                           EXCP_IN = 4'd4;

    localparam logic [15:0] SR_EXCP_PC = 16'd0,
                            SR_EXCP = 16'd1,
                            SR_KERNEL_PC = 16'd2,
                            SR_DM_BASE = 16'd3,
                            SR_QUANTUM = 16'd4,
                            SR_BIOS_MODE = 16'd5;

    logic sys_mode_reg;
    logic bios_mode_reg;
    logic [31:0] dm_base_reg;
    logic [31:0] kernel_pc_reg;
    logic [31:0] excp_pc_reg;
    logic [31:0] quantum_reg;
    logic [3:0] excp_id_reg;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            sys_mode_reg  <= KERNEL_MODE;
            bios_mode_reg <= 1'b1;
            dm_base_reg   <= 32'b0;
            kernel_pc_reg <= 32'b0;
            excp_pc_reg   <= 32'b0;
            quantum_reg   <= DEFAULT_QUANTUM;
            excp_id_reg   <= EXCP_NONE;
        end
        else begin
            if (flag_biosend) begin
                bios_mode_reg <= 1'b0;
            end
            else if (flag_runp) begin
                sys_mode_reg  <= USER_MODE;
                kernel_pc_reg <= in_kernel_pc;
            end
            else if (flag_endp) begin
                sys_mode_reg <= KERNEL_MODE;
                excp_id_reg  <= EXCP_ENDP;
            end
            else if (flag_sysout) begin
                sys_mode_reg <= KERNEL_MODE;
                excp_id_reg <= EXCP_OUT;
                excp_pc_reg  <= in_excp_pc;
            end
            else if (flag_sysin) begin
                sys_mode_reg <= KERNEL_MODE;
                excp_id_reg <= EXCP_IN;
                excp_pc_reg  <= in_excp_pc;
            end
            else if (flag_quantum_intrp && sys_mode_reg == USER_MODE) begin
                sys_mode_reg <= KERNEL_MODE;
                excp_id_reg  <= EXCP_PREEMPTION;
                excp_pc_reg  <= in_excp_pc;
            end
            else if (flag_wsysreg) begin
                case (in_sysreg_addr)
                    SR_EXCP_PC: excp_pc_reg <= in_sysreg_data;
                    SR_DM_BASE: dm_base_reg <= in_sysreg_data;
                    SR_QUANTUM: quantum_reg <= in_sysreg_data;
                    default: ;
                endcase
            end
        end
    end

    always_comb begin
        case (in_sysreg_addr)
            SR_EXCP_PC: out_sysreg_data = excp_pc_reg;
            SR_EXCP: out_sysreg_data = {28'b0, excp_id_reg};
            SR_KERNEL_PC: out_sysreg_data = kernel_pc_reg;
            SR_DM_BASE: out_sysreg_data = dm_base_reg;
            SR_QUANTUM: out_sysreg_data = quantum_reg;
            SR_BIOS_MODE: out_sysreg_data = {31'b0, bios_mode_reg};
            default: out_sysreg_data = 32'b0;
        endcase
    end

    assign sys_mode = sys_mode_reg;
    assign bios_mode = bios_mode_reg;
    assign out_dm_base = dm_base_reg;
    assign out_kernel_pc = kernel_pc_reg;
    assign out_excp_pc = excp_pc_reg;
    assign out_quantum = quantum_reg;

endmodule