--------------------------------------------------------------------------------
-- 32 registers: two read ports, one write port. Register 0 is always zero
--                                                      [from register_file.v]
-- Synchronous reset clears all registers (same as the Verilog version).
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.orbit9_pkg.all;

entity register_file is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        reg_write  : in  std_logic;
        read_reg1  : in  std_logic_vector(4 downto 0);
        read_reg2  : in  std_logic_vector(4 downto 0);
        write_reg  : in  std_logic_vector(4 downto 0);
        write_data : in  word_t;
        read_data1 : out word_t;
        read_data2 : out word_t
    );
end register_file;

architecture rtl of register_file is
    -- initial value 0 only avoids 'U' values before the first reset edge
    signal regs : regfile_t := (others => (others => '0'));
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                regs <= (others => (others => '0'));
            elsif reg_write = '1' and write_reg /= "00000" then
                regs(to_integer(unsigned(write_reg))) <= write_data;
            end if;
        end if;
    end process;

    read_data1 <= x"00000000" when read_reg1 = "00000"
                  else regs(to_integer(unsigned(read_reg1)));
    read_data2 <= x"00000000" when read_reg2 = "00000"
                  else regs(to_integer(unsigned(read_reg2)));
end rtl;
