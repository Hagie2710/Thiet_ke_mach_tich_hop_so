library ieee;
use ieee.std_logic_1164.all;

entity div_control is
  generic (N : positive);
  port (
    clk, rst, Start, b_zero : in std_logic;
    load, step, fix, Busy, Done, error : out std_logic
  );
end entity;

architecture rtl of div_control is
  type state_t is (IDLE, CHECK_B, DIVIDE, FIX_SIGN, FINISH);
  signal state : state_t;
  signal count : natural range 0 to N-1;
  signal start_d, accept_req, error_reg : std_logic;
begin
  accept_req <= '1' when state = IDLE and Start = '1' and start_d = '0'
                else '0';
  load <= accept_req;
  step <= '1' when state = DIVIDE else '0';
  fix <= '1' when state = FIX_SIGN else '0';
  Busy <= '1' when state = CHECK_B or state = DIVIDE or state = FIX_SIGN
          else '0';
  Done <= '1' when state = FINISH else '0';
  error <= error_reg;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= IDLE;
        count <= 0;
        start_d <= '0';
        error_reg <= '0';
      else
        start_d <= Start;
        case state is
          when IDLE =>
            if accept_req = '1' then
              state <= CHECK_B;
              count <= 0;
              error_reg <= '0';
            end if;
          when CHECK_B =>
            if b_zero = '1' then
              error_reg <= '1';
              state <= FINISH;
            else
              state <= DIVIDE;
            end if;
          when DIVIDE =>
            if count = N-1 then
              state <= FIX_SIGN;
            else
              count <= count + 1;
            end if;
          when FIX_SIGN =>
            state <= FINISH;
          when FINISH =>
            state <= IDLE;
        end case;
      end if;
    end if;
  end process;
end architecture;
