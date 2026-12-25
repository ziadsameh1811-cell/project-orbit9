--------------------------------------------------------------------------------
-- Read-only memory holding the ORBIT 9 rescue program   [from instruction_memory.v]
-- 128 words, words 72..127 are 0. Contents generated from the Verilog source.
-- comment format: operation destination source1 source2 (lw/sw: reg offset base)
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.orbit9_pkg.all;

entity instruction_memory is
    port (
        address     : in  word_t;
        instruction : out word_t
    );
end instruction_memory;

architecture rtl of instruction_memory is
    constant rom : imem_t := (
          0 => x"8c100000",  -- lw s0 0 zero
          1 => x"8c110004",  -- lw s1 4 zero
          2 => x"8c120054",  -- lw s2 84 zero
          3 => x"8c130058",  -- lw s3 88 zero
          4 => x"02104020",  -- add t0 s0 s0
          5 => x"01084820",  -- add t1 t0 t0
          6 => x"01284820",  -- add t1 t1 t0
          7 => x"00005020",  -- add t2 zero zero
          8 => x"1109003b",  -- LINK: beq t0 t1 FAIL
          9 => x"8d0b0000",  -- lw t3 0 t0
         10 => x"01715824",  -- and t3 t3 s1
         11 => x"11710003",  -- beq t3 s1 SAT
         12 => x"01515020",  -- add t2 t2 s1
         13 => x"01104020",  -- add t0 t0 s0
         14 => x"08000008",  -- j LINK
         15 => x"ac0a0040",  -- SAT: sw t2 64 zero
         16 => x"8c0c0018",  -- lw t4 24 zero
         17 => x"8c0d001c",  -- lw t5 28 zero
         18 => x"8c0e0020",  -- lw t6 32 zero
         19 => x"0220a020",  -- add s4 s1 zero
         20 => x"0180a820",  -- add s5 t4 zero
         21 => x"02ad782a",  -- slt t7 s5 t5
         22 => x"11e00002",  -- beq t7 zero C3
         23 => x"01a0a820",  -- add s5 t5 zero
         24 => x"0240a020",  -- add s4 s2 zero
         25 => x"02ae782a",  -- C3: slt t7 s5 t6
         26 => x"11e00002",  -- beq t7 zero SAVE
         27 => x"01c0a820",  -- add s5 t6 zero
         28 => x"0260a020",  -- add s4 s3 zero
         29 => x"ac14003c",  -- SAVE: sw s4 60 zero
         30 => x"02ac7822",  -- sub t7 s5 t4
         31 => x"ac0f005c",  -- sw t7 92 zero
         32 => x"8c080024",  -- lw t0 36 zero
         33 => x"8c090028",  -- lw t1 40 zero
         34 => x"8c0a002c",  -- lw t2 44 zero
         35 => x"8c0c0030",  -- lw t4 48 zero
         36 => x"8c0d0034",  -- lw t5 52 zero
         37 => x"8c0e0038",  -- lw t6 56 zero
         38 => x"0109782a",  -- CMP0: slt t7 t0 t1
         39 => x"11e00006",  -- beq t7 zero CMP1
         40 => x"01005820",  -- add t3 t0 zero
         41 => x"01204020",  -- add t0 t1 zero
         42 => x"01604820",  -- add t1 t3 zero
         43 => x"01805820",  -- add t3 t4 zero
         44 => x"01a06020",  -- add t4 t5 zero
         45 => x"01606820",  -- add t5 t3 zero
         46 => x"012a782a",  -- CMP1: slt t7 t1 t2
         47 => x"11e00006",  -- beq t7 zero CMP2
         48 => x"01205820",  -- add t3 t1 zero
         49 => x"01404820",  -- add t1 t2 zero
         50 => x"01605020",  -- add t2 t3 zero
         51 => x"01a05820",  -- add t3 t5 zero
         52 => x"01c06820",  -- add t5 t6 zero
         53 => x"01607020",  -- add t6 t3 zero
         54 => x"0109782a",  -- CMP2: slt t7 t0 t1
         55 => x"11e00006",  -- beq t7 zero CMP3
         56 => x"01005820",  -- add t3 t0 zero
         57 => x"01204020",  -- add t0 t1 zero
         58 => x"01604820",  -- add t1 t3 zero
         59 => x"01805820",  -- add t3 t4 zero
         60 => x"01a06020",  -- add t4 t5 zero
         61 => x"01606820",  -- add t5 t3 zero
         62 => x"ac0c0044",  -- CMP3: sw t4 68 zero
         63 => x"ac0d0048",  -- sw t5 72 zero
         64 => x"ac0e004c",  -- sw t6 76 zero
         65 => x"00117825",  -- or t7 zero s1
         66 => x"ac0f0050",  -- sw t7 80 zero
         67 => x"08000047",  -- j END
         68 => x"ac0a0040",  -- FAIL: sw t2 64 zero
         69 => x"00127825",  -- or t7 zero s2
         70 => x"ac0f0050",  -- sw t7 80 zero
         71 => x"08000047",  -- END: j END
        others => x"00000000"
    );
begin
    instruction <= rom(to_integer(unsigned(address(8 downto 2))));  -- byte address -> word index
end rtl;
