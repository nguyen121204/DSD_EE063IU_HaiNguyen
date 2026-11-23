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

-- ================= design: c05_prienc8 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity prienc8 is  -- 8:3 priority encoder, d(7) highest
  port (d     : in  std_logic_vector(7 downto 0);
        y     : out std_logic_vector(2 downto 0);
        valid : out std_logic);
end entity prienc8;
architecture structural of prienc8 is
  signal n2, n4, n5, n6 : std_logic;            -- inverted inputs
  signal t1, t2, t3, t4, t5, v1, v2 : std_logic;
begin
  i2: entity work.inv port map (d(2), n2);
  i4: entity work.inv port map (d(4), n4);
  i5: entity work.inv port map (d(5), n5);
  i6: entity work.inv port map (d(6), n6);
  -- y2 = d7 + d6 + d5 + d4
  o2: entity work.or4  port map (d(7), d(6), d(5), d(4), y(2));
  -- y1 = d7 + d6 + d5'd4'd3 + d5'd4'd2
  a1: entity work.and3 port map (n5, n4, d(3), t1);
  a2: entity work.and3 port map (n5, n4, d(2), t2);
  o1: entity work.or4  port map (d(7), d(6), t1, t2, y(1));
  -- y0 = d7 + d6'd5 + d6'd4'd3 + d6'd4'd2'd1
  a3: entity work.and2 port map (n6, d(5), t3);
  a4: entity work.and3 port map (n6, n4, d(3), t4);
  a5: entity work.and4 port map (n6, n4, n2, d(1), t5);
  o0: entity work.or4  port map (d(7), t3, t4, t5, y(0));
  -- valid = any input is 1
  ov: entity work.or8  port map (d, valid);
end architecture structural;
architecture dataflow of prienc8 is
begin
  y <= "111" when d(7) = '1' else
       "110" when d(6) = '1' else
       "101" when d(5) = '1' else
       "100" when d(4) = '1' else
       "011" when d(3) = '1' else
       "010" when d(2) = '1' else
       "001" when d(1) = '1' else
       "000";
  valid <= '1' when d /= "00000000" else '0';
end architecture dataflow;
architecture behavioral of prienc8 is
begin
  process (all)
  begin
    y <= "000";  valid <= '0';          -- defaults
    for i in 0 to 7 loop                -- later (higher) i wins
      if d(i) = '1' then
        y <= std_logic_vector(to_unsigned(i, 3));
        valid <= '1';
      end if;
    end loop;
  end process;
end architecture behavioral;
