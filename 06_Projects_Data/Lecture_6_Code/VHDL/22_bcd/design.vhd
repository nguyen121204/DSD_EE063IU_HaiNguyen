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

-- ================= design: 22_bcd =================
library ieee;
use ieee.std_logic_1164.all;
entity dff1 is                      -- leaf cell: D flip-flop
  port (d, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture behavioral of dff1 is
begin
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= d;
    end if;
  end process;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity bcd is
  port (clk, rst : in  std_logic;
        q        : out std_logic_vector(3 downto 0);
        tc       : out std_logic);
end entity bcd;
architecture structural of bcd is  -- 4 DFFs + next-state gates
  signal d, qn : std_logic_vector(3 downto 0);
  signal w1, w2, w3, w4, w5 : std_logic;
begin
  n0: entity work.inv  port map (q(0), qn(0));
  n1: entity work.inv  port map (q(1), qn(1));
  n3: entity work.inv  port map (q(3), qn(3));
  b0: entity work.buf1 port map (qn(0), d(0));  -- D0 = Q0'
  a1: entity work.and3 port map (qn(3), qn(1), q(0), w1);
  a2: entity work.and2 port map (q(1), qn(0), w2);
  o1: entity work.or2  port map (w1, w2, d(1));
  a3: entity work.and2 port map (q(1), q(0), w3);
  x1: entity work.xor2 port map (q(2), w3, d(2));
  a4: entity work.and2 port map (q(3), qn(0), w4);
  a5: entity work.and3 port map (q(2), q(1), q(0), w5);
  o2: entity work.or2  port map (w4, w5, d(3));
  a6: entity work.and2 port map (q(3), q(0), tc);  -- q = 9
  f0: entity work.dff1 port map (d(0), clk, rst, q(0));
  f1: entity work.dff1 port map (d(1), clk, rst, q(1));
  f2: entity work.dff1 port map (d(2), clk, rst, q(2));
  f3: entity work.dff1 port map (d(3), clk, rst, q(3));
end architecture structural;
architecture dataflow of bcd is
  signal cnt, cnt_next : unsigned(3 downto 0);
begin
  cnt_next <= "0000" when cnt = 9 else cnt + 1;
  tc       <= '1' when cnt = 9 else '0';
  process (clk, rst)                  -- state register
  begin
    if rst = '1' then cnt <= "0000";
    elsif rising_edge(clk) then cnt <= cnt_next;
    end if;
  end process;
  q <= std_logic_vector(cnt);
end architecture dataflow;
architecture behavioral of bcd is
  signal cnt : unsigned(3 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then    cnt <= "0000";
    elsif rising_edge(clk) then
      if cnt = 9 then    cnt <= "0000";
      else               cnt <= cnt + 1;
      end if;
    end if;
  end process;
  q  <= std_logic_vector(cnt);
  tc <= '1' when cnt = 9 else '0';
end architecture behavioral;
