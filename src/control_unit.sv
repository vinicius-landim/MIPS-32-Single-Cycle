module control_unit(
    input logic [5:0] inst_op,
    output logic [2:0] writeback,
    output logic [2:0] branch_type,
    output logic [2:0] aluop,
    output logic [1:0] regdst,
    output logic jump,
    output logic memread,
    output logic memwrite,
    output logic alusrc,
    output logic regwrite,
    output logic out,
    output logic in,
    output logic halt,
    output logic io_stall,
    output logic olcd,
    output logic hdread,
    output logic hdaddr,
    output logic hdwrite,
    output logic instwrite,
    output logic runp,
    output logic endp,
    output logic wsysreg,
    output logic sysin,
    output logic sysout,
    output logic biosend
);

    parameter   R_TYPE  = 6'b000000,
                ADDI    = 6'b000001,
                ANDI    = 6'b000010,
                ORI     = 6'b000011,
                XORI    = 6'b000100,
                LW      = 6'b000101,
                SW      = 6'b000110,
                LUI     = 6'b000111,
                BEQ     = 6'b001000,
                BNE     = 6'b001001,
                BLT     = 6'b001010,
                BGT     = 6'b001011,
                BLE     = 6'b001100,
                BGE     = 6'b001101,
                IN      = 6'b001110,
                OUT     = 6'b001111,
                J       = 6'b010000,
                JAL     = 6'b010001,
                NOP     = 6'b010010,
                HALT    = 6'b010011,
                OLCD    = 6'b010100,
                HDR     = 6'b010101,
                SINST   = 6'b010110,
                RUNP    = 6'b010111,
                ENDP    = 6'b011000,
                MTSR    = 6'b011001,
                OLCDW   = 6'b011010,
                HDA     = 6'b011011,
                HDW     = 6'b011100,
                MFSR    = 6'b011101,
                SYSIN   = 6'b011110,
                SYSOUT  = 6'b011111,
                BIOSEND = 6'b100000;

    always_comb begin
        writeback   = 3'b000;
        branch_type = 3'b000;
        aluop       = 3'b000;
        regdst      = 2'b00;
        jump        = 0;
        memread     = 0;
        memwrite    = 0;
        alusrc      = 0;
        regwrite    = 0;
        out         = 0;
        in          = 0;
        halt        = 0;
        io_stall    = 0;
        olcd        = 0;
        hdread      = 0;
        hdaddr      = 0;
        hdwrite     = 0;
        instwrite   = 0;
        runp        = 0;
        endp        = 0;
        wsysreg     = 0;
        sysin       = 0;
        sysout      = 0;
        biosend     = 0;

        case(inst_op)
            R_TYPE: begin
                writeback = 3'b001;
                aluop     = 3'b111;
                regdst    = 2'b10;
                regwrite  = 1;
            end

            ADDI: begin
                writeback = 3'b001;
                aluop     = 3'b000;
                regdst    = 2'b01;
                alusrc    = 1;
                regwrite  = 1;
            end

            ANDI: begin
                writeback = 3'b001;
                aluop     = 3'b001;
                regdst    = 2'b01;
                alusrc    = 1;
                regwrite  = 1;
            end

            ORI: begin
                writeback = 3'b001;
                aluop     = 3'b010;
                regdst    = 2'b01;
                alusrc    = 1;
                regwrite  = 1;
            end

            XORI: begin
                writeback = 3'b001;
                aluop     = 3'b011;
                regdst    = 2'b01;
                alusrc    = 1;
                regwrite  = 1;
            end

            LW: begin
                writeback = 3'b000;
                regdst    = 2'b01;
                memread   = 1;
                alusrc    = 1;
                regwrite  = 1;
            end

            SW: begin
                memwrite = 1;
                alusrc   = 1;
            end

            LUI: begin
                writeback = 3'b001;
                aluop     = 3'b101;
                regdst    = 2'b01;
                alusrc    = 1;
                regwrite  = 1;
            end

            BEQ: begin
                branch_type = 3'b001;
                aluop       = 3'b100;
            end

            BNE: begin
                branch_type = 3'b010;
                aluop       = 3'b100;
            end

            BLT: begin
                branch_type = 3'b011;
                aluop       = 3'b100;
            end

            BGT: begin
                branch_type = 3'b100;
                aluop       = 3'b100;
            end

            BLE: begin
                branch_type = 3'b101;
                aluop       = 3'b100;
            end

            BGE: begin
                branch_type = 3'b110;
                aluop       = 3'b100;
            end

            IN: begin
                writeback = 3'b011;
                regdst    = 2'b01;
                regwrite  = 1;
                in        = 1;
                io_stall  = 1;
            end

            OUT: begin
                writeback = 3'b100;
                out       = 1;
                io_stall  = 1;
            end

            J: begin
                jump = 1;
            end

            JAL: begin
                writeback = 3'b010;
                regdst    = 2'b11;
                jump      = 1;
                regwrite  = 1;
            end

            NOP: begin
                writeback = 3'b111;
            end

            HALT: begin
                writeback = 3'b111;
                halt      = 1;
            end

            OLCD: begin
                writeback = 3'b100;
                olcd      = 1;
            end

            HDR: begin
                writeback = 3'b101;
                regdst    = 2'b10;
                regwrite  = 1;
                hdread    = 1;
            end

            SINST: begin
                alusrc    = 1;
                instwrite = 1;
            end

            RUNP: begin
                runp = 1;
            end

            ENDP: begin
                endp = 1;
            end

            MTSR: begin
                wsysreg = 1;
            end

            OLCDW: begin
                writeback = 3'b100;
                olcd      = 1;
                io_stall  = 1;
            end

            HDA: begin
                hdaddr = 1;
            end

            HDW: begin
                hdwrite = 1;
            end

            MFSR: begin
                writeback = 3'b110;
                regdst    = 2'b01;
                regwrite  = 1;
            end

            SYSIN: begin
                sysin = 1;
            end

            SYSOUT: begin
                sysout = 1;
            end

            BIOSEND: begin
                biosend = 1;
            end

            default: begin
            end
        endcase
    end

endmodule