# 🎯 KẾ HOẠCH ÔN TẬP CHUYÊN SÂU LÝ THUYẾT: ANTENNA & DSD (PHỤC VỤ PHỎNG VẤN XIN VIỆC & THI CUỐI KỲ)

> **Người thực hiện:** Nguyễn Hồng Hải Nguyên (EEEEIU22093 - ECE, HCMIU)  
> **Mục tiêu kép:**  
> 1. Điểm A môn học & Thi cuối kỳ xuất sắc tại HCMIU.  
> 2. Xây dựng nền tảng kỹ thuật vững chắc để tự tin vượt qua các vòng **Technical Interview** tại các tập đoàn công nghệ phần cứng hàng đầu (Marvell, Qualcomm, Synopsys, Bosch, Viettel High Tech, Renesas, Amphenol...).  
> **Thời gian cập nhật:** Tháng 11/2026  

---

## 🏛️ MA TRẬN KIẾN THỨC PHỎNG VẤN XIN VIỆC CỐT LÕI (CORE INTERVIEW TOPICS)

### 📡 PHẦN 1: ANTENNA & MICROWAVE (KỸ SƯ RF / ANTENNA)

| STT | Chủ đề lý thuyết | Câu hỏi phỏng vấn kinh điển | Nguồn tài liệu trong máy |
| :---: | :--- | :--- | :--- |
| **1** | **Biểu đồ Smith & Phối hợp trở kháng** | • Điểm chính giữa biểu đồ Smith là gì ($Z_0 = 50\,\Omega$)?<br>• Khi nào dùng L-section, khi nào dùng Stub tuning (dây chêm)?<br>• Biến áp $\lambda/4$ làm việc như thế nào? | • Pozar - Chương 5<br>• [Antenna/01_Lectures/Lecture4_Impedance Matching](file:///C:/THIS%20PC/My%20PC/Antenna/01_Lectures/Lecture4_Impedance%20Matching%20and%20Tuning.pdf) |
| **2** | **Lý thuyết Đường truyền & Tham số S** | • Ý nghĩa vật lý của $S_{11}$ (Return Loss) và $S_{21}$ (Insertion Loss)?<br>• Mối quan hệ giữa $S_{11}$, hệ số phản xạ $\Gamma$ và $VSWR$?<br>• Trở kháng đặc trưng $Z_0$ phụ thuộc vào yếu tố hình học nào của đường vi dải? | • Pozar - Chương 2, 4<br>• [Antenna_Study_Notes.md](file:///C:/THIS%20PC/My%20PC/Antenna/04_Exams_Notes/Antenna_Study_Notes.md) |
| **3** | **Đặc tính Bức xạ Anten** | • Phân biệt Directivity ($D$) và Gain ($G$)? Hiệu suất bức xạ $\eta$ tính thế nào?<br>• Thế nào là phân cực tròn (CP) và điều kiện để tạo ra CP (Axial Ratio $\le 3\text{ dB}$)?<br>• Công thức truyền sóng Friis và ý nghĩa trong thiết kế Link Budget? | • Balanis - Chương 2<br>• [Lecture 1_Introduction to Antennas](file:///C:/THIS%20PC/My%20PC/Antenna/01_Lectures/Lecture%201_Introduction%20to%20Antennas%20and%20Fundamental%20Parameters.pdf) |
| **4** | **Ăng-ten Vi dải (Microstrip Patch)** | • Nguyên lý bức xạ của vi dải (Fringing fields, khe từ trường ảo)?<br>• Vì sao cần Inset feed (khía lõm) để phối hợp trở kháng $50\,\Omega$?<br>• Các kỹ thuật mở rộng băng thông: Substrate dày, Parasitic strip, khe DGS? | • Balanis - Chương 14<br>• Dự án Thực tập: [README_MUC_LUC_DU_AN.md](file:///C:/THIS%20PC/My%20PC/Antenna_Internship/README_MUC_LUC_DU_AN.md) |
| **5** | **Mảng Anten & Mảng Pha (Phased Arrays)** | • Hệ số mảng (Array Factor) là gì? Nguyên lý nhân giản đồ bức xạ?<br>• Làm thế nào để quét búp sóng điện tử (Beam steering) mà không cần quay cơ khí?<br>• Hiện tượng ghép tương hỗ (Mutual coupling) và búp sóng cách tử (Grating lobes)? | • Balanis - Chương 6<br>• Pozar - Chương 14 |

---

### ⚡ PHẦN 2: DIGITAL SYSTEM DESIGN & FPGA (KỸ SƯ THIẾT KẾ VI MẠCH / FPGA)

| STT | Chủ đề lý thuyết | Câu hỏi phỏng vấn kinh điển | Nguồn tài liệu trong máy |
| :---: | :--- | :--- | :--- |
| **1** | **Ngôn ngữ Verilog HDL chuẩn mực** | • Phân biệt Blocking (`=`) và Non-blocking (`<=`)? Quy tắc vàng khi viết RTL?<br>• Nguyên nhân sinh ra Latch không mong muốn và cách phòng tránh tuyệt đối?<br>• `wire` vs `reg`, `always @(*)` vs `always @(posedge clk)`? | • Roth & John - Verilog<br>• [DSD/01_Lectures/Lecture 2_Verilog HDL](file:///C:/THIS%20PC/My%20PC/DSD/01_Lectures/Lecture%202_Verilog%20HDL%20Programming%20Language.pptx) |
| **2** | **Phân tích Định thời (Static Timing Analysis - STA)** | • Định nghĩa **Setup Time ($T_{\text{setup}}$)** và **Hold Time ($T_{\text{hold}}$)**?<br>• Công thức tần số cực đại: $T_{\text{clk}} \ge T_{\text{cq}} + T_{\text{comb}} + T_{\text{setup}}$?<br>• Thế nào là Setup Violation và Hold Violation? Cách khắc phục từng lỗi? | • Harris & Harris - Digital Design<br>• Quartus TimeQuest Report |
| **3** | **Máy trạng thái hữu hạn (FSM)** | • Phân biệt máy Mealy và máy Moore?<br>• Cấu trúc chuẩn FSM 3 khối (`state_reg`, `next_state_logic`, `output_logic`)?<br>• Kỹ thuật mã hóa trạng thái: Binary, Gray code, One-hot (khi nào nên dùng)? | • [DSD/01_Lectures/Lecture 4B_RTL_Design_with Verilog](file:///C:/THIS%20PC/My%20PC/DSD/01_Lectures/Lecture%204B_RTL_Design_with%20Verilog.ppt) |
| **4** | **Kiến trúc CPU & Khối xử lý (Datapath)** | • 5 công đoạn nòng cốt của CPU: Fetch $\to$ Decode $\to$ Execute $\to$ Memory $\to$ Writeback.<br>• Mạch cộng nhanh: Ripple Carry Adder vs Carry Lookahead Adder.<br>• Phân tích xung đột trong Pipelining (Data hazard, Structural hazard, Control hazard). | • Harris & Harris - Chương 7<br>• [DSD/02_Labs/Lab4 CPU Building Blocks](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/) |
| **5** | **Giao thức Bus chuẩn công nghiệp (AMBA)** | • Giao thức AMBA APB: Chu trình 2 pha (Setup phase $\to$ Access phase, tín hiệu `PSEL`, `PENABLE`, `PREADY`).<br>• Giao thức AMBA AHB: Burst transfers, pipelined address/data phases.<br>• Bài toán vượt miền xung nhịp (Clock Domain Crossing - CDC) & Async FIFO? | • [DSD/01_Lectures/T1_APB_GPIO đến T14_AXI4Lite](file:///C:/THIS%20PC/My%20PC/DSD/01_Lectures/)<br>• Đồ án Midterm AMBA Bus Subsystem |

---

## 🗓️ LỊCH PHÂN BỔ HỌC TẬP XEN KẼ (WEEKLY CADENCE)

Để vừa đảm bảo hoàn thành bài tập học kỳ, vừa bồi đắp kiến thức xin việc lâu dài mà không bị quá tải não:

```
[ THỨ 2 ] ──► Lab DSD trên trường (Thực hành) + Emerging Tech
[ THỨ 3 ] ──► 45–60 phút: Chuyên sâu Lý thuyết DSD (FSM, Verilog, AMBA bus)
[ THỨ 4 ] ──► 45–60 phút: Chuyên sâu Lý thuyết Antenna (Pozar, Smith Chart)
[ THỨ 5 ] ──► Bài tập / Deadline học kỳ (Remote Sensing, Báo cáo Lab)
[ THỨ 6 ] ──► Antenna Lab trên trường + Cắm máy sweep HFSS
[ THỨ 7 ] ──► Học Stochastic + 45 phút ôn tập Pozar (Bài tập cuối kỳ)
[ CHỦ NHẬT ] ─► IELTS Task 2 + Sáng tạo YouTube / Xả hơi
```

---

## 🚀 KẾ HOẠCH HÀNH ĐỘNG CỤ THỂ CHO TUẦN NÀY (17/11 – 22/11)

1. **Thứ Ba (17/11):**
   * *Ưu tiên 1:* Làm 2 bài đầu tiên của [HW3_Digital Image Conversion.pdf](file:///C:/THIS%20PC/My%20PC/Remote%20Sensing/03_HW_Exercises/HW3_Digital%20Image%20Conversion.pdf) (Remote Sensing).
   * *Khối DSD (30p):* Đọc lại tài liệu [T1_APB_GPIO_Tutorial_Student.docx](file:///C:/THIS%20PC/My%20PC/DSD/01_Lectures/T1_APB_GPIO_Tutorial_Student.docx) để nắm vững giản đồ thời gian (Timing diagram) của giao thức APB bus phục vụ Checkpoint 1 đồ án.
2. **Thứ Tư (18/11):**
   * *Ưu tiên 1:* Hoàn thành nốt các bài còn lại của Remote Sensing HW3 để nộp trước hạn 13h00 Thứ Năm.
   * *Khối Antenna (30p):* Đọc lại Chương 5 Pozar: Phối hợp trở kháng bằng L-section và Single-stub tuning trên Smith Chart.
3. **Thứ Năm (19/11):**
   * Nộp Remote Sensing HW3 (Xong 1 gánh nặng lớn!).
   * Khối DSD: Triển khai vẽ sơ đồ khối và timing diagram Checkpoint 1 đồ án AMBA bus.
4. **Thứ Sáu (20/11):**
   * Mở Ansys HFSS chạy sweep parametric `Final_NoTaper` theo [Prompt_Final_KhongTaper.md](file:///C:/THIS%20PC/My%20PC/Antenna_Internship/Prompt_Final_KhongTaper.md).
   * Đi học Antenna Lab buổi tiếp theo.

---

> 💡 **Lời khuyên nghề nghiệp:**  
> Đừng học lý thuyết theo kiểu "học thuộc lòng đề thi". Hãy học theo tâm thế của một kỹ sư: **"Khi người phỏng vấn tại Marvell hay Qualcomm hỏi câu này, mình sẽ giải thích bản chất vật lý và vẽ sơ đồ như thế nào?"**. Khi đổi góc nhìn, việc học sẽ trở nên cực kỳ cuốn hút và sâu sắc.
