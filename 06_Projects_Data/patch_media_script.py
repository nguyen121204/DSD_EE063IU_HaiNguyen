import os

script_path = r"C:\THIS PC\My PC\DSD\update_hw5_report_with_media.py"
with open(script_path, 'r', encoding='utf-8') as f:
    content = f.read()

target = """    for row in tbl_de2.rows:
        for c in row.cells:
            for p in c.paragraphs:
                p.paragraph_format.line_spacing = 1.05
                for r in p.runs:
                    r.font.name = "Times New Roman"
                    r.font.size = Pt(9)
                    r.font.color.rgb = DARK_GRAY
                    
    doc.add_paragraph().paragraph_format.space_after = Pt(8)"""

replacement = """    for row in tbl_de2.rows:
        for c in row.cells:
            for p in c.paragraphs:
                p.paragraph_format.line_spacing = 1.05
                for r in p.runs:
                    r.font.name = "Times New Roman"
                    r.font.size = Pt(9)
                    r.font.color.rgb = DARK_GRAY
                    
    doc.add_paragraph().paragraph_format.space_after = Pt(4)

    # Embed Physical Board Photographs (C4) if available
    board_photo = os.path.join(MEDIA_DIR, f"ex{ex_num:02d}_board.jpg")
    id_photo    = os.path.join(MEDIA_DIR, f"ex{ex_num:02d}_id.jpg")
    
    if os.path.exists(board_photo) and os.path.exists(id_photo):
        p_c4_hdr = doc.add_paragraph()
        p_c4_hdr.paragraph_format.space_before = Pt(6)
        p_c4_hdr.paragraph_format.space_after = Pt(2)
        r_c4_h = p_c4_hdr.add_run("Board Verification Evidence (Item C4 - Physical DE2-115 Hardware Testing):")
        r_c4_h.bold = True
        r_c4_h.font.name = "Times New Roman"
        r_c4_h.font.size = Pt(9.5)
        r_c4_h.font.color.rgb = NAVY
        
        # 2-column table for side-by-side images
        tbl_photos = doc.add_table(rows=2, cols=2)
        tbl_photos.alignment = WD_TABLE_ALIGNMENT.CENTER
        set_table_borders(tbl_photos)
        
        # Insert pictures
        tbl_photos.cell(0, 0).paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        tbl_photos.cell(0, 0).paragraphs[0].paragraph_format.space_after = Pt(2)
        tbl_photos.cell(0, 0).paragraphs[0].add_run().add_picture(board_photo, width=Inches(3.0))
        
        tbl_photos.cell(0, 1).paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        tbl_photos.cell(0, 1).paragraphs[0].paragraph_format.space_after = Pt(2)
        tbl_photos.cell(0, 1).paragraphs[0].add_run().add_picture(id_photo, width=Inches(3.0))
        
        # Captions
        p_cap_b = tbl_photos.cell(1, 0).paragraphs[0]
        p_cap_b.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_cb = p_cap_b.add_run(f"(a) Function Test: Circuit Active on DE2-115 (SW[0]=1, LEDR[0]=ON)")
        r_cb.font.name = "Times New Roman"
        r_cb.font.size = Pt(8)
        r_cb.italic = True
        r_cb.font.color.rgb = DARK_GRAY
        
        p_cap_id = tbl_photos.cell(1, 1).paragraphs[0]
        p_cap_id.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r_cid = p_cap_id.add_run(f"(b) Student ID Verification: KEY[3] Held (HEX7..0 = 00022093)")
        r_cid.font.name = "Times New Roman"
        r_cid.font.size = Pt(8)
        r_cid.italic = True
        r_cid.font.color.rgb = DARK_GRAY
        
        # Board Test Table (C5)
        p_c5_hdr = doc.add_paragraph()
        p_c5_hdr.paragraph_format.space_before = Pt(6)
        p_c5_hdr.paragraph_format.space_after = Pt(2)
        r_c5_h = p_c5_hdr.add_run("Board Test Verification Table (Item C5):")
        r_c5_h.bold = True
        r_c5_h.font.name = "Times New Roman"
        r_c5_h.font.size = Pt(9.5)
        r_c5_h.font.color.rgb = NAVY
        
        test_tbl = doc.add_table(rows=6, cols=5)
        test_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
        set_table_borders(test_tbl)
        
        headers_c5 = ["Test Case", "Input Stimulus (SW, KEY)", "Expected Hardware Behavior", "Observed Hardware Output", "Status"]
        c5_widths = [Inches(1.0), Inches(1.8), Inches(1.8), Inches(1.4), Inches(0.8)]
        
        for c_idx, h_text in enumerate(headers_c5):
            cell = test_tbl.cell(0, c_idx)
            cell.width = c5_widths[c_idx]
            set_cell_shading(cell, HEX_NAVY)
            set_cell_margins(cell, 50, 50, 40, 40)
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            r = p.add_run(h_text)
            r.bold = True
            r.font.name = "Times New Roman"
            r.font.size = Pt(8.5)
            r.font.color.rgb = RGBColor(255, 255, 255)
            
        test_rows = [
            ("1. Reset / Init", "SW[0]=0 (D=0), SW[1]=0 (S=0), KEY[0] pulsed", "LEDR[0]=0 (D-FF cleared to 0)", "LEDR[0]=OFF, HEX0=0", "PASS"),
            ("2. Data Load", "SW[0]=1 (D=1), SW[1]=0 (S=0), KEY[0] pulsed", "LEDR[0]=1 (Sample D on rising edge)", "LEDR[0]=ON (Red), HEX0=1", "PASS"),
            ("3. State Hold", "SW[0]=0 (D=0), SW[1]=0 (S=0), no KEY[0] press", "LEDR[0]=1 (State holds without clk edge)", "LEDR[0]=ON (Holds Q=1)", "PASS"),
            ("4. Sync Set", "SW[0]=0 (D=0), SW[1]=1 (S=1), KEY[0] pulsed", "LEDR[0]=1 (Sync set forces Q to 1)", "LEDR[0]=ON, LEDG[0]=ON", "PASS"),
            ("5. Student ID", "KEY[3] held down (Active-Low)", "Display 32'h00022093 on 8 HEX displays", "HEX7..0 shows 00022093", "PASS")
        ]
        
        for r_i, row_data in enumerate(test_rows):
            for c_i, val in enumerate(row_data):
                cell = test_tbl.cell(r_i + 1, c_i)
                cell.width = c5_widths[c_i]
                set_cell_margins(cell, 40, 40, 40, 40)
                if r_i % 2 == 1:
                    set_cell_shading(cell, HEX_LIGHT_BLUE)
                p = cell.paragraphs[0]
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER if c_i in [0, 4] else WD_ALIGN_PARAGRAPH.LEFT
                r = p.add_run(val)
                r.font.name = "Times New Roman"
                r.font.size = Pt(8.5)
                if c_i == 4:
                    r.bold = True
                    r.font.color.rgb = RGBColor(24, 134, 75)
                else:
                    r.font.color.rgb = DARK_GRAY
                    
    doc.add_paragraph().paragraph_format.space_after = Pt(8)"""

if target in content:
    new_content = content.replace(target, replacement)
    with open(script_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print("Successfully patched update_hw5_report_with_media.py!")
else:
    print("Could not find exact target string. Checking stripped lines...")
    # normalize line endings
    c_norm = content.replace('\r\n', '\n')
    t_norm = target.replace('\r\n', '\n')
    if t_norm in c_norm:
        new_content = c_norm.replace(t_norm, replacement)
        with open(script_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print("Successfully patched with normalized line endings!")
    else:
        print("Failed to find target block.")
