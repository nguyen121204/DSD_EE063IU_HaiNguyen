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

-- ================= design: 06_rca4 =================
library ieee;
use ieee.std_logic_1164.all;
entity full_adder is                       -- building block
  port (a, b, cin : in std_logic; sum, cout : out std_logic);
end entity;
architecture dataflow of full_adder is
begin
  sum  <= a xor b xor cin;
  cout <= (a and b) or (b and cin) or (cin and a);
end architecture;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity rca4 is
  port (a, b : in  std_logic_vector(3 downto 0);
        cin  : in  std_logic;
        sum  : out std_logic_vector(3 downto 0);
        cout : out std_logic);
end entity rca4;
architecture structural of rca4 is
  signal c1, c2, c3 : std_logic;           -- internal carries
begin
  fa0: entity work.full_adder port map (a(0), b(0), cin, sum(0), c1);
  fa1: entity work.full_adder port map (a(1), b(1), c1,  sum(1), c2);
  fa2: entity work.full_adder port map (a(2), b(2), c2,  sum(2), c3);
  fa3: entity work.full_adder port map (a(3), b(3), c3,  sum(3), cout);
end architecture structural;
architecture dataflow of rca4 is
  signal s5 : unsigned(4 downto 0);        -- 5-bit result
begin
  s5   <= resize(unsigned(a), 5) + resize(unsigned(b), 5)
        + ("0000" & cin);
  sum  <= std_logic_vector(s5(3 downto 0));
  cout <= s5(4);
end architecture dataflow;
architecture behavioral of rca4 is
begin
  process (all)
    variable c : std_logic;
  begin
    c := cin;
    for i in 0 to 3 loop
      sum(i) <= a(i) xor b(i) xor c;
      c      := (a(i) and b(i)) or (b(i) and c) or (c and a(i));
    end loop;
    cout <= c;
  end process;
end architecture behavioral;
