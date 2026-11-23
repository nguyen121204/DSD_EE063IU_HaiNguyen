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

-- ================= design: c09_alu4 =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity arith4 is  -- adder / subtractor block
  port (a, b : in std_logic_vector(3 downto 0); sub : in std_logic;
        r    : out std_logic_vector(3 downto 0); c : out std_logic);
end entity;
architecture dataflow of arith4 is
  signal t : unsigned(4 downto 0);
begin
  t <= ('0' & unsigned(a)) + ('0' & unsigned(b)) when sub = '0' else
       ('0' & unsigned(a)) + ('0' & unsigned(not b)) + 1;
  r <= std_logic_vector(t(3 downto 0));
  c <= t(4);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity logic4 is                        -- logic unit block
  port (a, b : in std_logic_vector(3 downto 0);
        sel  : in std_logic_vector(1 downto 0);
        r    : out std_logic_vector(3 downto 0));
end entity;
architecture dataflow of logic4 is
begin
  with sel select
    r <= a and b when "00", a or b when "01",
         a xor b when "10", not a  when others;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity shift4 is                        -- shifter block (1 bit)
  port (a : in std_logic_vector(3 downto 0); right : in std_logic;
        r : out std_logic_vector(3 downto 0); c : out std_logic);
end entity;
architecture dataflow of shift4 is
begin
  r <= '0' & a(3 downto 1) when right = '1' else a(2 downto 0) & '0';
  c <= a(0) when right = '1' else a(3);
end architecture;

library ieee;
use ieee.std_logic_1164.all;
entity outsel is  -- result select + zero flag
  port (ar, lr, sr : in std_logic_vector(3 downto 0);
        ac, sc : in std_logic;
        sel : in std_logic_vector(1 downto 0);
        y   : out std_logic_vector(3 downto 0);
        carry, zero : out std_logic);
end entity;
architecture dataflow of outsel is
  signal yi : std_logic_vector(3 downto 0);
begin
  with sel select yi <= ar when "00", sr when "11", lr when others;
  with sel select
    carry <= ac when "00", sc when "11", '0' when others;
  y <= yi;
  zero <= '1' when yi = "0000" else '0';
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity alu4 is                          -- 4-bit ALU, 8 operations
  port (a, b      : in  std_logic_vector(3 downto 0);
        op        : in  std_logic_vector(2 downto 0);
        y         : out std_logic_vector(3 downto 0);
        carry, zero : out std_logic);
end entity alu4;
-- op: 000 a+b  001 a-b  010 and  011 or  100 xor  101 not a
--     110 shl a  111 shr a
architecture structural of alu4 is      -- 4 blocks wired together
  signal ar, lr, sr : std_logic_vector(3 downto 0);
  signal ac, sc     : std_logic;
begin
  u1: entity work.arith4 port map (a, b, op(0), ar, ac);
  u2: entity work.logic4 port map (a, b, op(2) & op(0), lr);
  u3: entity work.shift4 port map (a, op(0), sr, sc);
  u4: entity work.outsel port map (ar, lr, sr, ac, sc, op(2 downto 1),
                                   y, carry, zero);
end architecture structural;
architecture dataflow of alu4 is
  signal sum, dif : unsigned(4 downto 0);
  signal yi : std_logic_vector(3 downto 0);
begin
  sum <= ('0' & unsigned(a)) + ('0' & unsigned(b));
  dif <= ('0' & unsigned(a)) + ('0' & unsigned(not b)) + 1;
  with op select
    yi <= std_logic_vector(sum(3 downto 0)) when "000",
          std_logic_vector(dif(3 downto 0)) when "001",
          a and b when "010",  a or b when "011",
          a xor b when "100",  not a  when "101",
          a(2 downto 0) & '0' when "110",
          '0' & a(3 downto 1) when others;
  with op select
    carry <= sum(4) when "000", dif(4) when "001",
             a(3)   when "110", a(0)   when "111", '0' when others;
  y    <= yi;
  zero <= '1' when yi = "0000" else '0';
end architecture dataflow;
architecture behavioral of alu4 is
begin
  process (all)
    variable t : unsigned(4 downto 0);
    variable r : std_logic_vector(3 downto 0);
  begin
    carry <= '0';
    case op is
      when "000" => t := ('0' & unsigned(a)) + unsigned(b);
                    r := std_logic_vector(t(3 downto 0));
                    carry <= t(4);
      when "001" => t := ('0' & unsigned(a)) + unsigned(not b) + 1;
                    r := std_logic_vector(t(3 downto 0));
                    carry <= t(4);
      when "010" => r := a and b;
      when "011" => r := a or b;
      when "100" => r := a xor b;
      when "101" => r := not a;
      when "110" => r := a(2 downto 0) & '0';  carry <= a(3);
      when others => r := '0' & a(3 downto 1); carry <= a(0);
    end case;
    y <= r;
    if r = "0000" then zero <= '1'; else zero <= '0'; end if;
  end process;
end architecture behavioral;
