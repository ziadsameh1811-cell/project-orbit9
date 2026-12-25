--------------------------------------------------------------------------------
-- Chooses the ALU operation from ALUOp and funct          [from alu_control.v]
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity alu_control is
    port (
        alu_op   : in  std_logic_vector(1 downto 0);
        funct    : in  std_logic_vector(5 downto 0);
        alu_ctrl : out std_logic_vector(3 downto 0)
    );
end alu_control;

architecture rtl of alu_control is
begin
    process (alu_op, funct)
    begin
        case alu_op is
            when ALUOP_ADD =>                       -- lw / sw : add
                alu_ctrl <= ALU_ADD;
            when ALUOP_SUB =>                       -- beq     : subtract
                alu_ctrl <= ALU_SUB;
            when ALUOP_RTYPE =>                     -- R-type  : look at funct
                case funct is
                    when FUNCT_ADD => alu_ctrl <= ALU_ADD;   -- add
                    when FUNCT_SUB => alu_ctrl <= ALU_SUB;   -- sub
                    when FUNCT_AND => alu_ctrl <= ALU_AND;   -- and
                    when FUNCT_OR  => alu_ctrl <= ALU_OR;    -- or
                    when FUNCT_SLT => alu_ctrl <= ALU_SLT;   -- slt
                    when others    => alu_ctrl <= ALU_ADD;
                end case;
            when others =>
                alu_ctrl <= ALU_ADD;
        end case;
    end process;
end rtl;
