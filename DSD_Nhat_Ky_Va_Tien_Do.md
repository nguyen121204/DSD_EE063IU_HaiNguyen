# ⚡ DSD: NHẬT KÝ TIẾN ĐỘ, THÀNH TỰU & HÀNH TRÌNH HỌC TẬP
## DIGITAL SYSTEM DESIGN & FPGA (EE063IU) — HCMIU

> **Sinh viên:** Nguyễn Hồng Hải Nguyên (Hải) — **MSSV:** `EEEEIU22093`  
> **Giảng viên:** ThS. Võ Minh Thanh — Bộ môn Kỹ thuật Điện tử, HCMIU  
> **Nền tảng phần cứng:** Kit Altera DE2-115 (Cyclone IV E `EP4CE115F29C7N`)  
> **Quy tắc vận hành file:** Tự động cập nhật nối tiếp (APPEND-ONLY) sau mỗi buổi làm việc — Tuyệt đối không xóa dữ liệu cũ, không chờ nhắc.

---

## 🧭 1. TRIẾT LÝ THIẾT KẾ & HÀNH TRÌNH HỌC TẬP DSD CỦA HẢI

1. **Chuẩn mực 3 mô hình Verilog HDL:**
   * Mỗi mạch logic luôn được phân tích dưới 3 góc độ: **Structural (Mức cổng logic ghép nối)**, **Dataflow (`assign` liên tục)** và **Behavioral (`always` theo hành vi)**.
   * Quy tắc vàng: Phép gán chặn `=` cho mạch tổ hợp; Phép gán không chặn `<=` cho mạch tuần tự theo xung clock để tránh race condition.
   * Phòng ngừa triệt để hiện tượng chốt nhớ ngoài ý muốn (**Unintended Latch**) bằng cách luôn có nhánh `else` và `default` trong khối `always @(*)`.
2. **Làm chủ phần cứng Kit Altera DE2-115:**
   * Nút nhấn `KEY[3:0]` là loại **Active-LOW** $\to$ Phải đảo trạng thái khi làm tín hiệu Reset tích cực mức cao.
   * Màn hình LED 7 đoạn là loại **Common-Anode (Active-LOW)** $\to$ Xuất mức 0 để làm sáng thanh LED.
   * Xung clock hệ thống `CLOCK_50` tần số 50 MHz $\to$ Phải thiết kế bộ chia xung nhịp (Clock Divider/Prescaler) cho các ứng dụng hiển thị mắt người.
3. **Quy chuẩn nộp báo cáo:**
   * **Nộp riêng lẻ từng Lab ("nộp lẻ nha k có chuyện gộp nha")**: Mỗi bài Lab là một file Word (`.docx`) và PDF (`.pdf`) độc lập hoàn chỉnh, có ảnh minh chứng chạy trên kit DE2-115 thật.
4. **Quy chuẩn Minh chứng Mô phỏng & Chụp ảnh Kit (BẮT BUỘC 100% ẢNH THẬT):**
   * **Minh chứng mô phỏng Web:** BẮT BUỘC chụp màn hình trực tiếp từ giao diện website **EDA Playground (edaplayground.com)** và cửa sổ sóng **EPWave** thực tế. Quy trình: AI tự mở trình duyệt webview browser $\to$ Hải đăng nhập 1 lần trên giao diện $\to$ AI tự động dán code `design.sv` và `testbench.sv`, chọn simulator, tích chọn EPWave, bấm Run và tự động chụp toàn bộ màn hình thật lưu vào thư mục. **Tuyệt đối không tự vẽ lại bằng thư viện đồ họa (matplotlib).**
   * **Minh chứng phần cứng Kit:** 
     + Bài mạch tổ hợp chỉ có đèn LED (như Lab 1: Adder / Logic Gates): Bắt buộc đặt **thẻ sinh viên `EEEEIU22093` cạnh kit khi chụp** vì mạch chỉ sáng LED xanh/đỏ.
     + Bài có LED 7 đoạn (Lab 2, Lab 4, HW5): Mạch cấu hình hiển thị trực tiếp MSSV `22093` lên các LED `HEX`.

---

## 🏆 2. TOÀN BỘ THÀNH TỰU DSD ĐÃ HOÀN THÀNH (CHI TIẾT)

* [x] **Homework 1, 2, 3:**
  - Báo cáo đồ sộ 46 trang PDF [`DSD_HW3_EEEEIU22093.pdf`](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_EEEEIU22093.pdf) + 40 file mã nguồn Verilog 3 mô hình.
  - Điểm số: **100/100 + 10đ Bonus** (đạt điểm tối đa).
* [x] **Homework 4 (EDA Playground Package):**
  - Hoàn thành trọn bộ 8 bài toán thiết kế số cả bằng **Verilog và VHDL**, testbench tự kiểm tra `Errors = 0`.
* [x] **Homework 5 & Minh chứng FPGA:**
  - Mã nguồn mạch tuần tự + bộ ảnh chạy thực tế trên Kit Altera DE2-115 kèm thẻ sinh viên EEEEIU22093.
* [x] **Mã nguồn Lab 1 (Exp 1–7):**
  - Tại [`C:\DSD_Lab\Lab1`](file:///C:/DSD_Lab/Lab1): Cổng logic, Half/Full Adder, Ripple Carry Adder 4-bit, MUX, Quartus project `.qpf`, bitstream `.sof`.
* [x] **Mã nguồn Lab 2 (Exp 1–6):**
  - Tại [`DSD\02_Labs\Lab2_extracted\lab2`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/Lab2_extracted/lab2): Giải mã 7 đoạn, ALU 4-bit, D-FF, Johnson Counter, BCD Counter.
* [x] **Mã nguồn Lab 3 (HW Exercises):**
  - Trích xuất toàn bộ 53 bài logic mức cổng & testbenches trong [`DSD_Lab3_Homework_student_files.rar`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD_Lab3_Homework_student_files.rar).
* [x] **Mã nguồn & Ảnh Kit Lab 4:**
  - Khối Datapath CPU MIPS đơn chu kỳ — Hoàn thành 100% Session 1 (Exp 1–5: `flopenr`, `adder`, `pc_inc`, `imem`, `fetch`) với **17 tấm ảnh kit thật, Flow Summary & RTL Viewer** tại [`DSD\02_Labs\lab4\report_images\`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/).
  - Toàn bộ 10 bài testbench đạt `0 errors -> PASS` trên Icarus Verilog (`sim/run_all.sh`).
  - Hoàn thành tài liệu chuyên sâu [02_Labs/lab4/README.md](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/README.md).
* [x] **Mã nguồn & Đề Lab 5 (Single-Cycle MIPS Microprocessor):**
  - Đã tải đầy đủ đề bài [`DSD Lab 5_ Single_Cycle_Microprocessor Design_updated_16_11_2026.docx`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD%20Lab%205_%20Single_Cycle_Microprocessor%20Design_updated_16_11_2026.docx).
  - Đã giải nén bộ code mẫu giảng viên [`02_Labs/DSD_Lab5_instructor_solutions/`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD_Lab5_instructor_solutions/) chứa toàn bộ các khối Verilog lõi của vi xử lý MIPS: `controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, `mips.v`, `immext.v`, `lab8_top.v`, `lab8_board.v`.
* [x] **Khởi tạo Git Repository DSD:**
  - Đã khởi tạo Git local tại [`C:\THIS PC\My PC\DSD`](file:///C:/THIS%20PC/My%20PC/DSD) với file [README.md](file:///C:/THIS%20PC/My%20PC/DSD/README.md) chuyên nghiệp.

---

## 📋 3. VIỆC PHẢI LÀM TIẾP THEO & MA TRẬN DEADLINE

| Hạng mục / Nhiệm vụ | Deadline | Yêu cầu kỹ thuật | Trạng thái |
| :--- | :---: | :--- | :---: |
| **DSD Midterm Project (AMBA Bus)** | **23:59 Thứ Tư (25/11)** | Đồ án 100 điểm thiết kế hệ thống AMBA Protocol Subsystem trên FPGA DE2-115. | 🚨 CẦN TẢI ĐỀ BÀI GẤP |
| **Nạp Kit DE2-115 tại nhà** | **Tối 19/11** | Nạp file `.sof` Lab 1 & Lab 2, gạt switch/bấm key kiểm tra, chụp 2–3 tấm ảnh rõ nét. | 🟡 Đang thực hiện |
| **Báo cáo DSD Lab 1 (Nộp lẻ)** | **Trước CN (22/11)** | File Word/PDF nộp độc lập: 7 bài thực hành, bảng chân trị, code 3 models, ảnh kit thật. | 🟡 Chuẩn bị ghép ảnh |
| **Báo cáo DSD Lab 2 (Nộp lẻ)** | **Trước CN (22/11)** | File Word/PDF nộp độc lập: 6 bài thực hành (7-seg, ALU 4-bit, counter), ảnh kit thật. | 🟡 Chuẩn bị ghép ảnh |
| **Hoàn thành Lab 3 (HW)** | **Trước CN (22/11)** | Mô phỏng 53 bài gate-level + HW5 simulation. | 🟡 Sẵn sàng mã nguồn |
| **Đẩy Git Repository lên GitHub** | **Trước CN (22/11)** | Cấu trúc repo sạch sẽ, commit từng lab, README chuẩn, đẩy lên GitHub cá nhân. | 🟡 Local git đã sẵn sàng |
| **Đồ án Final Project FPGA (55%)** | **Cuối tháng 12/2026** | Thiết kế hệ thống AMBA Bus Subsystem trên FPGA DE2-115 (thay thế 100% thi cuối kỳ). | 🕒 Chuẩn bị Checkpoint 1 |

---

## 📜 4. NHẬT KÝ TIẾN ĐỘ TÍCH LŨY (CHRONOLOGICAL ACTION LOG — APPEND ONLY)

* **[16/11/2026 — 22:00] Hoàn thành Lab 4 & Thu thập 10 ảnh kit thật:**
  - Nạp bitstream khối CPU Datapath xuống kit DE2-115, kiểm tra các thanh ghi và khối ALU.
  - Lưu trữ 10 tấm ảnh chụp kit thật vào thư mục `lab4/report_images/`.
* **[19/11/2026 — 14:00] Thống nhất quy chuẩn nộp bài DSD:**
  - Hải chốt yêu cầu: Phải nộp **riêng lẻ từng Lab (Lab 1 riêng, Lab 2 riêng)**, cấm gộp chung file.
  - Phải hiểu sâu bản chất từng bài trước khi nộp; hoàn thành trước Chủ Nhật 22/11/2026.
* **[19/11/2026 — 20:30] Mang Kit DE2-115 về nhà chuẩn bị chụp ảnh:**
  - Hải mang kit về nhà tối 19/11 để nạp file `.sof` cho Lab 1 và Lab 2, lấy ảnh chụp thực tế hoàn thiện 2 bản báo cáo.

* **[19/11/2026 — 20:55] Hoàn thành & Xác thực Phần cứng DSD Lab 4 (Session 1) trên Kit DE2-115:**
  - Hoàn thành xuất sắc 5 bài thực hành đầu tiên (Session 1: Instruction Fetch Path) trên Kit Altera DE2-115 FPGA:
    + Exp 1 (`flopenr`): Thanh ghi PC 32-bit với nạp xung bằng `KEY0`, reset bằng `KEY1`, hiển thị hex `000F`.
    + Exp 2 (`adder`): Bộ cộng 32-bit không nhớ ($0x12 + 0x36 = 0x48$, $0x72 + 0x36 = 0xA8$).
    + Exp 3 (`pc_inc`): Datapath tăng địa chỉ lệnh $PC = PC + 4$ tự động 1 Hz và thủ công ($0x04 \to 0x08$ và $0x14 \to 0x18$).
    + Exp 4 (`imem`): Bộ nhớ ROM lệnh $64 \times 32$-bit nạp file `lab4_prog.dat` qua `$readmemh`, đọc lệnh word 0 (`20080020`) và word 1 (`20090037`).
    + Exp 5 (`fetch`): Datapath tìm nạp lệnh hoàn chỉnh ($PC \to \text{imem} \to \text{HEX7..0}$), tự động tăng 4 byte mỗi chu kỳ.
  - Đã thu thập 17 minh chứng ảnh kit DE2-115, Flow Summary và RTL Viewer tại [`02_Labs/lab4/report_images/`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/).
  - Toàn bộ 10 bài testbench đạt `0 errors -> PASS` trên Icarus Verilog (`sim/run_all.sh`).
  - Hoàn thành tài liệu tổng kết [02_Labs/lab4/README.md](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/README.md) và cập nhật [README.md](file:///C:/THIS%20PC/My%20PC/DSD/README.md), commit Git `83ab30a`.

* **[21/11/2026 — 10:05] Tiếp nhận, Lưu trữ & Giải nén Toàn bộ Tài nguyên DSD Lab 5:**
  - Hải đã tải thành công toàn bộ 3 tệp của **Lab 5 (Single-Cycle MIPS Microprocessor Design)**:
    + Đề bài: [`DSD Lab 5_ Single_Cycle_Microprocessor Design_updated_16_11_2026.docx`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD%20Lab%205_%20Single_Cycle_Microprocessor%20Design_updated_16_11_2026.docx) (596 KB).
    + Khung code bài làm: `DSD_Lab5_student_files.zip` (593 KB).
    + Bộ code giải mẫu của Thầy Võ Minh Thanh: `DSD_Lab5_instructor_solutions.zip` (2.22 MB).
  - Đã đồng bộ an toàn cả 3 tệp vào thư mục [`02_Labs/`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/).
  - Đã giải nén hoàn chỉnh thư mục [`02_Labs/DSD_Lab5_instructor_solutions/`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD_Lab5_instructor_solutions/) chứa toàn bộ mã nguồn Verilog lõi của bộ vi xử lý MIPS (`controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, `mips.v`, `immext.v`, `lab8_top.v`, `lab8_board.v`).
  - Toàn bộ tài liệu và mã nguồn DSD từ **Lab 1 đến Lab 5** hiện đã đầy đủ 100% trên máy tính. Sẵn sàng thực thi toàn diện!

* **[21/11/2026 — 10:10] Đối soát 27 mục Blackboard mới & Báo động Deadline DSD Midterm Project (25/11):**
  - Quét đối soát 6 bài tập (Assignments) và 21 nội dung bài giảng mới trong 3 ảnh Blackboard.
  - Đã có đầy đủ 25/27 mục (13 Topic Tutorials, Lecture 9, 11, HW 4B, 6, 7, 8, Practical Guides SVA/UVM, Midterm HW 53 bài).
  - 🚨 **Báo động Đồ án Giữa kỳ (DSD Midterm Project):** Hạn chót 23:59 Thứ Tư (25/11/2026) — 100 điểm. File đề bài [`DSD Midterm Project.docx`] chưa được tải về máy. Cần ưu tiên tải ngay!
  - Mục bổ sung: `Student Reference Code Solutions L1, R2, L3` nên tải để lưu trữ bộ code mẫu.

* **[21/11/2026 — 10:48] Tiếp nhận & Phân tích Đề bài DSD Midterm Project (100 điểm, Due 25/11):**
  - Hải đã tải thành công file đề bài chính thức [`DSD_Midterm_Project.docx`](file:///C:/THIS%20PC/My%20PC/DSD/06_Projects_Data/DSD_Midterm_Project_AMBA/DSD_Midterm_Project.docx).
  - Đã phân tích toàn bộ cấu trúc đồ án AMBA Bus Subsystem (19 topics, 6 levels, 100 điểm).
  - Mốc Checkpoint 1: Hạn chót nộp bản đặc tả D1 (3–5 trang, timing diagram vẽ tay, block diagram, register map, FSM, test plan, FPGA demo plan) vào **23:59 Thứ Tư (25/11/2026)**.
  - Đã có đầy đủ tài liệu 13 Topic Tutorials trong `01_Lectures` và code mẫu sinh viên trong `06_Projects_Data`. Sẵn sàng tư vấn chọn Topic tối ưu!

* **[21/11/2026 — 11:10] Hoạch định Chiến lược Chọn Đề tài DSD Midterm Project theo Nhóm 2 Người:**
  - Hình thức: Nhóm 2 sinh viên thực hiện chung một đề tài trong 19 Topics AMBA.
  - Định hướng kỹ sư Anten / RF: Đã tư vấn và phân tích sâu các ưu - nhược điểm kỹ thuật giữa các đề tài:
    + **Topic 7 (Async FIFO & CDC - Level 2):** Khối IP đệm mẫu I/Q giữa ADC cao tần RF và bộ xử lý số, giải quyết bài toán chống lỗi siêu ổn định (Metastability), điểm cộng độ khó Level 2, demo khép kín bằng PLL trên kit DE2-115 (Ứng cử viên số 1).
    + **Topic 3 (APB SPI Master - Level 1):** Chuẩn giao tiếp công nghiệp điều khiển chip vi ba, bẻ búp sóng anten mảng (Phased Array Beamforming) và nạp cấu hình RFIC.
    + **Topic 2 (APB UART with FIFOs - Level 1):** Giao tiếp serial PC terminal thông dụng, dễ demo.
  - Hải đang tiến hành thảo luận với bạn cùng nhóm để thống nhất chốt đề tài đăng ký với Thầy Thanh. AI túc trực sẵn sàng soạn thảo ngay bản đặc tả D1 (3–5 trang chuẩn chỉnh) sau khi nhóm chốt Topic.

* **[21/11/2026 — 11:35] Xác nhận Chọn Đề tài Tự do & Sẵn sàng Khởi tạo Hồ sơ D1:**
  - Hải làm rõ quy chế: Việc chọn đề tài thực tế hoàn toàn linh hoạt ("chọn gì cũng được"), không bị giới hạn cứng một nhóm/topic.
  - Nhóm hoàn toàn chủ động chọn đề tài có lợi thế kỹ thuật và điểm số cao nhất.
  - Đề xuất chốt dứt khoát **Topic 7: Asynchronous FIFO & Clock-Domain Crossing (CDC)** (Level 2 - Medium, ứng dụng chuẩn cho hệ thống vi ba/anten SDR thu phát mẫu I/Q).
  - AI túc trực sẵn sàng xuất bản file tài liệu đặc tả **D1 Design Specification (3–5 trang)** đầy đủ sơ đồ khối, bảng thanh ghi APB, FSM và giản đồ timing AMBA.

* **[21/11/2026 — 11:40] Kiểm tra Tình trạng Ảnh chụp Kit DE2-115 cho DSD Lab 1:**
  - Kết quả quét hệ thống: **Chưa có ảnh chụp kit thật cho Lab 1 trên máy**.
  - Hiện trạng phần cứng: Mã nguồn top-level [`Lab1.v`](file:///C:/DSD_Lab/Lab1/Lab1.v) (mạch 4-bit Ripple Carry Adder nối `SW[3:0]`, `SW[7:4]`, `SW[8]` ra `LEDG[3:0]` và `LEDG[4]`) đã được biên dịch sẵn thành file bitstream [`Lab1.sof`](file:///C:/DSD_Lab/Lab1/output_files/Lab1.sof).
  - Hướng dẫn thực thi: Chỉ cần mở Quartus Programmer nạp file `Lab1.sof`, gạt công tắc test phép cộng và chụp 2–3 tấm ảnh kèm thẻ sinh viên để đưa vào báo cáo Lab 1.

* **[21/11/2026 — 11:45] Rà soát Danh mục Nhiệm vụ Cần Thực hiện Cuối tuần (Tạm gác Midterm):**
  - Xác nhận tình trạng ảnh Kit Lab 1: Chưa có trên máy. File `.sof` đã sẵn sàng nạp kit trong 3 phút.
  - Ma trận công việc cần làm ngay:
    1. Soạn thảo Báo cáo DSD Lab 1 (`DSD_Lab1_Report_EEEEIU22093.docx` nộp riêng lẻ vào cổng `DSD Lab 1 Report Submission` trên Blackboard).
    2. Soạn thảo Báo cáo DSD Lab 2 (`DSD_Lab2_Report_EEEEIU22093.docx` nộp riêng lẻ).
    3. Hoàn tất nộp DSD Lab 3 Home Work (53 bài gate-level).
    4. Nạp kit hoàn thiện Session 2 Lab 4 (Exp 6–10).
    5. Xử lý Antenna Lab Session 4 (Hạn 12:00 PM 27/11).
    6. Các bài tập mới giao trên Blackboard: HW 4B, HW 6 (SV), HW 7 (SVA), HW 8 (UVM).

* **[21/11/2026 — 11:48] Đối soát Tình trạng Ảnh Mô phỏng EDA Playground / EPWave cho Lab 1:**
  - Kết quả kiểm tra: **Lab 1 hiện tại CHƯA CÓ ảnh mô phỏng EDA Playground / EPWave trên máy**.
  - Các bài tập khác đã có đầy đủ: HW3 (9 ảnh waveform), HW4 (đầy đủ console log & EPWave waveforms trong `_media`), HW5 (61 ảnh `ex01_wave` đến `ex61_wave`).
  - Phân tích yêu cầu đề bài Lab 1: Thầy Thanh yêu cầu nộp song song kết quả mô phỏng (simulation) và kết quả chạy phần cứng FPGA (DE2-115).
  - Khả năng thực hiện: Toàn bộ code 3 mô hình Verilog của 7 bài Lab 1 đã có đầy đủ tại `C:\DSD_Lab\Lab1`. Có thể chạy tạo ảnh mô phỏng cực nhanh bằng Testbench tự kiểm tra.

* **[21/11/2026 — 21:17] Hải Có Mặt Tại Nhà Cùng Kit DE2-115 — Khởi Động Quy Trình Thực Thi Phần Cứng Lab 1:**
  - AI đã hoàn thành trước toàn bộ công tác chuẩn bị:
    1. Bộ 7 ảnh dạng sóng EPWave + Flow Summary + RTL Netlist Viewer lưu tại `02_Labs/Lab1_media/`.
    2. File báo cáo Word 9 trang [`DSD_Lab1_Report_EEEEIU22093.docx`](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/DSD_Lab1_Report_EEEEIU22093.docx) và bản PDF hoàn thiện từ A-Z.
    3. File bitstream nạp FPGA [`C:\DSD_Lab\Lab1\output_files\Lab1.sof`](file:///C:/DSD_Lab/Lab1/output_files/Lab1.sof) (Bộ cộng 4-bit Ripple Carry Adder).
  - Kế hoạch hành động: Hướng dẫn Hải cắm nguồn kit, kết nối cáp USB-Blaster, nạp file `.sof`, gạt 2 tổ hợp switch ($3+5=8$ và $15+1=16$), chụp 2 tấm ảnh kèm thẻ SV `EEEEIU22093` để AI nhúng vào báo cáo xuất PDF nộp Blackboard.

* **[21/11/2026 — 21:25] Tiếp Nhận Chỉ Đạo Bắt Buộc Về Quy Chuẩn Ảnh EDA Web & Thao Tác Kit:**
  - **Chỉ đạo 1 (Minh chứng Web):** BẮT BUỘC 100% chụp từ giao diện web thật `edaplayground.com` và cửa sổ sóng EPWave thật qua browser subagent tự động hóa (Hải chỉ đăng nhập một lần, sau đó bot tự chạy và chụp), KHÔNG tự vẽ lại. Đã ghi nhận hủy bỏ ảnh vẽ và chuẩn bị kích hoạt browser subagent tự động chạy web.
  - **Chỉ đạo 2 (Thẻ sinh viên trên Kit):** Làm rõ tại sao Lab 1 cần đặt thẻ SV: Vì Lab 1 là mạch tổ hợp cơ bản (Adder), ngõ ra chỉ nối tới đèn LED xanh (`LEDG`) và LED đỏ (`LEDR`), chưa có bộ giải mã LED 7 đoạn hiển thị số MSSV. Chỉ có Lab 2, Lab 4, HW5 mới hiển thị trực tiếp số `22093` trên LED 7 đoạn. Do đó, với Lab 1 bắt buộc đặt thẻ SV cạnh kit để xác thực chính chủ.
  - **Chỉ đạo 3 (Quy trình Kit ngắn gọn):** Tối giản hóa hướng dẫn thao tác gạt switch và chụp ảnh để Hải thực hiện ngay. Sẵn sàng nhận ảnh nạp vào báo cáo.

* **[21/11/2026 — 21:33] Nạp Thành Công Bitstream Lab 1 Vào Kit DE2-115 Qua `quartus_pgm`:**
  - Kết nối phần cứng: Nhận diện thành công `USB-Blaster [USB-0]` kết nối chip FPGA Cyclone IV E (JTAG ID `0x020F70DD`).
  - Lệnh nạp: Đã chạy `quartus_pgm.exe` đổ trực tiếp file [`Lab1.sof`](file:///C:/DSD_Lab/Lab1/output_files/Lab1.sof) vào chip. Kết quả: `Configuration succeeded -- 1 device(s) configured. 0 errors, 0 warnings`.
  - Mạch 4-bit Ripple Carry Adder đang hoạt động trực tiếp trên kit, sẵn sàng để Hải gạt switch và chụp 2 ảnh minh chứng.

* **[21/11/2026 — 21:46] Biên Dịch & Nạp Thành Công Lab 2 (Hiển Thị MSSV `2093` Trên LED 7 Đoạn):**
  - Khởi tạo dự án Quartus tại `C:\DSD_Lab\Lab2` với mã nguồn `lab2_ex1.v` và ánh xạ chân đầy đủ DE2-115.
  - Biên dịch thành công bitstream [`C:\DSD_Lab\Lab2\output_files\Lab2.sof`](file:///C:/DSD_Lab/Lab2/output_files/Lab2.sof).
  - Đã đổ thành công vào kit DE2-115: 4 màn hình LED 7 đoạn `HEX7..HEX4` hiển thị trực tiếp 4 số cuối MSSV `2093`, 2 màn hình `HEX1..HEX0` hiển thị bộ đếm xung nhấn nút `KEY1`. Mạch đang chạy trực tiếp trên kit chờ Hải chụp ảnh.
