library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity div_datapath is
  generic (N : positive; M : positive; SIGNED_A : boolean);
  port (
    clk, rst, load, step, fix : in std_logic;
    A : in std_logic_vector(N-1 downto 0);
    B : in std_logic_vector(M-1 downto 0);
    b_zero : out std_logic;
    Q : out std_logic_vector(N-1 downto 0);
    R : out std_logic_vector(M downto 0)
  );
end entity;

architecture rtl of div_datapath is
  signal sign_a, sign_in, q_bit : std_logic;
  signal a_shift, q_reg, a_mag, q_out : unsigned(N-1 downto 0);
  signal b_reg, r_reg : unsigned(M-1 downto 0);
  signal b_ext, r_trial, r_diff, r_next, r_mag, r_out : unsigned(M downto 0);
begin
  sign_in <= A(N-1) when SIGNED_A else '0';
  a_mag <= unsigned(not A) + 1 when sign_in = '1' else unsigned(A);

  b_zero <= '1' when b_reg = 0 else '0';
  b_ext <= '0' & b_reg;
  r_trial <= r_reg & a_shift(N-1);
  q_bit <= '1' when r_trial >= b_ext else '0';
  r_diff <= r_trial - b_ext;
  r_next <= r_diff when q_bit = '1' else r_trial;
  r_mag <= '0' & r_reg;

  process (clk)
    variable q_next : unsigned(N-1 downto 0);
  begin
    if rising_edge(clk) then
      if rst = '1' then
        sign_a <= '0';
        a_shift <= (others => '0');
        b_reg <= (others => '0');
        q_reg <= (others => '0');
        r_reg <= (others => '0');
        q_out <= (others => '0');
        r_out <= (others => '0');
      elsif load = '1' then
        sign_a <= sign_in;
        a_shift <= a_mag;
        b_reg <= unsigned(B);
        q_reg <= (others => '0');
        r_reg <= (others => '0');
        q_out <= (others => '0');
        r_out <= (others => '0');
      elsif step = '1' then
        a_shift <= shift_left(a_shift, 1);
        q_next := shift_left(q_reg, 1);
        q_next(0) := q_bit;
        q_reg <= q_next;
        r_reg <= r_next(M-1 downto 0);
      elsif fix = '1' then
        if sign_a = '1' then
          q_out <= (not q_reg) + 1;
          r_out <= (not r_mag) + 1;
        else
          q_out <= q_reg;
          r_out <= r_mag;
        end if;
      end if;
    end if;
  end process;

  Q <= std_logic_vector(q_out);
  R <= std_logic_vector(r_out);
end architecture;
