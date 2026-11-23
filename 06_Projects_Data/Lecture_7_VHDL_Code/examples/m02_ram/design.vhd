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

-- ================= design: m02_ram =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity dec3to8e is                      -- decoder with enable
  port (a : in std_logic_vector(2 downto 0); en : in std_logic;
        d : out std_logic_vector(7 downto 0));
end entity;
architecture dataflow of dec3to8e is
begin
  d <= std_logic_vector(shift_left(to_unsigned(1, 8),
                                    to_integer(unsigned(a))))
       when en = '1' else (others => '0');
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity word4 is                         -- one 4-bit memory word
  port (clk, ld : in std_logic; d : in std_logic_vector(3 downto 0);
        q : out std_logic_vector(3 downto 0));
end entity;
architecture behavioral of word4 is
  signal r : std_logic_vector(3 downto 0) := "0000";
begin
  process (clk) begin
    if rising_edge(clk) then
      if ld = '1' then r <= d; end if;
    end if;
  end process;
  q <= r;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity rdmux is  -- read multiplexer (8 words)
  port (words : in std_logic_vector(31 downto 0);
        a : in std_logic_vector(2 downto 0);
        y : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of rdmux is
  signal k : natural range 0 to 7;
begin
  k <= to_integer(unsigned(a));
  y <= words(4*k + 3 downto 4*k);
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity ram8x4 is  -- 8 x 4 RAM: sync write, async read
  port (clk, we : in  std_logic;
        addr    : in  std_logic_vector(2 downto 0);
        din     : in  std_logic_vector(3 downto 0);
        dout    : out std_logic_vector(3 downto 0));
end entity ram8x4;
-- decoder + 8 words + read mux
architecture structural of ram8x4 is
  signal ld    : std_logic_vector(7 downto 0);
  -- word i = bits 4i+3..4i
  signal words : std_logic_vector(31 downto 0);
begin
  u0: entity work.dec3to8e port map (addr, we, ld);
  w:  for i in 0 to 7 generate
    r: entity work.word4
          port map (clk, ld(i), din, words(4*i+3 downto 4*i));
  end generate;
  u1: entity work.rdmux port map (words, addr, dout);
end architecture structural;
architecture dataflow of ram8x4 is
  type mem_t is array (0 to 7) of std_logic_vector(3 downto 0);
  signal mem : mem_t := (others => "0000");
begin
  mem(to_integer(unsigned(addr))) <= din
      when rising_edge(clk) and we = '1';
  dout <= mem(to_integer(unsigned(addr)));
end architecture dataflow;
architecture behavioral of ram8x4 is
  type mem_t is array (0 to 7) of std_logic_vector(3 downto 0);
  signal mem : mem_t := (others => "0000");
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        mem(to_integer(unsigned(addr))) <= din;   -- write
      end if;
    end if;
  end process;
  dout <= mem(to_integer(unsigned(addr)));  -- read (asynchronous)
end architecture behavioral;
