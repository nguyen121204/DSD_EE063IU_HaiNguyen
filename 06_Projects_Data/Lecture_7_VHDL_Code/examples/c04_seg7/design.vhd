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

-- ================= design: c04_seg7 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dec4to16 is                      -- one-hot decoder block
  port (a : in std_logic_vector(3 downto 0);
        d : out std_logic_vector(15 downto 0));
end entity;
architecture dataflow of dec4to16 is
begin
  d <= std_logic_vector(shift_left(to_unsigned(1, 16),
                                    to_integer(unsigned(a))));
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity seg7 is  -- BCD -> 7-segment (active high)
  port (bcd : in  std_logic_vector(3 downto 0);
        seg : out std_logic_vector(6 downto 0));  -- a b c d e f g
end entity seg7;
-- decoder + one OR per segment
architecture structural of seg7 is
  signal d : std_logic_vector(15 downto 0);
begin
  u0: entity work.dec4to16 port map (bcd, d);
  sa: entity work.orn generic map (8)
        port map (d(0) & d(2) & d(3) & d(5) &
                  d(6) & d(7) & d(8) & d(9), seg(6));
  sb: entity work.orn generic map (8)
        port map (d(0) & d(1) & d(2) & d(3) &
                  d(4) & d(7) & d(8) & d(9), seg(5));
  sc: entity work.orn generic map (9)
        port map (d(0) & d(1) & d(3) & d(4) & d(5) &
                  d(6) & d(7) & d(8) & d(9), seg(4));
  sd: entity work.orn generic map (7)
        port map (d(0) & d(2) & d(3) & d(5) &
                  d(6) & d(8) & d(9), seg(3));
  se: entity work.orn generic map (4)
        port map (d(0) & d(2) &
                  d(6) & d(8), seg(2));
  sf: entity work.orn generic map (6)
        port map (d(0) & d(4) & d(5) &
                  d(6) & d(8) & d(9), seg(1));
  sg: entity work.orn generic map (7)
        port map (d(2) & d(3) & d(4) & d(5) &
                  d(6) & d(8) & d(9), seg(0));
end architecture structural;
architecture dataflow of seg7 is
begin
  with bcd select            --   abcdefg
    seg <= "1111110" when "0000",
           "0110000" when "0001",
           "1101101" when "0010",
           "1111001" when "0011",
           "0110011" when "0100",
           "1011011" when "0101",
           "1011111" when "0110",
           "1110000" when "0111",
           "1111111" when "1000",
           "1111011" when "1001",
           "0000000" when others;   -- 10..15 blank
end architecture dataflow;
architecture behavioral of seg7 is
  type rom_t is array (0 to 15) of std_logic_vector(6 downto 0);
  constant TABLE : rom_t := (
    "1111110", "0110000", "1101101", "1111001", "0110011",
    "1011011", "1011111", "1110000", "1111111", "1111011",
    others => "0000000");
begin
  process (all)
  begin
    seg <= TABLE(to_integer(unsigned(bcd)));   -- table look-up
  end process;
end architecture behavioral;
