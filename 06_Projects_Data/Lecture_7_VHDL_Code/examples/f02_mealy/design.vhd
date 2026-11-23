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

-- ================= design: f02_mealy =================
library ieee;
use ieee.std_logic_1164.all;
entity mealy1011 is  -- Mealy detector for "1011" (overlap)
  port (clk, rst, x : in  std_logic;
        -- 1 on the last '1' of 1011
        z           : out std_logic);
end entity mealy1011;
-- encoding q1 q0:  A=00 start  B=01 "1"  C=10 "10"  D=11 "101"
architecture structural of mealy1011 is
  signal q, n : std_logic_vector(1 downto 0);
  signal xn, q0n, t1, t2 : std_logic;
begin
  i1: entity work.inv  port map (x, xn);
  i2: entity work.inv  port map (q(0), q0n);
  -- n1 = x' q0 + x q1 q0'
  a1: entity work.and2 port map (xn, q(0), t1);
  a2: entity work.and3 port map (x, q(1), q0n, t2);
  o1: entity work.or2  port map (t1, t2, n(1));
  -- n0 = x
  b0: entity work.buf1 port map (x, n(0));
  -- z = x q1 q0   (depends on the INPUT too)
  a3: entity work.and3 port map (x, q(1), q(0), z);
  ff: for i in 0 to 1 generate
    f: entity work.dffr port map (n(i), clk, rst, q(i));
  end generate;
end architecture structural;
architecture dataflow of mealy1011 is
  signal st, nx : std_logic_vector(1 downto 0);
begin
  with st & x select
    nx <= "00" when "000",  "01" when "001",     -- A
          "10" when "010",  "01" when "011",     -- B
          "00" when "100",  "11" when "101",     -- C
          "10" when "110",  "01" when "111",     -- D
          "00" when others;
  st <= "00" when rst = '1' else nx when rising_edge(clk);
  z  <= '1' when st = "11" and x = '1' else '0';
end architecture dataflow;
architecture behavioral of mealy1011 is
  type state_t is (A, B, C, D);
  signal st, nx : state_t;
begin
  reg: process (clk, rst)
  begin
    if rst = '1' then st <= A;
    elsif rising_edge(clk) then st <= nx;
    end if;
  end process;
  comb: process (all)
  begin
    z <= '0';  nx <= st;
    case st is
      when A => if x = '1' then nx <= B; end if;
      when B => if x = '0' then nx <= C; end if;
      when C => if x = '1' then nx <= D; else nx <= A; end if;
      -- Mealy output
      when D => if x = '1' then nx <= B;  z <= '1';
                else            nx <= C; end if;
    end case;
  end process;
end architecture behavioral;
