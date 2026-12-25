--------------------------------------------------------------------------------
-- Testbench for ORBIT 9                                      [from tb_orbit9.v]
--
-- Same 3 test cases, same expected memory contents and same trace file
-- (orbit9_trace.txt, one line per executed instruction) as the Verilog testbench.
--
-- Differences forced by the language (VHDL-93 / ISim 14.7):
--   * dut.u_dmem.mem[k] / dut.<signal> hierarchical references are replaced by the
--     dbg_* ports of orbit9_core.
--   * extra checks (not in the Verilog TB): instruction count per test (72/56/41,
--     from the project README) and a lock-step comparison of orbit9_top
--     (the real 6-port top) against orbit9_core during test 1.
--
-- Result: look for "ALL TESTS PASSED" in the ISim console.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use work.orbit9_pkg.all;

entity tb_orbit9 is
end tb_orbit9;

architecture sim of tb_orbit9 is
    constant CLK_PERIOD : time := 10 ns;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean   := false;

    -- core (observed + poked by this testbench)
    signal pc_out, instruction, alu_result : word_t;
    signal halted                          : std_logic;
    signal dbg_ctrl       : std_logic_vector(7 downto 0);
    signal dbg_write_reg  : std_logic_vector(4 downto 0);
    signal dbg_write_back : word_t;
    signal dbg_read_data2 : word_t;
    signal dbg_mem_we     : std_logic := '0';
    signal dbg_mem_addr   : std_logic_vector(4 downto 0) := "00000";
    signal dbg_mem_wdata  : word_t := x"00000000";
    signal dbg_mem_rdata  : word_t;

    -- real top level (original 6 ports)
    signal top_pc, top_instr, top_alu : word_t;
    signal top_halted                 : std_logic;

    signal test_sel     : integer := 0;
    signal top_mismatch : integer := 0;
begin

    -- 10 ns clock period, stops when the test is finished
    clk_gen : process
    begin
        while not done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    dut : orbit9_core
        port map (
            clk => clk, reset => reset,
            pc_out => pc_out, instruction => instruction,
            alu_result => alu_result, halted => halted,
            dbg_ctrl => dbg_ctrl, dbg_write_reg => dbg_write_reg,
            dbg_write_back => dbg_write_back, dbg_read_data2 => dbg_read_data2,
            dbg_mem_we => dbg_mem_we, dbg_mem_addr => dbg_mem_addr,
            dbg_mem_wdata => dbg_mem_wdata, dbg_mem_rdata => dbg_mem_rdata);

    dut_top : orbit9_top
        port map (
            clk => clk, reset => reset,
            pc_out => top_pc, instruction => top_instr,
            alu_result => top_alu, halted => top_halted);

    -- orbit9_top must behave exactly like the core (test 1 uses the default
    -- memory contents, so both instances see identical data)
    monitor : process
    begin
        wait until falling_edge(clk);
        wait for 1 ns;
        if test_sel = 1 and reset = '0' then
            if top_pc /= pc_out or top_instr /= instruction or
               top_alu /= alu_result or top_halted /= halted then
                top_mismatch <= top_mismatch + 1;
                report "orbit9_top differs from orbit9_core at pc=" & to_hex_str(pc_out)
                    severity error;
            end if;
        end if;
    end process;

    stimulus : process
        file trace_file : text;
        variable l       : line;
        variable errors  : integer := 0;
        variable cycles  : integer := 0;
        variable test_no : integer := 0;

        -- write one word into data memory on the next rising clock edge
        procedure poke(idx : in integer; val : in word_t) is
        begin
            dbg_mem_addr  <= std_logic_vector(to_unsigned(idx, 5));
            dbg_mem_wdata <= val;
            dbg_mem_we    <= '1';
            wait until rising_edge(clk);
            dbg_mem_we    <= '0';
        end procedure;

        procedure start_test(n : in integer) is
        begin
            wait until falling_edge(clk);
            reset   <= '1';
            test_no := n;
            test_sel <= n;
            wait until falling_edge(clk);
            for k in 15 to 20 loop                 -- clear outputs
                poke(k, x"00000000");
            end loop;
            poke(23, x"00000000");
        end procedure;

        procedure set_inputs(l0, l1, l2, l3, s1, s2, s3, p1, p2, p3 : in integer) is
        begin
            poke(2,  std_logic_vector(to_unsigned(l0, 32)));
            poke(3,  std_logic_vector(to_unsigned(l1, 32)));
            poke(4,  std_logic_vector(to_unsigned(l2, 32)));
            poke(5,  std_logic_vector(to_unsigned(l3, 32)));
            poke(6,  std_logic_vector(to_unsigned(s1, 32)));
            poke(7,  std_logic_vector(to_unsigned(s2, 32)));
            poke(8,  std_logic_vector(to_unsigned(s3, 32)));
            poke(9,  std_logic_vector(to_unsigned(p1, 32)));
            poke(10, std_logic_vector(to_unsigned(p2, 32)));
            poke(11, std_logic_vector(to_unsigned(p3, 32)));
        end procedure;

        -- format: test pc instruction alu_result controls write_reg write_data
        procedure log_line is
            variable wr   : integer;
            variable data : word_t;
        begin
            if dbg_ctrl(4) = '1' then                     -- reg_write
                wr := to_integer(unsigned(dbg_write_reg));
            else
                wr := 0;
            end if;
            if dbg_ctrl(2) = '1' then                     -- mem_write
                data := dbg_read_data2;
            else
                data := dbg_write_back;
            end if;
            write(l, string'(integer'image(test_no) & " " &
                             to_hex_str(pc_out) & " " &
                             to_hex_str(instruction) & " " &
                             to_hex_str(alu_result) & " " &
                             to_bin_str(dbg_ctrl) & " " &
                             integer'image(wr) & " " &
                             to_hex_str(data)));
            writeline(trace_file, l);
        end procedure;

        -- runs until "j END" and writes one trace line per instruction
        procedure run_program is
        begin
            wait until falling_edge(clk);
            reset  <= '0';
            cycles := 0;
            wait for 1 ns;
            while halted /= '1' and cycles < 500 loop
                log_line;
                cycles := cycles + 1;
                wait until falling_edge(clk);
                wait for 1 ns;
            end loop;
            log_line;
            cycles := cycles + 1;
            if halted /= '1' then
                report "FAIL: test " & integer'image(test_no) & " did not finish"
                    severity error;
                errors := errors + 1;
            end if;
            report "Test " & integer'image(test_no) & " finished in " &
                   integer'image(cycles) & " instructions" severity note;
        end procedure;

        procedure check(idx : in integer; expected : in word_t) is
        begin
            dbg_mem_addr <= std_logic_vector(to_unsigned(idx, 5));
            wait for 1 ns;
            if dbg_mem_rdata /= expected then
                report "FAIL: test " & integer'image(test_no) & " mem[" &
                       integer'image(idx) & "] = " & to_hex_str(dbg_mem_rdata) &
                       ", expected " & to_hex_str(expected) severity error;
                errors := errors + 1;
            else
                report "PASS: test " & integer'image(test_no) & " mem[" &
                       integer'image(idx) & "] = " & to_hex_str(expected)
                    severity note;
            end if;
        end procedure;

        procedure check_count(expected : in integer) is
        begin
            if cycles /= expected then
                report "FAIL: test " & integer'image(test_no) & " executed " &
                       integer'image(cycles) & " instructions, expected " &
                       integer'image(expected) severity error;
                errors := errors + 1;
            else
                report "PASS: test " & integer'image(test_no) & " instruction count = " &
                       integer'image(expected) severity note;
            end if;
        end procedure;

    begin
        file_open(trace_file, "orbit9_trace.txt", write_mode);

        -- Test 1: link lost twice, then connected; best satellite = 2
        start_test(1);
        set_inputs(0, 0, 1, 1,  35, 80, 55,  2, 9, 5);
        run_program;
        check(15, x"00000002"); check(16, x"00000002");
        check(17, x"2222bbbb"); check(18, x"3333cccc"); check(19, x"1111aaaa");
        check(20, x"00000001"); check(23, x"0000002d");
        check_count(72);

        -- Test 2: link connected immediately; best satellite = 1
        start_test(2);
        set_inputs(1, 1, 1, 1,  90, 40, 60,  7, 3, 8);
        run_program;
        check(15, x"00000001"); check(16, x"00000000");
        check(17, x"3333cccc"); check(18, x"1111aaaa"); check(19, x"2222bbbb");
        check(20, x"00000001"); check(23, x"00000000");
        check_count(56);

        -- Test 3: link never connected (4 failed attempts, mission lost)
        start_test(3);
        set_inputs(0, 0, 0, 0,  35, 80, 55,  2, 9, 5);
        run_program;
        check(15, x"00000000"); check(16, x"00000004");
        check(17, x"00000000"); check(18, x"00000000"); check(19, x"00000000");
        check(20, x"00000002"); check(23, x"00000000");
        check_count(41);

        file_close(trace_file);

        if top_mismatch /= 0 then
            report "orbit9_top / orbit9_core mismatch cycles: " &
                   integer'image(top_mismatch) severity error;
            errors := errors + 1;
        end if;

        if errors = 0 then
            report "ALL TESTS PASSED" severity note;
        else
            report integer'image(errors) & " CHECKS FAILED" severity error;
        end if;

        done <= true;
        wait;
    end process;

end sim;
