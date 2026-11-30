# 📓 Sổ Ghi Chú Cá Nhân — Digital System Design (EE063IU / EE117IU)

> **Chủ sổ:** Nguyễn Hồng Hải Nguyên (`EEEEIU22093`)  
> **Môn học:** Digital System Design & Lab (GV: ThS. Võ Minh Thành) — ĐH Quốc tế, ĐHQG-HCM  
> **Kit thực hành:** Altera / Terasic **DE2-115** (FPGA Cyclone IV E `EP4CE115F29C7N`, `CLOCK_50 = 50 MHz`)  
> **Phạm vi:** Toàn bộ **7 bài Lab + Lab 3 Homework (53 bài Gate-Level) + Midterm Project Topic 7 (Bài 8 — Async FIFO CDC & AMBA APB4)** — kèm **hướng dẫn chi tiết từng Exercise bấm nút gì / gạt switch nào → LED & HEX hiện ra gì!**

---

## 🗺️ Bản Đồ Tiến Hóa Toàn Môn (Nhìn 1 Lần Nhớ Hết)

Cả môn DSD đi theo đúng **1 đường thẳng duy nhất**: từ **cổng logic 1-bit** → **mạch tổ hợp & tuần tự** → **FSM & bộ nhớ** → **từng viên gạch của CPU** → **CPU MIPS 32-bit chạy thật trên FPGA (3 thế hệ: Single-Cycle → Multi-Cycle → Pipelined)** + **giao tiếp đa miền xung nhịp CDC (Async FIFO + APB4)**.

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
  3. **Behavioral (Hành vi):** `always @(*) begin ... end` — viết giống `if/case`, nhớ có `default` để **không sinh Latch**.

### 🎮 Chi Tiết Từng Exercise (Bấm gì → Ra gì)

| Exercise | Mô phỏng / Nạp Board | Bấm / Đưa vào gì | Kết quả hiện ra gì |
|---|---|---|---|
| **Exp 1:** All Basic Logic Gates (`allgate_DF`) | EDA Playground (EPWave) | Quét 4 tổ hợp `(a,b) = 00, 01, 10, 11` | Kiểm tra đủ 7 cổng `AND, OR, NOT, NAND, NOR, XOR, XNOR` (`ERRORS = 0`). |
| **Exp 2:** Half Adder (`half_adder_DF`) | EDA Playground (EPWave) | Quét 4 tổ hợp `(a,b)` | `Sum = a ^ b`, `Carry = a & b` (`1+1 → Sum=0, Carry=1`). |
| **Exp 3:** Full Adder (`full_adder_DF`) | EDA Playground (EPWave) | Quét 8 tổ hợp `(a,b,cin)` | `Sum = a ^ b ^ cin`, `Cout = (a&b)|(cin&(a^b))` (`1+1+1 → Sum=1, Cout=1`). |
| **Exp 4:** 4-bit Ripple Carry Adder (`Lab1.sof`) | **Nạp lên DE2-115!** | • `SW[3:0]` = số **A** (4-bit)<br>• `SW[7:4]` = số **B** (4-bit)<br>• `SW[8]` = bit nhớ vào **Cin** | • `LEDR[17:0]` sáng theo đúng các `SW` đang gạt lên.<br>• `LEDG[3:0]` = **Sum** (4-bit), `LEDG[4]` = **Cout**.<br>• **Ví dụ test thật:** Gạt `SW0, SW1` lên (`A=0011=3`) + `SW4, SW6` lên (`B=0101=5`), `SW8=0` → **`LEDG3` sáng (`1000 = 8`), `LEDG4 = 0`**. |
| **Exp 5:** 2:1 MUX (`mux2to1`) | EDA Playground (EPWave) | Quét 8 tổ hợp `(sel, d0, d1)` | `sel=0 → y=d0`; `sel=1 → y=d1`. |
| **Exp 6:** 4:1 MUX (`mux4to1`) | EDA Playground (EPWave) | Quét `sel[1:0] = 00..11` trên `d[3:0]` | Chọn đúng bit `d[sel]`, có `default` chống Latch. |
| **Exp 7:** 16:1 MUX (`mux16to1`, ghép 5 con 4:1 MUX) | EDA Playground (EPWave) | Cho `d = 16'hA5C3`, quét `sel = 0..15` | Ra đúng từng bit `0..15` của `0xA5C3` (`ERRORS = 0`). |

### ⚠️ Bẫy hay gặp
- Viết `always @(*)` mà thiếu `else` hoặc thiếu `default` trong `case` → Quartus sẽ tự suy ra **Latch**.

---

## 📗 LAB 2 — Số Học, Hiển Thị 7 Đoạn & Mạch Tuần Tự (Arithmetic, Display & Sequential)

### 🎯 Hiểu cốt lõi
- Bắt đầu bước vào **Mạch tuần tự (Sequential Logic)** dùng Flip-Flop (`always @(posedge clk)`).
- Hiểu rõ **Active-Low** của `HEX` & `KEY`, 4 cờ trạng thái ALU (`Z, C, V, N`), **Latch vs Flip-Flop**, **Async vs Sync Reset**, và **Clock Enable vs Clock Divider**.

### 🎮 Chi Tiết Từng Exercise (Bấm gì → Ra gì)

#### 🔹 Experiment 1 — Hex-to-7-Segment & Hiển thị MSSV + Đếm nhấn (`lab2_ex1.v`)
- **Nút bấm:**
  - `KEY[3]` = **Reset** bất đồng bộ (về `00`).
  - `KEY[1]` = **Tăng bộ đếm +1** mỗi lần bấm (đã qua mạch chống dội / bắt cạnh `key_pulse`).
  - `KEY[0]` = **Xóa bộ đếm về `00`**.
- **Hiển thị ra:**
  - `HEX7..HEX4`: Cố định hiện MSSV **`2093`** (`EEEEIU22093`).
  - `HEX3..HEX2`: Tắt (`7'h7F`).
  - `HEX1..HEX0`: Số lần bấm nút `KEY[1]` dạng Hex (`00` → `FF`). *(Ảnh thật: bấm 7 lần → hiện `07`)*
  - `LEDG[1]` sáng suốt lúc đang giữ `KEY[1]`; `LEDG[0]` chớp 1 nhịp khi tạo xung đếm.

#### 🔹 Experiment 2 — 4-bit ALU với 4 cờ trạng thái `Z, C, V, N` (`Lab2_ex2` / `lab2_ex2_full.v`)
- **Gạt switch đầu vào:**
  - `SW[3:0]` = toán hạng **A** (`0..F`).
  - `SW[7:4]` = toán hạng **B** (`0..F`).
  - `SW[10:8]` = mã phép toán **`op`** (3-bit):
    - `000`: **ADD** (`a + b`) · `001`: **SUB** (`a - b`) · `010`: **AND** · `011`: **OR**
    - `100`: **XOR** · `101`: **NOT a** · `110`: **SHL a** (`<< 1`) · `111`: **SHR a** (`>> 1`)
- **Hiển thị ra:**
  - `HEX6` = **A**, `HEX4` = **B**, `HEX2` = **`op`**, `HEX0` = kết quả **Y** (`HEX7,5,3,1` tắt).
  - `LEDR[10:0]` = phản chiếu vị trí các `SW[10:0]`.
  - **`LEDG[3:0]` = `{N, V, C, Z}`:**
    - `LEDG[0]` = **Z** (Zero: `y == 0`)
    - `LEDG[1]` = **C** (Carry out / bit bị dịch ra)
    - `LEDG[2]` = **V** (Signed Overflow: tràn số bù 2 có dấu)
    - `LEDG[3]` = **N** (Negative: bit dấu `y[3]`)
- **Ví dụ test thật ăn điểm:** Gạt `SW[3:0] = 0011` (`A=3`), `SW[7:4] = 0101` (`B=5`), `SW[10:8] = 000` (`ADD`):
  - `HEX6 = 3`, `HEX4 = 5`, `HEX2 = 0`, `HEX0 = 8`.
  - **`LEDG[3]` (N) và `LEDG[2]` (V) cùng sáng!** Vì với số có dấu 4-bit ($[-8, +7]$), $+3 + (+5) = +8$ bị tràn sang $-8$ (`1000`).

#### 🔹 Experiment 3 — Latch vs Flip-Flop, Async/Sync Reset & Reg_En *(Mô phỏng EDA Playground)*
- **Đưa vào trong testbench:** Kéo `rst_n = 0` **giữa chu kỳ clock** (khi chưa có cạnh lên `clk`) và đổi `d` khi `en = 1`.
- **Quan sát EPWave:**
  - `q_latch` thay đổi **ngay theo `d`** suốt lúc `en=1` (nhạy mức).
  - `q_async` bị xóa về `0` **ngay lập tức** tại thời điểm `rst_n` xuống `0`.
  - `q_sync` **không đổi** ở giữa chu kỳ, phải **chờ đến cạnh lên `posedge clk` kế tiếp** mới về `0`.

#### 🔹 Experiment 4 — Đồng hồ bấm giờ `MM:SS` dùng Clock Enable (`Lab2_ex4` / `lab2_ex4.v`)
- **Bấm / Gạt gì:**
  - `SW[0]` = **RUN / PAUSE** (`1` = chạy đếm giây, `0` = tạm dừng giữ nguyên thời gian).
  - `SW[17]` = **Tốc độ** (`0` = **1 Hz** chuẩn 1 giây/nhịp, `1` = **100 Hz** chạy nhanh để test chuyển phút `00:59 → 01:00`).
  - `KEY[0]` = **Clear đồng bộ** (xóa đồng hồ về `00:00`).
  - `KEY[3]` = **Reset bất đồng bộ** toàn mạch.
- **Hiển thị ra:**
  - `HEX7..HEX4`: Cố định MSSV **`2093`**.
  - `HEX3..HEX0`: Thời gian **`MM:SS`** (ví dụ chạy thật đến **`00:21`**).
  - `LEDR[0]` sáng khi đang chạy (`SW0=1`); `LEDG[0]` nhấp nháy theo nhịp 1 Hz.

#### 🔹 Experiment 5 — Knight Rider Light Bar & 8-bit LFSR (`Lab2_ex5` / `lab2_ex5.v`)
- **Bấm / Gạt gì:**
  - `SW[1:0]` = **Tốc độ đèn chạy Knight Rider:** `00` (2 Hz), `01` (5 Hz), `10` (10 Hz), `11` (20 Hz).
  - `SW[2]` = **Bật/Tắt chạy LFSR** (`1` = sinh số ngẫu nhiên 5 lần/giây, `0` = dừng).
  - `SW[17:10]` = **Seed 8-bit** muốn nạp cho LFSR *(nhớ đừng để toàn `0`!)* + bấm **`KEY[1]`** để **Load seed** vào LFSR.
  - `KEY[3]` = **Reset** (Knight Rider về `LEDR[0]`, LFSR về seed mặc định).
- **Hiển thị ra:**
  - `LEDR[17:0]`: 1 bóng đèn đỏ chạy qua chạy lại đập 2 biên (hiệu ứng Knight Rider).
  - `HEX7..HEX4`: MSSV **`2093`**; `HEX3..HEX2`: tắt; `HEX1..HEX0`: giá trị 8-bit ngẫu nhiên của **LFSR** dạng Hex (`01..FF`).
  - `LEDG[0]` sáng khi LFSR đang bật (`SW2=1`).

### 💬 Câu hỏi vấn đáp ăn điểm (Lab 2)
- **Tại sao dùng Clock Enable (`tick` 1 nhịp trên `CLOCK_50`) thay vì chia xung rồi nối vô chân `clk` Flip-Flop?**
  > Vì FPGA có mạng **Global Clock Tree** độ lệch (skew) ~0. Chia xung bằng logic thường tạo ra clock phụ (derived clock) có skew lớn, dễ vi phạm hold time và làm TimeQuest phân tích timing sai.

---

## 📙 LAB 3 — Máy Trạng Thái (FSM), Controller-Datapath & Bộ Nhớ (ROM / RAM)

### 🎯 Hiểu cốt lõi
- Tách hệ thống thành **Controller (FSM)** + **Datapath**.
- Xử lý tín hiệu bất đồng bộ từ nút nhấn bằng **2-FF Synchronizer + Edge Detector** chống Metastability.

### 🎮 Chi Tiết Từng Exercise (Bấm gì → Ra gì)

#### 🔹 Experiment 1 — Synchronizer & Edge Detector ("Nhấn 1 lần = Đúng 1 xung", `lab3_ex1.v`)
- **Bấm gì:**
  - `KEY[1]`: Bấm giữ bao lâu cũng chỉ tăng bộ đếm **đúng +1** (nhờ 2 tầng đồng bộ `s1, s2` + 1 tầng `s3` bắt cạnh `pulse = ~s2 & s3`).
  - `KEY[0]`: Xóa bộ đếm về `00`.
  - `KEY[3]`: Reset bất đồng bộ.
- **Ra gì:**
  - `HEX7..HEX4` = **`2093`**; `HEX1..HEX0` = số lần bấm (`00..FF`, ảnh thật = `07`).
  - `LEDG[1]` sáng suốt lúc giữ `KEY[1]`; `LEDG[0]` nháy xung 1 clock.

#### 🔹 Experiment 2 — Bộ phát hiện chuỗi chồng lấn `"1011"` (Moore & Mealy song song, `Lab3_ex2`)
- **Bấm gì:**
  - `SW[0]` = **Bit đầu vào `x`** (`0` hoặc `1`).
  - `KEY[1]` = **Nhập 1 bit `x` vào cả 2 FSM cùng lúc** (1 nhấn = 1 bước).
  - `KEY[3]` = **Reset** cả 2 FSM về trạng thái đầu `0`, lịch sử và số lần trúng về `00`.
- **Ra gì:**
  - `HEX0` = Trạng thái hiện tại của **Moore FSM** (`0..4`: `S0`→`S4`).
  - `HEX2` = Trạng thái hiện tại của **Mealy FSM** (`0..3`: `M0`→`M3`).
  - `HEX5..HEX4` = Tổng số lần phát hiện trúng chuỗi `"1011"` (`hits`).
  - `LEDR[7:0]` = **8 bit lịch sử nhập gần nhất** (bit mới nhất nằm ở `LEDR[0]`).
  - `LEDG[0]` = **Moore match** (sáng khi `HEX0 = 4` = `S4`).
  - `LEDG[1]` = **Mealy match** (sáng **sớm hơn 1 nhịp** ngay khi đang ở `M3` (`"101"`) và bạn gạt `SW[0] = 1` **trước cả khi bấm `KEY[1]`**!).
- **Cách test chuẩn:** Reset `KEY[3]` → lần lượt đặt `SW0` = `1` bấm `KEY1`, `0` bấm `KEY1`, `1` bấm `KEY1`, `1` *(lúc này chưa bấm `KEY1` thì `LEDG1` Mealy đã sáng!)* → bấm `KEY1` → **`LEDG0` (Moore) sáng, `HEX0=4`, `HEX2=1` (vì chồng lấn giữ lại bit `1` cuối!), `HEX5..4=01`, `LEDR[3:0]=1011`!**

#### 🔹 Experiment 3 — Đèn Giao Thông (Controller FSM + Datapath Timer, `Lab3_ex3`)
- **Bấm / Gạt gì:**
  - `SW[17]` = **Tốc độ** (`0` = 1 Hz bình thường, `1` = 10 Hz chạy nhanh để xem hết chu kỳ).
  - `KEY[1]` = **Nút xin qua đường cho người đi bộ (`ped`)** — đang pha đèn xanh dài sẽ rút ngắn về tối thiểu rồi chuyển đèn vàng!
  - `KEY[3]` = **Reset** về `NS_G` (trạng thái `0`).
- **Ra gì:**
  - `HEX4` = Mã trạng thái FSM (`0=NS_G`, `1=NS_Y`, `2=ALL_R1`, `3=EW_G`, `4=EW_Y`, `5=ALL_R2`).
  - `HEX0` = Bộ đếm ngược thời gian còn lại (`t`) của trạng thái đó.
  - **Đèn hướng Bắc–Nam (NS):** `LEDR[17]` = Đỏ, `LEDR[16]` = Vàng, `LEDG[7]` = Xanh.
  - **Đèn hướng Đông–Tây (EW):** `LEDR[1]` = Đỏ, `LEDR[0]` = Vàng, `LEDG[0]` = Xanh.
  - `LEDG[4]` = Báo đang có yêu cầu người đi bộ (`req`) chưa phục vụ.

#### 🔹 Experiment 4 — Synchronous ROM Chữ Chạy (`Lab3_ex4`)
- **Bấm / Gạt gì:**
  - `SW[1:0]` = **Tốc độ chạy chữ:** `00` (1 chữ/s), `01` (2 chữ/s), `10` (4 chữ/s), `11` (8 chữ/s).
  - `SW[2]` = **Tạm dừng (Pause):** gạt lên `1` để đứng yên chữ chụp ảnh (ví dụ dừng ngay chỗ **`22093`**!).
  - `KEY[3]` = **Reset** chạy lại từ đầu chuỗi `"HELLO DSD LAB3 - 22093"`.
- **Ra gì:**
  - `HEX7..HEX0`: 8 ký tự cuộn từ phải sang trái (`"dS d LAb3"`, `"22093"`...).
  - `LEDR[4:0]`: Địa chỉ ROM hiện tại đang đọc (`0..27`).
  - `LEDG[0]`: Sáng khi đang chạy (`SW2=0`), tắt khi Pause.

#### 🔹 Experiment 5 — Single-Port RAM Ghi & Phát Lại Mẫu LED (`Lab3_ex5`)
- **Bấm / Gạt gì:**
  - `SW[17]` = **Chọn chế độ:** `0` = **RECORD (Ghi)**, `1` = **PLAY (Phát lại)**.
  - `SW[7:0]` = **Mẫu 8-bit muốn ghi vào RAM** (khi ở chế độ RECORD).
  - `KEY[1]` = **Store** — lưu giá trị `SW[7:0]` vào ô RAM hiện tại và tăng `len` (tối đa 16 ô).
  - `KEY[0]` = **Clear** — xóa danh sách về `len = 0`.
  - `KEY[3]` = **Reset** toàn mạch.
- **Ra gì:**
  - `LEDG[0]` sáng = đang ở **RECORD**; `LEDG[1]` sáng = đang ở **PLAY**; `LEDG[2]` sáng = RAM đã đầy **16/16 ô**.
  - `HEX7..HEX6` = Tổng số mẫu đã ghi (`len`, `00..16`).
  - `HEX5..HEX4` = Địa chỉ ô RAM đang trỏ tới (`addr`, `00..0F`).
  - `HEX1..HEX0` = Dữ liệu 8-bit đọc ra từ RAM (`q`, ví dụ `0F`, `FF`).
  - `LEDR[7:0]` = Khi RECORD hiện `SW[7:0]`; khi PLAY tự động phát lần lượt các mẫu đã ghi trong RAM!
- **Cách test chuẩn:** Để `SW17=0`, gạt `SW[3:0]=1111` (`0x0F`) bấm `KEY1` (`len=01`), rồi gạt `SW[7:0]=11111111` (`0xFF`) bấm `KEY1` (`len=02`) → gạt `SW17=1` → **`LEDG1` sáng, `LEDR[7:0]` và `HEX1..0` tự chạy qua lại giữa `0F` và `FF`!**

---

## 📕 LAB 3 HOMEWORK — 53 Bài Thiết Kế Mức Cổng (Gate-Level Verilog)

> Toàn bộ 53 bài (Part A–G) kiểm chứng qua **58 testbench tự kiểm tra trên EDA Playground** (`58/58 PASS, 0 mismatches`, không nạp kit):

| Phần | Phạm vi | Nội dung cốt lõi & điều cần nhớ khi thi |
|---|---|---|
| **Part A (A1–A8)** | Cổng & Hàm Boolean | **NAND** và **NOR** là cổng phổ quát; SOP → NAND-NAND; POS → NOR-NOR; Majority (UDP); Parity chẵn/lẻ (XOR); Tri-state bus (`1'bz`). |
| **Part B (B1–B12)** | Mạch số học | HA/FA bằng 9 cổng NAND, Subtractor, RCA, Adder/Subtractor bù 2 (`B ^ sub + sub`), **Carry-Lookahead Adder (CLA)** ($G_i = A_i B_i, P_i = A_i \oplus B_i$), Comparator, Array Multiplier $2\times2$ & $4\times4$, BCD Adder (cộng `+6` nếu $> 9$), Negator bù 2. |
| **Part C (C1–C12)** | MUX, Decoder, Shifter, ALU | MUX cây phân cấp, dựng hàm Boolean bằng MUX, Decoder `2:4 → 4:16`, Priority Encoder, 7-Seg Active-Low, **Binary ↔ Gray** (`G = B ^ (B >> 1)`), **Barrel Shifter**, Gate-level 4-bit ALU. |
| **Part D (D1–D5)** | Latch & Flip-Flop từ cổng | SR Latch (NOR/NAND), Gated D Latch, Master-Slave DFF, **6-NAND Edge-Triggered DFF** có Preset/Clear, dựng JK & T FF từ DFF. |
| **Part E (E1–E11)** | Thanh ghi & Bộ đếm | Register Load-Enable, SIPO, Universal Shift Register `74194`, Ripple vs Synchronous Counter, BCD Counter, Ring & Johnson Counter, Gray Counter, 4-bit LFSR. |
| **Part F (F1–F3)** | FSM & Cộng nối tiếp | Moore vs Mealy `"101"`, Bit-Serial Adder (1 Full Adder + 1 Carry FF). |
| **Part G (G1–G2)** | Debug & Capstone | Sửa bug code Lab 1 + dựng **4-bit Accumulator Datapath** (`Acc <= Acc + Data`). |

---

## 📒 LAB 4 — 10 Viên Gạch Xây Dựng CPU MIPS (CPU Building Blocks)

### 🎯 Hiểu cốt lõi
Chia nhỏ CPU MIPS 32-bit thành **10 khối độc lập** (Buổi 1: Exp 1–5 khối Fetch; Buổi 2: Exp 6–10 khối Execute & Memory) — nạp từng `.sof` (`lab4_e1_top.sof` → `lab4_e10_top.sof` trong `Lab4\Quartus_Code\Lab4_sofs\`) để kiểm chứng tận tay trên DE2-115!

### 🎮 Chi Tiết Bấm Từng Exercise (Exp 1 → Exp 10)

| Exp | File `.sof` & Khối | Bấm / Gạt gì trên DE2-115 | Màn hình HEX & LED hiện ra gì + Ví dụ test thật |
|---|---|---|---|
| **Exp 1** | `lab4_e1_top.sof`<br>**PC Register (`flopenr`)** | • `SW[17:0]` = giá trị muốn nạp vào PC<br>• `KEY[0]` = **Load** (tạo 1 xung enable)<br>• `KEY[1]` = **Reset** (`PC = 0`) | • `HEX7..HEX0` = giá trị 32-bit của PC (`q`).<br>• `LEDR = SW`; `LEDG[0]` sáng khi giữ `KEY[0]`.<br>• *Test thật:* Gạt `SW[3:0]=1111`, bấm `KEY[0]` → **`HEX7..0 = 0000000F`**. |
| **Exp 2** | `lab4_e2_top.sof`<br>**32-bit Adder (`adder`)** | • `SW[15:8]` = số có dấu 8-bit **a** (tự mở rộng dấu lên 32-bit)<br>• `SW[7:0]` = số có dấu 8-bit **b**<br>• `SW[17]` = `0` xem 16 bit thấp `y[15:0]`; `1` xem 16 bit cao `y[31:16]` | • `HEX7..6 = a`, `HEX5..4 = b`, `HEX3..0 = y` (16 bit thấp hoặc cao).<br>• *Test thật:* `a=0x12`, `b=0x36` → **`12 36 0048`**; `a=0x72`, `b=0x36` → **`72 36 00A8`**. |
| **Exp 3** | `lab4_e3_top.sof`<br>**Vòng lặp `PC = PC + 4`** | • `SW[17] = 0`: bấm `KEY[0]` để tăng +4 từng bước<br>• `SW[17] = 1`: tự động tăng +4 mỗi giây (1 Hz)<br>• `KEY[1]` = Reset về `0` | • `HEX7..4 = pc[15:0]`, `HEX3..0 = pcplus4[15:0]` (luôn lớn hơn `pc` đúng `+4`!).<br>• `LEDR[7:0] = pc[7:0]`; `LEDG[0]` đảo trạng thái mỗi bước.<br>• *Test thật:* **`0004 0008`** → **`0014 0018`**. |
| **Exp 4** | `lab4_e4_top.sof`<br>**Instruction ROM (`imem`)** | • `SW[5:0]` = chỉ số **word** (`0..63`, địa chỉ byte = `word × 4`) | • `HEX7..0` = mã máy 32-bit của lệnh MIPS lưu trong `lab4_prog.dat`.<br>• *Test thật:* `SW=0` → **`20080020`** (`addi $t0,$0,32`); `SW=1` → **`20090037`** (`addi $t1,$0,55`). |
| **Exp 5** | `lab4_e5_top.sof`<br>**Khối Fetch hoàn chỉnh** | • `SW[17]` = `0` bấm `KEY[0]` từng lệnh / `1` chạy tự động 1 Hz<br>• `SW[16]` = `0` xem **lệnh `instr`** / `1` xem **địa chỉ `PC`**<br>• `KEY[1]` = Reset | • `HEX7..0` = lệnh `instr` (khi `SW16=0`) hoặc `PC` (khi `SW16=1`).<br>• `LEDR[7:0] = pc[7:0]`.<br>• *Test thật:* `PC=00` → **`20080020`**; bấm `KEY[0]` → `PC=04` → **`20090037`**. |
| **Exp 6** | `lab4_e6_top.sof`<br>**`signext`, `sl2`, `mux2`** | • `SW[15:0]` = hằng số 16-bit có dấu<br>• `SW[17] = 0` → xem **`SignImm`** (mở rộng dấu 32-bit)<br>• `SW[17] = 1` → xem **`SignImm << 2`** (dịch trái 2 bit) | • `HEX7..0` = kết quả 32-bit `y`.<br>• *Test thật:* Gạt `SW[15:0] = 0x8083`:<br>&nbsp;&nbsp;– `SW17=0` → **`FFFF8083`** (copy bit dấu `1` ra 16 bit cao).<br>&nbsp;&nbsp;– `SW17=1` → **`FFFE020C`** (nhân 4 chuẩn từng bit). |
| **Exp 7** | `lab4_e7_top.sof`<br>**Register File (`32×32`)** | • `SW[17:13]` = địa chỉ thanh ghi **A** (vừa là cổng ghi vừa là cổng đọc 1)<br>• `SW[12:8]` = địa chỉ thanh ghi **B** (cổng đọc 2)<br>• `SW[7:0]` = dữ liệu 8-bit muốn ghi<br>• `KEY[0]` = **Ghi `R[A] <= data`** | • `HEX7..4 = R[A][15:0]`, `HEX3..0 = R[B][15:0]`, `LEDG[0]` sáng khi bấm `KEY[0]`.<br>• *Test thật:* Ghi `R[1]=0x05`, `R[2]=0x0A`, đặt `A=2, B=1` → **`000A 0005`** (đọc 2 cổng cùng lúc!); thử ghi vào `A=0` → `R[0]` vẫn luôn là **`0000`**. |
| **Exp 8** | `lab4_e8_top.sof`<br>**MIPS ALU 32-bit (`alu`)** | • `SW[17:15]` = **`ALUControl`**: `000` AND, `001` OR, `010` ADD, `110` SUB, `111` SLT<br>• `SW[13:7]` = **a** (7-bit có dấu), `SW[6:0]` = **b** (7-bit có dấu)<br>• `SW[14]` = `0` xem **kết quả** / `1` xem `{a, b}` | • `HEX7..0` = kết quả 32-bit `result`.<br>• **`LEDG[0]` = cờ `Zero`** (sáng khi `result == 0`).<br>• *Test thật:* Đặt `a=5, b=5`:<br>&nbsp;&nbsp;– `SW[17:15]=010` (ADD) → **`0000000A`**, `LEDG0` tắt.<br>&nbsp;&nbsp;– `SW[17:15]=110` (SUB) → **`00000000`**, **`LEDG0` (Zero) sáng!** |
| **Exp 9** | `lab4_e9_top.sof`<br>**Data Memory (`dmem`)** | • `SW[13:8]` = chỉ số word (`0..63`)<br>• `SW[7:0]` = dữ liệu 8-bit muốn ghi<br>• `SW[17]` = **Write Enable (`we`)**<br>• `KEY[0]` = **Ghi vào RAM** (chỉ ghi khi `SW17=1`) | • `HEX7..0` = dữ liệu đọc ra tại địa chỉ đó (`ReadData`).<br>• `LEDG[0]` sáng khi `SW17=1` (cho phép ghi).<br>• *Test thật:* Chọn word 1, `SW[7:0]=0x93`, bật `SW17=1` bấm `KEY0` → **`00000093`**; tắt `SW17=0` và hạ `SW[7:0]=0` → RAM vẫn giữ nguyên **`00000093`**! |
| **Exp 10** | `lab4_e10_top.sof`<br>**R-Type Datapath (`RegFile + ALU`)** | • `SW[17:15]` = `ALUControl` (`010`=ADD, `110`=SUB...)<br>• `SW[14:10]` = **`rd`**, `SW[9:5]` = **`rs`**, `SW[4:0]` = **`rt`**<br>• **`KEY[2]`** = Nạp giá trị khởi tạo `R[rd] <= SW[9:0]`<br>• **`KEY[0]`** = Thực thi lệnh **`R[rd] <= R[rs] op R[rt]`** | • `HEX7..4` = giá trị đang lưu trong `R[rd]`.<br>• `HEX3..0` = kết quả xem trước của ALU (`aluout`).<br>• `LEDG[0]` = cờ `Zero`.<br>• *Test thật:* Dùng `KEY[2]` nạp `$1=5`, `$2=3` → đặt `rd=3, rs=1, rt=2, op=010 (ADD)` → `HEX3..0` báo trước `0008` → bấm `KEY[0]` → **`HEX7..0 = 0008 0008`**! |

---

## 📓 LAB 5 — CPU MIPS Single-Cycle (Đơn Chu Kỳ)

### 🎯 Hiểu cốt lõi
- Ghép toàn bộ 10 khối Lab 4 + **Control Unit (`maindec` + `aludec`)** thành CPU MIPS 32-bit chạy **1 lệnh / 1 chu kỳ clock** ($\text{CPI} = 1$).
- **Nhược điểm:** Chu kỳ clock phải dài bằng lệnh chậm nhất (`lw`).
- **Exp 1–4 & 6 (Mô phỏng Icarus Verilog):** Verify từng khối (Exp 1), Control Unit 11 hàng bảng chân trị (Exp 2), chương trình nhỏ ALU/Mem/Branch (Exp 3), benchmark `memfile.dat` ghi `7` vào `Mem[84]` (Exp 4), và mở rộng thêm 2 lệnh mới **`bne`** (dùng `~Zero`) + **`ori`** (dùng Zero-Extension `{16'b0, imm}`) ở Exp 6.

### 🎮 Hướng Dẫn Bấm Trên Kit DE2-115 (Exp 5 — `lab8_top.v`)

- **Nút điều khiển & Chọn chương trình:**
  - `KEY[1]` = **RESET** (`PC = 0`, số lệnh về `0`, tắt đèn `PASS`).
  - `KEY[0]` = **STEP** (chạy đúng **1 lệnh** mỗi lần bấm, khi `SW[17] = 0`).
  - `SW[17]` = **RUN** (`0` = Step từng lệnh, `1` = Chạy liên tục).
  - `SW[16]` = **Tốc độ RUN** (`0` = **2 lệnh/giây**, `1` = **50 lệnh/giây**).
  - `SW[12]` = **Chọn chương trình ROM** (`0` = `memfile.dat`, `1` = `fib.dat` Fibonacci) → **Nhớ bấm `KEY[1]` (RESET) sau khi đổi `SW[12]`!**
- **Chọn nội dung xem trên `HEX7..HEX0` bằng `SW[15:13]`:**
  - `000`: **PC** · `001`: **Instruction** · `010`: **ALU Result / DataAdr** · `011`: **WriteData**
  - `100`: **Thanh ghi `R[SW[4:0]]`** · `101`: **Bộ nhớ `Mem[SW[10:5]]`** · `110`: **Số lệnh đã chạy** · `111`: **ReadData**
- **Ý nghĩa đèn LED:**
  - `LEDG[0]` = **PASS** (sáng khi chương trình ghi thành công `7` vào địa chỉ byte `84`!).
  - `LEDG[7]` = **HALTED** (sáng khi chương trình rơi vào vòng lặp dừng `end: j end`, dùng cho `fib.dat`).
  - `LEDG[8]` = nhấp nháy mỗi lệnh chạy; `LEDG[1]` = `MemWrite`; `LEDG[2]` = `RegWrite`.
  - `LEDR[8:0]` = 9 tín hiệu điều khiển `{PCSrc, Zero, Jump, Branch, MemtoReg, MemWrite, ALUSrc, RegDst, RegWrite}`; `LEDR[11:9]` = `ALUControl`.
- **Cách demo 2 bài thật ăn điểm:**
  1. **Bài `memfile.dat`:** Gạt `SW[12]=0`, bấm `KEY[1]` Reset → gạt `SW[17]=1` (chạy) → vài giây sau **`LEDG[0]` (PASS) bật sáng!** Gạt `SW[15:13]=101`, chọn word 21 (`SW[10:5]=010101`) → `HEX7..0 = 00000007`.
  2. **Bài Fibonacci (`fib.dat`):** Gạt `SW[12]=1`, bấm `KEY[1]` Reset → gạt `SW[17]=1, SW[16]=1` (chạy nhanh) → **`LEDG[7]` (HALT) sáng**, đọc kết quả Fibonacci ra **`00000015`** (= 21 thập phân!).

---

## 📔 LAB 6 — CPU MIPS Multi-Cycle (Đa Chu Kỳ)

### 🎯 Hiểu cốt lõi
- Gộp `IMEM + DMEM` thành **1 bộ nhớ chung (`mem`)**, dùng chung **1 ALU duy nhất**, thêm 5 thanh ghi trung gian (`IR, Data, A, B, ALUOut`) và thay bộ giải mã tổ hợp bằng **Moore FSM 12 trạng thái (`S0..S11`)**.
- Tiết kiệm **629 LEs (-11.1%)** so với Lab 5 (`5,016 LEs`), mỗi lệnh tốn **3–5 chu kỳ** (`j/beq = 3`, `R-type/addi/sw = 4`, `lw = 5`), chạy `memfile.dat` hết **62 chu kỳ (`CPI = 3.875`)**.

### 🧠 Tóm tắt 12 trạng thái Moore FSM (`LEDR[3:0]`)
`S0 (0)` Fetch → `S1 (1)` Decode → rẽ nhánh:
- `lw/sw`: `S2 (2)` MemAdr → `S3 (3)` MemRd → `S4 (4)` MemWB (hoặc `S5 (5)` MemWr)
- `R-type`: `S6 (6)` Execute → `S7 (7)` ALUWB
- `beq`: `S8 (8)` Branch
- `addi`: `S9 (9)` ADDIEx → `S10 (A)` ADDIWB
- `j`: `S11 (B)` Jump

### 🎮 Hướng Dẫn Bấm Trên Kit DE2-115 (Exercise 11 — `top_de2_115.v`)

- **Nút bấm & Chế độ chạy:**
  - `KEY[0]` = **RESET** (đưa PC, FSM, `cycles`, `DONE` về `0`).
  - `KEY[1]` = **STEP 1 chu kỳ CPU** (khi `SW[9] = 0`).
  - `SW[9]` = **RUN** (`0` = bấm `KEY[1]` từng chu kỳ, `1` = chạy tự động chậm ~**2.98 Hz** → ~21 giây xong 62 chu kỳ).
- **Chọn nội dung xem trên `HEX7..HEX0` bằng `SW[7:5]` (kết hợp địa chỉ `SW[4:0]`):**
  - `000`: **PC** · `001`: **IR** (lệnh hiện tại) · `010`: **ALUOut** · `011`: **Thanh ghi `R[SW[4:0]]`**
  - `100`: **Bộ nhớ `Mem[SW[4:0] × 4]`** · `101`: **Số chu kỳ `cycles`** · `110`: **Adr** · `111`: **WriteData**
- **Ý nghĩa đèn LED đỏ (`LEDR`):**
  - `LEDR[3:0]` = **Trạng thái FSM 4-bit (`S0..S11`)** — nhìn thấy đèn nhảy từng trạng thái rất rõ!
  - `LEDR[7]` = **Nhịp xung CPU clock** (chớp ~3 lần/giây khi RUN).
  - `LEDR[8]` = **`MemWrite`** (chớp lên khi lệnh `sw` ghi vào bộ nhớ).
  - **`LEDR[9]` = `DONE`** (bật sáng và giữ luôn khi CPU ghi thành công `7` vào `Mem[84]`!).
- **Kịch bản demo chuẩn 3 bước (đã chụp thật):**
  1. Gạt hết SW xuống `0`, bấm `KEY[0]` (Reset) → gạt **`SW[9] = 1`** (RUN) → chờ ~21 giây thấy **`LEDR[9]` (DONE) bật sáng!** (nếu gạt `SW[7:5]=101` xem `cycles` sẽ thấy đạt mốc `0000003E` = 62 chu kỳ).
  2. **Kiểm tra `Mem[84]`:** Gạt **`SW[7:5] = 100`** + **`SW[4:0] = 10101`** (21 thập phân: bật `SW4, SW2, SW0`, vì $21 \times 4 = 84$) → **`HEX7..0 = 00000007`!**
  3. **Kiểm tra thanh ghi `$7` (`R[7]`):** Gạt **`SW[9] = 0`** (dừng) + **`SW[7:5] = 011`** + **`SW[4:0] = 00111`** (bật `SW2, SW1, SW0`) → **`HEX7..0 = 00000007`!**

---

## 📓 LAB 7 — CPU MIPS Pipelined 5 Tầng (Đường Ống & Hazard Unit)

### 🎯 Hiểu cốt lõi
- Chạy song song **5 lệnh cùng lúc** qua 5 tầng **`IF → ID → EX → MEM → WB`** ngăn bởi 4 thanh ghi pipeline.
- **Ex 1–12 (Mô phỏng Icarus Verilog):** Xây dựng từng bước từ thanh ghi có stall/clear (`flopenrc`, Ex 1), bộ so sánh nhánh sớm `eqcmp` (Ex 2), `regfile` ghi cạnh xuống `negedge clk` (Ex 3), Control Pipeline (Ex 4), 5 tầng datapath (Ex 5–8), lần lượt gắn Forwarding (Ex 9), Load-Use Stall (Ex 10), Early Branch & Flush (Ex 11), và thử tiêm lỗi đa chương trình (Ex 12).
- **Tổng hợp Quartus (đã sửa lỗi M9K bằng `(* ramstyle = "logic" *)`):** **`4,584 LEs`, `2,972 Regs`, `0 memory bits`**, chạy xong chương trình chỉ trong **25 chu kỳ (`0x19`) — nhanh gấp 2.48× Lab 6!**

### 🧠 3 Cơ Chế Của `hazard.v` (Trọng Tâm Thi Cuối Kỳ)
1. **EX/MEM → EX Data Hazard:** `ForwardAE/BE = 10` (lấy `ALUOutM`, ưu tiên cao nhất) hoặc `01` (lấy `ResultW`). Luôn kiểm tra `WriteReg != 0`.
2. **Load-Use Hazard (`lw`):** Phát hiện `MemtoRegE && (rtE == rsD || rtE == rtD)` → bật `StallF=1, StallD=1, FlushE=1` (chèn 1 bong bóng NOP).
3. **Control Hazard (`beq`, `j`):** So sánh nhánh sớm ngay tầng ID (`eqcmp` + `ForwardAD/BD` + `BranchStall`), khi nhảy bật `FlushD=1` xóa lệnh lỡ fetch nhầm.

### 🎮 Hướng Dẫn Bấm Trên Kit DE2-115 (Exercise 13 — `top_de2_115.v`)

- **Nút bấm & Chế độ chạy (giống hệt Lab 6 nên cực dễ nhớ!):**
  - `KEY[0]` = **RESET** (xóa toàn bộ pipeline, `cycles`, `DONE`).
  - `KEY[1]` = **STEP 1 chu kỳ CPU** (khi `SW[9] = 0`).
  - `SW[9]` = **RUN** (`0` = bấm `KEY[1]` từng bước, `1` = tự động chạy ~**3 Hz** → chỉ **~8 giây** là xong 25 chu kỳ!).
- **Chọn nội dung xem trên `HEX7..HEX0` bằng `SW[7:5]` (kết hợp `SW[4:0]`):**
  - `000`: **`PCF`** (PC tầng Fetch) · `001`: **`InstrD`** (lệnh tầng Decode) · `010`: **`ALUOutM`** · `011`: **Thanh ghi `R[SW[4:0]]`**
  - `100`: **Bộ nhớ `Mem[SW[4:0] × 4]`** · `101`: **Số chu kỳ `cycles`** · `110`: **`DataAdrM`** · `111`: **`WriteDataM`**
- **Ý nghĩa đèn LED quan sát Hazard trực tiếp trên phần cứng (rất ngầu khi demo!):**
  - `LEDR[0]` = **`StallD`** (chớp khi gặp Load-Use Stall!)
  - `LEDR[1]` = **`FlushE`** (chớp khi chèn NOP vào tầng EX!)
  - `LEDR[2]` = **`FlushD`** (chớp khi nhảy nhánh `beq`/`j` xóa lệnh tầng ID!)
  - `LEDR[3]` = **`ForwardAD | ForwardBD`** (forward cho nhánh ở tầng ID)
  - `LEDG[1:0]` = **`ForwardAE`**, `LEDG[3:2]` = **`ForwardBE`** (forward cho ALU ở tầng EX!)
  - `LEDR[7]` = **CPU clock** · `LEDR[8]` = **`MemWrite`**
  - **`LEDR[9]` (đỏ) & `LEDG[8]` (xanh) = `DONE`** (cả 2 cùng sáng khi ghi `7` vào `Mem[84]`!).
- **Kịch bản demo chuẩn 3 bước (đã chạy thật):**
  1. Gạt hết SW xuống `0`, bấm `KEY[0]` (Reset) → gạt **`SW[9] = 1`** (RUN) → chờ **~8 giây** thấy **cả `LEDR[9]` và `LEDG[8]` cùng bật sáng!** Khi chương trình lặp ở lệnh dừng, `HEX7..0` hiện **`0000004C`** và `LEDR[2]` (`FlushD`) sáng báo lệnh jump đang flush pipeline!
  2. **Kiểm tra `Mem[84]`:** Gạt `SW[9]=0` (hoặc giữ `1` vẫn xem được), gạt **`SW[7:5] = 100`** + **`SW[4:0] = 10101`** (`SW4, SW2, SW0` = word 21) → **`HEX7..0 = 00000007`!**
  3. **Kiểm tra thanh ghi `$7`:** Gạt **`SW[7:5] = 011`** + **`SW[4:0] = 00111`** (`SW2, SW1, SW0` = `$7`) → **`HEX7..0 = 00000007`!**

### 🏆 So Sánh 3 Thế Hệ CPU MIPS (Lab 5 vs Lab 6 vs Lab 7)

| Tiêu chí (Quartus 20.1 trên DE2-115) | Lab 5: Single-Cycle | Lab 6: Multi-Cycle | Lab 7: 5-Stage Pipelined |
|---|---|---|---|
| **Logic Elements (LEs)** | `5,645` (5%) | `5,016` (4%) | **`4,584` (4%)** |
| **Dedicated Registers** | `3,206` | `3,521` | `2,972` |
| **Embedded Memory Bits** | `0` | `2,048` | `0` (`ramstyle=logic`) |
| **Số chu kỳ chạy `memfile`** | `18 cycles` (clock rất dài) | `62 cycles` (`CPI=3.875`) | **`25 cycles`** (**nhanh gấp 2.48× Lab 6!**) |

---

## 📘 BÀI 8 / MIDTERM PROJECT TOPIC 7 — Async FIFO, CDC Gray Code & AMBA APB4

### 🎯 Hiểu cốt lõi
- Nối 2 miền xung nhịp **hoàn toàn độc lập** (`CLOCK_50` cho Domain A/APB và `CLOCK2_50` cho Domain B/Worker) bằng **2 con Async FIFO (TX & RX)** sâu 16 từ, chuẩn **Clifford Cummings (2002)**.
- **4 quy tắc vàng CDC:**
  1. Con trỏ Binary đổi nhiều bit cùng lúc → lỗi đồng bộ giữa 2 miền clock.
  2. **Gray Code (`g = b ^ (b >> 1)`)** chỉ đổi đúng **1 bit/bước** → đồng bộ qua **2-FF Synchronizer** không bao giờ ra giá trị rác.
  3. Con trỏ rộng **5 bit** (`[4:0]`) cho FIFO sâu $16 = 2^4$: **Empty** khi giống cả 5 bit (`rgray == wq2_rgray`), **Full** khi **2 bit MSB đảo nhau & 3 bit LSB giống nhau** (`wgray == {~rq2_wgray[4:3], rq2_wgray[2:0]}`).
  4. **AMBA APB4** (`SETUP → ACCESS`): 6 thanh ghi `0x00 TXDATA`, `0x04 RXDATA`, `0x08 STATUS`, `0x0C CTRL`, `0x10 THRESH`, `0x14 ID = "FIF1"`.
- **Tài nguyên sạch (không SignalTap):** **`668 LEs`, `356 Regs`, `512 mem bits`, $F_{\max} = 88.9 / 92.0\text{ MHz}$**, `37 synchronizer chains`, `0` lỗi CDC, đã chụp **SignalTap II 2 miền clock thật trên chip**!

### 🎮 Hướng Dẫn Bấm Demo 3 Case Trên Kit DE2-115 (`de2_115_top.v`)

- **Nút bấm & Switch điều khiển:**
  - `KEY[0]` = **RESET** toàn hệ thống (xóa cả 2 miền clock + bộ đếm từ về `0000`).
  - `SW[1:0]` = **Chọn phép xử lý `OP` của Worker ở Domain B:**
    - `00`: **Pass** (trả nguyên vẹn `x`)
    - `01`: **+1** (trả về `x + 1`)
    - `10`: **Invert** (đảo bit `~x`)
    - `11`: **Byte-Swap** (đổi 2 byte cao/thấp `{x[7:0], x[15:8]}`)
  - `SW[7:2]` = **`PACE`** (chỉnh tốc độ Worker chậm lại để dễ nhìn bằng mắt thường; mặc định gạt vài switch lên cho chậm).
  - `SW[17]` = **Pause Worker** (`0` = Worker chạy bình thường, `1` = tạm dừng Worker ở Domain B để ép đầy TX FIFO!).
- **Hiển thị ra:**
  - `HEX7..HEX4` = Tổng số từ đã nhận thành công từ RX FIFO (dạng Hex).
  - `HEX3..HEX0` = Giá trị 16-bit của **từ cuối cùng** vừa đọc từ RX FIFO.
  - `LEDR[4:0]` = Mức đầy **TX FIFO** (`0..16`, `LEDR4` sáng = `10000` = đầy 16/16 từ!).
  - `LEDR[12:8]` = Mức đầy **RX FIFO** (`0..16`).
  - `LEDG[0]` = Báo lỗi APB Bus (`PSLVERR`, phải luôn **TẮT** = 0 lỗi!).
  - `LEDG[8]` = Báo ngắt watermark (`IRQ`).
- **Kịch bản demo chuẩn 3 Case (đã chụp thật nộp báo cáo):**
  1. **Case 1 (`OP = 00` Pass):** Để `SW[1:0] = 00`, `SW[17] = 0` → `HEX7..4` tăng đều (vd `002A`) và `HEX3..0` luôn bằng `HEX7..4 - 1` (`0029`, vì gửi từ `0000`), `LEDG[0]` tắt → **0 mất gói qua 2 miền clock!**
  2. **Case 2 (`OP = 10` Invert):** Gạt **`SW[1] = 1, SW[0] = 0`** → ví dụ lúc nhận từ thứ 74 (`HEX7..4 = 004A`, tức vừa gửi `0x0049`) thì **`HEX3..0 = FFB6`** (đúng `~0x0049 = 0xFFB6` từng bit!).
  3. **Case 3 (Pause Worker — Backpressure):** Gạt **`SW[17] = 1`** → `RX FIFO` rút sạch về `0` (`LEDR[12:8] = 00000`), trong khi `TX FIFO` nạp đầy đúng **16 từ (`LEDR[4]` sáng = `10000`)** rồi dừng an toàn nhờ cờ `TX_FULL`, không hề tràn hay mất dữ liệu! Gạt `SW[17] = 0` lại là hệ thống xả tiếp bình thường.

---

## 🛠️ Phụ Lục: Cheat-Sheet Verilog & Kit DE2-115 Bỏ Túi

### 1. Quy tắc vàng viết Verilog
| Loại mạch | Khối `always` | Phép gán | Lưu ý bắt buộc |
|---|---|---|---|
| **Tổ hợp (Combinational)** | `always @(*)` / `assign` | **Blocking (`=`)** | Gán đủ mọi nhánh (`else`/`default`) để **không sinh Latch**. |
| **Tuần tự (Flip-Flop)** | `always @(posedge clk ...)` | **Non-blocking (`<=`)** | Không trộn `=` và `<=` cùng 1 biến; không gán cùng 1 `reg` ở 2 khối `always`. |

### 2. Bẫy phần cứng DE2-115 & Quartus Prime 20.1
- **`KEY[3:0]` & `HEX[7:0]`:** **Active-Low** (`0` = nhấn / sáng, `1` = thả / tắt).
- **`SW[17:0]` & `LEDR/LEDG`:** **Active-High** (`1` = gạt lên / sáng).
- **Đường dẫn Quartus:** Không dấu, không khoảng trắng (`C:\DSD_Lab\...`), file `.qpf/.qsf` lưu **ASCII thuần (không BOM)**.
- **Lỗi Lab 7 M9K RAM:** Thêm `(* ramstyle = "logic" *)` vào `regfile_dbg.v` / `dmem_dbg.v` + `AUTO_RAM_RECOGNITION OFF` để ép đọc tổ hợp 0-cycle.
- **Lỗi Topic 7 Flow Summary:** Nhớ chạy `quartus_stp --disable` trước khi chụp báo cáo tài nguyên kẻo bị cộng thêm ~1,300 LEs của SignalTap II.

---

*Cập nhật lần cuối: 30/11/2026 — Đã bổ sung hướng dẫn chi tiết từng Exercise (bấm nút gì, gạt SW nào → LED & HEX hiện ra gì) đối chiếu trực tiếp từ code Verilog thật của cả 7 Lab + Project Topic 7.*
