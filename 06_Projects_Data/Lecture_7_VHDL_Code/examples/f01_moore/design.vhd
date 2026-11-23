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

-- ================= design: f01_moore =================
library ieee;
use ieee.std_logic_1164.all;
entity moore1011 is  -- Moore detector for "1011" (overlap)
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);   -- 1 while in state S1011
end entity moore1011;
-- encoding q2 q1 q0:  S0=000  S1=001  S10=010  S101=011  S1011=100
-- gates from the K-maps + 3 DFFs
architecture structural of moore1011 is
  signal q, n : std_logic_vector(2 downto 0);
  signal xn, q0n, t1, t2, t3, t4 : std_logic;
begin
  i1: entity work.inv  port map (x, xn);
  i2: entity work.inv  port map (q(0), q0n);
  -- n2 = q1 q0 x
  a1: entity work.and3 port map (q(1), q(0), x, n(2));
  -- n1 = x'(q0 + q2) + x q1 q0'
  o1: entity work.or2  port map (q(0), q(2), t1);
  a2: entity work.and2 port map (xn, t1, t2);
  a3: entity work.and3 port map (x, q(1), q0n, t3);
  o2: entity work.or2  port map (t2, t3, n(1));
  -- n0 = x (q1 q0)'
  g1: entity work.nand2 port map (q(1), q(0), t4);
  a4: entity work.and2 port map (x, t4, n(0));
  ff: for i in 0 to 2 generate          -- state register
    f: entity work.dffr port map (n(i), clk, rst, q(i));
  end generate;
  z <= q(2);  -- Moore: output from state only
end architecture structural;
-- state table as with-select
architecture dataflow of moore1011 is
  signal st, nx : std_logic_vector(2 downto 0);
begin
  with st & x select
    nx <= "000" when "0000",  "001" when "0001",   -- S0
          "010" when "0010",  "001" when "0011",   -- S1
          "000" when "0100",  "011" when "0101",   -- S10
          "010" when "0110",  "100" when "0111",   -- S101
          "010" when "1000",  "001" when "1001",   -- S1011
          "000" when others;
  st <= "000" when rst = '1' else nx when rising_edge(clk);
  z  <= '1' when st = "100" else '0';
end architecture dataflow;
-- enumerated type, 2 processes
architecture behavioral of moore1011 is
  type state_t is (S0, S1, S10, S101, S1011);
  signal st, nx : state_t;
begin
  reg: process (clk, rst)               -- state register
  begin
    if rst = '1' then st <= S0;
    elsif rising_edge(clk) then st <= nx;
    end if;
  end process;
  comb: process (all)                   -- next state + output
  begin
    z <= '0';
    case st is
      when S0    => if x = '1' then nx <= S1;   
                    else nx <= S0;   end if;
      when S1    => if x = '1' then nx <= S1;   
                    else nx <= S10;  end if;
      when S10   => if x = '1' then nx <= S101; 
                    else nx <= S0;   end if;
      when S101  => if x = '1' then nx <= S1011;
                    else nx <= S10;  end if;
      when S1011 => z <= '1';
                    if x = '1' then nx <= S1;   
                    else nx <= S10;  end if;
    end case;
  end process;
end architecture behavioral;
