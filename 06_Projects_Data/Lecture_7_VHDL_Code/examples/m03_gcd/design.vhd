-- gates.vhd : small gate library used by the structural architectures
-- (VHDL has no built-in gate primitives like Verilog's and/or/xor)
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity buf1 is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of buf1 is begin y <= a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of and4 is begin y <= a and b and c and d; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of or2 is begin y <= a or b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of or3 is begin y <= a or b or c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of or4 is begin y <= a or b or c or d; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or8 is port (a : in std_logic_vector(7 downto 0); y : out std_logic); end entity;
architecture rtl of or8 is begin y <= or a; end architecture;   -- VHDL-2008 reduction

library ieee; use ieee.std_logic_1164.all;
entity nand2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of nand2 is begin y <= a nand b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity nor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of nor2 is begin y <= a nor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of xor3 is begin y <= a xor b xor c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and5 is port (a, b, c, d, e : in std_logic; y : out std_logic); end entity;
architecture rtl of and5 is begin y <= a and b and c and d and e; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or5 is port (a, b, c, d, e : in std_logic; y : out std_logic); end entity;
architecture rtl of or5 is begin y <= a or b or c or d or e; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity orn is                                -- N-input OR (generic width)
  generic (N : positive := 2);
  port (a : in std_logic_vector(N-1 downto 0); y : out std_logic); end entity;
architecture rtl of orn is begin y <= or a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity;  -- s=0 -> a
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity tbuf is port (a, en : in std_logic; y : out std_logic); end entity;      -- tri-state
architecture rtl of tbuf is begin y <= a when en = '1' else 'Z'; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffr is                               -- D flip-flop, async reset to 0
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffr is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffs is                               -- D flip-flop, async set to 1
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffs is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

-- ================= design: m03_gcd =================
library ieee;
use ieee.std_logic_1164.all;
entity reg8 is  -- 8-bit register with load
  port (clk, rst, ld : in std_logic;
        d : in std_logic_vector(7 downto 0);
        q : out std_logic_vector(7 downto 0));
end entity;
architecture behavioral of reg8 is
begin
  process (clk, rst) begin
    if rst = '1' then q <= (others => '0');
    elsif rising_edge(clk) then
      if ld = '1' then q <= d; end if;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity mux2x8 is                        -- 8-bit 2:1 mux, s=1 -> b
  port (a, b : in std_logic_vector(7 downto 0); s : in std_logic;
        y : out std_logic_vector(7 downto 0));
end entity;
architecture dataflow of mux2x8 is
begin
  y <= b when s = '1' else a;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity sub8 is                          -- 8-bit subtractor
  port (a, b : in std_logic_vector(7 downto 0);
        y : out std_logic_vector(7 downto 0));
end entity;
architecture dataflow of sub8 is
begin
  y <= std_logic_vector(unsigned(a) - unsigned(b));
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity cmp8 is  -- comparator: a > b, a = b
  port (a, b : in std_logic_vector(7 downto 0);
        gt, eq : out std_logic);
end entity;
architecture dataflow of cmp8 is
begin
  gt <= '1' when unsigned(a) > unsigned(b) else '0';
  eq <= '1' when a = b else '0';
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity gcd_ctrl is                      -- controller FSM
  port (clk, rst, start, gt, eq : in std_logic;
        ldx, ldy, selx, sely, done : out std_logic);
end entity;
architecture behavioral of gcd_ctrl is
  type state_t is (IDLE, CALC, FIN);
  signal st : state_t;
begin
  process (clk, rst) begin
    if rst = '1' then st <= IDLE;
    elsif rising_edge(clk) then
      case st is
        when IDLE | FIN => if start = '1' then st <= CALC; end if;
        when CALC       => if eq = '1' then st <= FIN; end if;
      end case;
    end if;
  end process;
  process (all) begin
    ldx <= '0'; ldy <= '0'; selx <= '0'; sely <= '0';
    case st is
      when IDLE | FIN =>
        if start = '1' then ldx <= '1'; ldy <= '1'; end if;
      when CALC => if eq = '0' then
                     if gt = '1' then ldx <= '1'; selx <= '1';
                     else             ldy <= '1'; sely <= '1'; end if;
                   end if;
    end case;
  end process;
  done <= '1' when st = FIN else '0';
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity gcd is  -- greatest common divisor (FSMD)
  port (clk, rst, start : in  std_logic;
        a_in, b_in      : in  std_logic_vector(7 downto 0);
        result          : out std_logic_vector(7 downto 0);
        done            : out std_logic);
end entity gcd;
-- algorithm: while x /= y: if x > y then x := x-y else y := y-x
architecture structural of gcd is  -- datapath blocks + controller
  signal x, y, xmy, ymx, xn, yn : std_logic_vector(7 downto 0);
  signal gt, eq, ldx, ldy, selx, sely : std_logic;
begin
  ctl: entity work.gcd_ctrl
        port map (clk, rst, start, gt, eq, ldx, ldy, selx, sely,
                  done);
  s1:  entity work.sub8   port map (x, y, xmy);
  s2:  entity work.sub8   port map (y, x, ymx);
  m1:  entity work.mux2x8 port map (a_in, xmy, selx, xn);
  m2:  entity work.mux2x8 port map (b_in, ymx, sely, yn);
  rx:  entity work.reg8   port map (clk, rst, ldx, xn, x);
  ry:  entity work.reg8   port map (clk, rst, ldy, yn, y);
  c1:  entity work.cmp8   port map (x, y, gt, eq);
  result <= x;
end architecture structural;
architecture dataflow of gcd is  -- RTL with concurrent statements
  type state_t is (IDLE, CALC, FIN);
  signal st, st_n : state_t;
  signal x, y, x_n, y_n : unsigned(7 downto 0);
begin
  st_n <= CALC when st /= CALC and start = '1' else
          FIN  when st = CALC and x = y else
          st;
  x_n <= unsigned(a_in) when st /= CALC and start = '1' else
         x - y          when st = CALC and x > y else
         x;
  y_n <= unsigned(b_in) when st /= CALC and start = '1' else
         y - x          when st = CALC and y > x else
         y;
  st <= IDLE when rst = '1' else st_n when rising_edge(clk);
  x  <= (others => '0') when rst = '1' else x_n when rising_edge(clk);
  y  <= (others => '0') when rst = '1' else y_n when rising_edge(clk);
  result <= std_logic_vector(x);
  done   <= '1' when st = FIN else '0';
end architecture dataflow;
architecture behavioral of gcd is  -- one clocked process (FSMD)
  type state_t is (IDLE, CALC, FIN);
  signal st   : state_t;
  signal x, y : unsigned(7 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then
      st <= IDLE;  x <= (others => '0');  y <= (others => '0');
    elsif rising_edge(clk) then
      case st is
        when IDLE | FIN =>
          if start = '1' then
            x <= unsigned(a_in);  y <= unsigned(b_in);  st <= CALC;
          end if;
        when CALC =>
          if    x > y then x <= x - y;
          elsif y > x then y <= y - x;
          else             st <= FIN;           -- x = y: finished
          end if;
      end case;
    end if;
  end process;
  result <= std_logic_vector(x);
  done   <= '1' when st = FIN else '0';
end architecture behavioral;
