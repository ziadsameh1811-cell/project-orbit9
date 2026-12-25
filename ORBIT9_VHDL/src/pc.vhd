--------------------------------------------------------------------------------
-- Program Counter: holds the address of the current instruction   [from pc.v]
-- Synchronous reset to 0, same as the Verilog version.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity pc is
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        next_pc : in  word_t;
        pc_out  : out word_t
    );
end pc;

architecture rtl of pc is
    -- initial value 0 only avoids 'U' values before the first clock edge
    signal pc_reg : word_t := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc_reg <= (others => '0');
            else
                pc_reg <= next_pc;
            end if;
        end if;
    end process;

    pc_out <= pc_reg;
end rtl;
