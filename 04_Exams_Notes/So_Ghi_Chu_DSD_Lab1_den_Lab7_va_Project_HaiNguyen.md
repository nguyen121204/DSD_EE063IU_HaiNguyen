# 📓 Sổ Ghi Chú Cá Nhân — Digital System Design (EE063IU / EE117IU)

> **Chủ sổ:** Nguyễn Hồng Hải Nguyên (`EEEEIU22093`)  
> **Môn học:** Digital System Design & Lab (GV: ThS. Võ Minh Thành) — ĐH Quốc tế, ĐHQG-HCM  
> **Kit thực hành:** Altera / Terasic **DE2-115** (FPGA Cyclone IV E `EP4CE115F29C7N`, `CLOCK_50 = 50 MHz`)  
> **Phạm vi:** Toàn bộ **7 bài Lab + Lab 3 Homework (53 bài Gate-Level) + Midterm Project Topic 7 (Bài thực hành số 8 — Async FIFO CDC & AMBA APB4)**

---

## 🗺️ Bản Đồ Tiến Hóa Toàn Môn (Nhìn 1 Lần Nhớ Hết)

Cả môn DSD thực ra đi theo đúng **1 đường thẳng duy nhất**: từ **cổng logic 1-bit** → **mạch tổ hợp & tuần tự** → **FSM & bộ nhớ** → **từng viên gạch của CPU** → **CPU MIPS 32-bit chạy thật trên FPGA (3 thế hệ: Single-Cycle → Multi-Cycle → Pipelined)** + **giao tiếp đa miền xung nhịp CDC (Async FIFO + APB4)**.

```mermaid
flowchart TD
    L1["Lab 1: Cổng Logic, Adder, MUX<br/>(Mạch tổ hợp thuần)"] --> L2["Lab 2: 7-Seg, ALU, DFF, Stopwatch, LFSR<br/>(Tổ hợp + Tuần tự + Clock Enable)"]
    L2 --> L3["Lab 3: Sync/Edge, Moore/Mealy, Traffic Light, ROM, RAM<br/>(+ HW 53 bài Gate-Level)"]
    L3 --> L4["Lab 4: 10 Viên Gạch CPU MIPS<br/>(PC, Adder, IMEM, SignExt, RegFile, ALU, DMEM)"]
    L4 --> L5["Lab 5: Single-Cycle MIPS<br/>(1 lệnh = 1 clock dài, 5,645 LEs)"]
    L5 --> L6["Lab 6: Multi-Cycle MIPS<br/>(12-state Moore FSM, 62 cycles, 5,016 LEs)"]
    L6 --> L7["Lab 7: 5-Stage Pipelined MIPS<br/>(Hazard/Forwarding/Stall/Flush, 25 cycles, 4,584 LEs)"]
    L3 --> P7["Bài 8 / Midterm Project Topic 7:<br/>Async FIFO + CDC Gray Code + AMBA APB4<br/>(2 miền clock 50 MHz, 668 LEs, SignalTap II)"]
```

### 📊 Bảng Tổng Hợp Kết Quả Thật Trên Kit DE2-115 Của Mình

| Bài | Chủ đề chính | Tài nguyên Quartus (EP4CE115) | Kết quả chạy thật trên DE2-115 |
|---|---|---|---|
| **Lab 1** | Cổng logic, HA/FA, 4-bit RCA, MUX 2:1 / 4:1 / 16:1 | `8 LEs` (4-bit RCA) | `3 + 5 = 8` (`LEDG3` sáng) |
| **Lab 2** | 7-Seg, ALU 4-bit (Z/C/V/N), DFF, Stopwatch, LFSR | `30 → 229 LEs` | MSSV `2093`, ALU `3+5=8` (`N,V=1`), Đồng hồ `00:21`, Knight Rider + LFSR |
| **Lab 3** | Sync/Edge, FSM `1011`, Đèn giao thông, ROM, RAM | `30 → 272 LEs` | Đếm nút `07`, `1011` (`LEDG0`), Đèn `NS_Y/EW_G`, ROM `dS d LAb3` / `22093`, RAM `REC 0F` / `PLAY FF` |
| **Lab 3 HW** | 53 bài thiết kế mạch mức cổng (Gate-Level A–G) | Mô phỏng thuần (58/58 TB) | `58/58 PASS` (0 mismatches) trên EDA Playground |
| **Lab 4** | 10 khối dựng CPU MIPS (Fetch + Execute + Mem) | `81 → 2,147 LEs` | Đủ 10/10 bài: `PC+4`, `IMEM`, `FFFF8083→FFFE020C`, `RegFile`, `ALU`, `DMEM=93`, `R-type 5+3=8` |
| **Lab 5** | CPU MIPS **Single-Cycle** (+ mở rộng `bne`, `ori`) | `5,645 LEs`, `3,206 Regs`, `50.59 MHz` | Chạy `memfile` (`PASS 0007`) & Fibonacci (`HALT 0015`) |
| **Lab 6** | CPU MIPS **Multi-Cycle** (12-state Moore FSM) | `5,016 LEs`, `3,521 Regs`, `2,048 mem bits` | `62 cycles (CPI=3.875)`, `DONE`, `Mem[84]=7`, `R[7]=7` |
| **Lab 7** | CPU MIPS **Pipelined 5 tầng** + Hazard Unit | `4,584 LEs`, `2,972 Regs`, `0 mem bits` | `25 cycles (2.48× nhanh hơn Lab 6)`, `PCF=004C`, `FlushD`, `Mem[84]=7`, `R[7]=7` |
| **Project T7** | **Async FIFO CDC** (Gray Code) + **AMBA APB4** | `668 LEs`, `356 Regs`, `512 mem bits`, `88.9 / 92.0 MHz` | Pass `002A/0029`, Invert `004A/FFB6`, Pause `TX_FULL=16`, SignalTap II 2 miền clock |

---

## 📘 LAB 1 — Mạch Tổ Hợp Cơ Bản (Basic Combinational Logic)

### 🎯 Hiểu cốt lõi
- **Mạch tổ hợp (Combinational Logic):** Đầu ra **chỉ phụ thuộc vào đầu vào hiện tại**, KHÔNG có bộ nhớ, KHÔNG có xung nhịp (`clk`).
- Làm quen **3 phong cách viết Verilog**:
  1. **Gate-level (Mức cổng):** `and u1(y, a, b);` — nối từng cổng vật lý.
  2. **Dataflow (Luồng dữ liệu):** `assign sum = a ^ b;` — viết phương trình logic, ngắn gọn nhất cho mạch tổ hợp.
  3. **Behavioral (Hành vi):** `always @(*) begin ... end` — viết giống `if/case`, dễ đọc với MUX/Decoder.

### 🧠 Nội dung 7 bài thí nghiệm
1. **Exp 1 — Các cổng cơ bản:** `AND, OR, NOT, NAND, NOR, XOR, XNOR`.
2. **Exp 2 — Half Adder (Bộ cộng bán phần):** Cộng 2 bit $a, b$:
   - $\text{Sum} = a \oplus b$, $\text{Carry} = a \cdot b$.
3. **Exp 3 — Full Adder (Bộ cộng toàn phần):** Cộng 3 bit $a, b, c_{\text{in}}$:
   - $\text{Sum} = a \oplus b \oplus c_{\text{in}}$, $c_{\text{out}} = (a \cdot b) + (c_{\text{in}} \cdot (a \oplus b))$.
4. **Exp 4 — 4-bit Ripple Carry Adder (RCA — Nạp lên DE2-115):**
   - Ghép nối tiếp (structural) 4 bộ Full Adder: `c_out` tầng trước nối vào `c_in` tầng sau.
   - Nhược điểm: bit nhớ phải "lan truyền" (ripple) qua từng tầng → chậm khi số bit lớn (sau này khắc phục bằng **Carry-Lookahead Adder** ở Lab 3 HW B7).
5. **Exp 5 — MUX 2:1:** `assign y = sel ? d1 : d0;`
6. **Exp 6 — MUX 4:1:** Dùng `case (sel)` với **nhánh `default`** để tránh sinh latch!
7. **Exp 7 — MUX 16:1 phân cấp (Structural):** Dùng **4 con MUX 4:1** ở tầng 1 (chọn bằng `sel[1:0]`) + **1 con MUX 4:1** ở tầng 2 (chọn bằng `sel[3:2]`). Tổng cộng = **5 con MUX 4:1**.

### 🔌 Kết quả DE2-115 của mình
- Gán chân: `SW[3:0] = A`, `SW[7:4] = B`, `SW[8] = Cin`, `LEDG[3:0] = Sum`, `LEDG[4] = Cout`.
- Test thực tế: $A = 3$ (`0011`), $B = 5$ (`0101`), $C_{\text{in}} = 0 \Rightarrow \text{Sum} = 8$ (`1000`, `LEDG3` sáng), tốn đúng **8 LEs**.

### ⚠️ Bẫy hay gặp
- Viết `always @(*)` mà thiếu `else` hoặc thiếu `default` trong `case` → Quartus sẽ tự suy ra **Latch** (lỗi kinh điển!).

---

## 📗 LAB 2 — Số Học, Hiển Thị 7 Đoạn & Mạch Tuần Tự (Arithmetic, Display & Sequential)

### 🎯 Hiểu cốt lõi
- Bắt đầu bước vào **Mạch tuần tự (Sequential Logic)** — mạch **có nhớ trạng thái** dùng Flip-Flop (`always @(posedge clk)`).
- Hiểu sự khác biệt sống còn giữa **Latch vs Flip-Flop**, **Reset đồng bộ vs bất đồng bộ**, và **Clock Enable vs Clock Divider**.

### 🧠 Nội dung 5 bài thí nghiệm
1. **Exp 1 — Giải mã Hex sang LED 7 đoạn (`hex7seg`) & Hiển thị MSSV `2093`:**
   - **Cực kỳ nhớ trên DE2-115:** LED 7 đoạn là **Active-Low** (`0` = sáng, `1` = tắt)! Ví dụ số `0` là `7'b100_0000` (tắt mỗi thanh giữa `g`).
   - Trên board của mình: `HEX7..HEX4` cố định hiện `2093` (4 số cuối `EEEEIU22093`), `HEX1..HEX0` hiện bộ đếm.
2. **Exp 2 — ALU 4-bit với 4 cờ trạng thái (`Z, C, V, N`):**
   - 8 phép toán: `ADD, SUB, AND, OR, XOR, NOT, SHL, SHR`.
   - Ý nghĩa 4 cờ (hay bị hỏi thi!):
     - **Z (Zero):** `1` khi kết quả bằng `0` (`y == 4'b0000`).
     - **N (Negative):** Bằng bit dấu MSB `y[3]`.
     - **C (Carry):** Bit nhớ ra thứ 5 (dùng cho số **không dấu — unsigned**).
     - **V (Overflow):** Tràn số **có dấu (signed two's complement)**. Phép cộng tràn khi *cùng dấu cộng nhau ra khác dấu*: `V = (~a[3] & ~b[3] & y[3]) | (a[3] & b[3] & ~y[3])`.
   - **Ví dụ thực tế trên board của mình:** $3 + 5 = 8$ (`0011 + 0101 = 1000`). Với số 4-bit có dấu (miền $[-8, +7]$), $+3 + (+5) = +8$ vượt quá $+7$ và biến thành $-8$ (`1000`) → cả **N = 1** và **V = 1** cùng sáng!
3. **Exp 3 — Latch vs Flip-Flop & Reset:**
   - **Latch:** Nhạy theo **mức** (`en == 1` thì thông suốt) → dễ dính glitch, tránh dùng trong FPGA.
   - **Flip-Flop (DFF):** Nhạy theo **cạnh lên xung clock** (`posedge clk`).
   - **Async Reset (`always @(posedge clk or negedge rst_n)`):** Nhấn reset là xóa **ngay lập tức**, không chờ cạnh clock.
   - **Sync Reset (`always @(posedge clk)`):** Chỉ xóa khi tới cạnh lên clock tiếp theo.
4. **Exp 4 — Clock Enable & Đồng hồ bấm giờ `MM:SS`:**
   - Tạo xung `tick_1hz` rộng đúng **1 chu kỳ clock** mỗi 50,000,000 nhịp của `CLOCK_50`.
   - Ghép tầng (cascade) 4 bộ đếm BCD: giây đơn vị (`0..9`) → giây chục (`0..5`) → phút đơn vị (`0..9`) → phút chục (`0..5`). Chạy thật trên board đến `00:21` rất mượt (`145 LEs, 81 Regs`).
5. **Exp 5 — Thanh ghi dịch: Knight Rider & 8-bit LFSR:**
   - **Knight Rider:** Bit `1` chạy qua lại trên dãy LED đỏ (`LEDR17..LEDR0`) đổi hướng khi chạm 2 biên.
   - **LFSR (Linear Feedback Shift Register):** Tạo chuỗi giả ngẫu nhiên (pseudo-random) cực nhẹ bằng XOR các tap theo đa thức nguyên thủy $x^8 + x^6 + x^5 + x^4 + 1$. **Chú ý:** Không bao giờ được khởi tạo LFSR bằng `0` (`seed = 8'h00`) vì XOR của toàn `0` sẽ bị kẹt mãi ở `0`!

### 💬 Câu hỏi vấn đáp ăn điểm
- **Tại sao nên dùng Clock Enable thay vì chia xung (Clock Divider) rồi nối trực tiếp vào chân `clk` của Flip-Flop?**
  > Vì trong FPGA có mạng phân phối clock toàn cục (Global Clock Tree) với độ lệch (skew) gần bằng 0. Nếu dùng bit của bộ đếm làm clock phụ (gated/derived clock), tín hiệu đó đi qua mạch logic thường → gây **clock skew lớn**, dễ lỗi **hold time** và khiến công cụ phân tích timing (TimeQuest) khó kiểm soát. Dùng **1 clock chung 50 MHz + 1 tín hiệu `tick_en` rộng 1 nhịp** giúp toàn mạch đồng bộ tuyệt đối!

---

## 📙 LAB 3 — Máy Trạng Thái (FSM), Controller-Datapath & Bộ Nhớ (ROM / RAM)

### 🎯 Hiểu cốt lõi
- Hiểu cách tách 1 hệ thống số lớn thành **2 phần kinh điển**:
  - **Controller (FSM):** "Bộ não" ra quyết định đang ở trạng thái nào và bật tín hiệu điều khiển gì.
  - **Datapath:** "Cơ bắp" chứa bộ đếm, bộ cộng, thanh ghi, ROM/RAM thực hiện tính toán.
- Biết xử lý nút nhấn vật lý (tín hiệu bất đồng bộ) trước khi đưa vào FSM.

### 🧠 Nội dung 5 bài thí nghiệm
1. **Exp 1 — 2-Stage Synchronizer & Edge Detector ("Nhấn 1 lần = Đúng 1 xung"):**
   - Nút `KEY[1]` trên DE2-115 là **Active-Low** (nhấn = `0`, thả = `1`) và là tín hiệu **bất đồng bộ** (nhấn bất kỳ lúc nào so với clock 50 MHz).
   - Đi qua **2 tầng Flip-Flop nối tiếp (`s1 <= raw; s2 <= s1;`)** để chống **Metastability** (trạng thái lưng chừng 0/1).
   - Dùng tầng thứ 3 (`prev <= s2`) để bắt cạnh: `pulse = s2 & ~prev` → giữ nút lâu mấy cũng chỉ sinh **đúng 1 xung rộng 20 ns (1 clock)**.
2. **Exp 2 — Bộ phát hiện chuỗi chồng lấn `"1011"` (Moore vs Mealy FSM):**
   - **Moore FSM:** Đầu ra chỉ phụ thuộc vào **trạng thái hiện tại** (`S4` mới bật `match = 1`) → cần **5 trạng thái** (`S0..S4`), trễ 1 nhịp nhưng đầu ra cực sạch (không glitch).
   - **Mealy FSM:** Đầu ra phụ thuộc vào **trạng thái + đầu vào hiện tại** → chỉ cần **4 trạng thái** (`M0..M3`), phản ứng nhanh hơn 1 nhịp ngay khi bit `1` cuối xuất hiện!
   - **Chồng lấn (Overlapping):** Sau khi nhận `"1011"`, bit `1` cuối cùng có thể làm bit đầu cho chuỗi `"1011"` tiếp theo → từ `S4` gặp `0` thì về `S2` (đã có `"10"`), không về `S0`!
3. **Exp 3 — Điều khiển đèn giao thông (FSM + Datapath Timer):**
   - **6 trạng thái:** `NS_G` → `NS_Y` → `ALL_R1` → `EW_G` → `EW_Y` → `ALL_R2` (luôn có trạng thái **All-Red** an toàn ở giữa để tránh 2 chiều cùng xanh!).
   - Có nút người đi bộ (`ped_req`): rút ngắn pha đèn xanh còn tối thiểu rồi chuyển vàng ngay.
4. **Exp 4 — Synchronous ROM (Chữ chạy trên 8 LED 7 đoạn):**
   - ROM lưu bảng ký tự cố định (`"dS d LAb3 ... 22093"`). Đọc đồng bộ theo địa chỉ tăng dần → tạo hiệu ứng chữ chạy qua `HEX7..HEX0`, bật `SW2=1` thì dừng lại hiện rõ MSSV `22093`.
5. **Exp 5 — Single-Port Synchronous RAM (Ghi & Phát lại mẫu LED):**
   - Chế độ **RECORD (`SW17=0`, `LEDG0` sáng):** Ghi giá trị `SW[7:0]` vào RAM tại `addr`, tăng `len`.
   - Chế độ **PLAY (`SW17=1`, `LEDG1` sáng):** Tự động đọc lần lượt từ `0` đến `len-1` và phát lại lên `HEX1..0` & `LEDR[7:0]`.
   - *Liên hệ bài sau:* Nếu thay 1 con trỏ địa chỉ `addr` bằng **2 con trỏ `wptr` (ghi) và `rptr` (đọc)** chạy vòng tròn → biến ngay thành **FIFO** (chính là Midterm Project Topic 7!).

---

## 📕 LAB 3 HOMEWORK — 53 Bài Thiết Kế Mức Cổng (Gate-Level Verilog)

> Bộ 53 bài luyện công nền tảng (đạt **58/58 testbench PASS, 0 mismatches** trên EDA Playground) — cực hữu ích để ôn thi viết mạch mức cổng & kiến trúc số:

| Phần | Phạm vi | Nội dung cốt lõi cần nhớ để đi thi |
|---|---|---|
| **Part A (A1–A8)** | Cổng & Hàm Boolean | Tính phổ quát của **NAND** và **NOR** (mọi cổng đều dựng được từ chỉ NAND hoặc chỉ NOR); SOP → NAND-NAND; POS → NOR-NOR; Majority (UDP); Parity chẵn/lẻ (XOR); Tri-state bus (`1'bz`). |
| **Part B (B1–B12)** | Mạch số học | Half/Full Adder (9 cổng NAND), Subtractor, 4/8-bit RCA, Adder/Subtractor bù 2 (`B ^ sub + sub`), **Carry-Lookahead Adder (CLA)** ($G_i = A_i B_i$, $P_i = A_i \oplus B_i$, $C_{i+1} = G_i + P_i C_i$ giúp tính carry song song), Comparator, Array Multiplier $2\times2$ & $4\times4$, BCD Adder (cộng thêm `+6` khi tổng $> 9$), Negator bù 2. |
| **Part C (C1–C12)** | MUX, Decoder, Shifter, ALU | MUX cây phân cấp, thực hiện hàm Boolean bằng MUX, Decoder $2:4 \to 4:16$, Priority Encoder, 7-Seg Active-Low, **Binary ↔ Gray Code** (`G = B ^ (B >> 1)`), **Barrel Shifter** (dịch nhiều bit trong 1 nhịp bằng tầng MUX), Gate-level 4-bit ALU. |
| **Part D (D1–D5)** | Latch & Flip-Flop từ cổng | SR Latch (NOR & NAND), Gated D Latch, Master-Slave DFF, **6-NAND Edge-Triggered DFF** có Preset/Clear, dựng JK & T Flip-Flop từ DFF. |
| **Part E (E1–E11)** | Thanh ghi & Bộ đếm | Register có Load Enable, SIPO, Universal Shift Register `74194` (Hold / Shift-R / Shift-L / Parallel Load), Ripple Counter vs Synchronous Counter, BCD Counter, Ring & Johnson Counter, Gray Counter, 4-bit LFSR. |
| **Part F (F1–F3)** | FSM & Cộng nối tiếp | Moore vs Mealy phát hiện `"101"`, Bit-Serial Adder (chỉ cần **1 Full Adder + 1 Flip-Flop nhớ Carry** để cộng số nhiều bit theo từng nhịp clock!). |
| **Part G (G1–G2)** | Debug & Capstone | Sửa lỗi code Lab 1 + dựng **4-bit Accumulator Datapath** (`Acc <= Acc + Data`). |

---

## 📒 LAB 4 — 10 Viên Gạch Xây Dựng CPU MIPS (CPU Building Blocks)

### 🎯 Hiểu cốt lõi
Trước khi ghép cả con CPU MIPS 32-bit, Lab 4 chia nhỏ CPU thành **10 module độc lập** (chia 2 buổi: **Buổi 1 = Khối lấy lệnh Fetch**, **Buổi 2 = Khối tính toán & Bộ nhớ**). Tất cả đều được kiểm chứng 100% trên DE2-115.

### 🧠 Chi tiết 10 viên gạch
**Buổi 1 — Instruction Fetch (Lấy lệnh):**
1. **`flopenr` (PC Register 32-bit):** Lưu địa chỉ lệnh hiện tại `PC`. Có `en` để chạy từng bước bằng `KEY0` mà vẫn dùng `CLOCK_50` chuẩn.
2. **`adder` (Bộ cộng 32-bit):** Dùng để tính `PC + 4` và địa chỉ nhảy nhánh `PCPlus4 + (SignImm << 2)`.
3. **`pc_inc` (Vòng lặp `PC = PC + 4`):** Nối `flopenr` + `adder(+4)`. Vì mỗi lệnh MIPS rộng **32 bit = 4 byte**, nên lệnh kế tiếp luôn cách `+4` byte (`0x00 → 0x04 → 0x08...`).
4. **`imem` (Instruction Memory ROM `64 × 32-bit`):** Đọc bất đồng bộ theo **địa chỉ từ (word-aligned)** `a[7:2]` (bỏ 2 bit cuối vì luôn chia hết cho 4!). Ví dụ word 0 = `0x20080020` (`addi $t0, $0, 32`).
5. **`fetch` (Hoàn chỉnh khối Fetch):** Ghép `PC` + `Adder(+4)` + `IMEM` → mỗi nhịp clock tự động tăng PC và xuất lệnh 32-bit mới.

**Buổi 2 — Execution & Memory (Thực thi & Bộ nhớ):**
6. **`signext`, `sl2`, `mux2`:**
   - **`signext`:** Mở rộng có dấu từ 16-bit lên 32-bit: `{{16{a[15]}}, a}`. Test thật: `0x8083` (bit dấu = 1) $\to$ `0xFFFF8083`.
   - **`sl2`:** Dịch trái 2 bit (`{a[29:0], 2'b00}` = nhân 4) để biến số từ (word offset) thành địa chỉ byte cho lệnh `beq`/`j`. Test thật: `0xFFFF8083 << 2 = 0xFFFE020C`.
7. **`regfile` (32 thanh ghi × 32-bit):**
   - **3 cổng:** 2 cổng đọc tổ hợp (`ra1→rd1`, `ra2→rd2`) + 1 cổng ghi đồng bộ (`wa3, wd3, we3`).
   - **Quy tắc bất di bất dịch của MIPS:** Thanh ghi `$0` **luôn bằng 0** (`(ra1 != 0) ? rf[ra1] : 0`), cố ghi vào `$0` cũng vô tác dụng!
8. **`alu` (ALU 32-bit MIPS):**
   - 5 phép chính theo `ALUControl[2:0]`: `000` (AND), `001` (OR), `010` (ADD), `110` (SUB), `111` (SLT — Set Less Than có dấu).
   - Có cờ `Zero = (result == 0)` để lệnh `beq` biết 2 thanh ghi có bằng nhau hay không (`a - b == 0`).
9. **`dmem` (Data Memory RAM `64 × 32-bit`):** Đọc tổ hợp `RAM[a[7:2]]`, ghi đồng bộ khi `we = 1`. Test thật: ghi `0x00000093` vào word 1, tắt `we` vẫn giữ nguyên giá trị.
10. **`rtype_dp` (Datapath lệnh R-type):** Ghép `RegFile + ALU` thực hiện `R[rd] = R[rs] op R[rt]` trong 1 nhịp clock (`$1=5, $2=3 → $3=8`, tốn `2,147 LEs`).

---

## 📓 LAB 5 — CPU MIPS Single-Cycle (Đơn Chu Kỳ)

### 🎯 Hiểu cốt lõi
- Ghép toàn bộ 10 viên gạch Lab 4 + thêm **Control Unit (`maindec` + `aludec`)** thành **CPU MIPS 32-bit hoàn chỉnh**.
- **Nguyên lý Single-Cycle:** **Mọi lệnh** (`lw, sw, beq, j, addi, add, sub, and, or, slt` + mở rộng `bne, ori`) đều hoàn thành trọn vẹn trong **đúng 1 chu kỳ clock** ($\text{CPI} = 1$).
- **Nhược điểm chí mạng:** Chu kỳ clock $T_{\text{clk}}$ bắt buộc phải dài bằng **lệnh chậm nhất** là `lw` (Fetch → Decode/RegFile → ALU tính địa chỉ → Đọc DMEM → Ghi ngược về RegFile)! Các lệnh nhanh như `add` hay `j` cũng phải chờ lê thê theo `lw`.

### 🧠 Kiến trúc Control Unit (2 tầng giải mã)
1. **`maindec` (Main Decoder):** Nhận `op[5:0]` (6 bit cao nhất của lệnh) → sinh 9 tín hiệu điều khiển: `RegWrite, RegDst, ALUSrc, Branch, MemWrite, MemtoReg, Jump, ALUOp[1:0]`.
2. **`aludec` (ALU Decoder):** Nhận `ALUOp[1:0]` + `funct[5:0]` → sinh `ALUControl[2:0]`.
   - `ALUOp = 00` → ADD (cho `lw, sw, addi`).
   - `ALUOp = 01` → SUB (cho `beq, bne`).
   - `ALUOp = 10` → Tra theo `funct` (cho R-type).
3. **Mở rộng ISA ở Exp 6 (`bne` và `ori`):**
   - **`bne` (Branch Not Equal):** Dùng thêm tín hiệu `BranchNE` → `PCSrc = (Branch & Zero) | (BranchNE & ~Zero)`.
   - **`ori` (OR Immediate):** Cần **Zero-Extension** (`{16'b0, instr[15:0]}`) thay vì Sign-Extension! (Vì phép OR logic không muốn nối thêm 16 bit `1` vào nửa trên khi bit 15 = 1).

### 🔌 Kết quả DE2-115 của mình
- Tổng hợp Quartus: **`5,645 LEs (5%)`, `3,206 Regs`, $F_{\max} = 50.59\text{ MHz}$** (đạt chuẩn `> 50 MHz`, Setup Slack `+0.234 ns`).
- Chạy thật 2 chương trình trên board:
  - `memfile.dat` (chuẩn Harris & Harris): ghi thành công `Mem[84] = 7` (`PASS 0007`).
  - `fib`: tính dãy Fibonacci đến `0x0015` (= 21 thập phân, `HALT 0015`).

---

## 📔 LAB 6 — CPU MIPS Multi-Cycle (Đa Chu Kỳ)

### 🎯 Hiểu cốt lõi
Khắc phục điểm yếu của Single-Cycle bằng **2 ý tưởng thiên tài**:
1. **Chia 1 lệnh thành nhiều bước nhỏ (3–5 chu kỳ clock)** → mỗi chu kỳ clock ngắn hơn hẳn, và lệnh ngắn (`j`: 3 cycles, `beq`: 3 cycles, R-type/`addi`: 4 cycles) không phải chờ lệnh dài (`lw`: 5 cycles)!
2. **Tái sử dụng phần cứng (Hardware Reuse):**
   - Gộp `IMEM` + `DMEM` thành **1 bộ nhớ chung duy nhất (`mem`)** (chọn địa chỉ bằng mux `IorD`: `0 = PC`, `1 = ALUOut`).
   - Bỏ luôn 2 bộ cộng `PC+4` và `Branch Adder` riêng → **dùng chung đúng 1 cái ALU duy nhất** cho mọi việc (tính `PC+4`, tính địa chỉ nhánh, tính ALU, tính địa chỉ bộ nhớ)!
   - Đổi lại: phải thêm **5 thanh ghi trung gian** (`IR, Data, A, B, ALUOut`) để lưu kết quả giữa các chu kỳ + thay bộ giải mã tổ hợp thành **Máy trạng thái Moore 12 trạng thái (`maindec`)**.

### 🧠 12 Trạng Thái Của Moore FSM (`maindec`)
| Nhóm | Trạng thái | Việc làm trong chu kỳ đó | Số cycle/lệnh |
|---|---|---|---|
| **Chung** | `S0: FETCH` | `IR <= Mem[PC]`; `PC <= PC + 4` (tận dụng ALU!) | Mọi lệnh đều qua S0, S1 |
| **Chung** | `S1: DECODE` | Đọc `A <= R[rs], B <= R[rt]`; tính sẵn `ALUOut <= PC + (SignImm<<2)` | |
| **`lw` / `sw`** | `S2: MEMADR` → `S3: MEMRD` → `S4: MEMWB` (`lw`) / `S5: MEMWR` (`sw`) | Tính địa chỉ → Đọc/Ghi bộ nhớ → Ghi về `R[rt]` | `lw` = **5**, `sw` = **4** |
| **R-type** | `S6: EXECUTE` → `S7: ALUWB` | `ALUOut <= A op B` → `R[rd] <= ALUOut` | R-type = **4** |
| **`beq`** | `S8: BRANCH` | Nếu `A - B == 0` (`Zero=1`) thì `PC <= ALUOut` (đã tính sẵn ở S1!) | `beq` = **3** |
| **`addi`** | `S9: ADDIEX` → `S10: ADDIWB` | `ALUOut <= A + SignImm` → `R[rt] <= ALUOut` | `addi` = **4** |
| **`j`** | `S11: JUMP` | `PC <= {PC[31:28], instr[25:0], 2'b00}` | `j` = **3** |

### 🔌 Kết quả DE2-115 của mình
- Chạy chương trình `memfile.dat` (16 lệnh thực thi): mất đúng **62 chu kỳ (`0x3E`) → $\text{CPI} = 62 / 16 = 3.875$**.
- Tài nguyên Quartus: **`5,016 LEs`** (giảm **629 LEs = -11.1%** và giảm **-24.2% LUTs** so với Lab 5 nhờ dùng chung ALU và bộ nhớ!), `3,521 Regs` (tăng thêm do các thanh ghi trung gian `IR, A, B, Data, ALUOut`).
- Chụp thật trên board: `LEDR9 (DONE)` sáng, `Mem[84] = 0x00000007`, `R[7] = 0x00000007` khớp từng bit!

---

## 📓 LAB 7 — CPU MIPS Pipelined 5 Tầng (Đường Ống & Xử Lý Hazard)

### 🎯 Hiểu cốt lõi
- Nếu Multi-Cycle giống như "giặt xong → phơi xong → ủi xong rồi mới giặt mẻ kế", thì **Pipelining** giống như **dây chuyền nhà máy**: tại mỗi nhịp clock có tối đa **5 lệnh cùng đang chạy song song** ở 5 tầng:
  $$\text{IF (Fetch)} \;\longrightarrow\; \text{ID (Decode)} \;\longrightarrow\; \text{EX (Execute)} \;\longrightarrow\; \text{MEM (Memory)} \;\longrightarrow\; \text{WB (Writeback)}$$
- Giữa các tầng là **4 thanh ghi pipeline** (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`) truyền cả **dữ liệu lẫn tín hiệu điều khiển**.
- **Lý tưởng:** $\text{CPI} \approx 1$ trong khi chu kỳ clock ngắn như Multi-Cycle → tốc độ tăng gấp nhiều lần!
- **Thực tế phải giải quyết 3 loại xung đột (Hazards)** trong `hazard.v`:

### 🧠 Cơ Chế Xử Lý Hazard (`hazard.v` — Trọng Tâm Thi Cuối Kỳ!)

| Loại Hazard | Nguyên nhân | Cách `hazard.v` xử lý | Tín hiệu bật |
|---|---|---|---|
| **1. Data Hazard (EX/MEM → EX)** | Lệnh sau ở tầng `EX` cần kết quả của lệnh trước đang ở tầng `MEM` hoặc `WB` (chưa kịp ghi về RegFile). | **Forwarding (Đẩy tắt dữ liệu):** Dùng MUX 3:1 (`mux3`) lấy thẳng `ALUOutM` (`10`, ưu tiên cao nhất vì mới hơn!) hoặc `ResultW` (`01`) đưa vào đầu vào ALU. **Nhớ kiểm tra `WriteReg != 0`!** | `ForwardAE[1:0]`, `ForwardBE[1:0]` |
| **2. Load-Use Data Hazard (`lw`)** | Lệnh `lw` chỉ có dữ liệu ở cuối tầng `MEM`, nên lệnh ngay sau nó ở tầng `EX` **không thể forward kịp**! | **Stall 1 nhịp + Chèn bong bóng (NOP):** Giữ nguyên `PC` và tầng `IF/ID`, xóa tầng `ID/EX` thành `0`. | `StallF=1`, `StallD=1`, `FlushE=1` |
| **3. Control Hazard (`beq`, `j`)** | Khi phát hiện nhánh nhảy (`beq` đúng hoặc `j`), lệnh ngay sau nó đã lỡ bị fetch vào tầng `ID` rồi. | **Early Branch Resolution** (đặt bộ so sánh `eqcmp` ngay tầng `ID` để biết nhảy sớm, cần thêm `ForwardAD/BD` + `BranchStall`) + **Flush tầng `ID`** để hủy lệnh fetch nhầm! | `ForwardAD/BD`, `BranchStall`, `FlushD=1` |

> **Mẹo siêu hay ở `regfile.v` của Pipeline:** Cho RegFile **ghi ở cạnh xuống (`negedge clk`)** và đọc tổ hợp ở nửa sau chu kỳ → lệnh ở tầng `WB` ghi vào nửa đầu chu kỳ, lệnh ở tầng `ID` đọc được **ngay trong cùng chu kỳ đó** (giải quyết luôn WB→ID hazard mà không cần thêm mạch forward!).

### ⚠️ Lỗi Thực Tế Xương Máu Mình Gặp Trên Kit DE2-115 (Rất Đáng Nhớ!)
- **Triệu chứng:** Mô phỏng Icarus Verilog chạy qua 13/13 bài PASS, nhưng nạp lên DE2-115 lần đầu chờ hơn 8 giây **đèn `LEDR9 (DONE)` không sáng!**
- **Nguyên nhân:** Quartus Prime tự động "tối ưu" suy ra khối **RAM đồng bộ M9K (`altsyncram`, `4,096 memory bits`)** cho `regfile_dbg` và `dmem_dbg` → làm phát sinh **trễ đọc 1 chu kỳ clock** phá hỏng timing ghi cạnh xuống / đọc tổ hợp của pipeline!
- **Cách sửa dứt điểm:** Thêm thuộc tính `(* ramstyle = "logic" *)` vào `regfile_dbg.v`, `dmem_dbg.v` và `AUTO_RAM_RECOGNITION OFF` trong `.qsf` → Quartus ép về `0 memory bits` (dùng Flip-Flop thuần) → nạp lại board **8 giây sau `LEDR9` + `LEDG8` bật sáng ngay lập tức**, `PCF = 0x0000004C`, `FlushD` (`LEDR2`) sáng, `Mem[84] = 00000007`, `R[7] = 00000007`!

### 🏆 So Sánh 3 Kiến Trúc CPU MIPS (Lab 5 vs Lab 6 vs Lab 7)

| Tiêu chí (Quartus 20.1 trên DE2-115) | Lab 5: Single-Cycle | Lab 6: Multi-Cycle | Lab 7: 5-Stage Pipelined |
|---|---|---|---|
| **Tổng Logic Elements (LEs)** | `5,645` (5%) | `5,016` (4%) | **`4,584` (4%)** |
| **Dedicated Registers** | `3,206` | `3,521` | `2,972` |
| **Số chu kỳ chạy `memfile`/`mipstest`** | `18 cycles` (clock rất dài) | `62 cycles` (`CPI=3.875`) | **`25 cycles`** (**nhanh gấp 2.48× Lab 6!**) |
| **Ưu điểm nổi bật** | Đơn giản nhất, `CPI = 1` | Dùng chung ALU & Mem, clock ngắn | Thông lượng cao nhất, clock ngắn, `CPI ≈ 1.4` |
| **Nhược điểm** | Chu kỳ clock bị kéo dài bởi `lw` | `CPI` lớn (~3.9), chậm | Phức tạp do Hazard Unit (Forwarding/Stall/Flush) |

---

## 📘 BÀI 8 / MIDTERM PROJECT TOPIC 7 — Async FIFO, Clock-Domain Crossing (CDC) & AMBA APB4

### 🎯 Hiểu cốt lõi
Trong chip thực tế (SoC), không phải mọi khối đều chạy chung 1 xung nhịp. Project Topic 7 xây dựng **1 ngoại vi hoàn chỉnh nối 2 miền xung nhịp hoàn toàn độc lập (`Domain A: PCLK` và `Domain B: BCLK`)** bằng chuẩn bus công nghiệp **AMBA APB4** và kỹ thuật **Asynchronous FIFO chuẩn Clifford Cummings (2002)**.

### 🧠 4 Khái Niệm Sống Còn Phải Thuộc Lòng
1. **Tại sao KHÔNG ĐƯỢC đồng bộ con trỏ nhị phân (Binary) qua 2 miền clock?**
   - Khi chuyển từ `7` (`0111`) sang `8` (`1000`), **cả 4 bit đổi cùng lúc**! Vì 2 clock lệch pha nhau, tầng đồng bộ 2-FF có thể bắt trúng lúc đang chuyển → đọc ra giá trị "ma" bất kỳ (ví dụ `1111 = 15` hay `0000 = 0`), làm FIFO tưởng nhầm là đầy/rỗng → **mất hoặc lặp dữ liệu**!
2. **Giải pháp Gray Code (`g = b ^ (b >> 1)`):**
   - Mỗi lần tăng 1 đơn vị, mã Gray **chỉ đổi đúng 1 bit duy nhất**!
   - Nếu cạnh clock bên kia bắt trúng đúng lúc bit đó đang chuyển: kết quả chỉ có thể là **giá trị cũ** hoặc **giá trị mới** — **không bao giờ ra giá trị rác** (chỉ hơi "bảo thủ" hơn 1 nhịp chứ tuyệt đối không corrupt!).
3. **Tại sao con trỏ FIFO sâu $16 = 2^4$ phải rộng 5 bit (`[4:0]`)?**
   - 4 bit thấp `[3:0]` đánh địa chỉ 16 ô nhớ (`0..15`).
   - Bit cao nhất `[4]` là **bit vòng (wrap bit)** để phân biệt **Empty** và **Full** khi cùng 1 ô nhớ:
     - **EMPTY (ở miền đọc):** `rgray_next == wq2_rgray` (giống nhau **cả 5 bit**).
     - **FULL (ở miền ghi):** `wgray_next == {~rq2_wgray[4:3], rq2_wgray[2:0]}` (**2 bit MSB đảo nhau**, **3 bit LSB giống nhau** — đây là điều kiện đặc trưng của mã Gray!).
4. **Giao thức AMBA APB4 (`PSEL`, `PENABLE`, `PWRITE`, `PREADY`, `PSLVERR`):**
   - Mỗi giao dịch gồm **2 pha**: `SETUP` (`PSEL=1, PENABLE=0`) → `ACCESS` (`PSEL=1, PENABLE=1`).
   - Bản đồ thanh ghi của mình: `0x00 TXDATA` (ghi vào TX FIFO), `0x04 RXDATA` (đọc từ RX FIFO + bit 31 `VALID`), `0x08 STATUS` (mức đầy/rỗng/cờ lỗi), `0x0C CTRL` (`B_EN` bật/tắt worker + `OP`: `00` Pass, `01` +1, `10` Invert `~x`, `11` Byte-swap), `0x10 THRESH`, `0x14 ID = "FIF1"`.

### 🔌 Kết quả DE2-115 & Kiểm chứng Silicon của mình
- **Mô phỏng stress:** 5 hạt giống ngẫu nhiên (riêng `SEED 3 = 20,002 từ` liên tiếp với 2 clock lệch tần số + mô hình **Metastability injection ON**) → **0 lỗi**! Thử nghiệm tiêm 7 bug chủ đích (Mutation Testing B1a–B5, W1) → testbench bắt dính 100%.
- **Tổng hợp Quartus (clean, không SignalTap):** **`668 LEs`, `356 Regs`, `512 memory bits`, $F_{\max} = 88.9\text{ MHz}$ (Domain A) / $92.0\text{ MHz}$ (Domain B)**, `37 synchronizer chains`, `0` lỗi CDC (`set_clock_groups -asynchronous`).
- **3 ca demo thật trên kit DE2-115** (dùng 2 chân clock độc lập `CLOCK_50` và `CLOCK2_50`):
  - **Case 1 (`OP = 00` Pass):** `HEX7..4 = 002A`, `HEX3..0 = 0029` (không mất 1 từ nào).
  - **Case 2 (`OP = 10` Invert, `SW1=1`):** `HEX7..4 = 004A` (gửi `0049`), `HEX3..0 = FFB6` (`~0x0049 = 0xFFB6` chuẩn từng bit!).
  - **Case 3 (Pause Worker, `SW17=1`):** `RX` xả về `0`, `TX` nạp đầy đúng **16 từ (`LEDR4` sáng)** rồi dừng an toàn nhờ `TX_FULL`, không tràn!
- **SignalTap II trên chip thật:** Chụp được cả 2 miền clock chạy song song trên phần cứng (`DomA_CLK50` và `DomB_CLK2_50`) chứng minh con trỏ Gray nhảy từng bit thật trên silicon.
- **Kinh nghiệm xương máu Quartus:** Nhớ tắt SignalTap (`quartus_stp --disable`) trước khi chụp **Flow Summary** báo cáo tài nguyên, nếu không SignalTap sẽ cộng thêm ~1,300 LEs & ~6,900 mem bits làm số liệu bị đội lên (`1,996 LEs` thay vì `668 LEs`)!

---

## 🛠️ Phụ Lục: Cheat-Sheet Verilog & Kit DE2-115 Bỏ Túi

### 1. Quy tắc vàng viết Verilog (không bao giờ bị trừ điểm)
| Loại mạch | Khối `always` | Phép gán | Lưu ý bắt buộc |
|---|---|---|---|
| **Tổ hợp (Combinational)** | `always @(*)` (hoặc `assign`) | **Blocking (`=`)** | Phải gán đầy đủ mọi nhánh (`else` / `default`) để **không sinh Latch**. |
| **Tuần tự (Flip-Flop)** | `always @(posedge clk ...)` | **Non-blocking (`<=`)** | Không bao giờ trộn `=` và `<=` cho cùng 1 biến; không gán cùng 1 `reg` trong 2 khối `always` khác nhau (lỗi Multi-Driver). |

### 2. Đặc điểm phần cứng DE2-115 hay quên
- **`KEY[3:0]` (nút nhấn):** **Active-Low** (nhấn = `0`, thả = `1`).
- **`HEX[7:0]` (LED 7 đoạn):** **Active-Low** (`0` = sáng, `1` = tắt).
- **`SW[17:0]` & `LEDR/LEDG`:** **Active-High** (gạt lên / sáng = `1`).
- **Quartus Prime 20.1 trên Windows:**
  - Luôn đặt project ở đường dẫn **không dấu, không khoảng trắng** (vd: `C:\DSD_Lab\...`) để tránh lỗi `297009`.
  - File `.qsf`/`.qpf` phải lưu dạng **ASCII thuần (không UTF-8 BOM)**.
  - Khi cần RegFile/DMEM đọc tổ hợp trong CPU (như Lab 7), dùng `(* ramstyle = "logic" *)` để ngăn Quartus tự biến mảng thành M9K RAM gây trễ 1 nhịp.

---

*Cập nhật lần cuối: 30/11/2026 — Đã tổng hợp đầy đủ 7/7 Lab + Lab 3 HW + Midterm Project Topic 7.*
