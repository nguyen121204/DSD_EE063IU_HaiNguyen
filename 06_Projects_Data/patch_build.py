# Patch build_hw3_package.py to add inline simulation evidence
with open(r"C:\THIS PC\My PC\DSD\build_hw3_package.py", "r", encoding="utf-8") as f:
    text = f.read()

helper_code = '''
# --- HELPER FUNCTION: INSERT INLINE SIMULATION EVIDENCE DIRECTLY UNDER EACH PROBLEM ---
def insert_problem_evidence_after_table(doc, tbl, prob_num, link, log_img, wave_img, title):
    tbl_elem = tbl._tbl
    curr = tbl_elem
    
    p_head = doc.add_paragraph()
    r_h = p_head.add_run(f"\\nSimulation Evidence and EDA Verification — Problem {prob_num}: {title}\\n")
    r_h.bold = True
    r_h.font.size = Pt(11)
    r_h.font.color.rgb = RGBColor(0, 51, 102)
    
    r_l = p_head.add_run(f"EDA Playground Share Link: {link}\\n")
    r_l.bold = True
    r_l.font.size = Pt(10)
    r_l.font.color.rgb = RGBColor(0, 102, 204)
    
    r_st = p_head.add_run("Simulation Status: PASS (Errors = 0)\\n")
    r_st.bold = True
    r_st.font.size = Pt(9.5)
    r_st.font.color.rgb = RGBColor(0, 153, 51)
    
    curr.addnext(p_head._p)
    curr = p_head._p
    
    if os.path.exists(log_img):
        p_log = doc.add_paragraph()
        p_log.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p_log.add_run().add_picture(log_img, width=Inches(5.8))
        curr.addnext(p_log._p)
        curr = p_log._p
        
        p_log_cap = doc.add_paragraph()
        p_log_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_lc = p_log_cap.add_run(f"Figure: Simulation Log Output for Problem {prob_num} (Errors = 0, Student ID: EEEEIU22093).")
        r_lc.italic = True
        r_lc.font.size = Pt(8.5)
        curr.addnext(p_log_cap._p)
        curr = p_log_cap._p
        
    if os.path.exists(wave_img):
        p_wave = doc.add_paragraph()
        p_wave.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p_wave.add_run().add_picture(wave_img, width=Inches(6.0))
        curr.addnext(p_wave._p)
        curr = p_wave._p
        
        p_wave_cap = doc.add_paragraph()
        p_wave_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_wc = p_wave_cap.add_run(f"Figure: EPWave Timing Waveform for Problem {prob_num}.")
        r_wc.italic = True
        r_wc.font.size = Pt(8.5)
        curr.addnext(p_wave_cap._p)
        curr = p_wave_cap._p
'''

# 1. Update Problem 1 paragraph 66
old_t7 = "r_t7.font.color.rgb = RGBColor(0, 51, 102)"
new_t7 = '''r_t7.font.color.rgb = RGBColor(0, 51, 102)

if len(doc.paragraphs) > 66:
    p66 = doc.paragraphs[66]
    r_p1h = p66.add_run("\\nSimulation Evidence and EDA Verification — Problem 1: Car Seat-Belt Controller\\n")
    r_p1h.bold = True
    r_p1h.font.size = Pt(11)
    r_p1h.font.color.rgb = RGBColor(0, 51, 102)
    
    r_p1l = p66.add_run("EDA Playground Share Link: https://edaplayground.com/x/jJVP\\n")
    r_p1l.bold = True
    r_p1l.font.size = Pt(10)
    r_p1l.font.color.rgb = RGBColor(0, 102, 204)
    
    r_p1s = p66.add_run("Simulation Status: PASS (Errors = 0)\\n")
    r_p1s.bold = True
    r_p1s.font.size = Pt(9.5)
    r_p1s.font.color.rgb = RGBColor(0, 153, 51)
''' + helper_code

text = text.replace(old_t7, new_t7, 1)

# 2. Add after Table 9
old_t9 = "r_t9.font.color.rgb = RGBColor(0, 51, 102)"
new_t9 = '''r_t9.font.color.rgb = RGBColor(0, 51, 102)
insert_problem_evidence_after_table(doc, t9, 2, "https://edaplayground.com/x/8Fxj", os.path.join(IMG_DIR, "p2_log.png"), os.path.join(IMG_DIR, "p2_wave.png"), "4-Bit Binary Adder / Subtractor with Overflow")'''
text = text.replace(old_t9, new_t9, 1)

# 3. Add after Table 11
old_t11 = "r_t11.font.color.rgb = RGBColor(0, 51, 102)"
new_t11 = '''r_t11.font.color.rgb = RGBColor(0, 51, 102)
insert_problem_evidence_after_table(doc, t11, 3, "https://edaplayground.com/x/hjEf", os.path.join(IMG_DIR, "p3_log.png"), os.path.join(IMG_DIR, "p3_wave.png"), "Multiplexers — 4:1 Tree and 8:1 Function")'''
text = text.replace(old_t11, new_t11, 1)

# 4. Add after Table 13
old_t13 = "r_t13.font.color.rgb = RGBColor(0, 51, 102)"
new_t13 = '''r_t13.font.color.rgb = RGBColor(0, 51, 102)
insert_problem_evidence_after_table(doc, t13, 4, "https://edaplayground.com/x/i_UK", os.path.join(IMG_DIR, "p4_log.png"), os.path.join(IMG_DIR, "p4_wave.png"), "8:3 Priority Encoder with Valid Output")'''
text = text.replace(old_t13, new_t13, 1)

# 5. Add after Table 15
old_t15 = "r_t15.font.color.rgb = RGBColor(0, 51, 102)"
new_t15 = '''r_t15.font.color.rgb = RGBColor(0, 51, 102)
insert_problem_evidence_after_table(doc, t15, 5, "https://edaplayground.com/x/qDaJ", os.path.join(IMG_DIR, "p5_log.png"), os.path.join(IMG_DIR, "p5_wave.png"), "D Flip-Flop with Synchronous Reset and Enable")'''
text = text.replace(old_t15, new_t15, 1)

# 6. Add after Table 17
old_t17 = "r_t17.font.color.rgb = RGBColor(0, 51, 102)"
new_t17 = '''r_t17.font.color.rgb = RGBColor(0, 51, 102)
insert_problem_evidence_after_table(doc, t17, 6, "https://edaplayground.com/x/TADF", os.path.join(IMG_DIR, "p6_log.png"), os.path.join(IMG_DIR, "p6_wave.png"), "Mod-6 Synchronous Counter with Enable and Terminal Count")'''
text = text.replace(old_t17, new_t17, 1)

with open(r"C:\THIS PC\My PC\DSD\build_hw3_package.py", "w", encoding="utf-8") as f:
    f.write(text)

print("Patch applied successfully!")
