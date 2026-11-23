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

-- ================= design: s05_modn =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity inc4 is                          -- +1 block
  port (a : in std_logic_vector(3 downto 0);
        y : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of inc4 is
begin
  y <= std_logic_vector(unsigned(a) + 1);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity eqk is                           -- compare with a constant
  generic (K : std_logic_vector(3 downto 0));
  port (a : in std_logic_vector(3 downto 0); y : out std_logic);
end entity;
architecture dataflow of eqk is
begin
  y <= '1' when a = K else '0';
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity mux2v is                         -- 4-bit 2:1 mux, s=1 -> b
  port (a, b : in std_logic_vector(3 downto 0); s : in std_logic;
        y : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of mux2v is
begin
  y <= b when s = '1' else a;
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity modn is  -- mod-N counter with load, 4 bits
  generic (N : positive range 2 to 16 := 10);
  port (clk, rst, en, load : in  std_logic;
        din                : in  std_logic_vector(3 downto 0);
        q                  : out std_logic_vector(3 downto 0);
        tc                 : out std_logic);   -- terminal count
end entity modn;
-- register + incrementer + compare
architecture structural of modn is
  constant LAST : std_logic_vector(3 downto 0)
                := std_logic_vector(to_unsigned(N-1, 4));
  signal qi, qp1, cnt_nx, nx1, nxt : std_logic_vector(3 downto 0);
  signal last_i : std_logic;
begin
  u1: entity work.inc4  port map (qi, qp1);
  u2: entity work.eqk   generic map (K => LAST) port map (qi, last_i);
  -- wrap
  m1: entity work.mux2v port map (qp1, "0000", last_i, cnt_nx);
  -- enable
  m2: entity work.mux2v port map (qi,  cnt_nx, en,     nx1);
  -- load
  m3: entity work.mux2v port map (nx1, din,    load,   nxt);
  bits: for i in 0 to 3 generate
    f: entity work.dffr port map (nxt(i), clk, rst, qi(i));
  end generate;
  q  <= qi;
  ga: entity work.and2 port map (last_i, en, tc);
end architecture structural;
architecture dataflow of modn is
  signal cnt, nxt : unsigned(3 downto 0);
begin
  nxt <= unsigned(din) when load = '1' else
         (others => '0') when en = '1' and cnt = N-1 else
         cnt + 1 when en = '1' else
         cnt;
  cnt <= (others => '0') when rst = '1' else
         nxt when rising_edge(clk);
  q   <= std_logic_vector(cnt);
  tc  <= '1' when cnt = N-1 and en = '1' else '0';
end architecture dataflow;
architecture behavioral of modn is
  signal cnt : integer range 0 to 15;   -- an integer counter
begin
  process (clk, rst)
  begin
    if rst = '1' then
      cnt <= 0;
    elsif rising_edge(clk) then
      if load = '1' then    cnt <= to_integer(unsigned(din));
      elsif en = '1' then
        if cnt = N-1 then cnt <= 0; else cnt <= cnt + 1; end if;
      end if;
    end if;
  end process;
  q  <= std_logic_vector(to_unsigned(cnt, 4));
  tc <= '1' when cnt = N-1 and en = '1' else '0';
end architecture behavioral;
