import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

subprocess.run([vlog, r'C:\THIS PC\My PC\DSD\HW5_ex06_NguyenHongHaiNguyen_EEEEIU22093\design.sv', r'C:\THIS PC\My PC\DSD\HW5_ex06_NguyenHongHaiNguyen_EEEEIU22093\testbench.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print(res.stdout)
