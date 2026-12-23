library ieee;
use ieee.std_logic_1164.all;

entity div_unit_fixed is
  port (
      clk, rst, Start : in std_logic;
          A : in std_logic_vector(3 downto 0);
          B : in std_logic_vector(2 downto 0);
          Busy, Done, error : out std_logic;
          Q, R : out std_logic_vector(3 downto 0)
          );
          end entity;
          
          architecture rtl of div_unit_fixed is
          begin
          u_dut : entity work.div_unit
          generic map (N => 4, M => 3, SIGNED_A => true)
          port map (clk => clk, rst => rst, Start => Start,
          A => A, B => B, Busy => Busy, Done => Done,
          error => error, Q => Q, R => R);
          end architecture;