--------------------------------------------------------------------------------
-- Top module: single-cycle MIPS-subset processor            [from orbit9_top.v]
-- Same 6-port interface as the Verilog top. The datapath lives in orbit9_core;
-- its test/observation ports are tied off here. Synthesis top = orbit9_top.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity orbit9_top is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        pc_out      : out word_t;
        instruction : out word_t;
        alu_result  : out word_t;
        halted      : out std_logic
    );
end orbit9_top;

architecture structural of orbit9_top is
begin
    u_core : orbit9_core
        port map (
            clk            => clk,
            reset          => reset,
            pc_out         => pc_out,
            instruction    => instruction,
            alu_result     => alu_result,
            halted         => halted,
            dbg_ctrl       => open,
            dbg_write_reg  => open,
            dbg_write_back => open,
            dbg_read_data2 => open,
            dbg_mem_we     => '0',
            dbg_mem_addr   => "00000",
            dbg_mem_wdata  => x"00000000",
            dbg_mem_rdata  => open);
end structural;
