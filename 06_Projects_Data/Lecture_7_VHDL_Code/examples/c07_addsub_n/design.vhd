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

-- ================= design: c07_addsub_n =================
library ieee;
use ieee.std_logic_1164.all;
entity fa is                            -- 1-bit full adder cell
  port (a, b, ci : in std_logic; s, co : out std_logic);
end entity;
architecture dataflow of fa is
begin
  s  <= a xor b xor ci;
  co <= (a and b) or (ci and (a xor b));
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity addsub is  -- N-bit adder / subtractor
  generic (N : positive := 4);
  port (a, b      : in  std_logic_vector(N-1 downto 0);
        m         : in  std_logic;      -- 0: a+b   1: a-b
        s         : out std_logic_vector(N-1 downto 0);
        cout, ovf : out std_logic);
end entity addsub;
architecture structural of addsub is
  signal bx : std_logic_vector(N-1 downto 0);
  signal c  : std_logic_vector(N downto 0);   -- carry chain
begin
  c(0) <= m;                            -- +1 for two's complement
  cells: for i in 0 to N-1 generate
    -- invert b when m=1
    x: entity work.xor2 port map (b(i), m, bx(i));
    f: entity work.fa   port map (a(i), bx(i), c(i), s(i), c(i+1));
  end generate;
  cout <= c(N);
  ov: entity work.xor2 port map (c(N), c(N-1), ovf);
end architecture structural;
architecture dataflow of addsub is
  signal bx : unsigned(N-1 downto 0);
  signal t  : unsigned(N downto 0);  -- N+1 bits keeps the carry
begin
  bx   <= unsigned(b) xor (N-1 downto 0 => m);
  -- VHDL-2008: unsigned + std_logic
  t    <= ('0' & unsigned(a)) + ('0' & bx) + m;
  s    <= std_logic_vector(t(N-1 downto 0));
  cout <= t(N);
  ovf  <= (a(N-1) xnor bx(N-1)) and (a(N-1) xor t(N-1));
end architecture dataflow;
architecture behavioral of addsub is
begin
  process (all)
    variable c, bi, cprev : std_logic;
  begin
    c := m;  -- ripple carry, bit by bit
    for i in 0 to N-1 loop
      bi    := b(i) xor m;
      s(i)  <= a(i) xor bi xor c;
      cprev := c;
      c     := (a(i) and bi) or (c and (a(i) xor bi));
    end loop;
    cout <= c;
    ovf  <= c xor cprev;
  end process;
end architecture behavioral;
