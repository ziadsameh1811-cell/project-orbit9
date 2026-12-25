--------------------------------------------------------------------------------
-- Main control unit: decodes the opcode                  [from control_unit.v]
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity control_unit is
    port (
        opcode     : in  std_logic_vector(5 downto 0);
        reg_dst    : out std_logic;
        alu_src    : out std_logic;
        mem_to_reg : out std_logic;
        reg_write  : out std_logic;
        mem_read   : out std_logic;
        mem_write  : out std_logic;
        branch     : out std_logic;
        jump       : out std_logic;
        alu_op     : out std_logic_vector(1 downto 0)
    );
end control_unit;

architecture rtl of control_unit is
begin
    process (opcode)
    begin
        -- safe default values
        reg_dst    <= '0';
        alu_src    <= '0';
        mem_to_reg <= '0';
        reg_write  <= '0';
        mem_read   <= '0';
        mem_write  <= '0';
        branch     <= '0';
        jump       <= '0';
        alu_op     <= "00";

        case opcode is
            when OP_RTYPE =>                                    -- R-type
                reg_dst   <= '1';
                reg_write <= '1';
                alu_op    <= "10";
            when OP_LW =>                                       -- lw
                alu_src    <= '1';
                mem_to_reg <= '1';
                reg_write  <= '1';
                mem_read   <= '1';
            when OP_SW =>                                       -- sw
                alu_src   <= '1';
                mem_write <= '1';
            when OP_BEQ =>                                      -- beq
                branch <= '1';
                alu_op <= "01";
            when OP_J =>                                        -- j
                jump <= '1';
            when others =>
                null;
        end case;
    end process;
end rtl;
