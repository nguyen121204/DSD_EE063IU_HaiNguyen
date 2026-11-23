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

-- ================= design: c10_mult4 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity add4c is  -- 4-bit adder with carry out
  port (x, y : in std_logic_vector(3 downto 0);
        s    : out std_logic_vector(3 downto 0); co : out std_logic);
end entity;
architecture dataflow of add4c is
  signal t : unsigned(4 downto 0);
begin
  t  <= ('0' & unsigned(x)) + unsigned(y);
  s  <= std_logic_vector(t(3 downto 0));
  co <= t(4);
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity mult4 is  -- 4 x 4 unsigned multiplier
  port (a, b : in  std_logic_vector(3 downto 0);
        p    : out std_logic_vector(7 downto 0));
end entity mult4;
architecture structural of mult4 is  -- AND array + 3 adder rows
  type pp_t is array (0 to 3) of std_logic_vector(3 downto 0);
  signal pp : pp_t;                     -- partial products
  signal s1, s2, s3 : std_logic_vector(3 downto 0);
  signal c1, c2, c3 : std_logic;
begin
  rows: for i in 0 to 3 generate
    cols: for j in 0 to 3 generate
      g: entity work.and2 port map (a(j), b(i), pp(i)(j));
    end generate;
  end generate;
  r1: entity work.add4c
        port map (pp(1), '0' & pp(0)(3 downto 1), s1, c1);
  r2: entity work.add4c
        port map (pp(2), c1 & s1(3 downto 1),     s2, c2);
  r3: entity work.add4c
        port map (pp(3), c2 & s2(3 downto 1),     s3, c3);
  p <= c3 & s3 & s2(0) & s1(0) & pp(0)(0);
end architecture structural;
architecture dataflow of mult4 is
begin
  -- 4 x 4 -> 8 bits
  p <= std_logic_vector(unsigned(a) * unsigned(b));
end architecture dataflow;
architecture behavioral of mult4 is
begin
  process (all)                         -- shift-and-add algorithm
    variable acc : unsigned(7 downto 0);
  begin
    acc := (others => '0');
    for i in 0 to 3 loop
      if b(i) = '1' then
        acc := acc + shift_left(resize(unsigned(a), 8), i);
      end if;
    end loop;
    p <= std_logic_vector(acc);
  end process;
end architecture behavioral;
