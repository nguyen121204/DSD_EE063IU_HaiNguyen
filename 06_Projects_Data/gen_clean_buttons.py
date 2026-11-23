import os

html_template = """<!DOCTYPE html>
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
      if (navigator.clipboard && navigator.clipboard.writeText) {{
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

art_dir = r"C:\Users\haing\.gemini\antigravity\brain\18470084-8621-4836-adfb-5c40b2d67d46"
base_dir = r"C:\THIS PC\My PC\DSD"

for num in range(45, 62):
    folder_name = f"HW5_ex{num:02d}_NguyenHongHaiNguyen_EEEEIU22093"
    fpath = os.path.join(base_dir, folder_name)
    if not os.path.exists(fpath):
        continue
    design_p = os.path.join(fpath, "design.sv")
    tb_p = os.path.join(fpath, "testbench.sv")
    with open(design_p, "r", encoding="utf-8") as f:
        design_code = f.read()
    with open(tb_p, "r", encoding="utf-8") as f:
        tb_code = f.read()
    
    html = html_template.format(
        title=folder_name,
        design=design_code.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"),
        tb=tb_code.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    )
    out_p = os.path.join(art_dir, f"ex{num:02d}_buttons.html")
    with open(out_p, "w", encoding="utf-8") as f:
        f.write(html)

print("Generated clean UTF-8 HTML widgets for ex45 to ex61 successfully.")
