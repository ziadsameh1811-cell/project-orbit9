--------------------------------------------------------------------------------
-- 2-to-1 multiplexer, width set by generic WIDTH (default 32)   [from mux2.v]
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux2 is
    generic (
        WIDTH : positive := 32
    );
    port (
        d0  : in  std_logic_vector(WIDTH - 1 downto 0);
        d1  : in  std_logic_vector(WIDTH - 1 downto 0);
        sel : in  std_logic;
        y   : out std_logic_vector(WIDTH - 1 downto 0)
    );
end mux2;

architecture rtl of mux2 is
begin
    y <= d1 when sel = '1' else d0;
end rtl;
