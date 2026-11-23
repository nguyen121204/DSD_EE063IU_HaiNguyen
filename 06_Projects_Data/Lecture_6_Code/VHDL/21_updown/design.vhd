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

-- ================= design: 21_updown =================
library ieee;
use ieee.std_logic_1164.all;
entity tff1 is                      -- leaf cell: T flip-flop
  port (t, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture behavioral of tff1 is
begin
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then
      if t = '1' then q <= not q; end if;
    end if;
  end process;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity updown is
  port (clk, rst, en, up : in  std_logic;
        q                : out std_logic_vector(3 downto 0));
end entity updown;
architecture structural of updown is  -- 4 TFFs + toggle logic
  signal up_n, u1, u2, u3, d1, d2, d3, a1, a2, a3 : std_logic;
  signal b1, b2, b3, t1, t2, t3, e1, e2, e3       : std_logic;
  signal qn : std_logic_vector(3 downto 0);
begin
  n0: entity work.inv port map (up, up_n);
  n1: entity work.inv port map (q(0), qn(0));
  n2: entity work.inv port map (q(1), qn(1));
  n3: entity work.inv port map (q(2), qn(2));
  b0: entity work.buf1 port map (q(0), u1);  -- count-up
  g1: entity work.and2 port map (u1, q(1), u2);
  g2: entity work.and2 port map (u2, q(2), u3);
  b4: entity work.buf1 port map (qn(0), d1);  -- count-down
  g3: entity work.and2 port map (d1, qn(1), d2);
  g4: entity work.and2 port map (d2, qn(2), d3);
  g5: entity work.and2 port map (up, u1, a1);
  g6: entity work.and2 port map (up, u2, a2);
  g7: entity work.and2 port map (up, u3, a3);
  g8: entity work.and2 port map (up_n, d1, b1);
  g9: entity work.and2 port map (up_n, d2, b2);
  g10: entity work.and2 port map (up_n, d3, b3);
  o1: entity work.or2 port map (a1, b1, t1);
  o2: entity work.or2 port map (a2, b2, t2);
  o3: entity work.or2 port map (a3, b3, t3);
  e_1: entity work.and2 port map (en, t1, e1);
  e_2: entity work.and2 port map (en, t2, e2);
  e_3: entity work.and2 port map (en, t3, e3);
  f0: entity work.tff1 port map (en, clk, rst, q(0));
  f1: entity work.tff1 port map (e1, clk, rst, q(1));
  f2: entity work.tff1 port map (e2, clk, rst, q(2));
  f3: entity work.tff1 port map (e3, clk, rst, q(3));
end architecture structural;
architecture dataflow of updown is
  signal cnt, cnt_next : unsigned(3 downto 0);
begin
  cnt_next <= cnt     when en = '0' else
              cnt + 1 when up = '1' else
              cnt - 1;
  process (clk, rst)                  -- state register
  begin
    if rst = '1' then cnt <= (others => '0');
    elsif rising_edge(clk) then cnt <= cnt_next;
    end if;
  end process;
  q <= std_logic_vector(cnt);
end architecture dataflow;
architecture behavioral of updown is
  signal cnt : unsigned(3 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then cnt <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        if up = '1' then cnt <= cnt + 1;
        else             cnt <= cnt - 1;
        end if;
      end if;
    end if;
  end process;
  q <= std_logic_vector(cnt);
end architecture behavioral;
