--------------------------------------------------------------------------------
-- Arithmetic Logic Unit                                          [from alu.v]
-- AND / OR / ADD / SUB / SLT (signed), anything else -> 0
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.orbit9_pkg.all;

entity alu is
    port (
        a        : in  word_t;
        b        : in  word_t;
        alu_ctrl : in  std_logic_vector(3 downto 0);
        result   : out word_t;
        zero     : out std_logic
    );
end alu;

architecture rtl of alu is
    signal result_i : word_t;
begin
    process (a, b, alu_ctrl)
    begin
        case alu_ctrl is
            when ALU_AND => result_i <= a and b;                                        -- AND
            when ALU_OR  => result_i <= a or b;                                         -- OR
            when ALU_ADD => result_i <= std_logic_vector(unsigned(a) + unsigned(b));    -- ADD
            when ALU_SUB => result_i <= std_logic_vector(unsigned(a) - unsigned(b));    -- SUB
            when ALU_SLT =>                                                             -- SLT
                if signed(a) < signed(b) then
                    result_i <= x"00000001";
                else
                    result_i <= x"00000000";
                end if;
            when others  => result_i <= x"00000000";
        end case;
    end process;

    result <= result_i;
    zero   <= '1' when result_i = x"00000000" else '0';
end rtl;
