--------------------------------------------------------------------------------
-- Data memory: mission data (inputs) and ground station (outputs)
--                                                        [from data_memory.v]
-- 32 words, word index = address(6 downto 2). Synchronous write, asynchronous
-- read (read_data = 0 when mem_read = '0').
--
-- Test-access port (dbg_*): VHDL-93 / ISim 14.7 has no equivalent of the Verilog
-- hierarchical reference "dut.u_dmem.mem[k]" used by the original testbench.
-- The dbg port lets the testbench write (synchronously) and read any word.
-- It is tied off ('0') in orbit9_top, so the real top level is unchanged.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.orbit9_pkg.all;

entity data_memory is
    port (
        clk        : in  std_logic;
        mem_write  : in  std_logic;
        mem_read   : in  std_logic;
        address    : in  word_t;
        write_data : in  word_t;
        read_data  : out word_t;
        dbg_we     : in  std_logic;
        dbg_addr   : in  std_logic_vector(4 downto 0);
        dbg_wdata  : in  word_t;
        dbg_rdata  : out word_t
    );
end data_memory;

architecture rtl of data_memory is
    signal mem : dmem_t := (
         0 => x"00000004",   -- constant 4
         1 => x"00000001",   -- constant 1
        21 => x"00000002",   -- constant 2
        22 => x"00000003",   -- constant 3
        -- link samples (0 = lost, 1 = connected)
         2 => x"00000000",
         3 => x"00000000",
         4 => x"00000001",
         5 => x"00000001",
        -- satellite signal strength (35, 80, 55)
         6 => x"00000023",
         7 => x"00000050",
         8 => x"00000037",
        -- packet priorities (2, 9, 5)
         9 => x"00000002",
        10 => x"00000009",
        11 => x"00000005",
        -- packet data
        12 => x"1111AAAA",
        13 => x"2222BBBB",
        14 => x"3333CCCC",
        others => x"00000000"
    );
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if mem_write = '1' then
                mem(to_integer(unsigned(address(6 downto 2)))) <= write_data;
            elsif dbg_we = '1' then
                mem(to_integer(unsigned(dbg_addr))) <= dbg_wdata;
            end if;
        end if;
    end process;

    read_data <= mem(to_integer(unsigned(address(6 downto 2)))) when mem_read = '1'
                 else x"00000000";

    dbg_rdata <= mem(to_integer(unsigned(dbg_addr)));
end rtl;
