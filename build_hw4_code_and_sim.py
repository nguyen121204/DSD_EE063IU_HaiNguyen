import os
import subprocess
import shutil

BASE_DIR = r"C:\THIS PC\My PC\DSD\DSD_HW4_EEEEIU22093"
IVERILOG = r"C:\iverilog\bin\iverilog.exe"
VVP = r"C:\iverilog\bin\vvp.exe"
GHDL = r"C:\Users\haing\AppData\Local\Microsoft\WinGet\Packages\ghdl.ghdl.ucrt64.mcode_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\ghdl.exe"

os.makedirs(BASE_DIR, exist_ok=True)

HEADER_V = """`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
"""

HEADER_VHD = """-- Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
"""

GATES_HW4_VHD = """-- gates_hw4.vhd : gate and flip-flop library for structural architectures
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
"""

CELLS_HW4_V = """// cells_hw4.v : leaf flip-flops allowed in structural models
module dff_r (input wire d, clk, rst, output reg q);
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule

module dff_s (input wire d, clk, rst, output reg q);
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b1; else q <= d;
endmodule
"""

PROBLEMS = {}

# ==============================================================================
# PART A: 1-bit Full Subtractor
# ==============================================================================
PROBLEMS["PartA_FullSubtractor"] = {
    "v_design": HEADER_V + """// W0 - 1-bit full subtractor: A - B - Bin -> Diff, Bout

module full_sub_str (input wire a, b, bin, output wire diff, bout);
  wire d1, na, nd1, b1, b2;
  xor g1 (d1, a, b);
  not g2 (na, a);
  and g3 (b1, na, b);
  xor g4 (diff, d1, bin);
  not g5 (nd1, d1);
  and g6 (b2, nd1, bin);
  or  g7 (bout, b1, b2);
endmodule

module full_sub_df (input wire a, b, bin, output wire diff, bout);
  assign diff = a ^ b ^ bin;
  assign bout = (~a & b) | (~(a ^ b) & bin);
endmodule

module full_sub_beh (input wire a, b, bin, output reg diff, bout);
  always @(*) begin
    case ({a, b, bin})
      3'b000: {bout, diff} = 2'b00;
      3'b001: {bout, diff} = 2'b11;
      3'b010: {bout, diff} = 2'b11;
      3'b011: {bout, diff} = 2'b10;
      3'b100: {bout, diff} = 2'b01;
      3'b101: {bout, diff} = 2'b00;
      3'b110: {bout, diff} = 2'b00;
      default: {bout, diff} = 2'b11;
    endcase
  end
endmodule
""",
    "v_design_broken": HEADER_V + """// W0 - 1-bit full subtractor (BROKEN: OR gate g7 changed to AND)

module full_sub_str (input wire a, b, bin, output wire diff, bout);
  wire d1, na, nd1, b1, b2;
  xor g1 (d1, a, b);
  not g2 (na, a);
  and g3 (b1, na, b);
  xor g4 (diff, d1, bin);
  not g5 (nd1, d1);
  and g6 (b2, nd1, bin);
  and g7 (bout, b1, b2); // INTENTIONAL BUG: OR -> AND
endmodule

module full_sub_df (input wire a, b, bin, output wire diff, bout);
  assign diff = a ^ b ^ bin;
  assign bout = (~a & b) | (~(a ^ b) & bin);
endmodule

module full_sub_beh (input wire a, b, bin, output reg diff, bout);
  always @(*) begin
    case ({a, b, bin})
      3'b000: {bout, diff} = 2'b00;
      3'b001: {bout, diff} = 2'b11;
      3'b010: {bout, diff} = 2'b11;
      3'b011: {bout, diff} = 2'b10;
      3'b100: {bout, diff} = 2'b01;
      3'b101: {bout, diff} = 2'b00;
      3'b110: {bout, diff} = 2'b00;
      default: {bout, diff} = 2'b11;
    endcase
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  a, b, bin;
  wire d_str, d_df, d_beh, bo_str, bo_df, bo_beh;
  reg  [1:0] e;
  integer n, errors = 0;

  full_sub_str u1 (a, b, bin, d_str, bo_str);
  full_sub_df  u2 (a, b, bin, d_df,  bo_df);
  full_sub_beh u3 (a, b, bin, d_beh, bo_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P0_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" a b bin | diff(s d b) bout(s d b)");
    for (n = 0; n < 8; n = n + 1) begin
      {a, b, bin} = n[2:0];
      #10;
      e = {1'b0, a} - {1'b0, b} - {1'b0, bin};
      if ({bo_str, d_str} === e && {bo_df, d_df} === e && {bo_beh, d_beh} === e)
        $display(" %b %b  %b  |    %b%b%b        %b%b%b      PASS", a, b, bin,
                 d_str, d_df, d_beh, bo_str, bo_df, bo_beh);
      else begin
        $display(" %b %b  %b  |    %b%b%b        %b%b%b      FAIL (expected diff=%b bout=%b)",
                 a, b, bin, d_str, d_df, d_beh, bo_str, bo_df, bo_beh, e[0], e[1]);
        errors = errors + 1;
      end
    end
    $display("checked 8 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= W0: 1-bit full subtractor =================
library ieee;
use ieee.std_logic_1164.all;

entity full_sub is
  port (a, b, bin  : in  std_logic;
        diff, bout : out std_logic);
end entity full_sub;

architecture structural of full_sub is
  signal d1, na, nd1, b1, b2 : std_logic;
begin
  g1: entity work.xor2 port map (a, b, d1);
  g2: entity work.inv  port map (a, na);
  g3: entity work.and2 port map (na, b, b1);
  g4: entity work.xor2 port map (d1, bin, diff);
  g5: entity work.inv  port map (d1, nd1);
  g6: entity work.and2 port map (nd1, bin, b2);
  g7: entity work.or2  port map (b1, b2, bout);
end architecture structural;

architecture dataflow of full_sub is
begin
  diff <= a xor b xor bin;
  bout <= ((not a) and b) or ((not (a xor b)) and bin);
end architecture dataflow;

architecture behavioral of full_sub is
begin
  process (all)
    variable v : std_logic_vector(2 downto 0);
  begin
    v := a & b & bin;
    case v is
      when "000"  => bout <= '0'; diff <= '0';
      when "001"  => bout <= '1'; diff <= '1';
      when "010"  => bout <= '1'; diff <= '1';
      when "011"  => bout <= '1'; diff <= '0';
      when "100"  => bout <= '0'; diff <= '1';
      when "101"  => bout <= '0'; diff <= '0';
      when "110"  => bout <= '0'; diff <= '0';
      when others => bout <= '1'; diff <= '1';
    end case;
  end process;
end architecture behavioral;
""",
    "vhd_design_broken": HEADER_VHD + GATES_HW4_VHD + """
-- ================= W0: 1-bit full subtractor (BROKEN: or2 -> and2) =================
library ieee;
use ieee.std_logic_1164.all;

entity full_sub is
  port (a, b, bin  : in  std_logic;
        diff, bout : out std_logic);
end entity full_sub;

architecture structural of full_sub is
  signal d1, na, nd1, b1, b2 : std_logic;
begin
  g1: entity work.xor2 port map (a, b, d1);
  g2: entity work.inv  port map (a, na);
  g3: entity work.and2 port map (na, b, b1);
  g4: entity work.xor2 port map (d1, bin, diff);
  g5: entity work.inv  port map (d1, nd1);
  g6: entity work.and2 port map (nd1, bin, b2);
  g7: entity work.and2 port map (b1, b2, bout); -- INTENTIONAL BUG: or2 -> and2
end architecture structural;

architecture dataflow of full_sub is
begin
  diff <= a xor b xor bin;
  bout <= ((not a) and b) or ((not (a xor b)) and bin);
end architecture dataflow;

architecture behavioral of full_sub is
begin
  process (all)
    variable v : std_logic_vector(2 downto 0);
  begin
    v := a & b & bin;
    case v is
      when "000"  => bout <= '0'; diff <= '0';
      when "001"  => bout <= '1'; diff <= '1';
      when "010"  => bout <= '1'; diff <= '1';
      when "011"  => bout <= '1'; diff <= '0';
      when "100"  => bout <= '0'; diff <= '1';
      when "101"  => bout <= '0'; diff <= '0';
      when "110"  => bout <= '0'; diff <= '0';
      when others => bout <= '1'; diff <= '1';
    end case;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a, b, bin : std_logic;
  signal d_str, d_df, d_beh, bo_str, bo_df, bo_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.full_sub(structural) port map (a, b, bin, d_str, bo_str);
  u2: entity work.full_sub(dataflow)   port map (a, b, bin, d_df,  bo_df);
  u3: entity work.full_sub(behavioral) port map (a, b, bin, d_beh, bo_beh);

  stim: process
    variable v   : std_logic_vector(2 downto 0);
    variable r   : integer;
    variable e_d, e_b : std_logic;
    variable ok  : boolean;
    variable err : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P0_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "a b bin    diff(str df beh)  bout(str df beh)" & LF);
    for n in 0 to 7 loop
      v := std_logic_vector(to_unsigned(n, 3));
      a <= v(2);  b <= v(1);  bin <= v(0);
      wait for 10 ns;
      r := to_integer(unsigned(v(2 downto 2))) - to_integer(unsigned(v(1 downto 1)))
           - to_integer(unsigned(v(0 downto 0)));
      if r < 0 then e_b := '1'; r := r + 2; else e_b := '0'; end if;
      if r = 1 then e_d := '1'; else e_d := '0'; end if;
      ok := d_str = e_d and d_df = e_d and d_beh = e_d
            and bo_str = e_b and bo_df = e_b and bo_beh = e_b;
      write(output, "abc = " & to_string(v) & "  diff = " & to_string(d_str) & to_string(d_df)
            & to_string(d_beh) & "  bout = " & to_string(bo_str) & to_string(bo_df)
            & to_string(bo_beh) & "  " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B1: 4-bit Prime-Number Detector (prime4)
# ==============================================================================
PROBLEMS["B1_Prime4"] = {
    "v_design": HEADER_V + """// Problem B1 - 4-bit Prime-Number Detector (2, 3, 5, 7, 11, 13)
// Minimal SOP: p = n3'n2'n1 + n3'n1n0 + n2n1'n0 + n2'n1n0

module prime4_str (input wire [3:0] n, output wire p);
  wire n3_n, n2_n, n1_n;
  wire t0, t1, t2, t3;

  not g_inv3 (n3_n, n[3]);
  not g_inv2 (n2_n, n[2]);
  not g_inv1 (n1_n, n[1]);

  and g_a0 (t0, n3_n, n2_n, n[1]);
  and g_a1 (t1, n3_n, n[1], n[0]);
  and g_a2 (t2, n[2], n1_n, n[0]);
  and g_a3 (t3, n2_n, n[1], n[0]);

  or  g_or (p, t0, t1, t2, t3);
endmodule

module prime4_df (input wire [3:0] n, output wire p);
  assign p = (~n[3] & ~n[2] &  n[1])
           | (~n[3] &  n[1] &  n[0])
           | ( n[2] & ~n[1] &  n[0])
           | (~n[2] &  n[1] &  n[0]);
endmodule

module prime4_beh (input wire [3:0] n, output reg p);
  always @(*) begin
    case (n)
      4'd2, 4'd3, 4'd5, 4'd7, 4'd11, 4'd13: p = 1'b1;
      default: p = 1'b0;
    endcase
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  [3:0] n;
  wire p_str, p_df, p_beh;
  integer i, d, errors = 0;
  reg exp_p;

  prime4_str u1 (n, p_str);
  prime4_df  u2 (n, p_df);
  prime4_beh u3 (n, p_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P1_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" dec  bin  | exp | str df beh | status");
    for (i = 0; i < 16; i = i + 1) begin
      n = i[3:0];
      #10;
      if (i < 2) begin
        exp_p = 1'b0;
      end else begin
        exp_p = 1'b1;
        for (d = 2; d < i; d = d + 1) begin
          if ((i % d) == 0) exp_p = 1'b0;
        end
      end

      if (p_str === exp_p && p_df === exp_p && p_beh === exp_p)
        $display(" %2d  %b |  %b  |  %b  %b   %b  | PASS", i, n, exp_p, p_str, p_df, p_beh);
      else begin
        $display(" %2d  %b |  %b  |  %b  %b   %b  | FAIL", i, n, exp_p, p_str, p_df, p_beh);
        errors = errors + 1;
      end
    end
    $display("checked 16 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= Problem B1: 4-bit Prime-Number Detector =================
library ieee;
use ieee.std_logic_1164.all;

entity prime4 is
  port (n : in  std_logic_vector(3 downto 0);
        p : out std_logic);
end entity prime4;

architecture structural of prime4 is
  signal n3_n, n2_n, n1_n : std_logic;
  signal t0, t1, t2, t3   : std_logic;
begin
  g_inv3: entity work.inv  port map (n(3), n3_n);
  g_inv2: entity work.inv  port map (n(2), n2_n);
  g_inv1: entity work.inv  port map (n(1), n1_n);

  g_a0: entity work.and3 port map (n3_n, n2_n, n(1), t0);
  g_a1: entity work.and3 port map (n3_n, n(1), n(0), t1);
  g_a2: entity work.and3 port map (n(2), n1_n, n(0), t2);
  g_a3: entity work.and3 port map (n2_n, n(1), n(0), t3);

  g_or: entity work.or4  port map (t0, t1, t2, t3, p);
end architecture structural;

architecture dataflow of prime4 is
begin
  p <= ((not n(3)) and (not n(2)) and n(1))
    or ((not n(3)) and n(1) and n(0))
    or (n(2) and (not n(1)) and n(0))
    or ((not n(2)) and n(1) and n(0));
end architecture dataflow;

architecture behavioral of prime4 is
begin
  process (all)
  begin
    case n is
      when "0010" | "0011" | "0101" | "0111" | "1011" | "1101" => p <= '1';
      when others => p <= '0';
    end case;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal n : std_logic_vector(3 downto 0);
  signal p_str, p_df, p_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.prime4(structural) port map (n, p_str);
  u2: entity work.prime4(dataflow)   port map (n, p_df);
  u3: entity work.prime4(behavioral) port map (n, p_beh);

  stim: process
    variable is_p  : boolean;
    variable exp_p : std_logic;
    variable ok    : boolean;
    variable err   : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P1_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "n    bin   exp | str df beh | status" & LF);
    for i in 0 to 15 loop
      n <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      if i < 2 then
        is_p := false;
      else
        is_p := true;
        for d in 2 to i - 1 loop
          if (i mod d) = 0 then is_p := false; end if;
        end loop;
      end if;
      if is_p then exp_p := '1'; else exp_p := '0'; end if;
      ok := (p_str = exp_p) and (p_df = exp_p) and (p_beh = exp_p);
      write(output, integer'image(i) & "   " & to_string(n) & "   " & to_string(exp_p)
            & "  |  " & to_string(p_str) & "  " & to_string(p_df) & "  " & to_string(p_beh)
            & "  | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 16 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B2: 3-to-8 Decoder with Enables, 74HC138 (dec138)
# ==============================================================================
PROBLEMS["B2_Dec138"] = {
    "v_design": HEADER_V + """// Problem B2 - 3-to-8 Decoder with Enables (74HC138)

module dec138_str (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output wire [7:0] y_n);
  wire g2a, g2b, en;
  wire a2_n, a1_n, a0_n;

  not g_inv_2a (g2a, g2a_n);
  not g_inv_2b (g2b, g2b_n);
  and g_en     (en, g1, g2a, g2b);

  not g_inv_a2 (a2_n, a[2]);
  not g_inv_a1 (a1_n, a[1]);
  not g_inv_a0 (a0_n, a[0]);

  nand g_y0 (y_n[0], en, a2_n, a1_n, a0_n);
  nand g_y1 (y_n[1], en, a2_n, a1_n, a[0]);
  nand g_y2 (y_n[2], en, a2_n, a[1], a0_n);
  nand g_y3 (y_n[3], en, a2_n, a[1], a[0]);
  nand g_y4 (y_n[4], en, a[2], a1_n, a0_n);
  nand g_y5 (y_n[5], en, a[2], a1_n, a[0]);
  nand g_y6 (y_n[6], en, a[2], a[1], a0_n);
  nand g_y7 (y_n[7], en, a[2], a[1], a[0]);
endmodule

module dec138_df (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output wire [7:0] y_n);
  wire en = g1 & ~g2a_n & ~g2b_n;
  assign y_n = en ? ~(8'b1 << a) : 8'hFF;
endmodule

module dec138_beh (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output reg [7:0] y_n);
  always @(*) begin
    y_n = 8'hFF;
    if (g1 && !g2a_n && !g2b_n)
      y_n[a] = 1'b0;
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  [2:0] a;
  reg        g1, g2a_n, g2b_n;
  wire [7:0] y_str, y_df, y_beh;
  reg  [7:0] exp_y;
  integer k, b, errors = 0;
  reg en;

  dec138_str u1 (a, g1, g2a_n, g2b_n, y_str);
  dec138_df  u2 (a, g1, g2a_n, g2b_n, y_df);
  dec138_beh u3 (a, g1, g2a_n, g2b_n, y_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P2_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" g1 g2a g2b  a  |  exp_y   |  y_str    y_df     y_beh   | status");
    for (k = 0; k < 64; k = k + 1) begin
      {g1, g2a_n, g2b_n, a} = k[5:0];
      #10;
      en = g1 & ~g2a_n & ~g2b_n;
      for (b = 0; b < 8; b = b + 1) begin
        exp_y[b] = ~(en && (a == b[2:0]));
      end
      if (y_str === exp_y && y_df === exp_y && y_beh === exp_y) begin
        if (en || k == 0 || k == 8 || k == 16 || k == 40 || k == 48)
          $display("  %b  %b   %b  %b | %b | %b %b %b | PASS",
                   g1, g2a_n, g2b_n, a, exp_y, y_str, y_df, y_beh);
      end else begin
        $display("  %b  %b   %b  %b | %b | %b %b %b | FAIL",
                 g1, g2a_n, g2b_n, a, exp_y, y_str, y_df, y_beh);
        errors = errors + 1;
      end
    end
    $display("checked 64 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= Problem B2: 74HC138 3-to-8 Decoder =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dec138 is
  port (a            : in  std_logic_vector(2 downto 0);
        g1, g2a_n, g2b_n : in  std_logic;
        y_n          : out std_logic_vector(7 downto 0));
end entity dec138;

architecture structural of dec138 is
  signal g2a, g2b, en      : std_logic;
  signal a2_n, a1_n, a0_n  : std_logic;
begin
  g_inv_2a: entity work.inv   port map (g2a_n, g2a);
  g_inv_2b: entity work.inv   port map (g2b_n, g2b);
  g_en:     entity work.and3  port map (g1, g2a, g2b, en);

  g_inv_a2: entity work.inv   port map (a(2), a2_n);
  g_inv_a1: entity work.inv   port map (a(1), a1_n);
  g_inv_a0: entity work.inv   port map (a(0), a0_n);

  g_y0: entity work.nand4 port map (en, a2_n, a1_n, a0_n, y_n(0));
  g_y1: entity work.nand4 port map (en, a2_n, a1_n, a(0), y_n(1));
  g_y2: entity work.nand4 port map (en, a2_n, a(1), a0_n, y_n(2));
  g_y3: entity work.nand4 port map (en, a2_n, a(1), a(0), y_n(3));
  g_y4: entity work.nand4 port map (en, a(2), a1_n, a0_n, y_n(4));
  g_y5: entity work.nand4 port map (en, a(2), a1_n, a(0), y_n(5));
  g_y6: entity work.nand4 port map (en, a(2), a(1), a0_n, y_n(6));
  g_y7: entity work.nand4 port map (en, a(2), a(1), a(0), y_n(7));
end architecture structural;

architecture dataflow of dec138 is
  signal en : std_logic;
begin
  en  <= g1 and (not g2a_n) and (not g2b_n);
  y_n <= not std_logic_vector(shift_left(to_unsigned(1, 8), to_integer(unsigned(a))))
         when en = '1' else (others => '1');
end architecture dataflow;

architecture behavioral of dec138 is
begin
  process (all)
  begin
    y_n <= (others => '1');
    if g1 = '1' and g2a_n = '0' and g2b_n = '0' then
      y_n(to_integer(unsigned(a))) <= '0';
    end if;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a            : std_logic_vector(2 downto 0);
  signal g1, g2a_n, g2b_n : std_logic;
  signal y_str, y_df, y_beh : std_logic_vector(7 downto 0);
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.dec138(structural) port map (a, g1, g2a_n, g2b_n, y_str);
  u2: entity work.dec138(dataflow)   port map (a, g1, g2a_n, g2b_n, y_df);
  u3: entity work.dec138(behavioral) port map (a, g1, g2a_n, g2b_n, y_beh);

  stim: process
    variable v     : std_logic_vector(5 downto 0);
    variable exp_y : std_logic_vector(7 downto 0);
    variable en    : boolean;
    variable ok    : boolean;
    variable err   : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P2_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "g1 g2a g2b a   | exp_y    | str      df       beh      | status" & LF);
    for k in 0 to 63 loop
      v := std_logic_vector(to_unsigned(k, 6));
      g1    <= v(5);
      g2a_n <= v(4);
      g2b_n <= v(3);
      a     <= v(2 downto 0);
      wait for 10 ns;
      en := (v(5) = '1') and (v(4) = '0') and (v(3) = '0');
      for b in 0 to 7 loop
        if en and (to_integer(unsigned(v(2 downto 0))) = b) then
          exp_y(b) := '0';
        else
          exp_y(b) := '1';
        end if;
      end loop;
      ok := (y_str = exp_y) and (y_df = exp_y) and (y_beh = exp_y);
      if (not ok) or en or k = 0 or k = 8 or k = 16 or k = 40 or k = 48 then
        write(output, to_string(v(5)) & "  " & to_string(v(4)) & "   " & to_string(v(3)) & "   "
              & to_string(v(2 downto 0)) & " | " & to_string(exp_y) & " | "
              & to_string(y_str) & " " & to_string(y_df) & " " & to_string(y_beh)
              & " | " & pf(ok) & LF);
      end if;
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 64 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B3: BCD to Excess-3 Converter (bcd2xs3)
# ==============================================================================
PROBLEMS["B3_Bcd2Xs3"] = {
    "v_design": HEADER_V + """// Problem B3 - BCD to Excess-3 Code Converter

module bcd2xs3_str (input wire [3:0] b, output wire [3:0] x);
  wire b2_n, b1_n, b0_n;
  wire t3a, t3b, t2a, t2b, t2c, t1a, t1b;

  not g_inv2 (b2_n, b[2]);
  not g_inv1 (b1_n, b[1]);
  not g_inv0 (b0_n, b[0]);

  // x3 = b3 + b2*b1 + b2*b0
  and g_3a (t3a, b[2], b[1]);
  and g_3b (t3b, b[2], b[0]);
  or  g_x3 (x[3], b[3], t3a, t3b);

  // x2 = b2'*b1 + b2'*b0 + b2*b1'*b0'
  and g_2a (t2a, b2_n, b[1]);
  and g_2b (t2b, b2_n, b[0]);
  and g_2c (t2c, b[2], b1_n, b0_n);
  or  g_x2 (x[2], t2a, t2b, t2c);

  // x1 = b1*b0 + b1'*b0'
  and g_1a (t1a, b[1], b[0]);
  and g_1b (t1b, b1_n, b0_n);
  or  g_x1 (x[1], t1a, t1b);

  // x0 = b0'
  buf g_x0 (x[0], b0_n);
endmodule

module bcd2xs3_df (input wire [3:0] b, output wire [3:0] x);
  assign x[3] = b[3] | (b[2] & b[1]) | (b[2] & b[0]);
  assign x[2] = (~b[2] & b[1]) | (~b[2] & b[0]) | (b[2] & ~b[1] & ~b[0]);
  assign x[1] = (b[1] & b[0]) | (~b[1] & ~b[0]);
  assign x[0] = ~b[0];
endmodule

module bcd2xs3_beh (input wire [3:0] b, output reg [3:0] x);
  always @(*) begin
    if (b <= 4'd9)
      x = b + 4'd3;
    else
      x = 4'bxxxx;
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  [3:0] b;
  wire [3:0] x_str, x_df, x_beh;
  reg  [3:0] exp_x;
  integer i, errors = 0;

  bcd2xs3_str u1 (b, x_str);
  bcd2xs3_df  u2 (b, x_df);
  bcd2xs3_beh u3 (b, x_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P3_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" dec   b   | exp  | str  df   beh  | status");
    for (i = 0; i < 16; i = i + 1) begin
      b = i[3:0];
      #10;
      if (i <= 9) begin
        exp_x = i[3:0] + 4'd3;
        if (x_str === exp_x && x_df === exp_x && x_beh === exp_x)
          $display(" %2d  %b | %b | %b %b %b | PASS", i, b, exp_x, x_str, x_df, x_beh);
        else begin
          $display(" %2d  %b | %b | %b %b %b | FAIL", i, b, exp_x, x_str, x_df, x_beh);
          errors = errors + 1;
        end
      end else begin
        $display(" %2d  %b | ---- | %b %b %b | don't care", i, b, x_str, x_df, x_beh);
      end
    end
    $display("checked 10 valid BCD inputs (10..15 printed as don't care)");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= Problem B3: BCD to Excess-3 Converter =================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd2xs3 is
  port (b : in  std_logic_vector(3 downto 0);
        x : out std_logic_vector(3 downto 0));
end entity bcd2xs3;

architecture structural of bcd2xs3 is
  signal b2_n, b1_n, b0_n : std_logic;
  signal t3a, t3b, t2a, t2b, t2c, t1a, t1b : std_logic;
begin
  g_inv2: entity work.inv port map (b(2), b2_n);
  g_inv1: entity work.inv port map (b(1), b1_n);
  g_inv0: entity work.inv port map (b(0), b0_n);

  g_3a: entity work.and2 port map (b(2), b(1), t3a);
  g_3b: entity work.and2 port map (b(2), b(0), t3b);
  g_x3: entity work.or3  port map (b(3), t3a, t3b, x(3));

  g_2a: entity work.and2 port map (b2_n, b(1), t2a);
  g_2b: entity work.and2 port map (b2_n, b(0), t2b);
  g_2c: entity work.and3 port map (b(2), b1_n, b0_n, t2c);
  g_x2: entity work.or3  port map (t2a, t2b, t2c, x(2));

  g_1a: entity work.and2 port map (b(1), b(0), t1a);
  g_1b: entity work.and2 port map (b1_n, b0_n, t1b);
  g_x1: entity work.or2  port map (t1a, t1b, x(1));

  x(0) <= b0_n;
end architecture structural;

architecture dataflow of bcd2xs3 is
begin
  x(3) <= b(3) or (b(2) and b(1)) or (b(2) and b(0));
  x(2) <= ((not b(2)) and b(1)) or ((not b(2)) and b(0)) or (b(2) and (not b(1)) and (not b(0)));
  x(1) <= (b(1) and b(0)) or ((not b(1)) and (not b(0)));
  x(0) <= not b(0);
end architecture dataflow;

architecture behavioral of bcd2xs3 is
begin
  process (all)
  begin
    if is_x(b) then
      x <= (others => '-');
    elsif unsigned(b) <= 9 then
      x <= std_logic_vector(unsigned(b) + 3);
    else
      x <= (others => '-');
    end if;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal b : std_logic_vector(3 downto 0) := "0000";
  signal x_str, x_df, x_beh : std_logic_vector(3 downto 0);
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.bcd2xs3(structural) port map (b, x_str);
  u2: entity work.bcd2xs3(dataflow)   port map (b, x_df);
  u3: entity work.bcd2xs3(behavioral) port map (b, x_beh);

  stim: process
    variable exp_x : std_logic_vector(3 downto 0);
    variable ok    : boolean;
    variable err   : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P3_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "b   | bin  | exp  | str  df   beh  | status" & LF);
    for i in 0 to 15 loop
      b <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      if i <= 9 then
        exp_x := std_logic_vector(to_unsigned(i + 3, 4));
        ok := (x_str = exp_x) and (x_df = exp_x) and (x_beh = exp_x);
        write(output, integer'image(i) & "   | " & to_string(b) & " | " & to_string(exp_x)
              & " | " & to_string(x_str) & " " & to_string(x_df) & " " & to_string(x_beh)
              & " | " & pf(ok) & LF);
        if not ok then err := err + 1; end if;
      else
        write(output, integer'image(i) & "  | " & to_string(b) & " | ---- | "
              & to_string(x_str) & " " & to_string(x_df) & " " & to_string(x_beh)
              & " | don't care" & LF);
      end if;
    end loop;
    write(output, "checked 10 valid BCD inputs (10..15 printed as don't care)" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B4: One-digit BCD Adder (bcdadd)
# ==============================================================================
PROBLEMS["B4_BcdAdd"] = {
    "v_design": HEADER_V + """// Problem B4 - One-Digit BCD Adder (Hierarchical: fa_gate -> rca4 -> bcdadd)

module fa_gate (input wire a, b, ci, output wire s, co);
  wire p, g, c1;
  xor g1 (p, a, b);
  xor g2 (s, p, ci);
  and g3 (g, a, b);
  and g4 (c1, p, ci);
  or  g5 (co, g, c1);
endmodule

module rca4 (input wire [3:0] a, b, input wire ci, output wire [3:0] s, output wire co);
  wire [4:0] c;
  assign c[0] = ci;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : gen_fa
      fa_gate u_fa (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
    end
  endgenerate
  assign co = c[4];
endmodule

module bcdadd_str (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [3:0] z;
  wire k, t1, t2, c, unused_co;
  wire zero_w;

  rca4 add1 (.a(a), .b(b), .ci(cin), .s(z), .co(k));

  // c = k + z3*z2 + z3*z1
  and g_t1 (t1, z[3], z[2]);
  and g_t2 (t2, z[3], z[1]);
  or  g_c  (c, k, t1, t2);
  buf g_co (cout, c);

  // Add {0, c, c, 0} using rca4 with ci = 0
  buf g_z  (zero_w, 1'b0);
  rca4 add2 (.a(z), .b({zero_w, c, c, zero_w}), .ci(zero_w), .s(s), .co(unused_co));
endmodule

module bcdadd_df (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [4:0] z    = {1'b0, a} + {1'b0, b} + {4'b0, cin};
  wire       c    = (z > 5'd9);
  wire [4:0] corr = c ? (z + 5'd6) : z;
  assign s    = corr[3:0];
  assign cout = c;
endmodule

module bcdadd_beh (input wire [3:0] a, b, input wire cin, output reg [3:0] s, output reg cout);
  reg [4:0] z;
  always @(*) begin
    z = {1'b0, a} + {1'b0, b} + {4'b0, cin};
    if (z > 5'd9) begin
      z    = z + 5'd6;
      cout = 1'b1;
    end else begin
      cout = 1'b0;
    end
    s = z[3:0];
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  [3:0] a, b;
  reg        cin;
  wire [3:0] s_str, s_df, s_beh;
  wire       co_str, co_df, co_beh;
  integer ia, ib, ic, total, errors = 0;
  reg  [3:0] exp_s;
  reg        exp_co;

  bcdadd_str u1 (a, b, cin, s_str, co_str);
  bcdadd_df  u2 (a, b, cin, s_df,  co_df);
  bcdadd_beh u3 (a, b, cin, s_beh, co_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P4_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" a  b cin | exp(c s) | str(c s) df(c s) beh(c s) | status");
    for (ia = 0; ia < 10; ia = ia + 1) begin
      for (ib = 0; ib < 10; ib = ib + 1) begin
        for (ic = 0; ic < 2; ic = ic + 1) begin
          a = ia[3:0]; b = ib[3:0]; cin = ic[0];
          #10;
          total  = ia + ib + ic;
          exp_co = (total / 10) ? 1'b1 : 1'b0;
          exp_s  = total % 10;
          if (co_str === exp_co && s_str === exp_s &&
              co_df  === exp_co && s_df  === exp_s &&
              co_beh === exp_co && s_beh === exp_s) begin
            if (ia == ib)
              $display(" %0d  %0d  %0d  |   %0d %0d   |   %0d %0d     %0d %0d     %0d %0d    | PASS",
                       ia, ib, ic, exp_co, exp_s, co_str, s_str, co_df, s_df, co_beh, s_beh);
          end else begin
            $display(" %0d  %0d  %0d  |   %0d %0d   |   %0d %0d     %0d %0d     %0d %0d    | FAIL",
                     ia, ib, ic, exp_co, exp_s, co_str, s_str, co_df, s_df, co_beh, s_beh);
            errors = errors + 1;
          end
        end
      end
    end
    $display("checked 200 valid BCD input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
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
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0) := "0000";
  signal cin  : std_logic := '0';
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal co_str, co_df, co_beh : std_logic;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.bcdadd(structural) port map (a, b, cin, s_str, co_str);
  u2: entity work.bcdadd(dataflow)   port map (a, b, cin, s_df,  co_df);
  u3: entity work.bcdadd(behavioral) port map (a, b, cin, s_beh, co_beh);

  stim: process
    variable total  : integer;
    variable exp_s  : std_logic_vector(3 downto 0);
    variable exp_co : std_logic;
    variable ok     : boolean;
    variable err    : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P4_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "a b cin | exp(c s) | str     df      beh     | status" & LF);
    for ia in 0 to 9 loop
      for ib in 0 to 9 loop
        for ic in 0 to 1 loop
          a <= std_logic_vector(to_unsigned(ia, 4));
          b <= std_logic_vector(to_unsigned(ib, 4));
          if ic = 1 then cin <= '1'; else cin <= '0'; end if;
          wait for 10 ns;
          total := ia + ib + ic;
          if (total / 10) = 1 then exp_co := '1'; else exp_co := '0'; end if;
          exp_s := std_logic_vector(to_unsigned(total mod 10, 4));
          ok := (co_str = exp_co) and (s_str = exp_s) and
                (co_df  = exp_co) and (s_df  = exp_s) and
                (co_beh = exp_co) and (s_beh = exp_s);
          if (not ok) or (ia = ib) then
            write(output, integer'image(ia) & " " & integer'image(ib) & " " & integer'image(ic)
                  & "   | " & to_string(exp_co) & " " & to_string(exp_s) & " | "
                  & to_string(co_str) & " " & to_string(s_str) & "   "
                  & to_string(co_df)  & " " & to_string(s_df)  & "   "
                  & to_string(co_beh) & " " & to_string(s_beh) & " | " & pf(ok) & LF);
          end if;
          if not ok then err := err + 1; end if;
        end loop;
      end loop;
    end loop;
    write(output, "checked 200 valid BCD input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B5: 4-bit LFSR with Load and Enable (lfsr4)
# ==============================================================================
PROBLEMS["B5_Lfsr4"] = {
    "v_design": HEADER_V + CELLS_HW4_V + """
// Gate-level 2:1 mux: s=0 -> a, s=1 -> b
module mux2_g (input wire a, b, s, output wire y);
  wire sn, w0, w1;
  not g_inv (sn, s);
  and g_a0  (w0, a, sn);
  and g_a1  (w1, b, s);
  or  g_or  (y, w0, w1);
endmodule

// Problem B5 - 4-bit LFSR (x^4 + x^3 + 1), async rst -> 0001, load > en > hold
module lfsr4_str (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  wire fb;
  wire [3:0] m_en, d_ff;

  xor g_fb (fb, q[3], q[2]);

  // Bit 0: shift_in = fb, reset = 1
  mux2_g m0_en (.a(q[0]), .b(fb), .s(en), .y(m_en[0]));
  mux2_g m0_ld (.a(m_en[0]), .b(d[0]), .s(load), .y(d_ff[0]));
  dff_s  ff0   (.d(d_ff[0]), .clk(clk), .rst(rst), .q(q[0]));

  // Bits 1..3: shift_in = q[i-1], reset = 0
  mux2_g m1_en (.a(q[1]), .b(q[0]), .s(en), .y(m_en[1]));
  mux2_g m1_ld (.a(m_en[1]), .b(d[1]), .s(load), .y(d_ff[1]));
  dff_r  ff1   (.d(d_ff[1]), .clk(clk), .rst(rst), .q(q[1]));

  mux2_g m2_en (.a(q[2]), .b(q[1]), .s(en), .y(m_en[2]));
  mux2_g m2_ld (.a(m_en[2]), .b(d[2]), .s(load), .y(d_ff[2]));
  dff_r  ff2   (.d(d_ff[2]), .clk(clk), .rst(rst), .q(q[2]));

  mux2_g m3_en (.a(q[3]), .b(q[2]), .s(en), .y(m_en[3]));
  mux2_g m3_ld (.a(m_en[3]), .b(d[3]), .s(load), .y(d_ff[3]));
  dff_r  ff3   (.d(d_ff[3]), .clk(clk), .rst(rst), .q(q[3]));
endmodule

module lfsr4_df (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  wire fb = q[3] ^ q[2];
  wire [3:0] q_next = load ? d : (en ? {q[2:0], fb} : q);

  always @(posedge clk or posedge rst) begin
    if (rst) q <= 4'b0001;
    else     q <= q_next;
  end
endmodule

module lfsr4_beh (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  always @(posedge clk or posedge rst) begin
    if (rst)
      q <= 4'b0001;
    else if (load)
      q <= d;
    else if (en)
      q <= {q[2:0], q[3] ^ q[2]};
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg        clk = 1'b0, rst = 1'b0, load = 1'b0, en = 1'b0;
  reg  [3:0] d = 4'b0000;
  wire [3:0] q_str, q_df, q_beh;
  reg  [3:0] exp_q;
  integer cyc, errors = 0;

  lfsr4_str u1 (clk, rst, load, en, d, q_str);
  lfsr4_df  u2 (clk, rst, load, en, d, q_df);
  lfsr4_beh u3 (clk, rst, load, en, d, q_beh);

  always #5 clk = ~clk; // 100 MHz

  task check_state(input [127:0] tag);
    begin
      if (q_str === exp_q && q_df === exp_q && q_beh === exp_q)
        $display(" %5t | %-14s | exp=%h | str=%h df=%h beh=%h | PASS",
                 $time, tag, exp_q, q_str, q_df, q_beh);
      else begin
        $display(" %5t | %-14s | exp=%h | str=%h df=%h beh=%h | FAIL",
                 $time, tag, exp_q, q_str, q_df, q_beh);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P5_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");

    // 1. Reset
    rst = 1'b1; exp_q = 4'b0001; #2;
    check_state("async_reset");
    @(negedge clk); rst = 1'b0;

    // 2. 15 shifts -> must return to 1
    en = 1'b1; load = 1'b0;
    for (cyc = 1; cyc <= 15; cyc = cyc + 1) begin
      @(posedge clk);
      exp_q = {exp_q[2:0], exp_q[3] ^ exp_q[2]};
      @(negedge clk);
      check_state("shift");
    end

    // 3. Hold with en = 0
    en = 1'b0;
    @(posedge clk); @(negedge clk); check_state("hold_1");
    @(posedge clk); @(negedge clk); check_state("hold_2");

    // 4. Load 1010 and shift
    load = 1'b1; d = 4'b1010;
    @(posedge clk); exp_q = 4'b1010; @(negedge clk); check_state("load_A");
    load = 1'b0; en = 1'b1;
    @(posedge clk); exp_q = {exp_q[2:0], exp_q[3] ^ exp_q[2]}; @(negedge clk); check_state("shift_after_A");

    // 5. Load 0000 (lock-up)
    load = 1'b1; d = 4'b0000;
    @(posedge clk); exp_q = 4'b0000; @(negedge clk); check_state("load_0_lockup");
    load = 1'b0; en = 1'b1;
    @(posedge clk); exp_q = 4'b0000; @(negedge clk); check_state("lockup_stay_0");

    // 6. Async reset between clock edges
    #2; rst = 1'b1; exp_q = 4'b0001; #1;
    check_state("midcycle_rst");
    #2; rst = 1'b0;

    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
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
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '0';
  signal load : std_logic := '0';
  signal en   : std_logic := '0';
  signal d    : std_logic_vector(3 downto 0) := "0000";
  signal q_str, q_df, q_beh : std_logic_vector(3 downto 0);
  signal done : boolean := false;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.lfsr4(structural) port map (clk, rst, load, en, d, q_str);
  u2: entity work.lfsr4(dataflow)   port map (clk, rst, load, en, d, q_df);
  u3: entity work.lfsr4(behavioral) port map (clk, rst, load, en, d, q_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    variable exp_q : std_logic_vector(3 downto 0) := "0001";
    variable err   : natural := 0;
    procedure chk(tag : in string) is
      variable ok : boolean;
    begin
      ok := (q_str = exp_q) and (q_df = exp_q) and (q_beh = exp_q);
      write(output, tag & " | exp=" & to_hstring(exp_q)
            & " | str=" & to_hstring(q_str) & " df=" & to_hstring(q_df)
            & " beh=" & to_hstring(q_beh) & " | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end procedure;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P5_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);

    -- 1. Reset
    rst <= '1'; exp_q := "0001"; wait for 2 ns;
    chk("async_rst     ");
    wait until falling_edge(clk); rst <= '0';

    -- 2. 15 shifts
    en <= '1'; load <= '0';
    for cyc in 1 to 15 loop
      wait until rising_edge(clk);
      exp_q := exp_q(2 downto 0) & (exp_q(3) xor exp_q(2));
      wait until falling_edge(clk);
      chk("shift         ");
    end loop;

    -- 3. Hold
    en <= '0';
    wait until rising_edge(clk); wait until falling_edge(clk); chk("hold_1        ");
    wait until rising_edge(clk); wait until falling_edge(clk); chk("hold_2        ");

    -- 4. Load 1010 and shift
    load <= '1'; d <= "1010";
    wait until rising_edge(clk); exp_q := "1010"; wait until falling_edge(clk); chk("load_A        ");
    load <= '0'; en <= '1';
    wait until rising_edge(clk); exp_q := exp_q(2 downto 0) & (exp_q(3) xor exp_q(2)); wait until falling_edge(clk); chk("shift_after_A ");

    -- 5. Load 0000 (lock-up)
    load <= '1'; d <= "0000";
    wait until rising_edge(clk); exp_q := "0000"; wait until falling_edge(clk); chk("load_0_lockup ");
    load <= '0'; en <= '1';
    wait until rising_edge(clk); exp_q := "0000"; wait until falling_edge(clk); chk("lockup_stay_0 ");

    -- 6. Async reset between clock edges
    wait for 2 ns; rst <= '1'; exp_q := "0001"; wait for 1 ns;
    chk("midcycle_rst  ");
    wait for 2 ns; rst <= '0';

    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# B6: Moore "1101" Sequence Detector (det1101)
# ==============================================================================
PROBLEMS["B6_Det1101"] = {
    "v_design": HEADER_V + CELLS_HW4_V + """
// Problem B6 - Moore "1101" Overlapping Sequence Detector

// Structural: one-hot encoding (s0 resets to 1, s1..s4 reset to 0)
module det1101_str (input wire clk, rst, x, output wire z);
  wire x_n;
  wire s0, s1, s2, s3, s4;
  wire any0, any2;
  wire n0, n1, n2, n3, n4;

  not g_inv (x_n, x);

  or  g_or0 (any0, s0, s1, s3, s4);
  and g_n0  (n0, x_n, any0);

  and g_n1  (n1, x, s0);

  or  g_or2 (any2, s1, s2, s4);
  and g_n2  (n2, x, any2);

  and g_n3  (n3, x_n, s2);
  and g_n4  (n4, x, s3);

  dff_s ff0 (.d(n0), .clk(clk), .rst(rst), .q(s0));
  dff_r ff1 (.d(n1), .clk(clk), .rst(rst), .q(s1));
  dff_r ff2 (.d(n2), .clk(clk), .rst(rst), .q(s2));
  dff_r ff3 (.d(n3), .clk(clk), .rst(rst), .q(s3));
  dff_r ff4 (.d(n4), .clk(clk), .rst(rst), .q(s4));

  buf g_out (z, s4);
endmodule

// Dataflow: binary encoding S0=000 .. S4=100
module det1101_df (input wire clk, rst, x, output wire z);
  reg  [2:0] st;
  wire [2:0] st_next = (st == 3'd0) ? (x ? 3'd1 : 3'd0) :
                       (st == 3'd1) ? (x ? 3'd2 : 3'd0) :
                       (st == 3'd2) ? (x ? 3'd2 : 3'd3) :
                       (st == 3'd3) ? (x ? 3'd4 : 3'd0) :
                       (st == 3'd4) ? (x ? 3'd2 : 3'd0) : 3'd0;

  always @(posedge clk or posedge rst) begin
    if (rst) st <= 3'd0;
    else     st <= st_next;
  end

  assign z = (st == 3'd4);
endmodule

// Behavioral: two always blocks
module det1101_beh (input wire clk, rst, x, output reg z);
  localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg [2:0] st, st_next;

  always @(posedge clk or posedge rst) begin
    if (rst) st <= S0;
    else     st <= st_next;
  end

  always @(*) begin
    case (st)
      S0:      st_next = x ? S1 : S0;
      S1:      st_next = x ? S2 : S0;
      S2:      st_next = x ? S2 : S3;
      S3:      st_next = x ? S4 : S0;
      S4:      st_next = x ? S2 : S0;
      default: st_next = S0;
    endcase
    z = (st == S4);
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  clk = 1'b0, rst = 1'b0, x = 1'b0;
  wire z_str, z_df, z_beh;
  reg  [23:0] stream = 24'b1101_1011_0101_1101_1100_1101;
  reg  [3:0]  hist;
  reg         exp_z;
  integer i, det_cnt = 0, errors = 0;

  det1101_str u1 (clk, rst, x, z_str);
  det1101_df  u2 (clk, rst, x, z_df);
  det1101_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P6_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display("bit | x | hist | exp | str df beh | status");

    rst = 1'b1; hist = 4'b0000; #2;
    @(negedge clk); rst = 1'b0;

    for (i = 23; i >= 0; i = i - 1) begin
      x = stream[i];
      @(posedge clk);
      hist = {hist[2:0], x};
      exp_z = (hist == 4'b1101);
      if (exp_z) det_cnt = det_cnt + 1;
      @(negedge clk);
      if (z_str === exp_z && z_df === exp_z && z_beh === exp_z)
        $display(" %2d | %b | %b |  %b  |  %b  %b   %b  | PASS",
                 23 - i, x, hist, exp_z, z_str, z_df, z_beh);
      else begin
        $display(" %2d | %b | %b |  %b  |  %b  %b   %b  | FAIL",
                 23 - i, x, hist, exp_z, z_str, z_df, z_beh);
        errors = errors + 1;
      end
    end

    $display("Total detections = %0d (expected 5)", det_cnt);
    if (det_cnt != 5) errors = errors + 1;
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= Problem B6: Moore "1101" Sequence Detector =================
library ieee;
use ieee.std_logic_1164.all;

entity det1101 is
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);
end entity det1101;

architecture structural of det1101 is
  signal x_n : std_logic;
  signal s0, s1, s2, s3, s4 : std_logic;
  signal any0, any2 : std_logic;
  signal n0, n1, n2, n3, n4 : std_logic;
begin
  g_inv: entity work.inv  port map (x, x_n);

  g_or0: entity work.or4  port map (s0, s1, s3, s4, any0);
  g_n0:  entity work.and2 port map (x_n, any0, n0);
  g_n1:  entity work.and2 port map (x, s0, n1);
  g_or2: entity work.or3  port map (s1, s2, s4, any2);
  g_n2:  entity work.and2 port map (x, any2, n2);
  g_n3:  entity work.and2 port map (x_n, s2, n3);
  g_n4:  entity work.and2 port map (x, s3, n4);

  ff0: entity work.dffs port map (n0, clk, rst, s0);
  ff1: entity work.dffr port map (n1, clk, rst, s1);
  ff2: entity work.dffr port map (n2, clk, rst, s2);
  ff3: entity work.dffr port map (n3, clk, rst, s3);
  ff4: entity work.dffr port map (n4, clk, rst, s4);

  z <= s4;
end architecture structural;

architecture dataflow of det1101 is
  signal st, st_next : std_logic_vector(2 downto 0);
begin
  st_next <= "001" when (st = "000" and x = '1') else
             "000" when (st = "000" and x = '0') else
             "010" when (st = "001" and x = '1') else
             "000" when (st = "001" and x = '0') else
             "010" when (st = "010" and x = '1') else
             "011" when (st = "010" and x = '0') else
             "100" when (st = "011" and x = '1') else
             "000" when (st = "011" and x = '0') else
             "010" when (st = "100" and x = '1') else
             "000";

  process (clk, rst)
  begin
    if rst = '1' then
      st <= "000";
    elsif rising_edge(clk) then
      st <= st_next;
    end if;
  end process;

  z <= '1' when st = "100" else '0';
end architecture dataflow;

architecture behavioral of det1101 is
  type state_t is (S0, S1, S2, S3, S4);
  signal st, st_next : state_t;
begin
  process (clk, rst)
  begin
    if rst = '1' then
      st <= S0;
    elsif rising_edge(clk) then
      st <= st_next;
    end if;
  end process;

  process (all)
  begin
    case st is
      when S0 => if x = '1' then st_next <= S1; else st_next <= S0; end if;
      when S1 => if x = '1' then st_next <= S2; else st_next <= S0; end if;
      when S2 => if x = '1' then st_next <= S2; else st_next <= S3; end if;
      when S3 => if x = '1' then st_next <= S4; else st_next <= S0; end if;
      when S4 => if x = '1' then st_next <= S2; else st_next <= S0; end if;
    end case;
    if st = S4 then z <= '1'; else z <= '0'; end if;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal x   : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  signal done : boolean := false;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.det1101(structural) port map (clk, rst, x, z_str);
  u2: entity work.det1101(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.det1101(behavioral) port map (clk, rst, x, z_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    constant stream : std_logic_vector(23 downto 0) := "110110110101110111001101";
    variable hist   : std_logic_vector(3 downto 0) := "0000";
    variable exp_z  : std_logic;
    variable det_cnt: natural := 0;
    variable ok     : boolean;
    variable err    : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P6_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "bit | x | hist | exp | str df beh | status" & LF);
    rst <= '1'; wait for 2 ns;
    wait until falling_edge(clk); rst <= '0';

    for i in 23 downto 0 loop
      x <= stream(i);
      wait until rising_edge(clk);
      hist := hist(2 downto 0) & stream(i);
      if hist = "1101" then
        exp_z := '1';
        det_cnt := det_cnt + 1;
      else
        exp_z := '0';
      end if;
      wait until falling_edge(clk);
      ok := (z_str = exp_z) and (z_df = exp_z) and (z_beh = exp_z);
      write(output, integer'image(23 - i) & " | " & to_string(stream(i)) & " | "
            & to_string(hist) & " | " & to_string(exp_z) & " | "
            & to_string(z_str) & " " & to_string(z_df) & " " & to_string(z_beh)
            & " | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;

    write(output, "Total detections = " & integer'image(det_cnt) & " (expected 5)" & LF);
    if det_cnt /= 5 then err := err + 1; end if;
    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
"""
}

# ==============================================================================
# BONUS: Mealy Serial Two's Complementer (tc)
# ==============================================================================
PROBLEMS["Bonus_MealyTC"] = {
    "v_design": HEADER_V + CELLS_HW4_V + """
// Bonus - Mealy Serial Two's Complementer (LSB first)
// z = x ^ q, q_next = q | x

module tc_str (input wire clk, rst, x, output wire z);
  wire q, q_next;
  xor   g_xor (z, x, q);
  or    g_or  (q_next, q, x);
  dff_r ff0   (.d(q_next), .clk(clk), .rst(rst), .q(q));
endmodule

module tc_df (input wire clk, rst, x, output wire z);
  reg  q;
  wire q_next = q | x;
  assign z = x ^ q;

  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else     q <= q_next;
  end
endmodule

module tc_beh (input wire clk, rst, x, output reg z);
  reg q;
  always @(*) begin
    z = x ^ q;
  end
  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else     q <= q | x;
  end
endmodule
""",
    "v_tb": HEADER_V + """module tb;
  reg  clk = 1'b0, rst = 1'b0, x = 1'b0;
  wire z_str, z_df, z_beh;
  reg  [7:0] tests [0:7];
  reg  [7:0] res_str, res_df, res_beh, exp_v, din;
  integer k, b, errors = 0;

  tc_str u1 (clk, rst, x, z_str);
  tc_df  u2 (clk, rst, x, z_df);
  tc_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    tests[0] = 8'h01; tests[1] = 8'h05; tests[2] = 8'h14; tests[3] = 8'h80;
    tests[4] = 8'h00; tests[5] = 8'hFF; tests[6] = 8'h6C; tests[7] = 8'h37;

    $display("DSD_HW4_EEEEIU22093_P7_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" in(hex) | exp(hex) | str df beh | status");
    for (k = 0; k < 8; k = k + 1) begin
      din = tests[k];
      exp_v = (256 - din) % 256;
      rst = 1'b1; x = 1'b0; #2;
      @(negedge clk); rst = 1'b0;
      for (b = 0; b < 8; b = b + 1) begin
        x = din[b];
        #1; // sample Mealy output before rising clock edge
        res_str[b] = z_str;
        res_df[b]  = z_df;
        res_beh[b] = z_beh;
        @(posedge clk);
        @(negedge clk);
      end
      if (res_str === exp_v && res_df === exp_v && res_beh === exp_v)
        $display("   %02h    |    %02h    | %02h  %02h  %02h | PASS",
                 din, exp_v, res_str, res_df, res_beh);
      else begin
        $display("   %02h    |    %02h    | %02h  %02h  %02h | FAIL",
                 din, exp_v, res_str, res_df, res_beh);
        errors = errors + 1;
      end
    end
    $display("checked 8 numbers");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
""",
    "vhd_design": HEADER_VHD + GATES_HW4_VHD + """
-- ================= Bonus: Mealy Serial Two's Complementer =================
library ieee;
use ieee.std_logic_1164.all;

entity tc is
  port (clk, rst, x : in  std_logic;
        z           : out std_logic);
end entity tc;

architecture structural of tc is
  signal q, q_next : std_logic;
begin
  g_xor: entity work.xor2 port map (x, q, z);
  g_or:  entity work.or2  port map (q, x, q_next);
  ff0:   entity work.dffr port map (q_next, clk, rst, q);
end architecture structural;

architecture dataflow of tc is
  signal q, q_next : std_logic;
begin
  z      <= x xor q;
  q_next <= q or x;
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= q_next;
    end if;
  end process;
end architecture dataflow;

architecture behavioral of tc is
  type state_t is (A, B);
  signal st, st_next : state_t;
begin
  process (clk, rst)
  begin
    if rst = '1' then st <= A;
    elsif rising_edge(clk) then st <= st_next;
    end if;
  end process;

  process (all)
  begin
    case st is
      when A =>
        z <= x;
        if x = '1' then st_next <= B; else st_next <= A; end if;
      when B =>
        z <= not x;
        st_next <= B;
    end case;
  end process;
end architecture behavioral;
""",
    "vhd_tb": HEADER_VHD + """library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal x   : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  signal done : boolean := false;
  function pf(ok : boolean) return string is
  begin
    if ok then return "PASS"; else return "FAIL"; end if;
  end function;
begin
  u1: entity work.tc(structural) port map (clk, rst, x, z_str);
  u2: entity work.tc(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.tc(behavioral) port map (clk, rst, x, z_beh);

  clk_gen: process
  begin
    while not done loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  stim: process
    type arr_t is array (0 to 7) of integer;
    constant tests : arr_t := (16#01#, 16#05#, 16#14#, 16#80#, 16#00#, 16#FF#, 16#6C#, 16#37#);
    variable din, exp_v, r_str, r_df, r_beh : std_logic_vector(7 downto 0);
    variable exp_int : integer;
    variable ok  : boolean;
    variable err : natural := 0;
  begin
    write(output, "DSD_HW4_EEEEIU22093_P7_H | Nguyen Hong Hai Nguyen (EEEEIU22093)" & LF);
    write(output, "in(hex) | exp | str df beh | status" & LF);
    for k in 0 to 7 loop
      din     := std_logic_vector(to_unsigned(tests(k), 8));
      exp_int := (256 - tests(k)) mod 256;
      exp_v   := std_logic_vector(to_unsigned(exp_int, 8));
      rst <= '1'; x <= '0'; wait for 2 ns;
      wait until falling_edge(clk); rst <= '0';
      for b in 0 to 7 loop
        x <= din(b);
        wait for 1 ns;
        r_str(b) := z_str;
        r_df(b)  := z_df;
        r_beh(b) := z_beh;
        wait until rising_edge(clk);
        wait until falling_edge(clk);
      end loop;
      ok := (r_str = exp_v) and (r_df = exp_v) and (r_beh = exp_v);
      write(output, to_hstring(din) & "      | " & to_hstring(exp_v) & "  | "
            & to_hstring(r_str) & "  " & to_hstring(r_df) & "  " & to_hstring(r_beh)
            & "  | " & pf(ok) & LF);
      if not ok then err := err + 1; end if;
    end loop;
    write(output, "checked 8 numbers" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
"""
}

def run_cmd(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return p.returncode, p.stdout, p.stderr

all_ok = True
for name, data in PROBLEMS.items():
    pdir = os.path.join(BASE_DIR, name)
    vdir = os.path.join(pdir, "verilog")
    vhddir = os.path.join(pdir, "vhdl")
    os.makedirs(vdir, exist_ok=True)
    os.makedirs(vhddir, exist_ok=True)

    with open(os.path.join(vdir, "design.sv"), "w", encoding="utf-8") as f:
        f.write(data["v_design"])
    with open(os.path.join(vdir, "testbench.sv"), "w", encoding="utf-8") as f:
        f.write(data["v_tb"])
    with open(os.path.join(vhddir, "design.vhd"), "w", encoding="utf-8") as f:
        f.write(data["vhd_design"])
    with open(os.path.join(vhddir, "testbench.vhd"), "w", encoding="utf-8") as f:
        f.write(data["vhd_tb"])

    # Run Verilog
    rc1, out1, err1 = run_cmd([IVERILOG, "-g2012", "-Wall", "-o", "sim", "testbench.sv", "design.sv"], vdir)
    rc2, out2, err2 = run_cmd([VVP, "sim"], vdir) if rc1 == 0 else (-1, "", "")
    with open(os.path.join(vdir, "sim.log"), "w", encoding="utf-8") as f:
        f.write(out1 + err1 + out2 + err2)
    v_pass = (rc1 == 0 and rc2 == 0 and err1.strip() == "" and "Errors = 0" in out2)
    print(f"[{name} - Verilog] compile_rc={rc1} warn='{err1.strip()}' run_rc={rc2} pass={v_pass}")
    if not v_pass:
        print("  OUT:", out2)
        all_ok = False

    # Run VHDL
    rc_a, o_a, e_a = run_cmd([GHDL, "-a", "--std=08", "design.vhd", "testbench.vhd"], vhddir)
    rc_e, o_e, e_e = run_cmd([GHDL, "-e", "--std=08", "tb"], vhddir) if rc_a == 0 else (-1, "", "")
    rc_r, o_r, e_r = run_cmd([GHDL, "-r", "--std=08", "tb", "--vcd=dump.vcd"], vhddir) if rc_e == 0 else (-1, "", "")
    with open(os.path.join(vhddir, "sim.log"), "w", encoding="utf-8") as f:
        f.write(o_a + e_a + o_e + e_e + o_r + e_r)
    vhd_pass = (rc_a == 0 and rc_e == 0 and rc_r == 0 and "Errors = 0" in o_r)
    print(f"[{name} - VHDL   ] analyze={rc_a} elab={rc_e} run={rc_r} warn='{e_a.strip()}' pass={vhd_pass}")
    if not vhd_pass:
        print("  ERR:", e_a, e_e, e_r)
        print("  OUT:", o_r)
        all_ok = False

    # Run Break-It for Part A
    if "v_design_broken" in data:
        with open(os.path.join(vdir, "design_broken.sv"), "w", encoding="utf-8") as f:
            f.write(data["v_design_broken"])
        rc1, out1, err1 = run_cmd([IVERILOG, "-g2012", "-Wall", "-o", "sim_broken", "testbench.sv", "design_broken.sv"], vdir)
        rc2, out2, err2 = run_cmd([VVP, "sim_broken"], vdir)
        with open(os.path.join(vdir, "broken.log"), "w", encoding="utf-8") as f:
            f.write(out2 + err2)
        print(f"[{name} - V_BROKEN] Errors in broken:", [l for l in out2.splitlines() if "FAIL" in l or "Errors" in l])

    if "vhd_design_broken" in data:
        bdir = os.path.join(vhddir, "broken_run")
        os.makedirs(bdir, exist_ok=True)
        with open(os.path.join(bdir, "design_broken.vhd"), "w", encoding="utf-8") as f:
            f.write(data["vhd_design_broken"])
        shutil.copy(os.path.join(vhddir, "testbench.vhd"), os.path.join(bdir, "testbench.vhd"))
        run_cmd([GHDL, "-a", "--std=08", "design_broken.vhd", "testbench.vhd"], bdir)
        run_cmd([GHDL, "-e", "--std=08", "tb"], bdir)
        _, o_br, _ = run_cmd([GHDL, "-r", "--std=08", "tb"], bdir)
        with open(os.path.join(vhddir, "broken.log"), "w", encoding="utf-8") as f:
            f.write(o_br)
        print(f"[{name} - H_BROKEN] Errors in broken:", [l for l in o_br.splitlines() if "FAIL" in l or "Errors" in l])

print("ALL PASSED CLEANLY:", all_ok)
