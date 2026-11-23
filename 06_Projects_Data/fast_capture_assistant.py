# -*- coding: utf-8 -*-
"""
Fast Screenshot Capture Assistant for Quartus Prime (HW5 - DE2-115)
Student: Nguyen Hong Hai Nguyen (EEEEIU22093)
Automatically manages project launching, clipboard grabbing, and report updating.
"""

import os
import sys
import time
import subprocess
import winsound
from PIL import Image, ImageGrab

try:
    import win32clipboard
except ImportError:
    win32clipboard = None

sys.stdout.reconfigure(encoding='utf-8')

DSD_DIR = r"C:\THIS PC\My PC\DSD"
MEDIA_DIR = os.path.join(DSD_DIR, "HW5_media")
BUILD_DIR = r"C:\DSD_build"
QUARTUS_EXE = r"C:\intelFPGA_lite\20.1\quartus\bin64\quartus.exe"

os.makedirs(MEDIA_DIR, exist_ok=True)

# List of all 59 exercises (skipping 41, 42)
EXERCISES = [i for i in range(1, 62) if i not in (41, 42)]

def clear_clipboard():
    if win32clipboard:
        try:
            win32clipboard.OpenClipboard()
            win32clipboard.EmptyClipboard()
            win32clipboard.CloseClipboard()
        except Exception:
            pass

def wait_for_clipboard_image(step_desc):
    clear_clipboard()
    print(f"\n👉 {step_desc}")
    print("   (Dung Win + Shift + S quet vung can chup. Script se tu dong bat va luu anh!)")
    
    dots = 0
    while True:
        time.sleep(0.3)
        try:
            img = ImageGrab.grabclipboard()
            if isinstance(img, Image.Image):
                clear_clipboard()
                # Play confirmation beep
                winsound.Beep(1200, 150)
                return img
        except Exception:
            pass
        
        dots = (dots + 1) % 4
        sys.stdout.write(f"\r   Dang doi ban chup Win+Shift+S{'.' * dots}   ")
        sys.stdout.flush()

def kill_quartus():
    subprocess.run(["taskkill", "/f", "/im", "quartus.exe"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(1)

def launch_quartus(ex_num):
    qpf = os.path.join(BUILD_DIR, f"ex{ex_num:02d}", f"hw5_ex{ex_num:02d}.qpf")
    if not os.path.exists(qpf):
        print(f"Khong tim thay project: {qpf}")
        return False
    
    print(f"\n🚀 Dang mo Quartus: hw5_ex{ex_num:02d}.qpf ...")
    subprocess.Popen([QUARTUS_EXE, qpf])
    # Give Quartus 4-5 seconds to initialize
    for i in range(5, 0, -1):
        sys.stdout.write(f"\r   Dang khoi dong Quartus... {i}s ")
        sys.stdout.flush()
        time.sleep(1)
    print("\n   Quartus da san sang!")
    return True

def main():
    print("=" * 70)
    print("   CONG CU CHUP ANH QUARTUS HW5 NHANH CHO SINH VIEN (TU DONG 100%)")
    print("   Sinh vien: Nguyen Hong Hai Nguyen (EEEEIU22093)")
    print("=" * 70)
    
    # Check what exercises are completed
    completed = []
    pending = []
    
    for ex in EXERCISES:
        fs = os.path.join(MEDIA_DIR, f"ex{ex:02d}_flow_summary.png")
        rtl = os.path.join(MEDIA_DIR, f"ex{ex:02d}_rtl.png")
        if os.path.exists(fs) and os.path.exists(rtl):
            completed.append(ex)
        else:
            pending.append(ex)
            
    print(f"\nTong so bai: {len(EXERCISES)} | Da xong: {len(completed)} bai | Con lai: {len(pending)} bai.")
    print(f"Cac bai da xong: {completed}")
    
    if not pending:
        print("\n🎉 CHUC MUNG! BAN DA CHUP DU 100% TAT CA 59 BAI!")
        choice = input("\nBan co muon cap nhat lai bao cao Word khong? (Y/N): ").strip().upper()
        if choice == 'Y':
            run_report_build()
        return

    print("\nHUONG DAN NHANH (Moi bai chi mat 15 giay):")
    print("1. Script se tu dong bat Quartus mo dung bai can chup.")
    print("2. Ban bam Ctrl+R de mo Flow Summary -> bam Win+Shift+S quet chup.")
    print("   -> Script tu dong luu 'exNN_flow_summary.png' va BEEP!")
    print("3. Ban vao Tools -> Netlist Viewers -> RTL Viewer -> bam Win+Shift+S quet chup.")
    print("   -> Script tu dong luu 'exNN_rtl.png' va BEEP!")
    print("4. Script tu dong tat Quartus va mo bai tiep theo!\n")
    
    input("👉 Bam ENTER de bat dau ngay bay gio...")

    for idx, ex in enumerate(pending):
        print("\n" + "=" * 70)
        print(f"[{idx + 1}/{len(pending)}] DANG CHUP: BAI EXERCISE {ex:02d} (hw5_ex{ex:02d})")
        print("=" * 70)
        
        fs_path = os.path.join(MEDIA_DIR, f"ex{ex:02d}_flow_summary.png")
        rtl_path = os.path.join(MEDIA_DIR, f"ex{ex:02d}_rtl.png")
        
        # Kill previous Quartus and launch this project
        kill_quartus()
        ok = launch_quartus(ex)
        if not ok:
            continue
            
        # Step 1: Flow Summary
        img_fs = wait_for_clipboard_image(f"BƯỚC 1: Bam Ctrl+R trong Quartus, roi Win+Shift+S chup Flow Summary [Ex {ex:02d}]")
        img_fs.save(fs_path, "PNG")
        print(f"\n   [OK] Da luu Flow Summary: ex{ex:02d}_flow_summary.png")
        
        # Step 2: RTL Viewer
        img_rtl = wait_for_clipboard_image(f"BƯỚC 2: Vao Tools -> Netlist Viewers -> RTL Viewer, roi Win+Shift+S chup RTL [Ex {ex:02d}]")
        img_rtl.save(rtl_path, "PNG")
        print(f"\n   [OK] Da luu RTL Viewer: ex{ex:02d}_rtl.png")
        
        print(f"\n🎉 XONG BAI {ex:02d}! Tien do: {len(completed) + idx + 1}/{len(EXERCISES)} bai.")
        winsound.Beep(800, 100)
        winsound.Beep(1200, 150)
        
    kill_quartus()
    print("\n" + "=" * 70)
    print("🎉 DA HOAN THANH CHUP 100% TAT CA CAC BAI!")
    print("=" * 70)
    run_report_build()

def run_report_build():
    print("\n⏳ Dang cap nhat bao cao Word va rebuild file zip...")
    script = os.path.join(DSD_DIR, "build_final_hw5_report.py")
    subprocess.run([sys.executable, script])
    print("\n✅ Hoan tat 100%! Báo cáo va file nộp da duoc cap nhat ngay tren Desktop!")

if __name__ == "__main__":
    main()
