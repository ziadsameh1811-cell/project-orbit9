--------------------------------------------------------------------------------
-- ORBIT 9: The Lost Galaxy  -  shared package
--
-- Holds everything that is shared between the design files and the testbench:
--   * sizes, subtypes and array types
--   * opcode / funct / ALU-control encodings (same values as the Verilog design)
--   * text helper functions (VHDL-93 has no to_hstring, so they are written here)
--   * component declarations for every entity of the processor
--
-- Language level: VHDL-93 (Xilinx ISE 14.7 / XST / ISim)
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package orbit9_pkg is

    ---------------------------------------------------------------------------
    -- Sizes, subtypes, array types
    ---------------------------------------------------------------------------
    constant IMEM_DEPTH : integer := 128;   -- instruction memory words
    constant DMEM_DEPTH : integer := 32;    -- data memory words
    constant NUM_REGS   : integer := 32;    -- register file size

    subtype word_t is std_logic_vector(31 downto 0);

    type imem_t    is array (0 to IMEM_DEPTH - 1) of word_t;
    type dmem_t    is array (0 to DMEM_DEPTH - 1) of word_t;
    type regfile_t is array (0 to NUM_REGS   - 1) of word_t;

    ---------------------------------------------------------------------------
    -- Main opcodes (instruction[31:26])
    ---------------------------------------------------------------------------
    constant OP_RTYPE : std_logic_vector(5 downto 0) := "000000";
    constant OP_LW    : std_logic_vector(5 downto 0) := "100011";
    constant OP_SW    : std_logic_vector(5 downto 0) := "101011";
    constant OP_BEQ   : std_logic_vector(5 downto 0) := "000100";
    constant OP_J     : std_logic_vector(5 downto 0) := "000010";

    ---------------------------------------------------------------------------
    -- ALUOp (control unit -> ALU control)
    ---------------------------------------------------------------------------
    constant ALUOP_ADD   : std_logic_vector(1 downto 0) := "00";  -- lw / sw
    constant ALUOP_SUB   : std_logic_vector(1 downto 0) := "01";  -- beq
    constant ALUOP_RTYPE : std_logic_vector(1 downto 0) := "10";  -- use funct

    ---------------------------------------------------------------------------
    -- R-type funct field (instruction[5:0])
    ---------------------------------------------------------------------------
    constant FUNCT_ADD : std_logic_vector(5 downto 0) := "100000";
    constant FUNCT_SUB : std_logic_vector(5 downto 0) := "100010";
    constant FUNCT_AND : std_logic_vector(5 downto 0) := "100100";
    constant FUNCT_OR  : std_logic_vector(5 downto 0) := "100101";
    constant FUNCT_SLT : std_logic_vector(5 downto 0) := "101010";

    ---------------------------------------------------------------------------
    -- ALU control codes (ALU control -> ALU)
    ---------------------------------------------------------------------------
    constant ALU_AND : std_logic_vector(3 downto 0) := "0000";
    constant ALU_OR  : std_logic_vector(3 downto 0) := "0001";
    constant ALU_ADD : std_logic_vector(3 downto 0) := "0010";
    constant ALU_SUB : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLT : std_logic_vector(3 downto 0) := "0111";

    ---------------------------------------------------------------------------
    -- Text helpers (used by the testbench for the trace file and messages)
    ---------------------------------------------------------------------------
    -- lower-case hexadecimal, length of v must be a multiple of 4
    function to_hex_str(v : std_logic_vector) return string;
    -- binary string, MSB first
    function to_bin_str(v : std_logic_vector) return string;

    ---------------------------------------------------------------------------
    -- Component declarations
    ---------------------------------------------------------------------------
    component adder is
        port (
            a : in  word_t;
            b : in  word_t;
            y : out word_t
        );
    end component;

    component mux2 is
        generic (
            WIDTH : positive := 32
        );
        port (
            d0  : in  std_logic_vector(WIDTH - 1 downto 0);
            d1  : in  std_logic_vector(WIDTH - 1 downto 0);
            sel : in  std_logic;
            y   : out std_logic_vector(WIDTH - 1 downto 0)
        );
    end component;

    component pc is
        port (
            clk    : in  std_logic;
            reset  : in  std_logic;
            next_pc : in  word_t;
            pc_out : out word_t
        );
    end component;

    component instruction_memory is
        port (
            address     : in  word_t;
            instruction : out word_t
        );
    end component;

    component control_unit is
        port (
            opcode     : in  std_logic_vector(5 downto 0);
            reg_dst    : out std_logic;
            alu_src    : out std_logic;
            mem_to_reg : out std_logic;
            reg_write  : out std_logic;
            mem_read   : out std_logic;
            mem_write  : out std_logic;
            branch     : out std_logic;
            jump       : out std_logic;
            alu_op     : out std_logic_vector(1 downto 0)
        );
    end component;

    component register_file is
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
    end component;

    component sign_extend is
        port (
            data_in  : in  std_logic_vector(15 downto 0);
            data_out : out word_t
        );
    end component;

    component alu_control is
        port (
            alu_op   : in  std_logic_vector(1 downto 0);
            funct    : in  std_logic_vector(5 downto 0);
            alu_ctrl : out std_logic_vector(3 downto 0)
        );
    end component;

    component alu is
        port (
            a        : in  word_t;
            b        : in  word_t;
            alu_ctrl : in  std_logic_vector(3 downto 0);
            result   : out word_t;
            zero     : out std_logic
        );
    end component;

    component data_memory is
        port (
            clk        : in  std_logic;
            mem_write  : in  std_logic;
            mem_read   : in  std_logic;
            address    : in  word_t;
            write_data : in  word_t;
            read_data  : out word_t;
            -- test-access port (replaces Verilog hierarchical access dut.u_dmem.mem[])
            dbg_we     : in  std_logic;
            dbg_addr   : in  std_logic_vector(4 downto 0);
            dbg_wdata  : in  word_t;
            dbg_rdata  : out word_t
        );
    end component;

    -- The complete processor datapath + extra observation / test-access ports
    component orbit9_core is
        port (
            clk           : in  std_logic;
            reset         : in  std_logic;
            pc_out        : out word_t;
            instruction   : out word_t;
            alu_result    : out word_t;
            halted        : out std_logic;
            -- observation ports (used for the trace file)
            -- dbg_ctrl = reg_dst & alu_src & mem_to_reg & reg_write &
            --            mem_read & mem_write & branch & jump   (bit 7 .. bit 0)
            dbg_ctrl      : out std_logic_vector(7 downto 0);
            dbg_write_reg : out std_logic_vector(4 downto 0);
            dbg_write_back : out word_t;
            dbg_read_data2 : out word_t;
            -- data-memory test-access port
            dbg_mem_we    : in  std_logic;
            dbg_mem_addr  : in  std_logic_vector(4 downto 0);
            dbg_mem_wdata : in  word_t;
            dbg_mem_rdata : out word_t
        );
    end component;

end package orbit9_pkg;


package body orbit9_pkg is

    function to_hex_str(v : std_logic_vector) return string is
        variable vv     : std_logic_vector(v'length - 1 downto 0) := v;
        variable nibble : std_logic_vector(3 downto 0);
        variable res    : string(1 to v'length / 4);
        variable hi     : integer;
    begin
        for i in res'range loop
            hi     := vv'high - 4 * (i - 1);
            nibble := vv(hi downto hi - 3);
            case nibble is
                when "0000" => res(i) := '0';
                when "0001" => res(i) := '1';
                when "0010" => res(i) := '2';
                when "0011" => res(i) := '3';
                when "0100" => res(i) := '4';
                when "0101" => res(i) := '5';
                when "0110" => res(i) := '6';
                when "0111" => res(i) := '7';
                when "1000" => res(i) := '8';
                when "1001" => res(i) := '9';
                when "1010" => res(i) := 'a';
                when "1011" => res(i) := 'b';
                when "1100" => res(i) := 'c';
                when "1101" => res(i) := 'd';
                when "1110" => res(i) := 'e';
                when "1111" => res(i) := 'f';
                when others => res(i) := 'x';
            end case;
        end loop;
        return res;
    end function to_hex_str;

    function to_bin_str(v : std_logic_vector) return string is
        variable res : string(1 to v'length);
        variable idx : integer := 1;
    begin
        for i in v'range loop
            if v(i) = '1' then
                res(idx) := '1';
            elsif v(i) = '0' then
                res(idx) := '0';
            else
                res(idx) := 'x';
            end if;
            idx := idx + 1;
        end loop;
        return res;
    end function to_bin_str;

end package body orbit9_pkg;
