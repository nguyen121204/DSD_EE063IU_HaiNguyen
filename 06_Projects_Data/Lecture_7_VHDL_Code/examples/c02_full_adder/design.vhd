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

-- ================= design: c02_full_adder =================
library ieee;
use ieee.std_logic_1164.all;
entity half_adder is                    -- building block
  port (a, b : in std_logic; s, c : out std_logic);
end entity;
architecture dataflow of half_adder is
begin
  s <= a xor b;
  c <= a and b;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity full_adder is
  port (a, b, cin : in  std_logic;
        s, cout   : out std_logic);
end entity full_adder;
architecture structural of full_adder is  -- 2 half adders + OR
  signal s1, c1, c2 : std_logic;
begin
  ha1: entity work.half_adder
        port map (a => a,  b => b,   s => s1, c => c1);
  ha2: entity work.half_adder
        port map (a => s1, b => cin, s => s,  c => c2);
  g1:  entity work.or2 port map (c1, c2, cout);
end architecture structural;
architecture dataflow of full_adder is
begin
  s    <= a xor b xor cin;
  cout <= (a and b) or (cin and (a xor b));
end architecture dataflow;
architecture behavioral of full_adder is
begin
  process (all)
    variable t : unsigned(1 downto 0);    -- 2-bit result
  begin
    t := ('0' & a) + ('0' & b) + ('0' & cin);
    cout <= t(1);
    s    <= t(0);
  end process;
end architecture behavioral;
