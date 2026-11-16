# DSD – Ghi chú ôn tập (EE063IU – Digital System Design)

> File tổng hợp những gì đã học/ôn trong quá trình học môn này. Cập nhật dần mỗi buổi học.
> Khi gần thi, nhờ Claude xuất file này ra Word (.docx) để in.

---

## 0. Thông tin chung (Lecture 0A)

**Giảng viên:** Võ Minh Thanh, M.Eng – School of Electrical Engineering, International University

> [!IMPORTANT]
> **CẬP NHẬT ĐẶC BIỆT TỪ GIẢNG VIÊN (24/10/2026):**
> - Môn này **KHÔNG THI CUỐI KỲ (No Final Exam)** mà chuyển sang **LÀM FINAL PROJECT (Đồ Án Cuối Kỳ)**!
> - Đề tài Project chắc chắn sẽ triển khai, demo và bảo vệ trực tiếp trên **Kit phần cứng FPGA (DE2-115 / Cyclone IV EP4CE115F29C7)**.
> - Điểm số tập trung vào: Mức độ hoàn thiện mạch Verilog, chạy thực tế trên Kit, xử lý giao tiếp ngoại vi (Switch, Button, LED, 7-Segment, Clock) và báo cáo kỹ thuật.

**Grading policy (Ban đầu theo Syllabus):**
- In-class quiz, class participation, assignment, learning attitude: **15%**
- Midterm exam: **30%**
- Final Project (Thay thế cho Final Exam truyền thống): **55%** (hoặc Final Exam chuyển 100% thành Project).

**Textbook chính:**
1. David Harris, Sarah Harris – *Digital Design and Computer Architecture* (2nd ed.), 2012
2. Cem Unsalan, Bora Tar – *Digital System Design with FPGA: Implementation Using Verilog and VHDL*
3. Zainalabedin Navabi – *Verilog Digital System Design*
4. Stephen Brown, Zvonko Vranesic – *Fundamentals of Digital Logic with Verilog Design*

---

## 1. Lecture 1A – Introduction to Digital System Design

### 1.1 Y-chart (Gajski & Kahn)

Mô hình 3 domain mô tả 1 thiết kế số, mỗi domain có nhiều mức trừu tượng từ cao → thấp:

| Domain | Từ cao → thấp |
|---|---|
| **Functional** (làm gì) | Algorithm (Behavioral) → Register-Transfer Language → Boolean Equation → Differential Equation |
| **Structural** (nối gì với gì) | Processor-Memory-Switch → Register-Transfer → Gate → Transistor |
| **Geometric** (layout vật lý) | Floor Plan → Standard Cells → Sticks → Polygons |

### 1.2 Vì sao cần modeling (Verilog HDL)

- Requirements specification, documentation, testing (simulation), formal verification, synthesis
- Mục tiêu: quy trình thiết kế đáng tin cậy nhất, chi phí & thời gian tối thiểu, tránh lỗi thiết kế

### 1.3 Verilog vs VHDL

- Verilog dùng phổ biến hơn trong công nghiệp điện tử/máy tính
- Cú pháp Verilog gần giống C

### 1.4 Ba kiểu mô hình Verilog (RẤT QUAN TRỌNG – hay ra bài tập)

| Kiểu | Đặc điểm | Ví dụ |
|---|---|---|
| **Gate-level / Structural** | Ghép các cổng nguyên thủy (`and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor`, `buf`) qua các `wire` trung gian — mô tả mạch giống sơ đồ mạch thật | `and #5 g1(f1, a, nsel);`<br>`or #5 g3(f, f1, f2);` |
| **Dataflow** | Dùng `assign` + biểu thức logic/điều kiện | `assign OUT = select ? A : B;` |
| **Behavioral** | Dùng `always @(...)` mô tả hành vi tuần tự hoặc tổ hợp | `always @(posedge clk) begin if(rst) q=0; else q=data_in; end` |

**Cú pháp gate instantiation chuẩn:**
```verilog
and #delay instance_name (out, in1, in2, in3, ...);
```
- `#delay`: trễ lan truyền (tùy chọn)
- `instance_name`: **bắt buộc**, mỗi lần gọi gate phải đặt tên riêng (vd `g1`, `g2`, `g3`...)
- Verilog gate primitive có sẵn: NAND, NOR, AND, OR, XOR, XNOR, BUF, NOT

**Ví dụ Half-Adder (gate-level):**
```verilog
module half_Adder (sum, cout, a, b);
    output sum, cout;
    input  a, b;

    xor #2 (sum, a, b);
    and #2 (cout, a, b);
endmodule
```

**Ví dụ MUX 2-to-1 (structural):**
```verilog
module mux (f, a, b, sel);
    output f;
    input  a, b, sel;

    and #5 g1 (f1, a, nsel),
           g2 (f2, b, sel);
    or  #5 g3 (f, f1, f2);
    not    g4 (nsel, sel);
endmodule
```

**Ví dụ MUX 2-to-1 (dataflow):**
```verilog
module mux2x1_df (A, B, select, OUT);
    input  A, B, select;
    output OUT;
    assign OUT = select ? A : B;
endmodule
```

**Ví dụ D Flip-Flop (behavioral):**
```verilog
module Flip_Flop (q, data_in, clk, rst);
    input data_in, clk, rst;
    output q;
    reg q;
    always @ (posedge clk)
    begin
        if (rst == 1) q = 0;
        else q = data_in;
    end
endmodule
```

### 1.5 Testbench – cấu trúc & quy tắc

**3 mảnh ghép:**
- **DESIGN** – module cần kiểm tra (DUT – Device Under Test)
- **TEST** – sinh input kích thích
- **TESTBENCH** – module nối DESIGN với TEST lại với nhau

**Quy tắc khai báo trong testbench:**
- Input của DUT → khai báo là `reg` trong testbench (để gán giá trị được)
- Output của DUT → khai báo là `wire` trong testbench
- Instance hóa DUT: `mux2x1_df mx (TA, TB, TS, Y);` — thứ tự port phải khớp module gốc (hoặc dùng named port `.A(TA)`)

**System tasks hay dùng:**
| Task | Công dụng |
|---|---|
| `$display(...)` | In giá trị 1 lần, tự động xuống dòng |
| `$write(...)` | Giống `$display` nhưng KHÔNG xuống dòng |
| `$monitor(...)` | In lại mỗi khi 1 trong các biến theo dõi thay đổi giá trị (chỉ được active 1 `$monitor` tại 1 thời điểm) |
| `$time` | Hiển thị thời gian mô phỏng hiện tại |
| `$finish` | Kết thúc mô phỏng |

Cú pháp: `task_name(format_specification, argument_list);`
Ví dụ: `$display("time = %0d A = %b B=%b", $time, A, B);`

Format specifier: `%b` (binary), `%d` (decimal), `%h` (hex)

**Ví dụ testbench đầy đủ (MUX 2-to-1):**
```verilog
module testmux;
    reg TA, TB, TS;   // inputs cho mux
    wire Y;           // output từ mux

    mux2x1_df mx (TA, TB, TS, Y);  // instance hóa DUT

    initial begin
        $monitor("select=%b A=%b B=%b OUT=%b", TS, TA, TB, Y);
        TS = 1; TA = 0; TB = 1;
        #10 TA = 1; TB = 0;
        #10 TS = 0;
        #10 TA = 0; TB = 1;
    end
endmodule
```
`#10` = delay 10 đơn vị thời gian trước khi thực thi câu lệnh kế tiếp trong `initial` block.

---

## 2. Lecture 1B – FPGA Based Digital System Design Flow

### 2.1 Quy trình thiết kế (nhớ đúng thứ tự — hay hỏi lý thuyết)

1. **Design Specification** — xác định feasibility (performance, power, cost), chọn platform (FPGA/CPLD hay ASIC), viết spec (Written hoặc Executable: UML/C/C++/Behavioral VHDL/SystemVerilog)
2. **RTL Specification** — xác định I/O signal, chia thiết kế thành block chức năng (datapath, control logic, memory...), xác định interface từng block, mô tả mỗi block ở mức RTL (MUX, counter, adder, flip-flop...)
3. **Detailed Design** — chọn phương pháp design entry:
   - *Schematic*: trực quan, dễ debug, nhưng không portable, năng suất thấp
   - *HDL* (Verilog/VHDL/SystemC): cần kinh nghiệm hơn, khó debug hơn, nhưng dễ sửa, portable, năng suất cao
   - *Mixed HDL & Schematic*
4. **Functional Simulation** — verify chức năng logic (chưa xét delay thật); cần sinh test pattern đủ & hiệu quả
5. **HDL Synthesis** = **Translation + Optimization** — dịch HDL → gate-level netlist, tối ưu theo constraint (area/timing/power)
6. **Design Implementation** — netlist merging/flattening, design rule check, logic optimization, block mapping & placement, net routing, sinh bitstream (FPGA) / scan FF insertion (ASIC)
7. **Timing Simulation** (optional) — post-layout, có tính delay linh kiện/dây, clock skew, setup/hold time
8. **Device Programming** (chỉ FPGA) — nạp bitstream qua cable hoặc lập trình vào bộ nhớ non-volatile
9. **Testing** (chỉ ASIC) — tìm defect từ quy trình sản xuất

### 2.2 Common pitfalls (điểm lý thuyết hay hỏi)

- Spec không đủ chi tiết → đừng bắt đầu design entry khi spec chưa rõ ràng
- Code tốt + constraint tốt cũng không cứu được 1 thiết kế tệ ngay từ spec
- Đôi khi nên để tool tự tối ưu (vd: state machine)
- **Không thể chứng minh 1 thiết kế phức tạp hoàn toàn không có bug**
- Với thiết kế phức tạp: **verification (simulation) + redesign chiếm ~80% tổng thời gian thiết kế**

### 2.3 Testing Basics — các định nghĩa dễ nhầm lẫn

| Thuật ngữ | Định nghĩa |
|---|---|
| **Defect** | Khác biệt giữa thiết kế dự định và phần cứng thực tế |
| **Error** | Output sai, sinh ra bởi 1 defect |
| **Fault** | Defect được biểu diễn ở mức trừu tượng cao hơn |
| **Controllability** | Độ khó khi ép 1 signal cụ thể về 0 hoặc 1 |
| **Observability** | Độ khó khi đọc giá trị 1 signal cụ thể |

### 2.4 Design For Testability (DFT)

- **Boundary scan**: tất cả flip-flop chuyển sang chế độ test (controllable & observable); sau khi functional verification xong, FF thường được thay bằng scan FF; **chỉ được dùng D flip-flop**; **clock không được tự sinh bên trong** (internally generated)
- **BIST** (Built-In Self-Test)

---

## 3. Ghi chú thực hành / debug code (từ bài tập cá nhân)

### 3.1 Bài toán: xây mạch tổ hợp bằng gate-level (structural) Verilog

Ví dụ code đang làm dở (Q1) — minh họa đúng kiểu structural modeling ở mục 1.4:

```verilog
module circuit_Q1(A,B,C,F);
    input A,B,C;
    output F;
    wire W1, W2, W3, W4, W5;

    //inverter
    not g2(W4, C);   // W4 = ~C
    not g3(W5, A);   // W5 = ~A

    //AND gates
    and g1(W1,A,B,C);      // W1 = A·B·C
    and g4(W2, A, B, W4);  // W2 = A·B·~C

    //OR gate
    or g5(W3,W5,C);        // W3 = ~A + C

    // (còn thiếu: 1 cổng nối W1, W2, W3 ra F, ví dụ)
    // or g6(F, W1, W2, W3);
endmodule
```

**Lỗi thường gặp cần tránh khi viết dạng này:**
1. Quên nối output cuối (`F`) — phải có 1 cổng cuối cùng gán ra port output.
2. Thiếu dấu `;` sau khi instance hóa module trong testbench.
3. Tên tín hiệu trong `reg`/`wire` phải khớp với tên dùng khi nối port (`.A(t_A)` thì phải khai báo đúng `t_A`, không phải `A`).
4. `initial begin ... end` không được để trống — phải gán giá trị input và dùng `$display`/`$monitor` để quan sát output.

### 3.2 Homework 1 — Module + testbench cho 7 cổng logic cơ bản

**Đề bài:** Viết module Verilog + testbench cho mỗi cổng logic (AND, OR, NOT, NAND, NOR, XOR, XNOR), mô phỏng trên trình biên dịch Verilog online, xuất kết quả dạng text.

**Đã hoàn thành:**
- Viết module + testbench riêng cho cả 7 cổng: AND, OR, NOT, NAND, NOR, XOR, XNOR
- Cài Icarus Verilog, chạy mô phỏng thật, xác nhận toàn bộ kết quả đều khớp bảng chân trị
- Code (`.v`) + kết quả mô phỏng (`.txt`) đã lưu trong `DSD_HW1_Logic_Gates_Verilog/` (và file zip cùng tên trong folder DSD)
- Đã có bài làm hoàn chỉnh: `DSD_Home_Work_1.docx` / `DSD_Home_Work_1_EEEEIU22093.pdf`

**Khái niệm đã ôn qua bài này:**
- `assign` — gán liên tục (continuous assignment), mô tả hành vi phần cứng chạy song song, không phải gán 1 lần như trong lập trình tuần tự
- `wire` vs `reg`:
  - `wire`: dùng cho tín hiệu được gán bởi `assign` hoặc nối ra từ cổng/module (không tự giữ giá trị, phản ánh tức thời)
  - `reg`: dùng cho tín hiệu được gán trong `initial`/`always` block (giữ giá trị cho tới khi được gán lại) — **không nhất thiết là phần cứng có thanh ghi thật**, chỉ là quy ước cú pháp Verilog
- Cấu trúc testbench: `initial` block, `#10` (delay), `$monitor` (theo dõi thay đổi), `$finish` (kết thúc mô phỏng)
- Tư duy chung để tự viết testbench cho 1 cổng bất kỳ: khai báo input là `reg`, output là `wire` → instance hóa DUT → trong `initial` gán lần lượt các tổ hợp input → dùng `$monitor`/`$display` để in kết quả → `$finish`

**Quy trình nộp bài đã thống nhất:**
1. Chạy mô phỏng từng cổng riêng lẻ (tránh chạy chung vì output dễ bị xen kẽ giữa các `$monitor`)
2. Chụp màn hình kết quả từng cổng
3. Làm báo cáo Word: gồm code + kết quả từng cổng
4. Nộp theo đúng định dạng lớp yêu cầu

### 3.3 Homework 2 — Phân tích & Mô phỏng mạch tổ hợp 3 biến (Circuit 1, 2, 3)

**Đề bài:** Cho 3 sơ đồ mạch số (Circuit 1, Circuit 2, Circuit 3):
1. Lập bảng chân trị từng bước (step by step truth table) cho từng mạch.
2. Viết module Verilog (Structural Gate-level) hiện thực từng mạch.
3. Viết testbench mô phỏng trên EDA Playground / Icarus Verilog.
4. Xuất mã nguồn Verilog, testbench, output text và waveform (timing diagram).

**Bản chất lý thuyết & Tương đương hàm logic:**
Cả 3 mạch đều tương đương hàm MUX 2-to-1: $F(A, B, C) = A \cdot B + \overline{A} \cdot C$ (với $A$ là chân chọn Select):
- **Circuit (1):** Dạng chuẩn tổng các tích (Canonical SOP): $F = (A \cdot B \cdot C) + (A \cdot B \cdot \overline{C}) + (\overline{A} \cdot C)$
- **Circuit (2):** Dạng chứa nhân tử thừa: $F = [(A \cdot B) \cdot (C + \overline{C})] + (\overline{A} \cdot C)$
- **Circuit (3):** Dạng SOP tối giản: $F = (A \cdot B) + (\overline{A} \cdot C)$

**Đã hoàn thành:**
- Viết code Verilog (`.v`), testbench (`_tb.v`), output text (`.txt`) và hình waveform (`.png`) cho cả 3 mạch trong thư mục `DSD_HW2_Combinational_Circuits/` và file zip `DSD_HW2_Combinational_Circuits.zip`.
- Đã xuất file báo cáo hoàn chỉnh: `DSD_Home_Work_2.docx` và `DSD_Home_Work_2_EEEEIU22093.pdf`.

---

## 4. TODO — cập nhật thêm khi học tiếp

- [ ] ⚠️ **NHẮC ĐẦU BUỔI HỌC SAU:** Tạo GitHub repository cho môn DSD để lưu trữ và quản lý code Verilog, bài tập HW và tài liệu.
- [ ] Lecture 2 trở đi (khi thầy gửi/khi lưu file mới vào folder)
- [x] Nội dung Homework 1 (logic gates cơ bản: and/or/not/nand/nor/xor/xnor) — xem mục 3.2
- [x] Nội dung Homework 2 (mạch tổ hợp 3 biến & EDA Playground waveform) — xem mục 3.3
- [x] Nội dung Homework 3 (3 mô hình Verilog, Self-checking TB, 6 Problem Part B, Part C) — xem mục 3.4 & file `DSD_HW3_On_Tap_Chi_Tiet.md`
- [ ] Boolean algebra, K-map, tối giản hàm logic (nếu có trong lecture sau)
- [ ] Sequential logic: FF, latch, counter, FSM (nếu có trong lecture sau)

---

### 3.4 Homework 3 — Thiết kế 3 mô hình Verilog & Self-checking Testbench (TỔNG HỢP ÔN THI)

> **File ôn tập chuyên sâu:** Toàn bộ lời giải chi tiết, phân tích K-map, bảng trạng thái, mã nguồn Verilog 3 mô hình (`_str`, `_df`, `_beh`) và giải 10 câu hỏi lý thuyết Part C đã được lưu tại:
> 👉 [DSD_HW3_On_Tap_Chi_Tiet.md](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_On_Tap_Chi_Tiet.md)

**Tóm tắt 6 dạng bài thiết kế cốt lõi (Part B):**
1. **Problem 1 (Logic Gates):** Car seat-belt controller. Dùng toàn cổng NAND (Universal Gate DeMorgan). $alarm = ign \cdot (\overline{belt} + door)$, $ready = ign \cdot belt \cdot \overline{door}$.
2. **Problem 2 (Binary Adders):** Mạch cộng/trừ 4-bit bù 2. Dùng cổng XOR đảo bit khi $m=1$, cờ tràn số có dấu $ovf = C_4 \oplus C_3$. `cout = 1` trong phép trừ nghĩa là không mượn (no borrow).
3. **Problem 3 (Multiplexers):** Cây MUX 4:1 ghép từ ba MUX 2:1 và hiện thực hàm 4 biến bằng MUX 8:1 + 1 cổng NOT.
4. **Problem 4 (Encoders):** Bộ mã hóa ưu tiên 8 sang 3 (`prienc8`). Bit $d_7$ ưu tiên cao nhất, có cờ báo hợp lệ $v = 1$.
5. **Problem 5 (Flip-flops):** D Flip-Flop có Reset đồng bộ và Enable. Phương trình trạng thái: $Q(t+1) = \overline{rst} \cdot (en \cdot D + \overline{en} \cdot Q)$. Reset đồng bộ chỉ tác dụng tại `posedge clk`.
6. **Problem 6 (Counters):** Bộ đếm Mod-6 ($0 \rightarrow 5$). Khi đếm tới 5 thì cờ kết thúc chu kỳ `tc = 1`. Mạch có tính tự khởi động lại (self-starting).

**Tóm tắt 2 bài Bonus (+10 điểm):**
1. **Bonus 1 (BCD-to-7-Segment):** Common-cathode (1 = sáng), bus `seg = {a,b,c,d,e,f,g}`. Chữ số $0 \dots 9$ hiển thị chữ số thập phân; mã bất hợp lệ $10 \dots 15$ tắt hết màn hình (`7'b0000000`).
2. **Bonus 2 (00-59 Seconds Counter):** Ghép tầng (cascade) bộ đếm BCD hàng đơn vị ($0 \to 9$) và Mod-6 hàng chục ($0 \to 5$). Tín hiệu `units_tc = 1` kích hoạt hàng chục đếm tiến. Tại 59 quay vòng mượt mà về 00.

**10 Câu hỏi lý thuyết thi cốt lõi (Part C tóm tắt):**
- 3 mô hình Verilog: Structural (ghép linh kiện), Dataflow (`assign`), Behavioral (`always`).
- `reg` chỉ là từ khóa cú pháp trong `always`, nếu mô tả mạch tổ hợp đủ nhánh thì phần cứng KHÔNG sinh ra Flip-Flop.
- Latch ngoài ý muốn (Unintended Latch): Do thiếu `else` hoặc thiếu `default` trong mạch tổ hợp `always @(*)`.
- `=` (Blocking) dùng cho mạch tổ hợp; `<=` (Non-blocking) bắt buộc dùng cho mạch tuần tự theo xung clock để tránh lỗi cập nhật dây chuyền.
- `x` = Unknown (chưa reset, xung đột), `z` = Trở kháng cao (hở mạch, Tri-state).
- Testbench không có port vì là top-level wrapper; input nối `reg` để gán giá trị, output nối `wire`.
- Latch nhạy mức (level-sensitive), Flip-Flop nhạy cạnh (edge-triggered).
- DEMUX 1:4 từ Decoder 2:4 + Enable: Đưa dữ liệu vào chân $E$, địa chỉ vào $A_1, A_0$.
- Sửa lỗi MUX 2:1 ngược nhánh: Khi $s=0$ chọn $i_0$, $s=1$ chọn $i_1$.

**Danh sách 14 EDA Playground Share Links chính thức (Ôn tập / Chạy mô phỏng online):**
- **Part A (Warm-up):**
  - Ex 1 (Logic gates): https://edaplayground.com/x/mTbw
  - Ex 3 (Full adder): https://edaplayground.com/x/n_PK
  - Ex 8 (4:1 MUX): https://edaplayground.com/x/n_YAh
  - Ex 16 (3:8 Decoder): https://edaplayground.com/x/9HS5
  - Ex 19 (JK Flip-flop): https://edaplayground.com/x/i_SP
  - Ex 22 (BCD Counter): https://edaplayground.com/x/AMzr
- **Part B (Design Problems):**
  - Problem 1 (Seat-belt): https://edaplayground.com/x/jJVP
  - Problem 2 (Adder/Subtractor): https://edaplayground.com/x/8Fxj
  - Problem 3 (MUX Tree & 8:1 MUX): https://edaplayground.com/x/hjEf
  - Problem 4 (Priority Encoder): https://edaplayground.com/x/i_UK
  - Problem 5 (DFF Sync Reset): https://edaplayground.com/x/qDaJ
  - Problem 6 (Mod-6 Counter): https://edaplayground.com/x/TADF
- **Bonus (+10 pts):**
  - Bonus 1 (BCD 7-Segment): https://edaplayground.com/x/Z6mV
  - Bonus 2 (00-59 Seconds Counter): https://edaplayground.com/x/i_Ur

**Tình trạng nộp bài Homework 3 (Hoàn tất 100%):**
- Sinh viên: **Nguyen Hong Hai Nguyen** | MSSV: **EEEEIU22093** | Lớp: **EE063IU**
- Hồ sơ nộp bài chính thức:
  - File báo cáo PDF: [`DSD_HW3_EEEEIU22093.pdf`](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_EEEEIU22093.pdf) (46 trang hoàn chỉnh, chuẩn barem 100/100 + 10đ Bonus, 0 ô trống, 100% tick ☑).
  - File nén mã nguồn: [`DSD_HW3_EEEEIU22093.zip`](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_EEEEIU22093.zip) (40 tệp: đầy đủ 22 file code `.sv` có header MSSV, 17 ảnh waveform/log, và bản sao PDF bên trong).

---

## 5. Cách học của Hải (phương pháp cố định — áp dụng từ 2026-09-30)

1. Claude đưa ra **một vấn đề thực tế** từ bài học.
2. Claude hỏi: bạn có biết cách giải quyết không?
   - Biết → Hải trả lời, Claude nhận xét / bổ sung.
   - Không biết → Claude đưa phần **bài giảng** liên quan.
3. Lặp lại cho tới hết bài.
4. Khi Hải yêu cầu: Claude viết **file tổng hợp kiến thức bằng tiếng Anh**, sau đó ra **quiz** và **bài tập**.
5. Cách học có thể điều chỉnh trong quá trình học.

**Độ sâu kiến thức (cập nhật 2026-09-28):** Hải học để ĐI THI, không cần hiểu sâu/nghiên cứu.
- Ưu tiên: công thức cần nhớ, ý nghĩa cốt lõi/trực giác, ví dụ ngắn gọn, dạng câu hỏi hay ra thi.
- Hạn chế: suy diễn toán chi tiết (derivation dài dòng), edge case lý thuyết sâu, mở rộng học thuật không cần thiết cho thi — trừ khi Hải chủ động hỏi thêm.
- Bài giảng nên ngắn gọn, đủ để làm bài tập/thi, không lan man.

**Định dạng mỗi phần giảng (khi Hải báo đang ở slide nào)** — trình bày đúng 6 phần, đúng thứ tự:
1. 📌 **Tiêu đề chính** — tên khái niệm đang học
2. 🌐 **Dịch slide** — dịch toàn bộ nội dung slide đó sang tiếng Việt
3. ❓ **Câu hỏi mà slide này trả lời** — vấn đề thực tế mà nội dung slide là câu trả lời cho nó
4. 🔑 **Keywords** — thuật ngữ cần nhớ (giữ nguyên tiếng Anh)
5. 📖 **Bài giảng** — giải thích ngắn gọn, đơn giản, tiếng Việt, đủ để thi, có ví dụ/công thức, KHÔNG suy diễn toán dài dòng
6. ✅ **Summary** — tóm tắt 1-3 câu chốt ý chính

**Lưu ý quan trọng:**
- **Quy tắc gom nhóm slide (cập nhật 2026-10-01):** Chỉ gom những slide thuộc **cùng 1 tiểu mục nhỏ xíu gắn liền trực tiếp với nhau** (ví dụ: Slide 1–3 cùng nói về định nghĩa/thông tin cơ bản thì gom chung 1–3, tuyệt đối KHÔNG nhảy cóc sang tiểu mục khác như 4 hay 6; hoặc Slide 14–15 cùng nói về một kỹ thuật cụ thể thì chỉ gom 14–15). Khi chuyển sang tiểu mục/khái niệm mới thì phải tách riêng, không gộp lẫn lộn.
- Luôn xác nhận số slide bằng ảnh render trang PDF (footer "Slide X of 38"), KHÔNG dựa vào thứ tự dòng text trích xuất bằng pdftotext (đã từng bị lệch số).

Hải thích câu trả lời độ dài vừa phải (không quá dài, không quá cụt).

---

## 6. Log tiến độ học (buổi 2026-09-30 → 2026-10-01)

**Tình trạng:** 
- Đang restart lại từ con số 0: Cổng logic → Viết module → Ghép mạch (Hierarchical) → Testbench → FPGA Flow.
- Thầy đang giảng **Lecture 2 (Slide 34/35) về Hierarchical Design**:
  - Module mẹ gọi module con: ráp MUX 4-bit (`mux2to1_4`) từ 4 khối MUX 1-bit (`mux2to1`).
  - Thầy dặn viết theo **Cách 2: Connection by Name** (`.S(Sel), .A(A[0]), ...`) để đảm bảo nối đúng chân, dù viết hơi rườm rà.

→ **Việc cần làm ở đầu buổi học sau:**
1. ⚠️ **ƯU TIÊN 1:** Nhắc Hải tạo **GitHub repository** cho môn DSD để quản lý toàn bộ code Verilog, báo cáo HW và tài liệu học tập.
2. Tiếp tục phần bài giảng/bài tập áp dụng của Hierarchical Verilog và lộ trình ôn tập.

---

## 7. DSD Lab 1 – Basic Combinational Logic Circuits (Kit DE2-115)

> Ngày học Lab: **2026-10-19** | Môn: **EE063IU / EE117IU** | Sinh viên: **Nguyen Hong Hai Nguyen (EEEEIU22093)**
> Kit thực hành: **Altera / Terasic DE2-115** (FPGA: **Cyclone IV E - EP4CE115F29C7**)
> Phần mềm: **Intel Quartus Prime 20.1 Lite Edition**
> Thư mục làm việc chuẩn: `C:\DSD_Lab\Lab1`
> ⏰ **DEADLINE NỘP BÁO CÁO LAB 1:** **Thứ Hai tuần sau, 26/10/2026 (trước 08:00 sáng - trước giờ học Lab 2)**

### 📋 Checklist hoàn thành trước Deadline (26/10/2026):
- [x] **Experiment 1 (All Logic Gates):** Code 3 models + Nạp Kit DE2-115 thành công 100% + Chụp ảnh minh chứng.
- [x] **Experiment 2 (Half Adder):** Đã viết xong code 3 models + Phân tích chân trị.
- [ ] **Experiment 3 (Full Adder):** Viết code + Viết Testbench mô phỏng sóng xung.
- [ ] **Experiment 4 (4-bit Ripple Carry Adder):** Viết code kết nối 4 khối Full Adder + Testbench.
- [ ] **Experiment 5 (2:1 Multiplexer):** Viết code + Testbench.
- [ ] **Experiment 6 (4:1 Multiplexer):** Viết code + Testbench.
- [ ] **Experiment 7 (16:1 Multiplexer):** Ghép cây từ năm khối 4:1 MUX + Testbench.
- [ ] **Hoàn thiện File Báo cáo Word / PDF:** Dán ảnh Kit, ảnh Waveform mô phỏng và nộp.

### 7.1 Kinh nghiệm sống còn khi làm Lab & Thi thực hành

1. **Lỗi treo Quartus (Not Responding) khi tạo Project:**
   - **Nguyên nhân:** Đường dẫn có khoảng trắng (`THIS PC`, `My PC`), nằm trong thư mục `OneDrive` bị khóa đồng bộ, hoặc bấm nút `...` (Browse) kích hoạt lỗi Explorer trên Windows 11.
   - **Khắc phục:** Luôn lưu project ở thư mục ngắn, không dấu cách, ngoài OneDrive (ví dụ: `C:\DSD_Lab\Lab1`).
2. **Lỗi không nhận USB-Blaster (Windows 11 chặn driver hết hạn):**
   - **Cách sửa cực nhanh không cần restart:** Vào cài đặt Windows tắt *Set time automatically*, lùi năm về **2020** $\to$ vào Device Manager Update Driver từ `C:\intelFPGA_lite\20.1\quartus\drivers\usb-blaster` $\to$ cài xong bật lại giờ tự động.
3. **Quy tắc đọc đèn trên Kit DE2-115:**
   - Công tắc `SW[0..17]`: Gạt **LÊN = 1**, Gạt **XUỐNG = 0**.
   - Đèn đỏ `LEDR[0..17]`: Phản chiếu trạng thái công tắc (`assign LEDR = SW;`).
   - Đèn xanh `LEDG[0..8]`: Mức **1 = SÁNG 🟢**, Mức **0 = TẮT ⚫**.

---

### 7.2 Experiment 1 – Hiện thực 7 cổng logic cơ bản (All Logic Gates)

#### A. Kiến thức cốt lõi & Quy tắc đèn sáng
| Cổng | Biểu thức | Nối đèn | Khi nào SÁNG 🟢? | Giải thích bản chất |
|---|---|:---:|---|---|
| **AND** | `a & b` | `LEDG[0]` | Cả 2 cùng gạt LÊN (`1, 1`) | Phép nhân ($1 \times 1 = 1$). Cả 2 cùng đóng mạch mới có điện. |
| **OR** | `a | b` | `LEDG[1]` | Có ít nhất 1 cái gạt LÊN | Phép cộng ($0+1=1, 1+0=1, 1+1=1$). Chỉ tắt khi cả 2 cùng xuống 0. |
| **NOT** | `~a` | `LEDG[2]` | `SW[0]` gạt XUỐNG (`0`) | Cổng đảo: $0 \to 1$ (sáng), $1 \to 0$ (tắt). Chỉ phụ thuộc `SW[0]`. |
| **NAND** | `~(a & b)` | `LEDG[3]` | Luôn sáng, CHỈ TẮT khi cả 2 cùng LÊN | Đảo của AND. Chỉ khi AND ra 1 thì NAND mới tắt. |
| **NOR** | `~(a | b)` | `LEDG[4]` | CHỈ SÁNG khi cả 2 cùng XUỐNG (`0, 0`) | Đảo của OR. Hễ có bất kỳ công tắc nào gạt lên 1 là tắt ngay. |
| **XOR** | `a ^ b` | `LEDG[5]` | 2 công tắc KHÁC NHAU (`0-1` hoặc `1-0`) | Bộ so sánh khác biệt: $a \neq b \implies 1$. |
| **XNOR** | `~(a ^ b)` | `LEDG[6]` | 2 công tắc GIỐNG NHAU (`0-0` hoặc `1-1`) | Bộ so sánh tương đương: $a == b \implies 1$. |

#### B. Bảng chân trị (Truth Table)
| `SW[0]` ($a$) | `SW[1]` ($b$) | `LEDR` (Đỏ) | Đèn xanh SÁNG 🟢 | Đèn xanh TẮT ⚫ |
|:---:|:---:|:---:|:---:|:---:|
| **0** | **0** | Tắt hết | **LEDG 2, 3, 4, 6** | LEDG 0, 1, 5 |
| **1** | **0** | `LEDR[0]` sáng | **LEDG 1, 3, 5** | LEDG 0, 2, 4, 6 |
| **0** | **1** | `LEDR[1]` sáng | **LEDG 1, 2, 3, 5** | LEDG 0, 4, 6 |
| **1** | **1** | Cả 2 đèn đỏ sáng | **LEDG 0, 1, 6** | LEDG 2, 3, 4, 5 |

#### C. Mã nguồn Verilog hoàn chỉnh (3 phương pháp)

**1. Dataflow Model:**
```verilog
module allgate_DF (
    input  wire a, b,
    output wire yand, yor, ynot, ynand, ynor, yxor, yxnor
);
    assign yand  = a & b;
    assign yor   = a | b;
    assign ynot  = ~a;
    assign ynand = ~(a & b);
    assign ynor  = ~(a | b);
    assign yxor  = a ^ b;
    assign yxnor = ~(a ^ b);
endmodule
```

**2. Behavioral Model:**
```verilog
module allgate_BH (
    input  wire a, b,
    output reg  yand, yor, ynot, ynand, ynor, yxor, yxnor
);
    always @(*) begin
        yand  = a & b;
        yor   = a | b;
        ynot  = ~a;
        ynand = ~(a & b);
        ynor  = ~(a | b);
        yxor  = a ^ b;
        yxnor = ~(a ^ b);
    end
endmodule
```

**3. Gate-Level Model:**
```verilog
module allgate_GL (
    input  wire a, b,
    output wire yand, yor, ynot, ynand, ynor, yxor, yxnor
);
    and  G1 (yand,  a, b);
    or   G2 (yor,   a, b);
    not  G3 (ynot,  a);
    nand G4 (ynand, a, b);
    nor  G5 (ynor,  a, b);
    xor  G6 (yxor,  a, b);
    xnor G7 (yxnor, a, b);
endmodule
```

**4. Module cấp cao (Top-Level) nối phần cứng DE2-115:**
```verilog
module Lab1 (
    input  wire [17:0] SW,
    output wire [8:0]  LEDG,
    output wire [17:0] LEDR
);
    assign LEDR = SW;

    allgate_DF DUT (
        .a(SW[0]),
        .b(SW[1]),
        .yand(LEDG[0]),
        .yor(LEDG[1]),
        .ynot(LEDG[2]),
        .ynand(LEDG[3]),
        .ynor(LEDG[4]),
        .yxor(LEDG[5]),
        .yxnor(LEDG[6])
    );

    assign LEDG[8:7] = 2'b00;
endmodule
```

---

### 7.3 Experiment 2 – Bộ cộng bán phần (Half Adder)

#### A. Kiến thức cốt lõi
- Bộ cộng bán phần thực hiện cộng 2 bit $a$ và $b$, tạo ra **Tổng (Sum - $s$)** và **Số nhớ (Carry out - $C_{out}$)**:
  - $$s = a \oplus b \quad (\text{cổng XOR})$$
  - $$C_{out} = a \cdot b \quad (\text{cổng AND})$$

#### B. Bảng chân trị & Ý nghĩa phép toán
| `SW[0]` ($a$) | `SW[1]` ($b$) | Tổng $s$ (`LEDG[0]`) | Nhớ $C_{out}$ (`LEDG[1]`) | Ý nghĩa toán học |
|:---:|:---:|:---:|:---:|---|
| **0** | **0** | **0** (Tắt) | **0** (Tắt) | $0 + 0 = 0$ |
| **0** | **1** | **1** (Sáng 🟢) | **0** (Tắt) | $0 + 1 = 1$ |
| **1** | **0** | **1** (Sáng 🟢) | **0** (Tắt) | $1 + 0 = 1$ |
| **1** | **1** | **0** (Tắt) | **1** (Sáng 🟢) | $1 + 1 = 2$ ($10_2$: tổng 0 nhớ 1) |

#### C. Mã nguồn Verilog hoàn chỉnh

**1. Dataflow Model:**
```verilog
module half_adder_DF (
    input  wire a, b,
    output wire s, Cout
);
    assign s    = a ^ b;
    assign Cout = a & b;
endmodule
```

**2. Behavioral Model:**
```verilog
module half_adder_BH (
    input  wire a, b,
    output reg  s, Cout
);
    always @(*) begin
        s    = a ^ b;
        Cout = a & b;
    end
endmodule
```

**3. Gate-Level Model:**
```verilog
module half_adder_GL (
    input  wire a, b,
    output wire s, Cout
);
    xor G1 (s,    a, b);
    and G2 (Cout, a, b);
endmodule
```

**4. Module cấp cao (Top-Level) nối phần cứng DE2-115:**
```verilog
module Lab1 (
    input  wire [17:0] SW,
    output wire [8:0]  LEDG,
    output wire [17:0] LEDR
);
    assign LEDR = SW;

    half_adder_DF DUT (
        .a(SW[0]),
        .b(SW[1]),
        .s(LEDG[0]),      // LEDG[0] hiển thị Tổng (Sum)
        .Cout(LEDG[1])    // LEDG[1] hiển thị Số nhớ (Cout)
    );

    assign LEDG[8:2] = 7'b0;
endmodule
```

---

### 7.4 Experiment 3 – Bộ cộng toàn phần 1-bit (Full Adder)

#### A. Kiến thức cốt lõi & Khác biệt với Half Adder
- **Half Adder:** Chỉ cộng 2 bit $a, b$, KHÔNG nhận số nhớ từ hàng trước.
- **Full Adder:** Cộng 3 bit gồm $a, b$ và **số nhớ ngõ vào $C_{in}$** (Carry-in từ hàng dưới chuyển sang):
  - $$S = a \oplus b \oplus C_{in} \quad (\text{Tổng 3 bit dùng 2 cổng XOR})$$
  - $$C_{out} = (a \cdot b) \ | \ (C_{in} \cdot (a \oplus b)) \quad (\text{Số nhớ mang đi})$$

#### B. Bảng chân trị (8 trạng thái)
| $a$ (`SW[2]`) | $b$ (`SW[1]`) | $C_{in}$ (`SW[0]`) | Tổng $S$ (`LEDG[0]`) | Nhớ $C_{out}$ (`LEDG[1]`) | Ý nghĩa toán học |
|:---:|:---:|:---:|:---:|:---:|---|
| 0 | 0 | 0 | **0** (Tắt) | **0** (Tắt) | $0+0+0 = 0$ |
| 0 | 0 | 1 | **1** (Sáng 🟢) | **0** (Tắt) | $0+0+1 = 1$ |
| 0 | 1 | 0 | **1** (Sáng 🟢) | **0** (Tắt) | $0+1+0 = 1$ |
| 0 | 1 | 1 | **0** (Tắt) | **1** (Sáng 🟢) | $0+1+1 = 2$ ($10_2$: tổng 0 nhớ 1) |
| 1 | 0 | 0 | **1** (Sáng 🟢) | **0** (Tắt) | $1+0+0 = 1$ |
| 1 | 0 | 1 | **0** (Tắt) | **1** (Sáng 🟢) | $1+0+1 = 2$ ($10_2$: tổng 0 nhớ 1) |
| 1 | 1 | 0 | **0** (Tắt) | **1** (Sáng 🟢) | $1+1+0 = 2$ ($10_2$: tổng 0 nhớ 1) |
| 1 | 1 | 1 | **1** (Sáng 🟢) | **1** (Sáng 🟢) | $1+1+1 = 3$ ($11_2$: tổng 1 nhớ 1) |

#### C. Mã nguồn Verilog hoàn chỉnh

**1. Dataflow Model:**
```verilog
module full_adder_DF (
    input  wire a, b, cin,
    output wire s, cout
);
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule
```

**2. Behavioral Model (Dùng khối case hoặc phép cộng):**
```verilog
module full_adder_BH (
    input  wire a, b, cin,
    output reg  s, cout
);
    always @(*) begin
        case ({a, b, cin})
            3'b000: {cout, s} = 2'b00;
            3'b001: {cout, s} = 2'b01;
            3'b010: {cout, s} = 2'b01;
            3'b011: {cout, s} = 2'b10;
            3'b100: {cout, s} = 2'b01;
            3'b101: {cout, s} = 2'b10;
            3'b110: {cout, s} = 2'b10;
            3'b111: {cout, s} = 2'b11;
        endcase
    end
endmodule
```

**3. Structural Model (Ghép từ 2 khối Half Adder + 1 cổng OR):**
```verilog
module full_adder_STRU (
    input  wire a, b, cin,
    output wire s, cout
);
    wire s1, c1, c2;

    // Tầng 1: Cộng a và b
    half_adder_DF HA1 (.a(a),  .b(b),   .s(s1), .Cout(c1));
    // Tầng 2: Cộng kết quả với cin
    half_adder_DF HA2 (.a(s1), .b(cin), .s(s),  .Cout(c2));
    // Tầng 3: Gộp số nhớ bằng cổng OR
    assign cout = c1 | c2;
endmodule
```

**4. Module cấp cao (Top-Level) nối Kit DE2-115:**
```verilog
module Lab1 (
    input  wire [17:0] SW,
    output wire [8:0]  LEDG,
    output wire [17:0] LEDR
);
    assign LEDR = SW;

    full_adder_DF DUT (
        .a(SW[2]),       // SW[2] là a
        .b(SW[1]),       // SW[1] là b
        .cin(SW[0]),     // SW[0] là Cin
        .s(LEDG[0]),     // LEDG[0] là Tổng S
        .cout(LEDG[1])   // LEDG[1] là Số nhớ Cout
    );

    assign LEDG[8:2] = 7'b0;
endmodule
```

---

### 7.5 Experiment 4 – Bộ cộng 4-bit (4-bit Ripple Carry Adder)

#### A. Kiến thức cốt lõi
- Bộ cộng 4 bit cộng 2 số nhị phân: $A[3:0] + B[3:0] + C_{in} = \{C_{out}, Sum[3:0]\}$.
- **Cơ chế Ripple Carry (Lan truyền số nhớ):**
  - Ghép nối tiếp **4 khối Full Adder 1-bit** (`FA0` đến `FA3`).
  - Số nhớ ngõ ra $C_{out}$ của tầng trước nối thẳng vào ngõ vào $C_{in}$ của tầng kế tiếp:
    $C_{in} \to \text{FA0} \xrightarrow{c_1} \text{FA1} \xrightarrow{c_2} \text{FA2} \xrightarrow{c_3} \text{FA3} \to C_{out}$.

#### B. Mã nguồn Verilog hoàn chỉnh

**1. Structural Model (Ghép 4 khối Full Adder):**
```verilog
module four_bit_adder_STRU (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire c1, c2, c3; // Các đường dây truyền số nhớ nội bộ

    full_adder_DF FA0 (.a(A[0]), .b(B[0]), .cin(Cin), .s(Sum[0]), .cout(c1));
    full_adder_DF FA1 (.a(A[1]), .b(B[1]), .cin(c1),  .s(Sum[1]), .cout(c2));
    full_adder_DF FA2 (.a(A[2]), .b(B[2]), .cin(c2),  .s(Sum[2]), .cout(c3));
    full_adder_DF FA3 (.a(A[3]), .b(B[3]), .cin(c3),  .s(Sum[3]), .cout(Cout));
endmodule
```

**2. Dataflow Model (Dùng toán tử cộng tổng quát):**
```verilog
module four_bit_adder_DF (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire [4:0] temp;
    assign temp = A + B + Cin;
    assign Sum  = temp[3:0];
    assign Cout = temp[4];
endmodule
```

**3. Module cấp cao (Top-Level) nối Kit DE2-115:**
```verilog
module Lab1 (
    input  wire [17:0] SW,
    output wire [8:0]  LEDG,
    output wire [17:0] LEDR
);
    assign LEDR = SW;

    // SW[3:0] là số A (4 công tắc đầu)
    // SW[7:4] là số B (4 công tắc tiếp theo)
    // SW[8]   là Cin  (công tắc số 8)
    // LEDG[3:0] hiển thị Tổng 4 bit (Sum)
    // LEDG[4]   hiển thị Số nhớ cuối cùng (Cout)
    four_bit_adder_STRU DUT (
        .A(SW[3:0]),
        .B(SW[7:4]),
        .Cin(SW[8]),
        .Sum(LEDG[3:0]),
        .Cout(LEDG[4])
    );

    assign LEDG[8:5] = 4'b0;
endmodule
```

---

### 7.6 Experiment 5 – Bộ chọn kênh 2 sang 1 (2:1 Multiplexer)

#### A. Kiến thức cốt lõi & Bảng chân trị
- **Chức năng:** Có 2 đường tín hiệu dữ liệu ngõ vào $i_0, i_1$. Tín hiệu điều khiển $sel$ quyết định ngõ ra $y$:
  - $sel = 0 \implies y = i_0$ (chọn đường 0)
  - $sel = 1 \implies y = i_1$ (chọn đường 1)
- **Phương trình Boolean:** $y = (i_0 \cdot \overline{sel}) \ | \ (i_1 \cdot sel)$

| $sel$ | $y$ | Ghi chú |
|:---:|:---:|---|
| **0** | $i_0$ | Ngõ ra bằng giá trị đầu vào $i_0$ |
| **1** | $i_1$ | Ngõ ra bằng giá trị đầu vào $i_1$ |

#### B. Mã nguồn Verilog hoàn chỉnh

**1. Dataflow Model (Dùng toán tử điều kiện 3 ngôi `? :`):**
```verilog
module mux21_DF (
    input  wire i0, i1, sel,
    output wire y
);
    assign y = sel ? i1 : i0;
endmodule
```

**2. Behavioral Model (Dùng câu lệnh `if-else`):**
```verilog
module mux21_BH (
    input  wire i0, i1, sel,
    output reg  y
);
    always @(*) begin
        if (sel)
            y = i1;
        else
            y = i0;
    end
endmodule
```

**3. Gate-Level Model (Mức cổng logic):**
```verilog
module mux21_GL (
    input  wire i0, i1, sel,
    output wire y
);
    wire nsel, w0, w1;
    not G1 (nsel, sel);
    and G2 (w0, i0, nsel);
    and G3 (w1, i1, sel);
    or  G4 (y,  w0, w1);
endmodule
```

---

### 7.7 Experiment 6 – Bộ chọn kênh 4 sang 1 (4:1 Multiplexer)

#### A. Kiến thức cốt lõi & Bảng chân trị
- **Chức năng:** Chọn 1 trong 4 ngõ vào $i_0, i_1, i_2, i_3$ xuất ra $y$, dựa trên 2 bit chọn $s[1:0]$:
  - $s = 00 \implies y = i_0$
  - $s = 01 \implies y = i_1$
  - $s = 10 \implies y = i_2$
  - $s = 11 \implies y = i_3$

#### B. Mã nguồn Verilog hoàn chỉnh

**1. Dataflow Model:**
```verilog
module mux41_DF (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output wire       y
);
    assign y = s[1] ? (s[0] ? in[3] : in[2]) : (s[0] ? in[1] : in[0]);
endmodule
```

**2. Behavioral Model (Dùng lệnh `case` - Khuyên dùng khi đi thi):**
```verilog
module mux41_BH (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output reg        y
);
    always @(*) begin
        case (s)
            2'b00: y = in[0];
            2'b01: y = in[1];
            2'b10: y = in[2];
            2'b11: y = in[3];
            default: y = 1'b0;
        endcase
    end
endmodule
```

**3. Structural Model (Ghép từ 3 bộ MUX 2:1):**
```verilog
module mux41_STRU (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output wire       y
);
    wire m0, m1;
    // Tầng 1: Chọn giữa (in[0], in[1]) và (in[2], in[3]) bằng bit chọn thấp s[0]
    mux21_DF M0 (.i0(in[0]), .i1(in[1]), .sel(s[0]), .y(m0));
    mux21_DF M1 (.i0(in[2]), .i1(in[3]), .sel(s[0]), .y(m1));
    // Tầng 2: Chọn kết quả cuối bằng bit chọn cao s[1]
    mux21_DF M2 (.i0(m0),    .i1(m1),    .sel(s[1]), .y(y));
endmodule
```

---

### 7.8 Experiment 7 – Cây chọn kênh 16 sang 1 (16:1 MUX Tree từ năm khối 4:1 MUX)

#### A. Kiến thức cốt lõi & Cấu trúc phân tầng
- Để chọn 1 trong 16 ngõ vào dữ liệu $W[15:0]$, ta cần **4 bit chọn** $S[3:0]$ ($2^4 = 16$).
- Đề bài yêu cầu ghép nối theo mô hình cấu trúc (**Structural Model**) từ **5 khối 4:1 MUX**:
  - **Tầng 1 (4 bộ 4:1 MUX):** Chia 16 ngõ vào thành 4 nhóm, mỗi nhóm 4 bit. Tất cả 4 bộ này đều được điều khiển bởi **2 bit chọn thấp `S[1:0]`**, xuất ra 4 kết quả trung gian $m[0], m[1], m[2], m[3]$.
  - **Tầng 2 (1 bộ 4:1 MUX):** Nhận 4 tín hiệu $m[3:0]$ từ tầng 1, được điều khiển bởi **2 bit chọn cao `S[3:2]`**, xuất ra kết quả cuối cùng $F$.

#### B. Mã nguồn Verilog hoàn chỉnh
```verilog
module mux161_STRU (
    input  wire [15:0] W,     // 16 ngõ vào dữ liệu
    input  wire [3:0]  S,     // 4 bit điều khiển chọn kênh
    output wire        F      // Ngõ ra cuối cùng
);
    wire [3:0] m; // 4 đường dây nối giữa tầng 1 và tầng 2

    // Tầng 1: 4 khối MUX 4:1 chọn theo 2 bit thấp S[1:0]
    mux41_BH MUX0 (.in(W[3:0]),   .s(S[1:0]), .y(m[0]));
    mux41_BH MUX1 (.in(W[7:4]),   .s(S[1:0]), .y(m[1]));
    mux41_BH MUX2 (.in(W[11:8]),  .s(S[1:0]), .y(m[2]));
    mux41_BH MUX3 (.in(W[15:12]), .s(S[1:0]), .y(m[3]));

    // Tầng 2: 1 khối MUX 4:1 chọn theo 2 bit cao S[3:2]
    mux41_BH MUX4 (.in(m[3:0]),   .s(S[3:2]), .y(F));
endmodule
```

---

### 7.9 Khung sườn Báo cáo Lab 1 (Lab Report Template) nộp trước 26/10

Báo cáo Lab 1 cần trình bày đầy đủ các mục theo chuẩn khoa học của trường:

1. **Trang bìa:**
   - Trường ĐH Quốc Tế - ĐHQG TP.HCM (IU - VNU HCM).
   - Bộ môn: Điện tử Viễn thông / Kỹ thuật Điện.
   - Báo cáo thí nghiệm: **LAB 1 - BASIC COMBINATIONAL LOGIC CIRCUITS IN FPGA USING VERILOG**.
   - Sinh viên: **Nguyen Hong Hai Nguyen** | MSSV: **EEEEIU22093** | Lớp: **EE063IU**.
2. **Nội dung từng Experiment (từ Exp 1 đến Exp 7):**
   - **Mục tiêu & Sơ đồ nguyên lý (Schematic):** Vẽ hoặc chụp sơ đồ khối.
   - **Bảng chân trị (Truth Table):** Liệt kê đầy đủ các trường hợp đầu vào/đầu ra.
   - **Mã nguồn Verilog:** Trình bày code sạch sẽ, thụt đầu dòng chuẩn.
   - **Kết quả mô phỏng (Simulation Waveform):** Ảnh chụp dạng sóng xung ModelSim chứng minh mạch chạy đúng lý thuyết.
   - **Kết quả nạp Kit phần cứng (FPGA Hardware Implementation):** Ảnh chụp đèn LED trên Kit DE2-115 (cho Bài 1 và Bài 2).
3. **Nhận xét & Kết luận:**
   - So sánh giữa mô phỏng phần mềm và nạp chạy thực tế trên Kit phần cứng.
   - Tóm tắt kinh nghiệm thu được khi sử dụng phần mềm Quartus Prime và Kit DE2-115.

---

## 8. Hướng Dẫn & Chiến Lược Làm Final Project Trên Kit FPGA DE2-115

> [!TIP]
> **Tư duy thiết kế cho Final Project:**
> Vì thầy cho làm Project trên Kit, toàn bộ các bài tập trong **Homework 5** và **Lab 1 - Lab 4** chính là các "khối gạch Lego" để lắp ráp thành đồ án hoàn chỉnh. Không cần học thuộc lòng lý thuyết suông để thi viết, mà tập trung vào **khả năng viết code tổng hợp được (Synthesizable Verilog)** và **nạp chạy thật không bị lỗi chập chờn**.

### 8.1 Tài nguyên phần cứng trên Kit DE2-115 (`EP4CE115F29C7`) cần nắm chắc

1. **Ngõ vào điều khiển (Inputs):**
   - **18 công tắc gạt (`SW[17:0]`):** Dùng để nạp dữ liệu data, chuyển mode (chế độ), cài đặt thông số ban đầu.
   - **4 nút nhấn mềm (`KEY[3:0]`):** Cực kỳ quan trọng:
     - Trên board DE2-115, các nút `KEY` là **Active-LOW** (Bình thường thả ra = 1, bấm giữ = 0).
     - Phải luôn nhớ đảo trạng thái: `wire reset = ~KEY[0];` hoặc dùng mạch chống dội phím (Debounce).
2. **Ngõ ra hiển thị (Outputs):**
   - **8 LED 7 đoạn (`HEX0` đến `HEX7`):** Dùng hiển thị số thập phân/hex, giờ phút giây, điểm số, trạng thái. Nhớ bộ giải mã `hex7seg` (Active-LOW: 0 là sáng thanh LED, 1 là tắt).
   - **18 LED đỏ (`LEDR[17:0]`):** Báo trạng thái bit dữ liệu hoặc thanh tiến trình.
   - **9 LED xanh lá (`LEDG[8:0]`):** Báo trạng thái FSM, xung clock nhịp đập, cờ báo (Done, Error, Pass).
3. **Bộ tạo xung nhịp (Clock Generator):**
   - Xung thạch anh chuẩn trên board: `CLOCK_50` (50 MHz = 50.000.000 Hz).
   - Mắt người chỉ nhìn thấy tần số từ 1 Hz - 10 Hz. Do đó, **bộ chia xung (Clock Divider / Prescaler)** là module bắt buộc phải có trong mọi đồ án!
   - Ví dụ chia về 1 Hz: Bộ đếm đếm từ `0` đến `24_999_999` thì đảo trạng thái xung `clk_1hz`.

### 8.2 Cấu trúc chuẩn của một Project FPGA lớn (Top-Level Architecture)

Một đồ án FPGA tốt luôn chia thành các module con rõ ràng:

```mermaid
graph TD
    CLK50["Thạch anh 50MHz (CLOCK_50)"] --> CLKDIV["Bộ chia xung (Clock Divider 1Hz/100Hz)"]
    KEYS["Nút nhấn (KEY)"] --> DEBOUNCE["Khối chống dội (Debouncer)"]
    SW["Công tắc (SW)"] --> FSM["Bộ điều khiển trung tâm (FSM Controller)"]
    CLKDIV --> FSM
    DEBOUNCE --> FSM
    FSM --> DATAPATH["Khối xử lý dữ liệu (Counter / ALU / Register)"]
    DATAPATH --> HEXDEC["Bộ giải mã 7 đoạn (7-Segment Decoder)"]
    HEXDEC --> HEX["Màn hình 8 LED 7 đoạn (HEX7..HEX0)"]
    FSM --> LEDS["Đèn LED báo hiệu (LEDR / LEDG)"]
```

### 8.3 Các chủ đề Final Project kinh điển và tính ứng dụng cao

1. **Đồng hồ số đa năng / Bấm giờ thể thao (Digital Multi-function Clock / Stopwatch):**
   - Hiển thị Giờ:Phút:Giây trên 6 con LED 7 đoạn (`HEX5..HEX0`).
   - Có chức năng Start/Stop/Reset bằng `KEY`, chỉnh giờ bằng `SW`.
   - Báo chuông báo thức (Alarm) nhấp nháy đèn LED.
2. **Máy bán nước tự động (Vending Machine FSM):**
   - Nhận các mệnh giá tiền ảo (qua `SW` và `KEY`).
   - Tính tổng tiền tích lũy hiển thị lên LED 7 đoạn.
   - Chọn món hàng, xả hàng (sáng LEDR tương ứng) và thối lại tiền thừa (FSM nhiều trạng thái).
3. **Bộ điều khiển đèn giao thông thông minh (Smart Traffic Light Controller):**
   - Điều khiển ngã tư (Đỏ, Vàng, Xanh) với thời gian đếm lùi trên 7-segment.
   - Có chế độ ưu tiên xe cứu thương (nhấn nút khẩn cấp) hoặc chế độ ban đêm chỉ nhấp nháy đèn vàng.
4. **Hệ thống khóa mã số an toàn (Digital Security Lock System):**
   - Nhập mật mã số bằng nút bấm hoặc công tắc.
   - So sánh với mật mã lưu sẵn trong thanh ghi.
   - Đúng mật mã $\to$ Mở khóa (LED xanh sáng, hiển thị "OPEN").
   - Sai 3 lần $\to$ Báo động (LED đỏ nhấp nháy, còi kêu, khóa bàn phím trong 10 giây).
5. **Trò chơi phản xạ nhanh / Game mini (Reaction Timer / Mini Game):**
   - Đèn LED sáng ngẫu nhiên sau một khoảng thời gian chờ. Người chơi bấm nút thật nhanh.
   - Đếm thời gian phản xạ bằng micro-giây/mili-giây và hiển thị lên màn hình 7 đoạn.
   - Lưu kỷ lục người chơi có phản xạ nhanh nhất.




---

## 9. Tổng kết kiến trúc & Cạm bẫy RTL kinh điển từ Homework 5 (59 Benchmark Examples)

> [!TIP]
> **Bản chất kỹ thuật rút ra:** Khi viết Verilog, người kỹ sư IC giỏi không nhìn vào cú pháp ngôn ngữ lập trình, mà **nhìn xuyên qua dòng code để thấy phần cứng tương ứng** (Bao nhiêu Flip-Flop? Mạch tổ hợp sâu mấy tầng cổng? Có bị Latch ký sinh không? Xung clock có sạch không?).

### 9.1 Phân biệt Flip-Flop vs Latch & Xử lý Clock Enable (Chương 1)
1. **D-Latch (Level-sensitive):**
   - Nhạy theo mức ($G = 1$ cho thông, $G = 0$ chốt giữ).
   - Phương trình kích: $Q_{next} = G \cdot D + \bar{G} \cdot Q$.
   - **Bẫy Inferred Latch:** Trong khối `always @*`, nếu dùng `if` mà thiếu `else`, hoặc `case` thiếu `default`, trình tổng hợp (Quartus) bắt buộc phải tạo Latch để giữ giá trị cũ. Latch làm mạch cực kỳ dễ bị lỗi chạy sai do trôi pha (timing closure thất bại).
2. **D Flip-Flop (Edge-triggered):**
   - Chỉ lấy mẫu đúng tại sườn xung clock (`posedge clk`).
   - Phương trình Synchronous Set: $D = S + d$ (Cổng OR đặt trước ngõ vào D). Tín hiệu $S$ chỉ có tác dụng khi có sườn xung clock, không bị nhiễu giữa chu kỳ.
3. **Cấm tuyệt đối Clock Gating bằng cổng logic (`clk & ce`):**
   - Dùng cổng AND để khóa clock gây ra **Clock Skew** (lệch pha clock) và **Glitch** (xung gai giả), phá vỡ mạng clock toàn cục (Global Clock Tree).
   - **Giải pháp chuẩn công nghiệp:** Dùng **Feedback Mux** đưa vào chân D ($D_{next} = ce \ ?\ d : q$), giữ nguyên xung clock sạch cấp trực tiếp vào chân CLK của Flip-Flop.

### 9.2 Bộ đệm 3 trạng thái (Tri-State Buffers) & Tránh xung đột Bus (Chương 2)
1. **High-Z (`1'bz`):** Ngõ ra ngắt điện hoàn toàn khỏi đường dây (trở kháng cực cao), cho phép các thiết bị khác truyền dữ liệu trên cùng một dây chung (Shared Bus).
2. **Cạm bẫy Bus Contention (Xung đột Bus):**
   - Xảy ra khi có từ 2 driver trở lên cùng bật Enable đồng thời nhưng lái 2 mức điện áp trái ngược nhau ($Driver_A = 0$, $Driver_B = 1$).
   - Tạo đường ngắn mạch trực tiếp từ VDD xuống GND, gây sụt áp toàn hệ thống, tỏa nhiệt làm hỏng chip.
   - **Mạch giám sát Contention trong Top-Level:**
     $$\text{Contention} = (\overline{ta} \cdot \overline{tb} \cdot (ia \neq ib)) + (\overline{ta} \cdot \overline{tc} \cdot (ia \neq ic)) + (\overline{tb} \cdot \overline{tc} \cdot (ib \neq ic))$$

### 9.3 Bộ đếm (Counters) & Tối ưu hóa chu kỳ (Chương 3)
1. **Quy luật lật bit (Toggle Rule):**
   - Bit $Q_i$ chỉ lật trạng thái khi tất cả các bit trước nó đều bằng 1: $T_i = Q_{i-1} \cdot Q_{i-2} \dots Q_0$.
   - Phương trình kích: $D_i = Q_i \oplus T_i$.
2. **Đếm lên / Đếm xuống kết hợp (Up/Down Counter):**
   - Thống nhất chuỗi mang (Carry/Borrow) bằng cổng XNOR: $A_i = Q_i \odot \text{up\_down}$.
3. **Toán tử Modulo `%` trong phần cứng:**
   - Cấm dùng `count <= (count + 1) % MAX;` trong mạch tốc độ cao vì toán tử chia `%` tổng hợp ra bộ chia phần cứng rất cồng kềnh, chậm chạp và tốn hàng trăm Logic Elements.
   - Thay vào đó dùng so sánh đơn giản: `if (count == MAX - 1) count <= 0; else count <= count + 1;`.

### 9.4 Thanh ghi dịch (Shift Registers) & Bẫy phép gán Blocking (Chương 4)
1. **Bắt buộc dùng phép gán Non-blocking (`<=`) cho mạch tuần tự:**
   - Trong thanh ghi dịch: `always @(posedge clk) begin q <= {q[6:0], si}; end`.
   - **Bẫy sụp đổ thanh ghi (Shift Register Collapse):** Nếu dùng phép gán blocking (`=`) theo thứ tự `stage1 = in; stage2 = stage1; stage3 = stage2;`, toàn bộ dữ liệu bị trôi tuột qua tất cả các tầng trong cùng 1 chu kỳ clock. Thanh ghi dịch 8 tầng bị sụp đổ thành đúng 1 flip-flop!

### 9.5 Multiplexer, Decoder & Tối ưu hóa logic (Chương 5)
1. **`if-else if` vs `case`:**
   - `if-else if`: Mô tả **logic ưu tiên (Priority Logic)**, tổng hợp ra chuỗi Mux nối tiếp lệch pha.
   - `case`: Mô tả **logic song song đối xứng (Parallel Logic)**, trình tổng hợp tạo cây Mux cân bằng, tối ưu trễ truyền lan đồng đều cho mọi ngõ vào.
2. **Khai thác Don't-Care (`x`) để thu nhỏ diện tích chip:**
   - Với các mã vào không bao giờ xuất hiện, gán `default: res = 8'bxxxx_xxxx;`. Bộ tổng hợp (Quartus) gom các ô X này vào bìa Karnaugh (K-map) để gom nhóm lớn hơn, giúp triệt tiêu biến và giảm số lượng cổng logic.

### 9.6 Mạch số học (ALU) & Tối ưu hóa tài nguyên (Chương 6)
1. **Mẹo giữ Carry Out trong phép cộng:**
   - Khai báo biến tạm có độ rộng $N+1$ bit: `wire [8:0] tmp = a + b + ci; assign sum = tmp[7:0]; assign co = tmp[8];`. Nếu gán thẳng cho vector 8-bit thì bit nhớ tràn sẽ bị cắt xén (truncate) mất.
2. **Nguyên lý cộng/trừ thống nhất bằng bù 2:**
   - $a - b = a + b' + 1$.
   - Dùng cổng XOR điều khiển: $B_i \oplus \text{oper}$. Khi $\text{oper} = 1$ (phép trừ), ngõ vào $B$ bị đảo bit thành $b'$ và đưa $\text{oper} = 1$ vào chân Carry-In ($C_{in}$) để cộng 1.
3. **Cờ phát hiện tràn số có dấu (Signed Overflow $V$):**
   - Tràn số xảy ra khi cộng 2 số dương ra số âm, hoặc 2 số âm ra số dương:
     $$V = C_{in\_msb} \oplus C_{out\_msb}$$
4. **Chia sẻ tài nguyên (Resource Sharing):**
   - Thay vì tạo 1 bộ cộng ($a+b$) và 1 bộ trừ riêng biệt ($a-c$) rồi dùng Mux chọn ngõ ra (tốn 16 bộ cộng toàn phần Full Adders), hãy dùng Mux chọn toán hạng thứ hai trước ($b$ hoặc $c$) rồi đưa vào **duy nhất 1 bộ cộng/trừ ALU dùng chung** (chỉ tốn 8 Full Adders, tiết kiệm 50% diện tích).

### 9.7 Kiến trúc bộ nhớ RAM & ROM (Chương 7)
So sánh 3 chế độ đồng bộ khi vừa đọc vừa ghi đồng thời (`we = 1, posedge clk`):

| Chế độ RAM | Dữ liệu xuất ra `dout` | Cơ chế phần cứng | Ứng dụng thực tế |
|---|---|---|---|
| **Read-First** (Read-Before-Write) | **Dữ liệu CŨ (OLD data)** trước khi ghi | Non-blocking assignment đọc giá trị ô nhớ tại sườn xung clock trước khi ghi mới | Xử lý dữ liệu đồ họa, tính toán tích lũy MAC |
| **Write-First** (Read-After-Write) | **Dữ liệu MỚI (NEW data)** vừa ghi vào | Có đường rẽ nhánh Feed-Forward Write-Bypass đưa thẳng `di` ra `dout` | Bộ đệm đường truyền (Buffer), bộ nhớ cache |
| **No-Change** | **GIỮ NGUYÊN (Không đổi)** | Thanh ghi ngõ ra `dout` bị khóa clock khi `we = 1` | **Tiết kiệm công suất động (Low Power)**, chống rung bus |

- **Phân biệt Block RAM vs Distributed RAM:**
  - *Block RAM (M4K / M9K):* Bộ nhớ cứng chuyên dụng trên FPGA, dung lượng lớn, **bắt buộc đọc đồng bộ (phải có clock)**.
  - *Distributed RAM:* Tạo từ các ô nhớ logic (LUTs/LEs), cho phép **đọc bất đồng bộ không cần clock** (`assign dout = ram[addr]`), nhưng tốn rất nhiều tài nguyên logic nếu mảng nhớ lớn.

### 9.8 Thiết kế máy trạng thái hữu hạn (FSM) chuẩn công nghiệp (Chương 8)
1. **Kiến trúc 3 tiến trình (Three-Process FSM) - Chuẩn dễ verify nhất:**
   - *Process 1 (Clocked Sequential):* Chỉ chứa thanh ghi trạng thái và reset bất đồng bộ (`if (reset) state <= S0; else state <= next_state;`).
   - *Process 2 (Combinational Next-State):* Đánh giá ngõ vào và trạng thái hiện tại để sinh ra `next_state` (`always @*`).
   - *Process 3 (Output Logic):* Giải mã ngõ ra (có thể tổ hợp hoặc đăng ký qua flip-flop để triệt tiêu xung gai glitch).
2. **Mã hóa trạng thái (State Encoding):**
   - *Binary Encoding:* Dùng ít Flip-Flop nhất ($\lceil \log_2 N \rceil$), nhưng logic giải mã trạng thái tiếp theo phải qua nhiều tầng cổng logic $\to$ Giảm tần số hoạt động cực đại ($F_{max}$).
   - *One-Hot Encoding:* Mỗi trạng thái là 1 Flip-Flop riêng biệt ($N$ Flip-Flop). Mặc dù tốn Flip-Flop nhưng logic chuyển trạng thái chỉ là cổng AND/OR 1-2 ngõ vào cực nông $\to$ **Tốc độ cực nhanh, đạt $F_{max}$ tối đa trên FPGA**.

---

## 10. Đồ án Giữa kỳ (DSD Midterm Project) – Thiết kế Hệ thống Bus Chuẩn AMBA

> [!IMPORTANT]
> **Tầm quan trọng của chuẩn Bus AMBA trong Thiết kế Vi mạch (IC Design / SoC):**
> Trong các chip vi xử lý hiện đại (Apple A-series/M-series, Qualcomm Snapdragon, STM32), CPU không bao giờ nối dây trực tiếp đến từng ngoại vi. Thay vào đó, toàn bộ CPU, Bộ nhớ (RAM/ROM) và Ngoại vi (GPIO, UART, SPI, Timer) giao tiếp với nhau qua một chuẩn bus đồng bộ duy nhất gọi là **AMBA (Advanced Microcontroller Bus Architecture)** do tập đoàn **Arm** phát minh.
> 
> Đồ án giữa kỳ yêu cầu nhóm 2 sinh viên hiện thực 1 thành phần trong hệ sinh thái AMBA từ chuẩn Specification chính thức của Arm, mô phỏng self-checking testbench và nạp chạy thực tế trên Kit FPGA.

```mermaid
graph LR
    CPU["ARM / RISC-V / MIPS Processor"] <--> AXI["Hệ thống Bus Tốc độ cao (AXI / AHB-Lite)"]
    AXI <--> BRIDGE["Cầu nối Bus (AHB-to-APB / AXI-to-APB Bridge)"]
    AXI <--> MEM["Bộ nhớ chính (SRAM / DDR Controller)"]
    BRIDGE <--> APB["Hệ thống Bus Ngoại vi (AMBA APB Bus)"]
    APB <--> GPIO["APB GPIO"]
    APB <--> UART["APB UART"]
    APB <--> TIMER["APB Timer / Watchdog"]
    APB <--> SPI["APB SPI / I2C"]
```

### 10.1 Chuẩn Giao Tiếp Ngoại Vi AMBA APB (Advanced Peripheral Bus - v2.0)
APB là bus tối ưu hóa cho các ngoại vi tiêu thụ ít năng lượng, tần số vừa phải và giao diện điều khiển đơn giản.

#### 1. Bảng tín hiệu chuẩn APB:
| Tín hiệu | Hướng (từ Master) | Ý nghĩa kỹ thuật |
|---|---|---|
| `PCLK` | Input | Xung nhịp đồng bộ của bus (thường lấy từ hệ thống hoặc bộ chia tần) |
| `PRESETn` | Input | Tín hiệu reset tích cực mức THẤP (Active-LOW reset) |
| `PADDR[31:0]` | Input | Địa chỉ thanh ghi của ngoại vi cần truy xuất |
| `PSELx` | Input | Tín hiệu chọn ngoại vi (Chip Select) do bộ giải mã địa chỉ lái |
| `PENABLE` | Input | Tín hiệu kích hoạt truyền nhận (bật ở chu kỳ thứ hai) |
| `PWRITE` | Input | Hướng truyền dữ liệu: `1` = Ghi (Write), `0` = Đọc (Read) |
| `PWDATA[31:0]` | Input | Dữ liệu ghi từ Master gửi xuống Slave |
| `PRDATA[31:0]` | Output | Dữ liệu đọc từ Slave gửi ngược về Master |
| `PREADY` | Output | Báo Slave đã sẵn sàng (`1` = Hoàn thành chu kỳ; `0` = Chèn chu kỳ chờ Wait State) |
| `PSLVERR` | Output | Báo lỗi truyền nhận (truy xuất sai địa chỉ hoặc vi phạm quyền bảo vệ) |

#### 2. Máy trạng thái (FSM) chuẩn của APB Master:
Một chu kỳ truyền nhận dữ liệu APB cơ bản diễn ra trong tối thiểu **2 chu kỳ clock**:
```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> SETUP : Bắt đầu truyền dữ liệu (Assert PSEL, PADDR, PWRITE, PWDATA)
    SETUP --> ACCESS : Chu kỳ tiếp theo (Assert PENABLE = 1)
    ACCESS --> IDLE : PREADY = 1 và không còn lệnh mới (Deassert PSEL, PENABLE)
    ACCESS --> SETUP : PREADY = 1 và có lệnh truyền tiếp theo
    ACCESS --> ACCESS : PREADY = 0 (Chèn Wait State, giữ nguyên dữ liệu)
```

1. **Trạng thái `IDLE`:** Bus rảnh. `PSEL = 0`, `PENABLE = 0`.
2. **Trạng thái `SETUP` (Chu kỳ 1):** Master kích hoạt `PSEL = 1`, đưa địa chỉ `PADDR`, hướng `PWRITE` và dữ liệu `PWDATA` lên bus. `PENABLE` vẫn giữ ở mức 0.
3. **Trạng thái `ACCESS / ENABLE` (Chu kỳ 2):** Master kích hoạt `PENABLE = 1`. 
   - Nếu Slave phản hồi `PREADY = 1`: Dữ liệu được ghi vào thanh ghi Slave (nếu Write) hoặc Master lấy mẫu `PRDATA` (nếu Read). Chu kỳ kết thúc, bus quay về `IDLE`.
   - Nếu Slave chưa sẵn sàng (`PREADY = 0`): Mạch dừng lại ở trạng thái ACCESS để chèn các chu kỳ chờ (Wait states) cho đến khi Slave kéo `PREADY = 1`.

---

### 10.2 Bản đồ 19 Đề tài Midterm Project (Phân cấp theo 6 Cấp độ)

Mỗi nhóm gồm **2 sinh viên**, chọn 1 trong 19 đề tài sau:

#### Level 1: Ngoại vi APB cơ bản (APB Peripherals - Dễ tiếp cận nhất cho người mới)
* **Topic 1: APB GPIO & Register Bank with Interrupts:**
  - Khối GPIO 32-bit gồm các thanh ghi `DATA_OUT`, `DATA_IN`, `DIRECTION`, `INT_ENABLE`, `INT_STATUS` (Ghi 1 để xóa cờ - W1C).
  - Có bộ lọc chống dội và bộ đồng bộ 2 tầng Flip-Flop chống hiện tượng siêu bền (Metastability).
* **Topic 2: APB Timer & Watchdog Counter:**
  - Timer 32-bit đếm lùi, có tính năng Auto-reload, ngắt định thời định kỳ và Watchdog Reset khi CPU bị treo code.
* **Topic 3: APB UART Controller với FIFO:**
  - Giao tiếp truyền nối tiếp RS-232 tốc độ chuẩn (9600, 115200 bps), tích hợp bộ đệm FIFO 16 byte cho cả kênh TX và RX.
* **Topic 4: APB SPI Master Controller:**
  - Giao tiếp chuẩn SPI 4 dây (`SCLK`, `MOSI`, `MISO`, `SS_n`) hỗ trợ đủ 4 chế độ clock CPOL/CPHA.
* **Topic 5: APB I2C Master Controller:**
  - Giao tiếp chuẩn 2 dây I2C (`SCL`, `SDA`) hỗ trợ tốc độ Standard (100 kHz) và Fast Mode (400 kHz), xử lý điều kiện START/STOP và ACK/NACK.
* **Topic 6: APB PWM (Pulse Width Modulation) Generator:**
  - Bộ phát xung PWM đa kênh điều khiển độ sáng LED hoặc tốc độ động cơ servo với độ phân giải chu kỳ và duty cycle tùy chỉnh.

#### Level 2: Bộ đệm & Chuyển miền xung nhịp (Buffering & Clock-Domain Crossing)
* **Topic 7: Synchronous FIFO:**
  - Bộ nhớ hàng đợi FIFO cùng miền xung nhịp, tính toán cờ Full, Empty, Almost Full, Almost Empty an toàn.
* **Topic 8: Asynchronous FIFO với Gray-Code Pointers (Đề tài kinh điển chuẩn phỏng vấn IC):**
  - Chuyển dữ liệu giữa 2 miền xung nhịp bất đồng bộ hoàn toàn (`clk_write` $\neq$ `clk_read`) sử dụng con trỏ mã Gray và mạch đồng bộ 2 Flip-Flop.
* **Topic 9: APB Dual-Port SRAM Memory Controller:**
  - Bộ điều khiển SRAM 2 cổng: 1 cổng phục vụ bus APB từ CPU, 1 cổng phục vụ ngoại vi ngoại tuyến hoặc hiển thị đồ họa.

#### Level 3: Hệ thống con APB & Điều khiển truyền trực tiếp (APB Subsystems & DMA)
* **Topic 10: APB Crossbar / Interconnect:**
  - Bộ chia bus liên kết: 1 Master giao tiếp đồng thời với 4 Slave APB thông qua giải mã địa chỉ động.
* **Topic 11: APB DMA (Direct Memory Access) Controller:**
  - Cho phép truyền dữ liệu tự động giữa bộ nhớ và ngoại vi mà không cần CPU can thiệp, giải phóng năng lực xử lý cho vi xử lý.

#### Level 4: Chuẩn Bus Hiệu Năng Cao AHB-Lite (Advanced High-Performance Bus)
* **Topic 12: AHB-Lite Single-Port Memory & Peripheral Slave:**
  - Hiện thực ngoại vi bus AHB hỗ trợ cơ chế đường ống 2 pha: Phase địa chỉ (`HTRANS`, `HADDR`) và Phase dữ liệu (`HWDATA`, `HRDATA`).
* **Topic 13: AHB-Lite Master FSM:**
  - Thiết kế Master tự động phát sinh các chu kỳ truyền burst (`HBURST`: SINGLE, INCR4, WRAP4).
* **Topic 14: AHB-to-APB Bridge:**
  - Cầu nối chuyển đổi giao thức: Nhận các gói tin tốc độ cao từ AHB-Lite và chuyển đổi thành chu kỳ 2 pha phù hợp cho bus ngoại vi APB.

#### Level 5: Chuẩn Bus Đỉnh Cao AXI4-Lite & Cầu Nối (Advanced eXtensible Interface)
* **Topic 15: AXI4-Lite Memory-Mapped Slave:**
  - Thiết kế Slave giao tiếp qua **5 kênh độc lập**: AW (Ghi địa chỉ), W (Ghi dữ liệu), B (Phản hồi ghi), AR (Đọc địa chỉ), R (Đọc dữ liệu) sử dụng cơ chế bắt tay `VALID / READY`.
* **Topic 16: AXI4-Lite Master Controller:**
  - Bộ điều khiển Master phát sinh giao dịch đọc/ghi độc lập trên 5 kênh AXI4-Lite.
* **Topic 17: AXI4-to-APB Bridge:**
  - Cầu nối chuyển đổi từ hệ thống bus AXI hiện đại sang mạng ngoại vi APB.

#### Level 6: Hệ thống Đa Master & Hệ thống tích hợp SoC hoàn chỉnh (Advanced Systems)
* **Topic 18: Multi-Master Interconnect với Bộ phân xử ưu tiên (Arbiter):**
  - Quản lý truy cập bus công bằng giữa nhiều Master thông qua thuật toán Round-Robin hoặc Fixed Priority.
* **Topic 19: Full SoC Subsystem (CPU MIPS + Bus Interconnect + Peripherals):**
  - Tích hợp nhân CPU Single-Cycle MIPS (đã học trên lớp) với Bus APB và các ngoại vi GPIO/UART/Timer, chạy chương trình thực tế trên Kit FPGA.

---

### 10.3 6 Sản phẩm Bắt buộc phải Nộp (Deliverables D1 – D6)

| Mã | Tên sản phẩm | Yêu cầu chi tiết chuẩn công nghiệp |
|---|---|---|
| **D1** | **Specification & Register Map** | Tài liệu đặc tả kỹ thuật: Sơ đồ khối (Block Diagram), Bảng địa chỉ thanh ghi (Register Map chi tiết từng bit), Giản đồ thời gian đọc/ghi (Timing Diagrams). |
| **D2** | **Synthesizable Verilog RTL** | Mã nguồn Verilog chuẩn tổng hợp, không có Latch ký sinh, phân chia module rõ ràng (FSM điều khiển, Datapath, Register File). |
| **D3** | **Self-Checking Testbench** | Testbench tự động kiểm tra: Có Bus Functional Model (BFM), mô hình tham chiếu (Scoreboard), tạo stimulus ngẫu nhiên và in cờ `PASS/FAIL`. |
| **D4** | **Simulation Log & Waveforms** | Báo cáo mô phỏng trên QuestaSim / ModelSim / EDA Playground: Transcripts chứng minh quét hết mọi trường hợp biên và giản đồ sóng đo đạc độ trễ. |
| **D5** | **FPGA Implementation & Live Demo** | Nạp và chạy thực tế trên Kit Altera DE2 / DE2-115: Báo cáo tài nguyên Quartus (LEs, Memory bits, $F_{max}$) và video/hình ảnh demo chức năng qua Switch, Key, LED, 7-Segment. |
| **D6** | **Technical Report & Slides** | Báo cáo học thuật định dạng chuẩn kỹ thuật và slide thuyết trình bảo vệ trước lớp. |

---

### 10.4 Khung Thang Điểm Đánh Giá (Midterm Grading Rubric)

```
Tổng điểm: 100 điểm
├── 1. RTL Design & Code Quality (30%):
│   ├── Đúng chuẩn AMBA Spec tuyệt đối (10đ)
│   ├── Mã nguồn sạch, tổng hợp được, không Latch ký sinh (10đ)
│   └── Cấu trúc FSM, xử lý reset và phân cấp module chuẩn (10đ)
├── 2. Verification & Testbench (25%):
│   ├── Self-checking testbench tự so sánh ngõ ra với Scoreboard (10đ)
│   ├── Độ bao phủ trường hợp biên (Corner cases, Wait states, Error) (10đ)
│   └── Sóng mô phỏng chuẩn xác từng chu kỳ clock (5đ)
├── 3. FPGA Demonstration (25%):
│   ├── Chạy thành công trên Kit DE2 / DE2-115 (15đ)
│   ├── Giao tiếp ngoại vi trực quan qua Switch, Key, LED, 7-Segment (5đ)
│   └── Tối ưu tài nguyên logic và thỏa mãn ràng buộc định thời Fmax (5đ)
└── 4. Technical Documentation & Presentation (20%):
    ├── Register Map và Timing Diagram chuyên nghiệp (10đ)
    └── Báo cáo kỹ thuật rõ ràng, giải trình thuyết phục (10đ)
```
