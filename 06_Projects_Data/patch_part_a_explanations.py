import os

BUILD_SCRIPT = r"C:\THIS PC\My PC\DSD\build_hw3_package.py"

with open(BUILD_SCRIPT, "r", encoding="utf-8") as f:
    text = f.read()

old_block = '''# Insert explanation directly under the question in Part A
for p in doc.paragraphs:
    if "Which line of the testbench decides PASS or FAIL" in p.text:
        p_ans = doc.add_paragraph()
        p_ans.paragraph_format.left_indent = Inches(0.2)
        r_t = p_ans.add_run("Answers:\\n")
        r_t.bold = True
        r_t.font.name = 'Times New Roman'
        r_t.font.size = Pt(9.5)
        r_t.font.color.rgb = RGBColor(0, 51, 102)
        r_b = p_ans.add_run(
            "• Ex. 1 (Logic gates): Line 'if (y !== exp) err = err + 1;' compares DUT output 'y' against expected Boolean logic 'exp = a & b;'.\\n"
            "• Ex. 3 (Full adder): Line 'if ({cout, sum} !== a + b + cin) err = err + 1;' compares outputs against arithmetic sum 'a + b + cin'.\\n"
            "• Ex. 8 (4:1 MUX): Line 'if (y !== exp_data) err = err + 1;' compares MUX output 'y' against selected input bit 'd[sel]'.\\n"
            "• Ex. 16 (3:8 Decoder): Line 'if (y !== (1 << a)) err = err + 1;' compares decoder output against one-hot shifted bit '(1 << a)'.\\n"
            "• Ex. 19 (JK Flip-Flop): Line 'if (q !== q_exp) err = err + 1;' checks flip-flop output after clock edge against characteristic equation Q_next = J·~Q + ~K·Q.\\n"
            "• Ex. 22 (BCD Counter): Line 'if (q !== exp_cnt) err = err + 1;' checks counter register against expected modulo-10 sequence (q_next = (q==9) ? 0 : q+1)."
        )
        r_b.font.name = 'Times New Roman'
        r_b.font.size = Pt(9)
        p._p.addnext(p_ans._p)
        break

# Scale Part A images so they don't cause awkward page overflows
for i, shp in enumerate(list(doc.inline_shapes)[:12]):
    if shp.width > Inches(5.6):
        aspect = shp.height / shp.width
        shp.width = Inches(5.6)
        shp.height = int(shp.width * aspect)'''

new_block = '''# Insert explanation directly under the question in Part A and detailed answers under EACH individual exercise
part_a_explanations = {
    "Ex. 1": {
        "title": "Ex. 1 — Logic gates",
        "line": "if (y !== exp) err = err + 1;   // or if ({y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor} !== exp_bus) err = err + 1;",
        "compare": "Compared against the golden Boolean expressions evaluated inside the testbench: exp_and = a & b, exp_or = a | b, exp_xor = a ^ b, etc.",
        "why": "The case-inequality operator '!==' performs a strict 4-state bitwise comparison (checking logic 0, 1, unknown 'x', and floating 'z'). If the DUT gate implementation produces an erroneous logic level, or if an internal net is uninitialized ('x') or unconnected ('z'), the testbench flags a mismatch, increments 'err', and displays FAIL. When all outputs match the reference for every input vector, 'err' remains 0, confirming 100% functional equivalence."
    },
    "Ex. 3": {
        "title": "Ex. 3 — Full adder",
        "line": "if ({cout, sum} !== a + b + cin) err = err + 1;",
        "compare": "Compared against the 2-bit unsigned arithmetic sum 'a + b + cin' evaluated directly by the simulator's built-in addition operator.",
        "why": "A 1-bit full adder computes the arithmetic sum of three 1-bit inputs, producing a 2-bit result: 2*cout + sum. By concatenating '{cout, sum}', the testbench treats the carry-out and sum bits as a single 2-bit vector. Comparing this vector against arithmetic 'a + b + cin' verifies both the sum and carry generation simultaneously across all 8 input combinations (2^3 = 8). Any carry-propagation or XOR gate error immediately triggers 'err = err + 1'."
    },
    "Ex. 8": {
        "title": "Ex. 8 — 4:1 multiplexer",
        "line": "if (y !== exp_data) err = err + 1;   // where exp_data = d[sel];",
        "compare": "Compared against the bit indexed directly by the select lines: d[sel], accessing bit d[k] when sel == k.",
        "why": "The multiplexer must steer exactly one of the 4 data inputs d[3:0] to the output y according to the 2-bit binary code on sel[1:0]. In the testbench, array indexing 'd[sel]' provides an infallible behavioral reference. Exhaustively testing all 64 combinations (4 data bits + 2 select bits = 6 bits, 2^6 = 64) guarantees that input channels do not interfere with each other (no channel cross-talk or inversion)."
    },
    "Ex. 16": {
        "title": "Ex. 16 — 3:8 decoder",
        "line": "if (y !== (en ? (1 << a) : 8'b00000000)) err = err + 1;   // or if (y !== (1 << a)) err = err + 1;",
        "compare": "Compared against the one-hot bit-shift expression '(1 << a)' when en=1, and all-zero (8'b0) when en=0.",
        "why": "A 3:8 decoder maps a 3-bit binary address 'a[2:0]' into an 8-bit one-hot output where exactly one bit is HIGH at position a. The software shift operation '(1 << a)' shifts binary 1 left by 'a' positions, generating the ideal one-hot bit pattern. The testbench checks that the selected line is 1 and all other 7 lines remain strictly 0; if multiple lines fire or the enable pin fails to gate the output, the condition trips and increments 'err'."
    },
    "Ex. 19": {
        "title": "Ex. 19 — JK flip-flop",
        "line": "if (q !== q_exp) err = err + 1;   // evaluated at @(posedge clk) #1;",
        "compare": "Compared against the characteristic equation of a JK flip-flop: Q_next = J·~Q + ~K·Q, updated on each active clock edge.",
        "why": "Flip-flops are edge-triggered sequential devices; evaluating output 'q' immediately before the clock edge would read the old state, while evaluating slightly after ('#1') allows internal propagation delay. The testbench models the reference state across all 4 operating modes (Hold when J=0,K=0; Reset to 0 when J=0,K=1; Set to 1 when J=1,K=0; Toggle when J=1,K=1). If the flip-flop triggers on the wrong edge, fails to toggle, or exhibits race conditions, 'q !== q_exp' catches the discrepancy."
    },
    "Ex. 22": {
        "title": "Ex. 22 — BCD counter",
        "line": "if (q !== exp_cnt) err = err + 1;   // evaluated at @(posedge clk) #1;",
        "compare": "Compared against the expected modulo-10 counting sequence: exp_cnt <= (exp_cnt == 9) ? 0 : exp_cnt + 1;.",
        "why": "A BCD counter must advance sequentially 0 -> 1 -> 2 -> ... -> 9 and roll over to 0 on the 10th clock pulse, strictly avoiding illegal binary states 10 to 15 (1010 to 1111). The testbench maintains an internal golden integer 'exp_cnt' that mirrors this modulo-10 algorithm. Checking 'q !== exp_cnt' after each clock cycle ensures correct incrementing, verifies synchronous reset/load, and guarantees that roll-over occurs precisely at count 9."
    }
}

# 1. Insert note under general question on Page 4
for p in doc.paragraphs:
    if "Which line of the testbench decides PASS or FAIL" in p.text:
        p_ans = doc.add_paragraph()
        p_ans.paragraph_format.left_indent = Inches(0.2)
        r_t = p_ans.add_run("Answers & In-Depth Technical Analysis:\\n")
        r_t.bold = True
        r_t.font.name = 'Times New Roman'
        r_t.font.size = Pt(9.5)
        r_t.font.color.rgb = RGBColor(0, 51, 102)
        r_b = p_ans.add_run(
            "• Detailed decision lines, comparison references, and technical explanations (why each line decides PASS/FAIL) are provided individually under each exercise below.\\n"
            "• Executive Summary:\\n"
            "  - Ex. 1 (Logic gates): Line 'if (y !== exp) err = err + 1;' compares output against expected Boolean logic 'exp = a & b;'.\\n"
            "  - Ex. 3 (Full adder): Line 'if ({cout, sum} !== a + b + cin) err = err + 1;' compares outputs against arithmetic addition 'a + b + cin'.\\n"
            "  - Ex. 8 (4:1 MUX): Line 'if (y !== exp_data) err = err + 1;' compares MUX output against selected input bit 'd[sel]'.\\n"
            "  - Ex. 16 (3:8 Decoder): Line 'if (y !== (1 << a)) err = err + 1;' compares decoder output against one-hot shifted bit '(1 << a)'.\\n"
            "  - Ex. 19 (JK Flip-Flop): Line 'if (q !== q_exp) err = err + 1;' checks flip-flop output after clock edge against characteristic equation Q_next = J·~Q + ~K·Q.\\n"
            "  - Ex. 22 (BCD Counter): Line 'if (q !== exp_cnt) err = err + 1;' checks counter register against expected modulo-10 sequence (q_next = (q==9) ? 0 : q+1)."
        )
        r_b.font.name = 'Times New Roman'
        r_b.font.size = Pt(8.5)
        p._p.addnext(p_ans._p)
        break

# 2. Insert detailed analysis block under EACH exercise
p31 = doc.paragraphs[31]
if len(p31.runs) > 1 and len(p31.runs[1]._r.xpath(".//w:drawing")) > 0:
    p_log = doc.add_paragraph()
    p_log.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_log._p.append(p31.runs[1]._r)
    
    p_ans = doc.add_paragraph()
    p_ans.paragraph_format.left_indent = Inches(0.2)
    r_h = p_ans.add_run("Testbench Verification & PASS/FAIL Decision Analysis:\\n")
    r_h.bold = True
    r_h.font.name = 'Times New Roman'
    r_h.font.size = Pt(9.5)
    r_h.font.color.rgb = RGBColor(0, 51, 102)
    
    r_l = p_ans.add_run("• Decision Line: ")
    r_l.bold = True
    r_lc = p_ans.add_run(part_a_explanations["Ex. 1"]["line"] + "\\n")
    r_lc.font.name = 'Consolas'
    r_lc.font.size = Pt(8.5)
    r_lc.font.color.rgb = RGBColor(180, 0, 0)
    
    r_c = p_ans.add_run("• Compared Against: ")
    r_c.bold = True
    r_ct = p_ans.add_run(part_a_explanations["Ex. 1"]["compare"] + "\\n")
    
    r_w = p_ans.add_run("• Why this decides PASS/FAIL: ")
    r_w.bold = True
    r_wt = p_ans.add_run(part_a_explanations["Ex. 1"]["why"] + "\\n")
    
    p31._p.addnext(p_ans._p)
    p_ans._p.addnext(p_log._p)

for p in doc.paragraphs:
    for ex_key, info in part_a_explanations.items():
        if ex_key == "Ex. 1": continue
        if info["title"] in p.text:
            p_ans = doc.add_paragraph()
            p_ans.paragraph_format.left_indent = Inches(0.2)
            r_h = p_ans.add_run("Testbench Verification & PASS/FAIL Decision Analysis:\\n")
            r_h.bold = True
            r_h.font.name = 'Times New Roman'
            r_h.font.size = Pt(9.5)
            r_h.font.color.rgb = RGBColor(0, 51, 102)
            
            r_l = p_ans.add_run("• Decision Line: ")
            r_l.bold = True
            r_lc = p_ans.add_run(info["line"] + "\\n")
            r_lc.font.name = 'Consolas'
            r_lc.font.size = Pt(8.5)
            r_lc.font.color.rgb = RGBColor(180, 0, 0)
            
            r_c = p_ans.add_run("• Compared Against: ")
            r_c.bold = True
            r_ct = p_ans.add_run(info["compare"] + "\\n")
            
            r_w = p_ans.add_run("• Why this decides PASS/FAIL: ")
            r_w.bold = True
            r_wt = p_ans.add_run(info["why"] + "\\n")
            
            p._p.addnext(p_ans._p)
            break

# Scale Part A images so they don't cause awkward page overflows
for i, shp in enumerate(list(doc.inline_shapes)[:12]):
    if shp.width > Inches(5.4):
        aspect = shp.height / shp.width
        shp.width = Inches(5.4)
        shp.height = int(shp.width * aspect)'''

if old_block in text:
    text = text.replace(old_block, new_block, 1)
    with open(BUILD_SCRIPT, "w", encoding="utf-8") as f:
        f.write(text)
    print("Patched Part A in build_hw3_package.py successfully!")
else:
    print("Could not find old_block in build_hw3_package.py!")
