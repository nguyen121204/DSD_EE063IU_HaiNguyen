import os, sys
sys.path.append(r"C:\THIS PC\My PC\DSD")
from hw5_data_ch1_to_ch4 import DATA_CH1_TO_CH4
from hw5_data_ch5_to_ch8 import DATA_CH5_TO_CH8

ALL_EXAMPLES = DATA_CH1_TO_CH4 + DATA_CH5_TO_CH8
desktop_dir = r"C:\Users\haing\OneDrive\Desktop\CHUP_QUARTUS_HW5"
os.makedirs(desktop_dir, exist_ok=True)

count = 0
for ex in ALL_EXAMPLES:
    num = ex["num"]
    clean_title = "".join(c if c.isalnum() or c in " _-" else "_" for c in ex["title"])
    clean_title = clean_title.replace(" ", "_")[:25]
    bat_name = f"{num:02d}_Ex{num:02d}_{clean_title}.bat"
    bat_path = os.path.join(desktop_dir, bat_name)
    
    content = f'''@echo off
cd /d "C:\\DSD_build\\ex{num:02d}"
start "" "C:\\intelFPGA_lite\\20.1\\quartus\\bin64\\quartus.exe" "C:\\DSD_build\\ex{num:02d}\\hw5_ex{num:02d}.qpf"
'''
    with open(bat_path, "w", encoding="utf-8") as f:
        f.write(content)
    count += 1

print(f"Created {count} batch launcher files in {desktop_dir}")
