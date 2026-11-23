import os
import win32com.client

desktop = r'C:\Users\haing\OneDrive\Desktop'
target_dir = os.path.join(desktop, 'CHUP_QUARTUS_HW5')
os.makedirs(target_dir, exist_ok=True)

quartus_exe = r'C:\intelFPGA_lite\20.1\quartus\bin64\quartus.exe'
dsd_dir = r'C:\THIS PC\My PC\DSD'

key_exs = [
    (1, 'Ex01_D_FlipFlop'),
    (9, 'Ex09_Up_Counter'),
    (26, 'Ex26_Mux_4to1'),
    (38, 'Ex38_Multiplier_8x4'),
    (46, 'Ex46_RAM_32x4'),
    (61, 'Ex61_FSM_3always')
]

shell = win32com.client.Dispatch('WScript.Shell')

for num, name in key_exs:
    qpf = os.path.join(dsd_dir, f'HW5_ex{num:02d}_NguyenHongHaiNguyen_EEEEIU22093', f'hw5_ex{num:02d}.qpf')
    
    # 1. Create .bat file (1-click launch)
    bat_path = os.path.join(target_dir, f'{num:02d}_{name}.bat')
    with open(bat_path, 'w', encoding='utf-8') as f:
        f.write('@echo off\n')
        f.write(f'echo Dang mo Quartus Prime cho {name}...\n')
        f.write(f'start "" "{quartus_exe}" "{qpf}"\n')
        
    # 2. Create Windows Shortcut (.lnk)
    lnk_path = os.path.join(target_dir, f'{num:02d}_{name}.lnk')
    shortcut = shell.CreateShortCut(lnk_path)
    shortcut.TargetPath = quartus_exe
    shortcut.Arguments = f'"{qpf}"'
    shortcut.WorkingDirectory = os.path.dirname(qpf)
    shortcut.Description = f'Open {name} in Quartus Prime'
    shortcut.save()

# Guide text file
guide_path = os.path.join(target_dir, 'HUONG_DAN_CHUP.txt')
with open(guide_path, 'w', encoding='utf-8') as f:
    f.write('''=== HƯỚNG DẪN CHỤP ẢNH QUARTUS (CHỈ 6 BÀI NÀY LÀ ĐỦ) ===

1. Bấm đúp vào file bất kỳ (ví dụ: 01_Ex01_D_FlipFlop.lnk hoặc .bat).
   Quartus Prime sẽ tự động mở lên với project đó.

2. Chụp 2 ảnh cho mỗi bài:
   - Ảnh 1 (Flow Summary): Nhìn khung bên trái, bấm vào dòng 'Flow Summary' ở mục Compilation Report. 
     Bấm phím 'Win + Shift + S' quét chuột chụp cái bảng tóm tắt đó.
   - Ảnh 2 (RTL Viewer): Trên thanh menu trên cùng, bấm:
     Tools -> Netlist Viewers -> RTL Viewer
     Cửa sổ sơ đồ mạch hiện ra, bấm 'Win + Shift + S' quét chuột chụp sơ đồ đó.

3. Dán thẳng ảnh vào khung chat cho mình (kèm tên bài, vd: Ex 01).
   Mình sẽ tự động gắn vào báo cáo chuẩn chỉ 100%!
''')

print('Successfully created folder and shortcuts on Desktop at:', target_dir)
