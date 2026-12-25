--------------------------------------------------------------------------------
-- 32-bit adder (used for PC+4 and branch target)          [from adder.v]
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.orbit9_pkg.all;

entity adder is
    port (
        a : in  word_t;
        b : in  word_t;
        y : out word_t
    );
end adder;

architecture rtl of adder is
begin
    y <= std_logic_vector(unsigned(a) + unsigned(b));
end rtl;
