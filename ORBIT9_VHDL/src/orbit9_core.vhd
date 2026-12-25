--------------------------------------------------------------------------------
-- ORBIT 9 single-cycle MIPS-subset processor: complete datapath
--                                                         [from orbit9_top.v]
-- This is the exact structure of the Verilog top module. The only additions are
-- the dbg_* ports, which replace the hierarchical references (dut.reg_dst,
-- dut.u_dmem.mem[...] ...) that the Verilog testbench used and that VHDL-93 /
-- ISim 14.7 cannot express. orbit9_top instantiates this entity and ties the
-- dbg_* ports off, so orbit9_top keeps the original 6-port interface.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.orbit9_pkg.all;

entity orbit9_core is
    port (
        clk            : in  std_logic;
        reset          : in  std_logic;
        pc_out         : out word_t;
        instruction    : out word_t;
        alu_result     : out word_t;
        halted         : out std_logic;
        -- observation: reg_dst & alu_src & mem_to_reg & reg_write &
        --              mem_read & mem_write & branch & jump  (bit 7 .. bit 0)
        dbg_ctrl       : out std_logic_vector(7 downto 0);
        dbg_write_reg  : out std_logic_vector(4 downto 0);
        dbg_write_back : out word_t;
        dbg_read_data2 : out word_t;
        -- data memory test access
        dbg_mem_we     : in  std_logic;
        dbg_mem_addr   : in  std_logic_vector(4 downto 0);
        dbg_mem_wdata  : in  word_t;
        dbg_mem_rdata  : out word_t
    );
end orbit9_core;

architecture structural of orbit9_core is
    signal next_pc, pc_plus4, branch_target, pc_after_branch, jump_target : word_t;
    signal read_data1, read_data2, imm_ext, imm_shifted : word_t;
    signal alu_b, mem_data, write_back : word_t;
    signal write_reg : std_logic_vector(4 downto 0);
    signal alu_ctrl  : std_logic_vector(3 downto 0);
    signal alu_op    : std_logic_vector(1 downto 0);
    signal reg_dst, alu_src, mem_to_reg, reg_write : std_logic;
    signal mem_read, mem_write, branch, jump, zero, pc_src : std_logic;
    signal mem_write_g : std_logic;
    -- internal copies of output ports (VHDL-93 cannot read out-mode ports)
    signal pc_s, instr_s, alu_result_s : word_t;
begin
    -- ---- Fetch ----
    u_pc : pc
        port map (clk => clk, reset => reset, next_pc => next_pc, pc_out => pc_s);

    u_add4 : adder
        port map (a => pc_s, b => x"00000004", y => pc_plus4);

    u_imem : instruction_memory
        port map (address => pc_s, instruction => instr_s);

    -- ---- Decode ----
    u_ctrl : control_unit
        port map (
            opcode     => instr_s(31 downto 26),
            reg_dst    => reg_dst,
            alu_src    => alu_src,
            mem_to_reg => mem_to_reg,
            reg_write  => reg_write,
            mem_read   => mem_read,
            mem_write  => mem_write,
            branch     => branch,
            jump       => jump,
            alu_op     => alu_op);

    u_mux_dst : mux2
        generic map (WIDTH => 5)
        port map (d0 => instr_s(20 downto 16), d1 => instr_s(15 downto 11),
                  sel => reg_dst, y => write_reg);

    u_rf : register_file
        port map (
            clk        => clk,
            reset      => reset,
            reg_write  => reg_write,
            read_reg1  => instr_s(25 downto 21),
            read_reg2  => instr_s(20 downto 16),
            write_reg  => write_reg,
            write_data => write_back,
            read_data1 => read_data1,
            read_data2 => read_data2);

    u_sext : sign_extend
        port map (data_in => instr_s(15 downto 0), data_out => imm_ext);

    -- ---- Execute ----
    u_aluctrl : alu_control
        port map (alu_op => alu_op, funct => instr_s(5 downto 0), alu_ctrl => alu_ctrl);

    u_mux_alu : mux2
        port map (d0 => read_data2, d1 => imm_ext, sel => alu_src, y => alu_b);

    u_alu : alu
        port map (a => read_data1, b => alu_b, alu_ctrl => alu_ctrl,
                  result => alu_result_s, zero => zero);

    -- ---- Memory (writes are blocked during reset) ----
    mem_write_g <= mem_write and (not reset);

    u_dmem : data_memory
        port map (
            clk        => clk,
            mem_write  => mem_write_g,
            mem_read   => mem_read,
            address    => alu_result_s,
            write_data => read_data2,
            read_data  => mem_data,
            dbg_we     => dbg_mem_we,
            dbg_addr   => dbg_mem_addr,
            dbg_wdata  => dbg_mem_wdata,
            dbg_rdata  => dbg_mem_rdata);

    -- ---- Write back ----
    u_mux_wb : mux2
        port map (d0 => alu_result_s, d1 => mem_data, sel => mem_to_reg, y => write_back);

    -- ---- Next PC ----
    imm_shifted <= imm_ext(29 downto 0) & "00";

    u_add_br : adder
        port map (a => pc_plus4, b => imm_shifted, y => branch_target);

    pc_src <= branch and zero;

    u_mux_br : mux2
        port map (d0 => pc_plus4, d1 => branch_target, sel => pc_src, y => pc_after_branch);

    jump_target <= pc_plus4(31 downto 28) & instr_s(25 downto 0) & "00";

    u_mux_j : mux2
        port map (d0 => pc_after_branch, d1 => jump_target, sel => jump, y => next_pc);

    -- program ends with "j END" (a jump to itself)
    halted <= '1' when (reset = '0' and jump = '1' and next_pc = pc_s) else '0';

    -- ---- outputs ----
    pc_out      <= pc_s;
    instruction <= instr_s;
    alu_result  <= alu_result_s;

    dbg_ctrl       <= reg_dst & alu_src & mem_to_reg & reg_write &
                      mem_read & mem_write & branch & jump;
    dbg_write_reg  <= write_reg;
    dbg_write_back <= write_back;
    dbg_read_data2 <= read_data2;
end structural;
