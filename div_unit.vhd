library ieee;
use ieee.std_logic_1164.all;

entity div_unit is
  generic (
    N : positive := 8;
    M : positive := 4;
    SIGNED_A : boolean := false
  );
  port (
    clk, rst, Start : in std_logic;
    A : in std_logic_vector(N-1 downto 0);
    B : in std_logic_vector(M-1 downto 0);
    Busy, Done, error : out std_logic;
    Q : out std_logic_vector(N-1 downto 0);
    R : out std_logic_vector(M + boolean'pos(SIGNED_A)-1 downto 0)
  );
end entity;

architecture rtl of div_unit is
  signal load, step, fix, b_zero : std_logic;
  signal r_full : std_logic_vector(M downto 0);
begin
  assert N >= M report "DIV_UNIT requires N >= M" severity failure;

  u_cu : entity work.div_control
    generic map (N => N)
    port map (
      clk => clk, rst => rst, Start => Start, b_zero => b_zero,
      load => load, step => step, fix => fix,
      Busy => Busy, Done => Done, error => error
    );

  u_dp : entity work.div_datapath
    generic map (N => N, M => M, SIGNED_A => SIGNED_A)
    port map (
      clk => clk, rst => rst, load => load, step => step, fix => fix,
      A => A, B => B, b_zero => b_zero, Q => Q, R => r_full
    );

  R <= r_full(R'range);
end architecture;
