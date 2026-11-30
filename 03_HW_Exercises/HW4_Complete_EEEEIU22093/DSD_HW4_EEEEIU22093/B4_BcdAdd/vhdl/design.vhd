-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
-- gates_hw4.vhd : gate and flip-flop library for structural architectures
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;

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
entity nand4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of nand4 is begin y <= not (a and b and c and d); end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity;
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffr is
  port (d, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture rtl of dffr is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffs is
  port (d, clk, rst : in std_logic; q : out std_logic);
end entity;
architecture rtl of dffs is
begin
  process (clk, rst) begin
    if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if;
  end process;
end architecture;

-- ================= Problem B4: Hierarchical BCD Adder =================
library ieee;
use ieee.std_logic_1164.all;

entity fa_gate is
  port (a, b, ci : in  std_logic;
        s, co    : out std_logic);
end entity fa_gate;

architecture rtl of fa_gate is
  signal p, g, c1 : std_logic;
begin
  u1: entity work.xor2 port map (a, b, p);
  u2: entity work.xor2 port map (p, ci, s);
  u3: entity work.and2 port map (a, b, g);
  u4: entity work.and2 port map (p, ci, c1);
  u5: entity work.or2  port map (g, c1, co);
end architecture rtl;

library ieee;
use ieee.std_logic_1164.all;

entity rca4 is
  port (a, b : in  std_logic_vector(3 downto 0);
        ci   : in  std_logic;
        s    : out std_logic_vector(3 downto 0);
        co   : out std_logic);
end entity rca4;

architecture rtl of rca4 is
  signal c : std_logic_vector(4 downto 0);
begin
  c(0) <= ci;
  gen_fa: for i in 0 to 3 generate
    u_fa: entity work.fa_gate port map (a(i), b(i), c(i), s(i), c(i+1));
  end generate;
  co <= c(4);
end architecture rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcdadd is
  port (a, b : in  std_logic_vector(3 downto 0);
        cin  : in  std_logic;
        s    : out std_logic_vector(3 downto 0);
        cout : out std_logic);
end entity bcdadd;

architecture structural of bcdadd is
  signal z, corr_vec : std_logic_vector(3 downto 0);
  signal k, t1, t2, c, unused_co : std_logic;
begin
  add1: entity work.rca4 port map (a, b, cin, z, k);
  g_t1: entity work.and2 port map (z(3), z(2), t1);
  g_t2: entity work.and2 port map (z(3), z(1), t2);
  g_c:  entity work.or3  port map (k, t1, t2, c);
  cout <= c;
  corr_vec <= '0' & c & c & '0';
  add2: entity work.rca4 port map (z, corr_vec, '0', s, unused_co);
end architecture structural;

architecture dataflow of bcdadd is
  signal z, corr : unsigned(4 downto 0);
  signal c       : std_logic;
begin
  z    <= ('0' & unsigned(a)) + ('0' & unsigned(b)) + ("0000" & cin);
  c    <= '1' when (not is_x(std_logic_vector(z)) and z > 9) else '0';
  corr <= z + 6 when c = '1' else z;
  s    <= std_logic_vector(corr(3 downto 0));
  cout <= c;
end architecture dataflow;

architecture behavioral of bcdadd is
begin
  process (all)
    variable z : unsigned(4 downto 0);
  begin
    if is_x(a) or is_x(b) or is_x(cin) then
      s    <= (others => 'X');
      cout <= 'X';
    else
      z := ('0' & unsigned(a)) + ('0' & unsigned(b)) + ("0000" & cin);
      if z > 9 then
        z    := z + 6;
        cout <= '1';
      else
        cout <= '0';
      end if;
      s <= std_logic_vector(z(3 downto 0));
    end if;
  end process;
end architecture behavioral;
