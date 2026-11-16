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

-- ================= Problem B5: 4-bit LFSR with Load and Enable =================
library ieee;
use ieee.std_logic_1164.all;

entity lfsr4 is
  port (clk, rst, load, en : in  std_logic;
        d                  : in  std_logic_vector(3 downto 0);
        q                  : out std_logic_vector(3 downto 0));
end entity lfsr4;

architecture structural of lfsr4 is
  signal fb        : std_logic;
  signal m_en, dff_in : std_logic_vector(3 downto 0);
begin
  g_fb: entity work.xor2 port map (q(3), q(2), fb);

  -- Bit 0 (resets to 1)
  m0_en: entity work.mux21 port map (q(0), fb, en, m_en(0));
  m0_ld: entity work.mux21 port map (m_en(0), d(0), load, dff_in(0));
  ff0:   entity work.dffs  port map (dff_in(0), clk, rst, q(0));

  -- Bits 1..3 (reset to 0)
  gen_bits: for i in 1 to 3 generate
    mi_en: entity work.mux21 port map (q(i), q(i-1), en, m_en(i));
    mi_ld: entity work.mux21 port map (m_en(i), d(i), load, dff_in(i));
    ffi:   entity work.dffr  port map (dff_in(i), clk, rst, q(i));
  end generate;
end architecture structural;

architecture dataflow of lfsr4 is
  signal fb            : std_logic;
  signal q_reg, q_next : std_logic_vector(3 downto 0);
begin
  fb <= q_reg(3) xor q_reg(2);
  q_next <= d when load = '1' else
            (q_reg(2 downto 0) & fb) when en = '1' else
            q_reg;
  q <= q_reg;

  process (clk, rst)
  begin
    if rst = '1' then
      q_reg <= "0001";
    elsif rising_edge(clk) then
      q_reg <= q_next;
    end if;
  end process;
end architecture dataflow;

architecture behavioral of lfsr4 is
  signal q_reg : std_logic_vector(3 downto 0);
begin
  q <= q_reg;
  process (clk, rst)
  begin
    if rst = '1' then
      q_reg <= "0001";
    elsif rising_edge(clk) then
      if load = '1' then
        q_reg <= d;
      elsif en = '1' then
        q_reg <= q_reg(2 downto 0) & (q_reg(3) xor q_reg(2));
      end if;
    end if;
  end process;
end architecture behavioral;
