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

-- ================= design: f03_traffic =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity tl_timer is  -- 2-bit timer with sync clear
  port (clk, rst, clr : in std_logic;
        t : out std_logic_vector(1 downto 0));
end entity;
architecture behavioral of tl_timer is
  signal c : unsigned(1 downto 0);
begin
  process (clk, rst) begin
    if rst = '1' then c <= "00";
    elsif rising_edge(clk) then
      if clr = '1' then c <= "00"; else c <= c + 1; end if;
    end if;
  end process;
  t <= std_logic_vector(c);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity tl_next is                       -- next-state logic
  port (st, t : in std_logic_vector(1 downto 0);
        nst   : out std_logic_vector(1 downto 0);
        done  : out std_logic);
end entity;
architecture dataflow of tl_next is
  signal d : std_logic;
begin
  d <= '1' when (st(0) = '0' and t = "11") or
               (st(0) = '1' and t = "01") else
       '0';
  nst  <= std_logic_vector(unsigned(st) + 1) when d = '1' else st;
  done <= d;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity tl_out is                        -- output decoder (R Y G)
  port (st : in std_logic_vector(1 downto 0);
        ns, ew : out std_logic_vector(2 downto 0));
end entity;
architecture dataflow of tl_out is
begin
  with st select
    ns <= "001" when "00", "010" when "01", "100" when others;
  with st select
    ew <= "001" when "10", "010" when "11", "100" when others;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity traffic is  -- 2-road traffic light controller
  port (clk, rst : in  std_logic;
        ns, ew   : out std_logic_vector(2 downto 0));  -- R Y G
end entity traffic;
-- states: NS_G (4 clk) -> NS_Y (2) -> EW_G (4) -> EW_Y (2) -> ...
-- timer + next + register + outputs
architecture structural of traffic is
  signal st, nst, t : std_logic_vector(1 downto 0);
  signal done : std_logic;
begin
  u1: entity work.tl_timer port map (clk, rst, done, t);
  u2: entity work.tl_next  port map (st, t, nst, done);
  r0: entity work.dffr     port map (nst(0), clk, rst, st(0));
  r1: entity work.dffr     port map (nst(1), clk, rst, st(1));
  u3: entity work.tl_out   port map (st, ns, ew);
end architecture structural;
architecture dataflow of traffic is
  signal st, t, tn : unsigned(1 downto 0);
  signal done      : std_logic;
begin
  done <= '1' when (st(0) = '0' and t = 3) or
                  (st(0) = '1' and t = 1) else
          '0';
  st <= "00" when rst = '1' else
        st + 1 when rising_edge(clk) and done = '1';
  tn <= "00" when done = '1' else t + 1;  -- timer next value
  t  <= "00" when rst = '1' else tn when rising_edge(clk);
  with st select
    ns <= "001" when "00", "010" when "01", "100" when others;
  with st select
    ew <= "001" when "10", "010" when "11", "100" when others;
end architecture dataflow;
architecture behavioral of traffic is
  type state_t is (NS_G, NS_Y, EW_G, EW_Y);
  signal st : state_t;
begin
  process (clk, rst)
    variable t : natural range 0 to 3;
  begin
    if rst = '1' then
      st <= NS_G;  t := 0;
    elsif rising_edge(clk) then
      case st is
        when NS_G => if t = 3 then st <= NS_Y; t := 0;
                     else t := t + 1; end if;
        when NS_Y => if t = 1 then st <= EW_G; t := 0;
                     else t := t + 1; end if;
        when EW_G => if t = 3 then st <= EW_Y; t := 0;
                     else t := t + 1; end if;
        when EW_Y => if t = 1 then st <= NS_G; t := 0;
                     else t := t + 1; end if;
      end case;
    end if;
  end process;
  ns <= "001" when st = NS_G else "010" when st = NS_Y else "100";
  ew <= "001" when st = EW_G else "010" when st = EW_Y else "100";
end architecture behavioral;
