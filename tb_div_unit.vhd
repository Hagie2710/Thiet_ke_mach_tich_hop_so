library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_div_unit is
  generic (
    N : positive := 4;
    M : positive := 3;
    SIGNED_A : boolean := false
  );
end entity;

architecture test of tb_div_unit is
  signal clk : std_logic := '0';
  signal rst, Start : std_logic := '0';
  signal A : std_logic_vector(N-1 downto 0) := (others => '0');
  signal B : std_logic_vector(M-1 downto 0) := (others => '0');
  signal Busy, Done, error : std_logic;
  signal Q : std_logic_vector(N-1 downto 0);
  signal R : std_logic_vector(M + boolean'pos(SIGNED_A)-1 downto 0);
begin
  clk <= not clk after 5 ns;

  dut : entity work.div_unit
    generic map (N => N, M => M, SIGNED_A => SIGNED_A)
    port map (
      clk => clk, rst => rst, Start => Start, A => A, B => B,
      Busy => Busy, Done => Done, error => error, Q => Q, R => R
    );

  stimulus : process
    procedure tick is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure check_idle is
    begin
      assert Busy = '0' and Done = '0'
        report "Expected IDLE" severity failure;
    end procedure;

    procedure divide(a_value : integer; b_value : natural;
                     hold_start : boolean := false) is
      variable q_actual, r_actual : integer;
      variable latency : positive := 1;
    begin
      if SIGNED_A then
        A <= std_logic_vector(to_signed(a_value, N));
      else
        A <= std_logic_vector(to_unsigned(a_value, N));
      end if;
      B <= std_logic_vector(to_unsigned(b_value, M));
      Start <= '1';
      tick;
      assert Busy = '1' and Done = '0' and error = '0'
        report "Request not accepted or stale error" severity failure;

      -- Change both inputs after capture. The result uses the initial values.
      A <= not A;
      B <= not B;
      if not hold_start then
        Start <= '0';
      end if;
      if b_value /= 0 then
        latency := N + 2;
      end if;
      for cycle in 1 to latency loop
        tick;
        if cycle < latency then
          assert Busy = '1' and Done = '0' and error = '0'
            report "Unexpected status during division" severity failure;
        end if;
      end loop;

      assert Busy = '0' and Done = '1'
        report "Completion latency differs from specification" severity failure;
      if SIGNED_A then
        q_actual := to_integer(signed(Q));
        r_actual := to_integer(signed(R));
      else
        q_actual := to_integer(unsigned(Q));
        r_actual := to_integer(unsigned(R));
      end if;
      if b_value = 0 then
        assert error = '1' and q_actual = 0 and r_actual = 0
          report "Incorrect division-by-zero response" severity failure;
      else
        assert error = '0' and q_actual = a_value / b_value
               and r_actual = a_value rem b_value
               and a_value = q_actual * b_value + r_actual
          report "Incorrect Q/R for A=" & integer'image(a_value)
                 & " B=" & integer'image(b_value) severity failure;
      end if;

      tick;
      check_idle;
      for cycle in 1 to 2 loop
        tick;
        check_idle;
      end loop;
      Start <= '0';
      tick;
      check_idle;
    end procedure;

    variable a_min, a_max : integer;
  begin
    assert N <= 8 and M <= N report "Use 1 <= M <= N <= 8 in this test"
      severity failure;
    rst <= '1';
    tick;
    check_idle;
    assert error = '0' and unsigned(Q) = 0 and unsigned(R) = 0
      report "Reset did not clear outputs" severity failure;
    rst <= '0';

    if SIGNED_A then
      a_min := -(2**(N-1));
      a_max := 2**(N-1)-1;
    else
      a_min := 0;
      a_max := 2**N-1;
    end if;
    for a_value in a_min to a_max loop
      for b_value in 0 to 2**M-1 loop
        divide(a_value, b_value);
      end loop;
    end loop;
    divide(a_min, 1, true);

    -- Reset after CHECK_B has entered DIVIDE.
    A <= (others => '1');
    B <= std_logic_vector(to_unsigned(1, M));
    Start <= '1';
    tick;
    Start <= '0';
    tick;
    assert Busy = '1' severity failure;
    rst <= '1';
    tick;
    check_idle;
    assert error = '0' and unsigned(Q) = 0 and unsigned(R) = 0
      report "Reset did not abort the operation" severity failure;

    report "PASS: arithmetic, latency, input capture, held Start, reset";
    finish;
    wait;
  end process;
end architecture;
