import os, zipfile

brain = r'C:\Users\haing\.gemini\antigravity\brain\18470084-8621-4836-adfb-5c40b2d67d46'

def make_html(title, design, tb):
    return f"""<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>
</head>
<body class="bg-transparent text-[var(--foreground)] antialiased p-1">
  <div class="flex flex-wrap items-center gap-2 p-2 bg-[var(--card)] border border-[var(--border)] rounded-lg">
    <button onclick="copyTitle(this)" class="px-4 py-2 text-xs font-semibold rounded bg-neutral-700 hover:bg-neutral-600 text-white transition flex items-center gap-1.5 shadow-sm active:scale-95">
      <span>📋</span> <span>Copy Tiêu đề bài</span>
    </button>
    <button onclick="copyDesign(this)" class="px-4 py-2 text-xs font-bold rounded bg-blue-600 hover:bg-blue-500 text-white transition flex items-center gap-1.5 shadow-sm active:scale-95">
      <span>📋</span> <span>Copy design.sv</span>
    </button>
    <button onclick="copyTb(this)" class="px-4 py-2 text-xs font-bold rounded bg-emerald-600 hover:bg-emerald-500 text-white transition flex items-center gap-1.5 shadow-sm active:scale-95">
      <span>📋</span> <span>Copy testbench.sv</span>
    </button>
    <span id="status-msg" class="text-xs text-neutral-400 italic ml-1"></span>
  </div>

  <textarea id="src-title" class="hidden">{title}</textarea>
  <textarea id="src-design" class="hidden">{design}</textarea>
  <textarea id="src-tb" class="hidden">{tb}</textarea>

  <script>
    function doCopy(text, btn, name) {{
      if (navigator.clipboard && window.isSecureContext) {{
        navigator.clipboard.writeText(text).then(() => {{
          flash(btn, name);
        }}).catch(() => {{
          execCopy(text, btn, name);
        }});
      }} else {{
        execCopy(text, btn, name);
      }}
    }}

    function execCopy(text, btn, name) {{
      const ta = document.createElement('textarea');
      ta.value = text;
      ta.style.position = 'fixed';
      ta.style.left = '-9999px';
      document.body.appendChild(ta);
      ta.select();
      document.execCommand('copy');
      document.body.removeChild(ta);
      flash(btn, name);
    }}

    function flash(btn, name) {{
      const orig = btn.innerHTML;
      btn.innerHTML = '<span>✅</span> <span>Đã copy!</span>';
      document.getElementById('status-msg').innerText = 'Đã lưu ' + name + ' vào clipboard laptop!';
      setTimeout(() => {{
        btn.innerHTML = orig;
        document.getElementById('status-msg').innerText = '';
      }}, 2000);
    }}

    function copyTitle(btn) {{ doCopy(document.getElementById('src-title').value, btn, 'Tiêu đề'); }}
    function copyDesign(btn) {{ doCopy(document.getElementById('src-design').value, btn, 'design.sv'); }}
    function copyTb(btn) {{ doCopy(document.getElementById('src-tb').value, btn, 'testbench.sv'); }}
  </script>
</body>
</html>"""

titles = {
    "ex53": "Dual-Port RAM with Asynchronous Read",
    "ex54": "Dual-Port RAM with False Synchronous Read",
    "ex55": "Dual-Port RAM with Synchronous Read",
    "ex56": "Dual-Port RAM with Clock Enable",
    "ex57": "ROM with Registered Output"
}

with zipfile.ZipFile(r'C:\THIS PC\My PC\DSD\HW5_EEEEIU22093_code.zip', 'r') as z:
    for ex in ['ex53', 'ex54', 'ex55', 'ex56', 'ex57']:
        test_dir = rf'C:\THIS PC\My PC\DSD\HW5_{ex}_test'
        student_dir = rf'C:\THIS PC\My PC\DSD\HW5_{ex}_NguyenHongHaiNguyen_EEEEIU22093'
        os.makedirs(test_dir, exist_ok=True)
        os.makedirs(student_dir, exist_ok=True)
        
        d = ""
        t = ""
        for name in z.namelist():
            if ex in name and name.endswith('design.sv'):
                d = z.read(name).decode('utf-8', errors='ignore')
            if ex in name and name.endswith('testbench.sv'):
                t = z.read(name).decode('utf-8', errors='ignore')
                
        if "Nguyen Hong Hai Nguyen" not in t:
            insert_marker = "module tb;"
            std_decl = """module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";"""
            t = t.replace(insert_marker, std_decl, 1)
            
            ex_num = ex.replace("ex", "")
            header_print = f"""$display("==============================================================");
    $display(" DSD HW5 | Example {ex_num} | {titles[ex]}");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");"""
            t = t.replace('$dumpvars(0, tb);', '$dumpvars(0, tb);\n    ' + header_print, 1)
            
            t = t.replace('$display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");',
                          f'if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example {ex_num}: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example {ex_num}: %0d mismatches -> FAIL", err);')

        with open(os.path.join(student_dir, 'design.sv'), 'w', encoding='utf-8') as f:
            f.write(d.strip() + '\n')
        with open(os.path.join(student_dir, 'testbench.sv'), 'w', encoding='utf-8') as f:
            f.write(t.strip() + '\n')
        with open(os.path.join(test_dir, 'design.sv'), 'w', encoding='utf-8') as f:
            f.write(d.strip() + '\n')
        with open(os.path.join(test_dir, 'testbench.sv'), 'w', encoding='utf-8') as f:
            f.write(t.strip() + '\n')
            
        title = f'HW5_{ex}_NguyenHongHaiNguyen_EEEEIU22093'
        html = make_html(title, d, t)
        with open(os.path.join(brain, f'{ex}_buttons.html'), 'w', encoding='utf-8') as f:
            f.write(html)
        print(f'Created {ex}_buttons.html and student folder.')
