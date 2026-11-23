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

-- ================= design: s04_ushift =================
library ieee;
use ieee.std_logic_1164.all;
entity mux41 is                         -- 1-bit 4:1 mux block
  port (i0, i1, i2, i3 : in std_logic;
        s : in std_logic_vector(1 downto 0);
        y : out std_logic);
end entity;
architecture dataflow of mux41 is
begin
  with s select
    y <= i0 when "00", i1 when "01", i2 when "10", i3 when others;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
entity ushift4 is  -- 4-bit universal shift register
  port (d          : in  std_logic_vector(3 downto 0);
        mode       : in  std_logic_vector(1 downto 0);
        sr_in, sl_in : in std_logic;    -- serial inputs
        clk, rst   : in  std_logic;
        q          : out std_logic_vector(3 downto 0));
end entity ushift4;
-- mode: 00 hold  01 shift right  10 shift left  11 parallel load
architecture structural of ushift4 is   -- per bit: 4:1 MUX + DFF
  signal qi, dn : std_logic_vector(3 downto 0);
  -- right / left neighbour
  signal r, l   : std_logic_vector(3 downto 0);
begin
  r <= sr_in & qi(3 downto 1);  -- value coming from the left
  l <= qi(2 downto 0) & sl_in;  -- value coming from the right
  bits: for i in 0 to 3 generate
    m: entity work.mux41
          port map (qi(i), r(i), l(i), d(i), mode, dn(i));
    f: entity work.dffr  port map (dn(i), clk, rst, qi(i));
  end generate;
  q <= qi;
end architecture structural;
architecture dataflow of ushift4 is
  signal qi, nxt : std_logic_vector(3 downto 0);
begin
  with mode select
    nxt <= qi                    when "00",
           sr_in & qi(3 downto 1) when "01",
           qi(2 downto 0) & sl_in when "10",
           d                     when others;
  qi <= "0000" when rst = '1' else nxt when rising_edge(clk);
  q  <= qi;
end architecture dataflow;
architecture behavioral of ushift4 is
  signal qi : std_logic_vector(3 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then
      qi <= "0000";
    elsif rising_edge(clk) then
      case mode is
        when "01"   => qi <= sr_in & qi(3 downto 1);   -- right
        when "10"   => qi <= qi(2 downto 0) & sl_in;   -- left
        when "11"   => qi <= d;                        -- load
        when others => null;                           -- hold
      end case;
    end if;
  end process;
  q <= qi;
end architecture behavioral;
