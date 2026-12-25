--------------------------------------------------------------------------------
-- Copies the sign bit to widen 16 bits into 32 bits      [from sign_extend.v]
-- (Verilog ports "in"/"out" are reserved words in VHDL -> data_in / data_out)
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity sign_extend is
    port (
        data_in  : in  std_logic_vector(15 downto 0);
        data_out : out word_t
    );
end sign_extend;

architecture rtl of sign_extend is
begin
    data_out(15 downto 0)  <= data_in;
    data_out(31 downto 16) <= (others => data_in(15));
end rtl;
