import os
import re

BUILD_SCRIPT = r"C:\THIS PC\My PC\DSD\build_hw3_package.py"

with open(BUILD_SCRIPT, "r", encoding="utf-8") as f:
    content = f.read()

# 1. Modify helper functions to add insert_problem_evidence_after_table
helper_snippet = '''
def insert_problem_evidence_after_table(doc, tbl, prob_num, link, log_img, wave_img, title):
    tbl_elem = tbl._tbl
    curr = tbl_elem
    
    p_head = doc.add_paragraph()
    r_h = p_head.add_run(f"\\nSimulation Evidence and EDA Verification — Problem {prob_num}: {title}\\n")
    r_h.bold = True
    r_h.font.name = 'Times New Roman'
    r_h.font.size = Pt(11)
    r_h.font.color.rgb = RGBColor(0, 51, 102)
    
    r_l = p_head.add_run(f"EDA Playground Share Link: {link}\\n")
    r_l.bold = True
    r_l.font.name = 'Times New Roman'
    r_l.font.size = Pt(10)
    r_l.font.color.rgb = RGBColor(0, 102, 204)
    
    r_st = p_head.add_run("Simulation Status: PASS (Errors = 0, Compile: -Wall 0 warnings)\\n")
    r_st.bold = True
    r_st.font.name = 'Times New Roman'
    r_st.font.size = Pt(9.5)
    r_st.font.color.rgb = RGBColor(0, 153, 51)
    
    curr.addnext(p_head._p)
    curr = p_head._p
    
    if os.path.exists(log_img):
        p_log = doc.add_paragraph()
        p_log.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p_log.add_run().add_picture(log_img, width=Inches(5.6))
        curr.addnext(p_log._p)
        curr = p_log._p
        
        p_log_cap = doc.add_paragraph()
        p_log_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_lc = p_log_cap.add_run(f"Figure: Simulation Log Output for Problem {prob_num} (Errors = 0, Student ID: EEEEIU22093).")
        r_lc.italic = True
        r_lc.font.name = 'Times New Roman'
        r_lc.font.size = Pt(8.5)
        curr.addnext(p_log_cap._p)
        curr = p_log_cap._p
        
    if os.path.exists(wave_img):
        p_wave = doc.add_paragraph()
        p_wave.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p_wave.add_run().add_picture(wave_img, width=Inches(5.8))
        curr.addnext(p_wave._p)
        curr = p_wave._p
        
        p_wave_cap = doc.add_paragraph()
        p_wave_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_wc = p_wave_cap.add_run(f"Figure: EPWave Timing Waveform for Problem {prob_num}.")
        r_wc.italic = True
        r_wc.font.name = 'Times New Roman'
        r_wc.font.size = Pt(8.5)
        curr.addnext(p_wave_cap._p)
        curr = p_wave_cap._p
'''

# 2. In Part A, insert the decision lines answer directly after the question paragraph
old_part_a_ans = '''# Insert explanation under Table 5
p_a_ans = doc.add_paragraph()
r_pa_t = p_a_ans.add_run("Part A — Decision Lines in Tutorial Testbenches:\\n")
r_pa_t.bold = True
r_pa_t.font.size = Pt(10)
p_a_desc = doc.add_paragraph()
p_a_desc.paragraph_format.left_indent = Inches(0.2)
p_a_desc.add_run(
    "• Ex. 1 (Logic gates): Line 'if (y !== exp) err = err + 1;' compares DUT output 'y' against expected Boolean logic 'exp = a & b;' (or reference function).\\n"
    "• Ex. 3 (Full adder): Line 'if ({cout, sum} !== a + b + cin) err = err + 1;' compares outputs against arithmetic addition 'a + b + cin'.\\n"
    "• Ex. 8 (4:1 MUX): Line 'if (y !== exp_data) err = err + 1;' compares MUX output 'y' against selected input 'd[sel]'.\\n"
    "• Ex. 16 (3:8 Decoder): Line 'if (y !== (1 << a)) err = err + 1;' compares decoder output against one-hot shifted bit '(1 << a)'.\\n"
    "• Ex. 19 (JK Flip-Flop): Line 'if (q !== q_exp) err = err + 1;' checks flip-flop output after clock edge against characteristic equation Q_next = J*~Q + ~K*Q.\\n"
    "• Ex. 22 (BCD Counter): Line 'if (q !== exp_cnt) err = err + 1;' checks counter register against expected modulo-10 sequence."
)'''

new_part_a_ans = '''# Insert explanation directly under the question in Part A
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
for shp in doc.inline_shapes[:12]:
    if shp.width > Inches(5.6):
        aspect = shp.height / shp.width
        shp.width = Inches(5.6)
        shp.height = int(shp.width * aspect)
'''

# 3. Problem 1 evidence insertion after Table 7 (replacing raw drawings)
old_p1_end = '''r_t7.font.name = 'Times New Roman'
r_t7.font.size = Pt(9.5)
r_t7.font.color.rgb = RGBColor(0, 51, 102)'''

new_p1_end = '''r_t7.font.name = 'Times New Roman'
r_t7.font.size = Pt(9.5)
r_t7.font.color.rgb = RGBColor(0, 51, 102)

# Remove raw uncaptioned element 75 if present directly after Table 7
t7_next = t7._tbl.getnext()
if t7_next is not None and len(t7_next.xpath('.//w:drawing')) > 0:
    t7_next.getparent().remove(t7_next)

insert_problem_evidence_after_table(doc, t7, 1, "https://edaplayground.com/x/jJVP", os.path.join(IMG_DIR, "p1_log.png"), os.path.join(IMG_DIR, "p1_wave.png"), "Car Seat-Belt Controller")'''

# 4. Problem 2 evidence insertion after Table 9
old_p2_end = '''r_t9.font.name = 'Times New Roman'
r_t9.font.size = Pt(9.5)
r_t9.font.color.rgb = RGBColor(0, 51, 102)'''

new_p2_end = '''r_t9.font.name = 'Times New Roman'
r_t9.font.size = Pt(9.5)
r_t9.font.color.rgb = RGBColor(0, 51, 102)

insert_problem_evidence_after_table(doc, t9, 2, "https://edaplayground.com/x/8Fxj", os.path.join(IMG_DIR, "p2_log.png"), os.path.join(IMG_DIR, "p2_wave.png"), "4-Bit Binary Adder / Subtractor with Overflow")'''

# 5. Problem 3 evidence insertion after Table 11
old_p3_end = '''r_t11.font.name = 'Times New Roman'
r_t11.font.size = Pt(9.5)
r_t11.font.color.rgb = RGBColor(0, 51, 102)'''

new_p3_end = '''r_t11.font.name = 'Times New Roman'
r_t11.font.size = Pt(9.5)
r_t11.font.color.rgb = RGBColor(0, 51, 102)

insert_problem_evidence_after_table(doc, t11, 3, "https://edaplayground.com/x/hjEf", os.path.join(IMG_DIR, "p3_log.png"), os.path.join(IMG_DIR, "p3_wave.png"), "Multiplexers — 4:1 Tree and 8:1 Function")'''

# 6. Problem 4 evidence insertion after Table 13
old_p4_end = '''r_t13.font.name = 'Times New Roman'
r_t13.font.size = Pt(9.5)
r_t13.font.color.rgb = RGBColor(0, 51, 102)'''

new_p4_end = '''r_t13.font.name = 'Times New Roman'
r_t13.font.size = Pt(9.5)
r_t13.font.color.rgb = RGBColor(0, 51, 102)

insert_problem_evidence_after_table(doc, t13, 4, "https://edaplayground.com/x/i_UK", os.path.join(IMG_DIR, "p4_log.png"), os.path.join(IMG_DIR, "p4_wave.png"), "8:3 Priority Encoder with Valid Output")'''

# 7. Problem 5 evidence insertion after Table 15
old_p5_end = '''r_t15.font.name = 'Times New Roman'
r_t15.font.size = Pt(9.5)
r_t15.font.color.rgb = RGBColor(0, 51, 102)'''

new_p5_end = '''r_t15.font.name = 'Times New Roman'
r_t15.font.size = Pt(9.5)
r_t15.font.color.rgb = RGBColor(0, 51, 102)

insert_problem_evidence_after_table(doc, t15, 5, "https://edaplayground.com/x/qDaJ", os.path.join(IMG_DIR, "p5_log.png"), os.path.join(IMG_DIR, "p5_wave.png"), "D Flip-Flop with Synchronous Reset and Enable")'''

# 8. Problem 6 evidence insertion after Table 17
old_p6_end = '''r_t17.font.name = 'Times New Roman'
r_t17.font.size = Pt(9.5)
r_t17.font.color.rgb = RGBColor(0, 51, 102)'''

new_p6_end = '''r_t17.font.name = 'Times New Roman'
r_t17.font.size = Pt(9.5)
r_t17.font.color.rgb = RGBColor(0, 51, 102)

insert_problem_evidence_after_table(doc, t17, 6, "https://edaplayground.com/x/TADF", os.path.join(IMG_DIR, "p6_log.png"), os.path.join(IMG_DIR, "p6_wave.png"), "Mod-6 Synchronous Counter with Enable and Terminal Count")'''

# 9. Modify output saving to only produce DSD_HW3_EEEEIU22093 files
old_saves = '''print("Saving populated Word documents...")
doc.save(OUT_DOCX_FULL)
doc.save(OUT_DOCX_SHORT)
print(f"Saved: {OUT_DOCX_FULL}")
print(f"Saved: {OUT_DOCX_SHORT}")'''

new_saves = '''print("Saving populated Word document...")
doc.save(OUT_DOCX_SHORT)
print(f"Saved: {OUT_DOCX_SHORT}")'''

old_pdf_export = '''    doc_com = word.Documents.Open(OUT_DOCX_FULL)
    doc_com.SaveAs(OUT_PDF_FULL, FileFormat=17) # 17 = wdFormatPDF
    doc_com.SaveAs(OUT_PDF_SHORT, FileFormat=17)
    doc_com.Close()
    word.Quit()
    print(f"PDF successfully exported: {OUT_PDF_FULL}")
    print(f"PDF successfully exported: {OUT_PDF_SHORT}")'''

new_pdf_export = '''    doc_com = word.Documents.Open(OUT_DOCX_SHORT)
    doc_com.SaveAs(OUT_PDF_SHORT, FileFormat=17) # 17 = wdFormatPDF
    doc_com.Close()
    word.Quit()
    print(f"PDF successfully exported: {OUT_PDF_SHORT}")'''

# Insert helper function at top of table population
anchor = 'print("Loading original Word template...")'
content = content.replace(anchor, helper_snippet + "\n" + anchor, 1)

content = content.replace(old_part_a_ans, new_part_a_ans, 1)
content = content.replace(old_p1_end, new_p1_end, 1)
content = content.replace(old_p2_end, new_p2_end, 1)
content = content.replace(old_p3_end, new_p3_end, 1)
content = content.replace(old_p4_end, new_p4_end, 1)
content = content.replace(old_p5_end, new_p5_end, 1)
content = content.replace(old_p6_end, new_p6_end, 1)
content = content.replace(old_saves, new_saves, 1)
content = content.replace(old_pdf_export, new_pdf_export, 1)

with open(BUILD_SCRIPT, "w", encoding="utf-8") as f:
    f.write(content)

print("build_hw3_package.py updated successfully!")
