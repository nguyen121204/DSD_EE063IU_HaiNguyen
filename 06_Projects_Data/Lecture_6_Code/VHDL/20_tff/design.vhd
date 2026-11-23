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

-- ================= design: 20_tff =================
library ieee;
use ieee.std_logic_1164.all;
entity dlatch_nand is                      -- gated D latch (NAND)
  port (d, en : in std_logic; q, qn : out std_logic);
end entity;
architecture structural of dlatch_nand is
  signal d_n, s_n, r_n : std_logic;
begin
  g1: entity work.inv   port map (d, d_n);
  g2: entity work.nand2 port map (d, en, s_n);
  g3: entity work.nand2 port map (d_n, en, r_n);
  g4: entity work.nand2 port map (s_n, qn, q);
  g5: entity work.nand2 port map (r_n, q, qn);
end architecture;
library ieee;
use ieee.std_logic_1164.all;
entity dff is
  port (d, clk, rst : in  std_logic;
        q, qn       : out std_logic);
end entity dff;
architecture structural of dff is
  signal clk_n, rst_n, dm, em, ds, es, qm, qm_n : std_logic;
begin
  g1: entity work.inv port map (clk, clk_n);
  g2: entity work.inv port map (rst, rst_n);
  g3: entity work.and2 port map (d, rst_n, dm);      -- reset forces 0
  g4: entity work.or2  port map (clk_n, rst, em);    -- master: clk = 0
  g5: entity work.and2 port map (qm, rst_n, ds);
  g6: entity work.or2  port map (clk, rst, es);      -- slave: clk = 1
  master: entity work.dlatch_nand port map (dm, em, qm, qm_n);
  slave:  entity work.dlatch_nand port map (ds, es, q, qn);
end architecture structural;
library ieee;
use ieee.std_logic_1164.all;
entity tff is
  port (t, clk, rst : in  std_logic;
        q, qn       : out std_logic);
end entity tff;
architecture structural of tff is    -- D flip-flop + XOR (D = T xor Q)
  signal d : std_logic;
begin
  g1: entity work.xor2 port map (t, q, d);
  ff: entity work.dff(structural) port map (d, clk, rst, q, qn);
end architecture structural;
architecture dataflow of tff is
  signal qm : std_logic;
begin
  qm <= '0' when rst = '1' else qm when clk = '1' else t xor q;
  q  <= '0' when rst = '1' else q  when clk = '0' else qm;
  qn <= not q;
end architecture dataflow;
architecture behavioral of tff is
begin
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then
      if t = '1' then q <= not q; end if;
    end if;
  end process;
  qn <= not q;
end architecture behavioral;
