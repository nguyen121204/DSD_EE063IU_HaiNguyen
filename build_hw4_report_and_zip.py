import os
import zipfile
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls

BASE_DIR = r"C:\THIS PC\My PC\DSD"
HW4_DIR = os.path.join(BASE_DIR, "DSD_HW4_EEEEIU22093")
MEDIA_DIR = os.path.join(HW4_DIR, "_media")
FIG_DIR = r"C:\Users\haing\.gemini\antigravity\brain\18470084-8621-4836-adfb-5c40b2d67d46\scratch\hw4_images"

OUT_DOCX = os.path.join(BASE_DIR, "DSD_HW4_EEEEIU22093.docx")
OUT_PDF  = os.path.join(BASE_DIR, "DSD_HW4_EEEEIU22093.pdf")
OUT_ZIP  = os.path.join(BASE_DIR, "DSD_HW4_EEEEIU22093.zip")

doc = Document()
for s in doc.sections:
    s.top_margin = Inches(0.65)
    s.bottom_margin = Inches(0.65)
    s.left_margin = Inches(0.7)
    s.right_margin = Inches(0.7)

style_normal = doc.styles["Normal"]
style_normal.font.name = "Calibri"
style_normal.font.size = Pt(10.5)

def shade(cell, hex_color):
    cell._tc.get_or_add_tcPr().append(parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>'))

def add_h1(text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(12)
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    r.bold = True
    r.font.size = Pt(14)
    r.font.color.rgb = RGBColor(0x0F, 0x3D, 0x7A)
    return p

def add_h2(text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(3)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    r.bold = True
    r.font.size = Pt(11.5)
    r.font.color.rgb = RGBColor(0x1E, 0x56, 0x31)
    return p

def add_p(text, bold_prefix=None, space_after=4):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.bold = True
    p.add_run(text)
    return p

def add_code_box(title, code_text):
    p_t = doc.add_paragraph()
    p_t.paragraph_format.space_before = Pt(4)
    p_t.paragraph_format.space_after = Pt(1)
    p_t.paragraph_format.keep_with_next = True
    rt = p_t.add_run(title)
    rt.bold = True
    rt.font.size = Pt(9.5)
    rt.font.color.rgb = RGBColor(0x33, 0x41, 0x55)

    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    c = tbl.cell(0, 0)
    shade(c, "F8FAFC")
    p = c.paragraphs[0]
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.line_spacing = 1.05
    r = p.add_run(code_text.rstrip())
    r.font.name = "Consolas"
    r.font.size = Pt(8.5)

def add_table(headers, rows, col_widths=None):
    tbl = doc.add_table(rows=len(rows) + 1, cols=len(headers))
    tbl.style = "Table Grid"
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    for j, h in enumerate(headers):
        c = tbl.cell(0, j)
        shade(c, "1E3A5F")
        p = c.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(9)
        r.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
    for i, row in enumerate(rows):
        for j, val in enumerate(row):
            c = tbl.cell(i + 1, j)
            if i % 2 == 1:
                shade(c, "F1F5F9")
            p = c.paragraphs[0]
            p.paragraph_format.space_before = Pt(1.5)
            p.paragraph_format.space_after = Pt(1.5)
            r = p.add_run(str(val))
            r.font.size = Pt(9)
    if col_widths:
        for row_obj in tbl.rows:
            for j, w in enumerate(col_widths):
                row_obj.cells[j].width = Inches(w)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)

def add_img(path, width_in=6.4, caption=None):
    if not os.path.exists(path):
        add_p(f"[Missing image: {path}]")
        return
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(3)
    p.paragraph_format.space_after = Pt(2)
    p.add_run().add_picture(path, width=Inches(width_in))
    if caption:
        pc = doc.add_paragraph()
        pc.alignment = WD_ALIGN_PARAGRAPH.CENTER
        pc.paragraph_format.space_after = Pt(5)
        rc = pc.add_run(caption)
        rc.italic = True
        rc.font.size = Pt(9)
        rc.font.color.rgb = RGBColor(0x47, 0x55, 0x69)

def read_src(prob, lang, fname):
    return open(os.path.join(HW4_DIR, prob, lang, fname), "r", encoding="utf-8").read()

def strip_gates_header(vhd_src):
    marker = "-- ================="
    idx = vhd_src.find(marker)
    if idx != -1:
        return "-- [Includes gates_hw4.vhd entities at top of design.vhd]\n\n" + vhd_src[idx:]
    return vhd_src

# ==============================================================================
# COVER PAGE
# ==============================================================================
p_uni = doc.add_paragraph()
p_uni.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_uni.paragraph_format.space_before = Pt(18)
r = p_uni.add_run("VIETNAM NATIONAL UNIVERSITY – HO CHI MINH CITY\nINTERNATIONAL UNIVERSITY\nSCHOOL OF ELECTRICAL ENGINEERING")
r.bold = True
r.font.size = Pt(13)
r.font.color.rgb = RGBColor(0x0F, 0x3D, 0x7A)

p_title = doc.add_paragraph()
p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_title.paragraph_format.space_before = Pt(28)
p_title.paragraph_format.space_after = Pt(8)
rt = p_title.add_run("EE063IU – DIGITAL SYSTEM DESIGN\nHOMEWORK 4 REPORT")
rt.bold = True
rt.font.size = Pt(20)
rt.font.color.rgb = RGBColor(0x1E, 0x3A, 0x5F)

p_sub = doc.add_paragraph()
p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_sub.paragraph_format.space_after = Pt(24)
rs = p_sub.add_run("Digital Logic Review in VHDL and Verilog — One Circuit, Two Languages, Three Models")
rs.italic = True
rs.font.size = Pt(12)

add_table(
    ["Student Information", "Details", "Course Information", "Details"],
    [
        ["Student Name", "Nguyen Hong Hai Nguyen", "Course / Instructor", "EE063IU — Vo Minh Thanh, M.Eng"],
        ["Student ID", "EEEEIU22093", "Class / Group", "EE063IU - Group 1"],
        ["Submission Date", "13 / 11 / 2026", "Total Points", "100 (+10 bonus)"],
        ["Simulators Verified", "EDA Playground & Local (Icarus 12.0 / GHDL 6.0.0)", "Scope Completed", "Part A + Part B (B1–B6) + Part C + Bonus"],
    ],
    col_widths=[1.5, 2.0, 1.5, 2.0]
)

add_p("All 16 Verilog and VHDL designs, testbenches, and intentional Break-It tests have been compiled and verified with zero warnings and Errors = 0 both locally (Icarus Verilog 12.0 -g2012 -Wall, GHDL 6.0.0 --std=08) and online on EDA Playground (Icarus Verilog 12.0, GHDL 5.1.1 --std=08, with EPWave enabled). All 16 public EDA Playground Share URLs are indexed below and repeated in each problem section.", bold_prefix="Verification Statement: ")

add_table(
    ["Problem", "Verilog Share Link (Icarus 12.0)", "VHDL Share Link (GHDL 5.1.1 --std=08)"],
    [
        ["Part A (Full Subtractor)", "https://www.edaplayground.com/x/bDNM", "https://www.edaplayground.com/x/nYiT"],
        ["B1 (4-bit Prime Detector)", "https://www.edaplayground.com/x/p6Vr", "https://www.edaplayground.com/x/dNUu"],
        ["B2 (74HC138 3-to-8 Decoder)", "https://www.edaplayground.com/x/NFg6", "https://www.edaplayground.com/x/Ze7d"],
        ["B3 (BCD to Excess-3)", "https://www.edaplayground.com/x/Caja", "https://www.edaplayground.com/x/JXJq"],
        ["B4 (1-Digit BCD Adder)", "https://www.edaplayground.com/x/QTt5", "https://www.edaplayground.com/x/gfEe"],
        ["B5 (4-bit LFSR)", "https://www.edaplayground.com/x/Ejs8", "https://www.edaplayground.com/x/FHdW"],
        ["B6 (Moore 1101 Detector)", "https://www.edaplayground.com/x/FqQu", "https://www.edaplayground.com/x/YZYs"],
        ["Bonus (Mealy Two's Comp.)", "https://www.edaplayground.com/x/wAhJ", "https://www.edaplayground.com/x/eW87"],
    ],
    col_widths=[2.0, 2.5, 2.5]
)

doc.add_page_break()

# ==============================================================================
# PART A: WORKED EXAMPLE - 1-BIT FULL SUBTRACTOR
# ==============================================================================
add_h1("PART A — Worked Example: 1-Bit Full Subtractor (16 points)")
add_p("A 1-bit full subtractor computes A - B - Bin and produces the difference bit Diff and borrow output Bout using two half subtractors and an OR gate (Diff = A ^ B ^ Bin, Bout = A'B + (A ^ B)'Bin).")

add_h2("A.1 Truth Table & Circuit Diagram")
add_table(
    ["A", "B", "Bin", "A - B - Bin", "Diff", "Bout"],
    [["0","0","0","0","0","0"], ["0","0","1","-1","1","1"], ["0","1","0","-1","1","1"], ["0","1","1","-2","0","1"],
     ["1","0","0","1","1","0"], ["1","0","1","0","0","0"], ["1","1","0","0","0","0"], ["1","1","1","-1","1","1"]]
)
add_img(os.path.join(FIG_DIR, "image1.png"), width_in=4.8, caption="Figure 2 — 1-bit Full Subtractor (Two Half Subtractors + OR Gate)")

add_h2("A.2 Verilog & VHDL Source Code and Testbenches")
add_code_box("Verilog — design.sv", read_src("PartA_FullSubtractor", "verilog", "design.sv"))
add_code_box("Verilog — testbench.sv", read_src("PartA_FullSubtractor", "verilog", "testbench.sv"))
add_code_box("VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("PartA_FullSubtractor", "vhdl", "design.vhd")))
add_code_box("VHDL — testbench.vhd", read_src("PartA_FullSubtractor", "vhdl", "testbench.vhd"))

add_h2("A.3 Simulation Logs & Waveforms (Run — 4 pts)")
add_img(os.path.join(MEDIA_DIR, "PartA_FullSubtractor_verilog_log.png"), width_in=6.2, caption="Part A Verilog Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "PartA_FullSubtractor_verilog_wave.png"), width_in=6.4, caption="Part A Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "PartA_FullSubtractor_vhdl_log.png"), width_in=6.2, caption="Part A VHDL Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "PartA_FullSubtractor_vhdl_wave.png"), width_in=6.4, caption="Part A VHDL Waveform")
add_p("Verilog Share Link (DSD_HW4_EEEEIU22093_P0_V): https://www.edaplayground.com/x/bDNM\nVHDL Share Link (DSD_HW4_EEEEIU22093_P0_H): https://www.edaplayground.com/x/nYiT")

add_h2("A.4 Construct Comparison Table (Read — 2 pts)")
add_table(
    ["Concept", "Verilog (Worked Example)", "VHDL (Worked Example)"],
    [
        ["Design unit", "module full_sub_str (...); ... endmodule", "entity full_sub is port (...); end entity; + architecture structural of full_sub is ..."],
        ["Internal wire / signal", "wire d1, na, nd1, b1, b2;", "signal d1, na, nd1, b1, b2 : std_logic;"],
        ["Gate primitive / instance", "xor g1 (d1, a, b);", "g1: entity work.xor2 port map (a, b, d1);"],
        ["Continuous assignment", "assign diff = a ^ b ^ bin;", "diff <= a xor b xor bin;"],
        ["Combinational process", "always @(*) begin ... end", "process (all) begin ... end process;"],
        ["Case statement", "case ({a, b, bin}) 3'b000: ... default: ... endcase", "case v is when \"000\" => ... when others => ... end case;"],
        ["Bit concatenation", "{a, b, bin}", "a & b & bin"],
        ["Testbench instantiation", "full_sub_str u1 (a, b, bin, d_str, bo_str);", "u1: entity work.full_sub(structural) port map (a, b, bin, d_str, bo_str);"],
        ["Console output", "$display(\"...\", ...);", "write(output, \"...\" & LF);"],
        ["Simulation stop", "$finish;", "std.env.finish;"],
    ],
    col_widths=[1.7, 2.5, 2.8]
)

add_h2("A.5 Break It Experiment (4 pts)")
add_p("In both languages, the final OR gate g7 driving bout in the structural model was intentionally changed to an AND gate (and g7 (bout, b1, b2); in Verilog; entity work.and2 in VHDL), while leaving dataflow and behavioral intact.")
add_img(os.path.join(MEDIA_DIR, "PartA_verilog_broken_log.png"), width_in=6.0, caption="Part A Break It — Verilog Log (Errors = 4)")
add_img(os.path.join(MEDIA_DIR, "PartA_vhdl_broken_log.png"), width_in=6.0, caption="Part A Break It — VHDL Log (Errors = 4)")
add_p("Explanation: The two borrow terms b1 = a'·b (stage 1 borrow) and b2 = (a^b)'·bin (stage 2 borrow) are mutually exclusive because whenever b1 = 1 (a=0, b=1), a^b = 1 so (a^b)' = 0, forcing b2 = 0. Thus b1·b2 is always 0. Every input combination that legitimately requires a borrow (001, 010, 011, and 111) outputs bout_str = 0 instead of 1, causing exactly 4 FAIL rows and Errors = 4.")

add_h2("A.6 Part A Questions (6 pts)")
add_table(
    ["#", "Question & Answer"],
    [
        ["1", "Why compute expected {bout, diff} via {1'b0, a} - b - bin instead of copying dataflow equations? Copying the dataflow Boolean expression creates a circular check that would fail to catch a conceptual algebra error shared by both the DUT and testbench. Computing arithmetic subtraction directly from the specification independently validates all three HDL models."],
        ["2", "How does gates_hw4.vhd solve VHDL's lack of gate primitives, and why does structural need internal signals? VHDL has no built-in gate primitives like and/xor instantiations, so gates_hw4.vhd wraps Boolean expressions inside tiny reusable entities (inv, and2, xor2, etc.) instantiated via entity work.<gate>. Internal signals are required in the architecture header to interconnect gate outputs to downstream gate inputs because VHDL ports cannot be created inline."],
        ["3", "Why is there a wait for 10 ns after stimulus assignment in VHDL? In VHDL, signal assignments (a <= ..., b <= ...) schedule updates for the next delta/simulation cycle, not immediately within the current process step. Without wait for 10 ns (or at least wait for 0 ns), the assertions would read stale outputs from the previous loop iteration."],
        ["4", "Is default: needed in 3-bit Verilog case, and what happens without assigning every branch? For 3-bit 2-value inputs {0,1}, cases 000..111 are exhaustive, so default covers 3'b111 as well as simulation X/Z states. If any case/branch leaves an output unassigned inside always @(*), synthesis infers an unintended transparent latch to hold the old value."],
        ["5", "One entity with three architectures (VHDL) vs three modules (Verilog): how does the testbench select a model? In Verilog, each model is a distinct module name (full_sub_str, full_sub_df, full_sub_beh). In VHDL, all three share entity full_sub and the testbench picks the architecture explicitly in the instantiation: entity work.full_sub(structural) vs (dataflow) vs (behavioral)."],
        ["6", "Which flip-flop-free circuit of Part B could you build from two full subtractors? A 2-bit ripple-borrow subtractor (analogous to the 2-bit/4-bit ripple-carry adder rca4 in B4) cascades two 1-bit full subtractors by feeding bout of bit 0 into bin of bit 1."],
    ],
    col_widths=[0.4, 6.6]
)

doc.add_page_break()

# ==============================================================================
# PART B: DESIGN PROBLEMS B1 - B6
# ==============================================================================
add_h1("PART B — Design Problems (72 points)")

# ---------------- B1 ----------------
add_h2("Problem B1 — 4-Bit Prime-Number Detector (prime4)")
add_p("Detects 4-bit unsigned prime numbers n in {2, 3, 5, 7, 11, 13}, outputting p = 1 for primes and p = 0 otherwise.")
tt_b1 = [[str(i), f"{i:04b}", "1" if i in (2,3,5,7,11,13) else "0",
          str(i+8), f"{i+8:04b}", "1" if (i+8) in (2,3,5,7,11,13) else "0"] for i in range(8)]
add_table(["n", "n3 n2 n1 n0", "p", "n", "n3 n2 n1 n0", "p"], tt_b1)
add_img(os.path.join(MEDIA_DIR, "B1_kmap.png"), width_in=3.8, caption="B1 E1: 4-Variable K-Map (Minimal SOP)")
add_img(os.path.join(FIG_DIR, "image3.png"), width_in=4.8, caption="Figure 4 — Structural Circuit for prime4")
add_p("Another minimal cover? YES. Minterms 2, 11, and 13 make n3'n2'n1, n2'n1n0, and n2n1'n0 essential prime implicants, leaving only minterm 7 (0111). Pairing 7 with 3 gives n3'n1n0 (Figure 4), while pairing 7 with 5 gives the alternative minimal cover n3'n2n0: p = n3'n2'n1 + n3'n2n0 + n2n1'n0 + n2'n1n0.")
add_code_box("B1 Verilog — design.sv", read_src("B1_Prime4", "verilog", "design.sv"))
add_code_box("B1 Verilog — testbench.sv", read_src("B1_Prime4", "verilog", "testbench.sv"))
add_code_box("B1 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B1_Prime4", "vhdl", "design.vhd")))
add_code_box("B1 VHDL — testbench.vhd", read_src("B1_Prime4", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B1_Prime4_verilog_log.png"), width_in=6.0, caption="B1 Verilog Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B1_Prime4_verilog_wave.png"), width_in=6.4, caption="B1 Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "B1_Prime4_vhdl_log.png"), width_in=6.0, caption="B1 VHDL Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B1_Prime4_vhdl_wave.png"), width_in=6.4, caption="B1 VHDL Waveform")
add_p("Share Links: DSD_HW4_EEEEIU22093_P1_V: https://www.edaplayground.com/x/p6Vr | DSD_HW4_EEEEIU22093_P1_H: https://www.edaplayground.com/x/dNUu")
add_p("Questions B1: (1) Using only 2-input gates: 3 inverters (n3', n2', n1') + 8 two-input AND gates (2 per 3-input term × 4 terms) + 3 two-input OR gates (for the 4-input OR tree) = 14 gates total (11 two-input gates + 3 inverters). (2) Trial division verifies primality directly from the mathematical definition without relying on K-map reduction, catching any K-map or Boolean simplification bug.", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ---------------- B2 ----------------
add_h2("Problem B2 — 3-to-8 Decoder with Enables, 74HC138 (dec138)")
add_p("Active-HIGH enable G1 and active-LOW enables G2A', G2B' control EN = G1 · G2A' · G2B'. When EN = 1, output Yi' = (EN · mi)' is 0 for i = A2A1A0 and 1 elsewhere; when EN = 0, all outputs Y7'..Y0' = 1111_1111.")
ft_b2 = [
    ["0","X","X","XXX","1111 1111"], ["X","1","X","XXX","1111 1111"], ["X","X","1","XXX","1111 1111"],
    ["1","0","0","000","1111 1110"], ["1","0","0","001","1111 1101"], ["1","0","0","010","1111 1011"],
    ["1","0","0","011","1111 0111"], ["1","0","0","100","1110 1111"], ["1","0","0","101","1101 1111"],
    ["1","0","0","110","1011 1111"], ["1","0","0","111","0111 1111"],
]
add_table(["G1", "G2A'", "G2B'", "A2 A1 A0", "Y7' ... Y0'"], ft_b2)
add_img(os.path.join(FIG_DIR, "image4.png"), width_in=3.8, caption="Figure 5 — 74HC138 Structural Circuit")
add_p("Dataflow Shift Explanation: In Verilog, ~(8'b1 << a) shifts 0000_0001 left by a positions (0..7) and bitwise-inverts it so only bit a is 0. In VHDL, to_unsigned(1, 8) is shifted left by to_integer(unsigned(a)), converted back to std_logic_vector, and inverted; otherwise (others => '1') outputs FF.")
add_code_box("B2 Verilog — design.sv", read_src("B2_Dec138", "verilog", "design.sv"))
add_code_box("B2 Verilog — testbench.sv", read_src("B2_Dec138", "verilog", "testbench.sv"))
add_code_box("B2 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B2_Dec138", "vhdl", "design.vhd")))
add_code_box("B2 VHDL — testbench.vhd", read_src("B2_Dec138", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B2_Dec138_verilog_log.png"), width_in=6.0, caption="B2 Verilog Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B2_Dec138_verilog_wave.png"), width_in=6.4, caption="B2 Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "B2_Dec138_vhdl_log.png"), width_in=6.0, caption="B2 VHDL Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B2_Dec138_vhdl_wave.png"), width_in=6.4, caption="B2 VHDL Waveform")
add_p("Share Links: DSD_HW4_EEEEIU22093_P2_V: https://www.edaplayground.com/x/NFg6 | DSD_HW4_EEEEIU22093_P2_H: https://www.edaplayground.com/x/Ze7d")
add_p("Questions B2: (1) 4-to-16 decoder from two 74HC138s + 1 inverter: tie A[2:0] to both decoders' A[2:0], tie G2B' = 0 on both, connect global enable EN to G1 (or G2A'), and use A[3] on G2A' of chip 0 (low 0..7) and inverted A[3]' on G2A' of chip 1 (high 8..15) [equivalently A[3]' -> G1 of chip 0, A[3] -> G1 of chip 1]. (2) Real decoders use active-LOW outputs because external memory/chip-select pins (CS#) are active-LOW and NAND gates are faster/smaller in CMOS than AND gates; multiple enables allow glueless address-decoding expansion without extra glue logic.", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ---------------- B3 ----------------
add_h2("Problem B3 — BCD to Excess-3 Converter (bcd2xs3)")
add_p("Converts valid BCD digit b[3:0] (0..9) into Excess-3 x = b + 3; invalid codes 10..15 are don't cares.")
tt_b3 = [[str(i), f"{i:04b}", f"{i+3:04b}", str(i+8), f"{i+8:04b}", f"{i+11:04b}" if i+8 <= 9 else "d d d d"] for i in range(8)]
add_table(["b", "b3 b2 b1 b0", "x3 x2 x1 x0", "b", "b3 b2 b1 b0", "x3 x2 x1 x0"], tt_b3)
add_img(os.path.join(MEDIA_DIR, "B3_kmap_x3.png"), width_in=3.4, caption="B3 K-Map for x3")
add_img(os.path.join(MEDIA_DIR, "B3_kmap_x2.png"), width_in=3.4, caption="B3 K-Map for x2")
add_p("From the four K-maps with don't cares (10..15): x3 = b3 + b2b1 + b2b0; x2 = b2'b1 + b2'b0 + b2b1'b0'; x1 = b1b0 + b1'b0'; x0 = b0'.")
add_img(os.path.join(FIG_DIR, "image5.png"), width_in=4.5, caption="Figure 6 — Minimized Structural Circuit for bcd2xs3")
add_code_box("B3 Verilog — design.sv", read_src("B3_Bcd2Xs3", "verilog", "design.sv"))
add_code_box("B3 Verilog — testbench.sv", read_src("B3_Bcd2Xs3", "verilog", "testbench.sv"))
add_code_box("B3 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B3_Bcd2Xs3", "vhdl", "design.vhd")))
add_code_box("B3 VHDL — testbench.vhd", read_src("B3_Bcd2Xs3", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B3_Bcd2Xs3_verilog_log.png"), width_in=6.0, caption="B3 Verilog Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B3_Bcd2Xs3_verilog_wave.png"), width_in=6.4, caption="B3 Verilog Waveform (x_beh = X for 10..15)")
add_img(os.path.join(MEDIA_DIR, "B3_Bcd2Xs3_vhdl_log.png"), width_in=6.0, caption="B3 VHDL Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B3_Bcd2Xs3_vhdl_wave.png"), width_in=6.4, caption="B3 VHDL Waveform (x_beh = '-' for 10..15)")
add_p("Share Links: DSD_HW4_EEEEIU22093_P3_V: https://www.edaplayground.com/x/Caja | DSD_HW4_EEEEIU22093_P3_H: https://www.edaplayground.com/x/JXJq")
add_p("Questions B3: (1) No, b = 13 (1101) is an invalid BCD input whose output is a don't-care: the structural gate circuit deterministically resolves don't-care cells to concrete logic values (1000) to minimize gates, whereas the behavioral model explicitly outputs 4'bxxxx / '----'. The testbench only asserts correctness on valid BCD inputs 0..9. (2) Self-complementing check: 2 -> XS3 = 0101 (5), and 9's complement of 2 is 7 -> XS3 = 1010 (10), which is the exact bitwise NOT of 0101!", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ---------------- B4 ----------------
add_h2("Problem B4 — One-Digit BCD Adder (bcdadd)")
add_p("Hierarchical design: fa_gate -> rca4 (4-bit ripple-carry adder) -> bcdadd (binary adder + correction c = k + z3·z2 + z3·z1 + second adder adding 0110 when c = 1).")
tt_b4 = [
    ["3","4","0","7","0 0111","0","0 0111"],
    ["5","5","0","10","0 1010","1","1 0000"],
    ["9","8","0","17","1 0001","1","1 0111"],
    ["9","9","1","19","1 0011","1","1 1001"],
    ["7","2","1","10","0 1010","1","1 0000"],
    ["6","6","0","12","0 1100","1","1 0010"],
]
add_table(["a", "b", "cin", "z (bin)", "k z3z2z1z0", "c", "cout s (BCD)"], tt_b4)
add_img(os.path.join(MEDIA_DIR, "B4_kmap_c.png"), width_in=3.5, caption="B4 K-Map for Correction c (k = 0)")
add_p("Why k = 1 always needs correction: If carry-out k = 1 from the 4-bit binary adder, then z >= 16, which always exceeds 9 and therefore unconditionally requires adding 6 (and setting cout = 1). Thus c = k + z3·z2 + z3·z1.")
add_img(os.path.join(FIG_DIR, "image6.png"), width_in=5.2, caption="Figure 7 — Hierarchical BCD Adder Block Diagram")
add_code_box("B4 Verilog — design.sv", read_src("B4_BcdAdd", "verilog", "design.sv"))
add_code_box("B4 Verilog — testbench.sv", read_src("B4_BcdAdd", "verilog", "testbench.sv"))
add_code_box("B4 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B4_BcdAdd", "vhdl", "design.vhd")))
add_code_box("B4 VHDL — testbench.vhd", read_src("B4_BcdAdd", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B4_BcdAdd_verilog_log.png"), width_in=6.0, caption="B4 Verilog Log (200 cases, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B4_BcdAdd_verilog_wave.png"), width_in=6.4, caption="B4 Verilog Waveform (First 250 ns)")
add_img(os.path.join(MEDIA_DIR, "B4_BcdAdd_vhdl_log.png"), width_in=6.0, caption="B4 VHDL Log (200 cases, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B4_BcdAdd_vhdl_wave.png"), width_in=6.4, caption="B4 VHDL Waveform (First 250 ns)")
add_p("Share Links: DSD_HW4_EEEEIU22093_P4_V: https://www.edaplayground.com/x/QTt5 | DSD_HW4_EEEEIU22093_P4_H: https://www.edaplayground.com/x/gfEe")
add_p("Questions B4: (1) A 2-digit (00–99) BCD adder simply cascades two 1-digit bcdadd modules by connecting cout of the units digit to cin of the tens digit (with the tens cout becoming the hundreds carry). (2) Structural models restrict building blocks to gate primitives and sub-blocks; integer modulo 10 (%) is not a primitive hardware gate and would synthesize huge divider hardware instead of the minimal +6 correction.", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ---------------- B5 ----------------
add_h2("Problem B5 — 4-Bit LFSR with Load and Enable (lfsr4)")
add_p("Maximal-length 4-bit Fibonacci LFSR with polynomial x^4 + x^3 + 1 (feedback fb = q3 ^ q2). Async rst = 1 resets q to 0001; rising clk: load > en > hold.")
lfsr_seq = [1, 2, 4, 9, 3, 6, 13, 10, 5, 11, 7, 15, 14, 12, 8, 1]
add_table(
    ["Clock", "0(rst)", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15"],
    [
        ["q (hex)"] + [f"{v:X}" for v in lfsr_seq],
        ["fb"] + [str(((v>>3)^(v>>2))&1) for v in lfsr_seq[:-1]] + ["-"],
    ]
)
add_p("Lock-up at 0000: If q ever becomes 0000, then fb = 0 ^ 0 = 0, so shifting continuously feeds 0 back into q0, trapping the LFSR at 0000 permanently unless rst or load recovers it.")
add_img(os.path.join(FIG_DIR, "image7.png"), width_in=5.5, caption="Figure 8 — Structural LFSR Circuit (MUX2 + dffs/dffr)")
add_code_box("B5 Verilog — design.sv", read_src("B5_Lfsr4", "verilog", "design.sv"))
add_code_box("B5 Verilog — testbench.sv", read_src("B5_Lfsr4", "verilog", "testbench.sv"))
add_code_box("B5 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B5_Lfsr4", "vhdl", "design.vhd")))
add_code_box("B5 VHDL — testbench.vhd", read_src("B5_Lfsr4", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B5_Lfsr4_verilog_log.png"), width_in=6.0, caption="B5 Verilog Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B5_Lfsr4_verilog_wave.png"), width_in=6.4, caption="B5 Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "B5_Lfsr4_vhdl_log.png"), width_in=6.0, caption="B5 VHDL Log (Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B5_Lfsr4_vhdl_wave.png"), width_in=6.4, caption="B5 VHDL Waveform")
add_p("Share Links: DSD_HW4_EEEEIU22093_P5_V: https://www.edaplayground.com/x/Ejs8 | DSD_HW4_EEEEIU22093_P5_H: https://www.edaplayground.com/x/FHdW")
add_p("Questions B5: (1) q0 must reset to 1 so the initial seed is non-zero (0001), avoiding the 0000 all-zero lock-up state. (2) Implemented using async-set flip-flops dff_s (Verilog) and dffs (VHDL) for q0, and dff_r / dffr for q1–q3. (3) Two common uses of LFSRs: Built-In Self-Test (BIST) pseudo-random test-pattern generation and CRC / stream scrambling in communications.", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ---------------- B6 ----------------
add_h2("Problem B6 — Moore \"1101\" Overlapping Sequence Detector (det1101)")
add_p("Detects overlapping '1101' sequences in serial input x; Moore output z = 1 during the clock cycle after '1101' completes (S4).")
add_table(
    ["Present State", "Meaning", "Next (x = 0)", "Next (x = 1)", "z"],
    [
        ["S0", "nothing yet", "S0", "S1", "0"],
        ["S1", "\"1\"", "S0", "S2", "0"],
        ["S2", "\"11\"", "S3", "S2", "0"],
        ["S3", "\"110\"", "S0", "S4", "0"],
        ["S4", "\"1101\"", "S0", "S2", "1"],
    ]
)
add_p("One-hot next-state equations (s0 resets to 1; s1..s4 reset to 0): n0 = x'·(s0 + s1 + s3 + s4), n1 = x·s0, n2 = x·(s1 + s2 + s4), n3 = x'·s2, n4 = x·s3, z = s4.")
add_img(os.path.join(FIG_DIR, "image8.png"), width_in=4.6, caption="Figure 9 — Moore FSM State Diagram")
add_code_box("B6 Verilog — design.sv", read_src("B6_Det1101", "verilog", "design.sv"))
add_code_box("B6 Verilog — testbench.sv", read_src("B6_Det1101", "verilog", "testbench.sv"))
add_code_box("B6 VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("B6_Det1101", "vhdl", "design.vhd")))
add_code_box("B6 VHDL — testbench.vhd", read_src("B6_Det1101", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "B6_Det1101_verilog_log.png"), width_in=6.0, caption="B6 Verilog Log (5 detections, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B6_Det1101_verilog_wave.png"), width_in=6.4, caption="B6 Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "B6_Det1101_vhdl_log.png"), width_in=6.0, caption="B6 VHDL Log (5 detections, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "B6_Det1101_vhdl_wave.png"), width_in=6.4, caption="B6 VHDL Waveform")
add_p("Share Links: DSD_HW4_EEEEIU22093_P6_V: https://www.edaplayground.com/x/FqQu | DSD_HW4_EEEEIU22093_P6_H: https://www.edaplayground.com/x/YZYs")
add_p("Questions B6: (1) State encoding (one-hot, binary, or enumerated) is an internal representation choice; all three machines implement the exact same isomorphic state-transition graph and Moore output mapping, so their external output z matches at every clock cycle. (2) A Mealy detector requires only 4 states (S0='none', S1='1', S2='11', S3='110') because it asserts z = 1 combinationaly inside S3 while x = 1 (and transitions S3 -> S2 on x = 1), making Mealy z appear one clock cycle earlier than Moore z.", bold_prefix="E7 Answers: ")

doc.add_page_break()

# ==============================================================================
# PART C: 12 CONCEPT QUESTIONS
# ==============================================================================
add_h1("PART C — 12 Concept Questions (12 points)")
part_c_qa = [
    ["1", "VHDL signal vs variable inside a process: A signal schedules its new value only when the process suspends (all reads see the old value until wait/end process), whereas a variable updates immediately. Example:\n  a <= b; c <= a;  -- c gets OLD a (swap/pipeline)\n  va := b; vc := va; -- vc gets NEW b immediately"],
    ["2", "Verilog = vs <=: Use blocking (=) in combinational always @(*) blocks so sequential statements within the block evaluate top-to-bottom like software/wires; use non-blocking (<=) in clocked always @(posedge clk) blocks so all right-hand sides sample before any flip-flop updates, preventing race conditions."],
    ["3", "VHDL-2008 process (all): Automatically puts every signal read inside the process into the sensitivity list. With an incomplete sensitivity list in simulation, changing an omitted input fails to trigger the process (stale simulation output), whereas synthesis ignores the list and builds pure combinational logic—causing sim/synth mismatch."],
    ["4", "std_logic (9 values: U,X,0,1,Z,W,L,H,-) vs Verilog 4-value (0,1,X,Z): Uninitialized VHDL signals start at 'U' before time 0; Verilog regs start at 'x' (seen in B3 behavioral x=4'bxxxx for 10..15). VHDL B3 behavioral uses '-' (don't care) for 10..15."],
    ["5", "Why VHDL needs ieee.numeric_std: std_logic_vector is purely an array of bits with no signed/unsigned numerical meaning, enforcing strong typing. numeric_std defines unsigned/signed types with + / - / < / > arithmetic operators and to_integer / to_unsigned conversions, whereas Verilog treats vectors as unsigned bitstrings directly."],
    ["6", "rising_edge(clk) vs clk'event and clk='1' vs posedge clk for 'X' -> '1': rising_edge(clk) checks strictly for '0'/'L' -> '1'/'H' and returns FALSE for 'X' -> '1'. Both clk'event and clk='1' AND Verilog posedge clk return TRUE on 'X' -> '1', which can accidentally clock flip-flops at startup/reset release."],
    ["7", "Async vs Sync Reset DFF (4 fragments):\n• Verilog Async: always @(posedge clk or posedge rst) if (rst) q <= 0; else q <= d;\n• Verilog Sync:  always @(posedge clk) if (rst) q <= 0; else q <= d;\n• VHDL Async: process(clk, rst) begin if rst='1' then q<='0'; elsif rising_edge(clk) then q<=d; end if; end process;\n• VHDL Sync:  process(clk) begin if rising_edge(clk) then if rst='1' then q<='0'; else q<=d; end if; end if; end process;"],
    ["8", "Inferred latch: Occurs when a combinational block fails to assign an output on every path.\n• Verilog buggy: always @(*) if (en) y = d;  --> Fix: add else y = 1'b0; (or default at top).\n• VHDL buggy: process(all) begin if en='1' then y<=d; end if; end process; --> Fix: add y <= '0'; before if."],
    ["9", "Why a testbench has no ports & how each ends: A testbench sits at the top of the simulation hierarchy as a self-contained closed world generating stimulus and checking DUT outputs, so it has no external pins. Verilog ends with $finish; VHDL-2008 ends with std.env.finish;."],
    ["10", "Moore vs Mealy glitch: Mealy outputs can glitch between clock edges because z is a combinational function of both current state and asynchronous/changing input x. In the Bonus Mealy TC waveform (around byte $14), when x becomes 1 while q=0, z jumps to 1 immediately and drops back down to 0 right after the rising clock edge sets q=1, forming a short pulse."],
    ["11", "One-hot vs binary encoding for 10 states: Binary uses ceil(log2(10)) = 4 flip-flops with denser, more complex next-state Boolean logic (functions of up to 4 state bits + inputs). One-hot uses 10 flip-flops (1 per state) but each next-state equation is very small and fast (OR of only the incoming transition AND terms)."],
    ["12", "Synthesis model vs why learn structural: Large designs are written in behavioral/RTL style (compact, readable, retargetable by synthesis). We still learn structural design to understand how gates, hierarchy, fan-in, critical paths, and flip-flop primitives actually map onto hardware and to debug low-level netlists."],
]
add_table(["#", "Concept Question & Complete Answer"], part_c_qa, col_widths=[0.4, 6.6])

doc.add_page_break()

# ==============================================================================
# BONUS: MEALY SERIAL TWO'S COMPLEMENTER
# ==============================================================================
add_h1("BONUS (+10 pts) — Mealy Serial Two's Complementer (tc)")
add_p("Computes two's complement serially, LSB first: copies bits up to and including the first '1' (state A, q=0), then inverts all subsequent bits (state B, q=1). Next-state and Mealy output: z = x ^ q, q_next = q | x.")
add_img(os.path.join(FIG_DIR, "image9.png"), width_in=4.2, caption="Figure 10 — Mealy State Diagram for Serial Two's Complementer")
add_code_box("Bonus Verilog — design.sv", read_src("Bonus_MealyTC", "verilog", "design.sv"))
add_code_box("Bonus Verilog — testbench.sv", read_src("Bonus_MealyTC", "verilog", "testbench.sv"))
add_code_box("Bonus VHDL — design.vhd (after gates_hw4.vhd)", strip_gates_header(read_src("Bonus_MealyTC", "vhdl", "design.vhd")))
add_code_box("Bonus VHDL — testbench.vhd", read_src("Bonus_MealyTC", "vhdl", "testbench.vhd"))
add_img(os.path.join(MEDIA_DIR, "Bonus_MealyTC_verilog_log.png"), width_in=6.0, caption="Bonus Verilog Log (8/8 numbers PASS, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "Bonus_MealyTC_verilog_wave.png"), width_in=6.4, caption="Bonus Verilog Waveform")
add_img(os.path.join(MEDIA_DIR, "Bonus_MealyTC_vhdl_log.png"), width_in=6.0, caption="Bonus VHDL Log (8/8 numbers PASS, Errors = 0)")
add_img(os.path.join(MEDIA_DIR, "Bonus_MealyTC_vhdl_wave.png"), width_in=6.4, caption="Bonus VHDL Waveform")
add_p("Share Links: DSD_HW4_EEEEIU22093_P7_V: https://www.edaplayground.com/x/wAhJ | DSD_HW4_EEEEIU22093_P7_H: https://www.edaplayground.com/x/eW87")
add_p("Explanation of the short pulse around the first 1 of $14 (0001_0100, LSB first): On bit 2 (the first '1'), x switches from 0 to 1 while the machine is still in state A (q = 0). Because z = x ^ q depends directly on x (Mealy property), z rises immediately to 1 before the rising clock edge. At the rising clock edge, q latches q_next = 0 | 1 = 1 (entering state B), so while x is still 1 during the second half of the cycle, z = 1 ^ 1 immediately drops back to 0—creating a half-cycle pulse. Is it harmful if sampled by a flip-flop? No, as long as the downstream flip-flop samples z on the rising clock edge (or at setup time before q updates) while z is stably 1; however, feeding an unregistered Mealy output asynchronously or to level-sensitive logic can cause false triggers.", bold_prefix="Bonus Waveform Question: ")

doc.save(OUT_DOCX)
print("Saved DOCX:", OUT_DOCX)

# Create clean ZIP submission containing per-problem verilog/ and vhdl/ source files
with zipfile.ZipFile(OUT_ZIP, "w", zipfile.ZIP_DEFLATED) as zf:
    for prob in ["PartA_FullSubtractor", "B1_Prime4", "B2_Dec138", "B3_Bcd2Xs3",
                 "B4_BcdAdd", "B5_Lfsr4", "B6_Det1101", "Bonus_MealyTC"]:
        for lang, files in [("verilog", ["design.sv", "testbench.sv"]),
                            ("vhdl",    ["design.vhd", "testbench.vhd"])]:
            for fn in files:
                src = os.path.join(HW4_DIR, prob, lang, fn)
                arc = f"{prob}/{lang}/{fn}"
                zf.write(src, arc)
print("Saved ZIP:", OUT_ZIP)
