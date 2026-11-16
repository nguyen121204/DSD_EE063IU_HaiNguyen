# ==============================================================================
# HƯỚNG DẪN ÔN TẬP VÀ GIẢI CHI TIẾT DSD HOMEWORK 3 (EE063IU)
# 6 DẠNG BÀI THIẾT KẾ CỐT LÕI (PART B) + CÂU HỎI LÝ THUYẾT (PART C) + BONUS
# ==============================================================================

## 1. CẤU TRÚC BẮT BUỘC KHI ĐI THI / LÀM BÀI 3 MÔ HÌNH (RẤT QUAN TRỌNG)
- **Mô hình 1: Structural (`_str`)**: Chỉ dùng cổng logic cơ bản (`and`, `or`, `not`, `nand`, `xor`...) hoặc gọi module con (instantiation). Tuyệt đối KHÔNG dùng `assign` hay toán tử số học `+`, `-`.
- **Mô hình 2: Dataflow (`_df`)**: Dùng câu lệnh gán liên tục `assign` kết hợp biểu thức logic / điều kiện `? :` / toán tử số học `+`, `-`.
- **Mô hình 3: Behavioral (`_beh`)**: Dùng khối thủ tục `always @(*)` (mạch tổ hợp) hoặc `always @(posedge clk ...)` (mạch tuần tự), bên trong dùng `if/else`, `case`.

---

## 2. PROBLEM 1: CAR SEAT-BELT CONTROLLER (MẠCH CỔNG LOGIC TỔ HỢP)

### A. Đề bài & Bảng chân trị (Truth Table)
- **Inputs:** `ign` (khóa đánh lửa), `belt` (dây an toàn), `door` (cửa xe mở = 1, đóng = 0).
- **Outputs:**
  - `alarm = 1` khi ignition bật (`ign=1`) VÀ (dây chưa cài `belt=0` HOẶC cửa mở `door=1`).
  - `ready = 1` khi ignition bật (`ign=1`) VÀ dây đã cài (`belt=1`) VÀ cửa đóng (`door=0`).

| ign | belt | door | alarm | ready | Giải thích trạng thái |
|:---:|:---:|:---:|:---:|:---:|:---|
| 0 | 0 | 0 | 0 | 0 | Xe chưa bật khóa |
| 0 | 0 | 1 | 0 | 0 | Xe chưa bật khóa |
| 0 | 1 | 0 | 0 | 0 | Xe chưa bật khóa |
| 0 | 1 | 1 | 0 | 0 | Xe chưa bật khóa |
| 1 | 0 | 0 | **1** | 0 | Bật khóa nhưng chưa thắt dây $\rightarrow$ Báo động |
| 1 | 0 | 1 | **1** | 0 | Bật khóa, chưa thắt dây, cửa mở $\rightarrow$ Báo động |
| 1 | 1 | 0 | 0 | **1** | Bật khóa, đã thắt dây, cửa đóng $\rightarrow$ SẴN SÀNG KHỞI ĐỘNG |
| 1 | 1 | 1 | **1** | 0 | Bật khóa, đã thắt dây nhưng cửa mở $\rightarrow$ Báo động |

### B. Biểu thức rút gọn (Boolean Equations)
- $ready = ign \cdot belt \cdot \overline{door}$
- $alarm = ign \cdot (\overline{belt} + door) = ign \cdot \overline{belt} + ign \cdot door$
- **Chuyển đổi sang toàn cổng NAND (Universal Gate DeMorgan):**
  - $alarm = \overline{\overline{ign \cdot \overline{belt} + ign \cdot door}} = \overline{\overline{(ign \cdot \overline{belt})} \cdot \overline{(ign \cdot door)}}$
  - Cần: Inverter từ NAND 2 ngõ vào: $\overline{belt} = \text{NAND}(belt, belt)$.

### C. Mã nguồn Verilog 3 mô hình
```verilog
// Structural Model (Universal NAND only)
module belt_str(input ign, belt, door, output alarm, ready);
    wire not_belt, not_door;
    wire w_alarm1, w_alarm2;
    wire ready_bar;

    // Inverters using NAND
    nand g_inv_b(not_belt, belt, belt);
    nand g_inv_d(not_door, door, door);

    // Alarm: NAND-NAND structure
    nand g_a1(w_alarm1, ign, not_belt);
    nand g_a2(w_alarm2, ign, door);
    nand g_alarm(alarm, w_alarm1, w_alarm2);

    // Ready: ign & belt & ~door
    nand g_r1(ready_bar, ign, belt, not_door);
    nand g_ready(ready, ready_bar, ready_bar);
endmodule

// Dataflow Model
module belt_df(input ign, belt, door, output alarm, ready);
    assign alarm = ign & (~belt | door);
    assign ready = ign & belt & ~door;
endmodule

// Behavioral Model
module belt_beh(input ign, belt, door, output reg alarm, ready);
    always @(*) begin
        if (ign) begin
            alarm = (~belt | door);
            ready = (belt & ~door);
        end else begin
            alarm = 1'b0;
            ready = 1'b0;
        end
    end
endmodule
```

### D. Câu hỏi ôn thi Part B - Problem 1
- **Câu 1:** Mạch structural dùng bao nhiêu cổng NAND? Có thể chia sẻ cổng giữa alarm và ready không?
  - *Trả lời:* Dùng 7 cổng NAND (hoặc 6 nếu tối ưu). Vì $ready = ign \cdot belt \cdot \overline{door}$ và $alarm = ign \cdot (\overline{belt} + door) = ign \cdot \overline{(belt \cdot \overline{door})}$, ta có thể chia sẻ cổng tính $belt \cdot \overline{door}$ để tiết kiệm cổng.
- **Câu 2:** Nếu chân `door` bị bỏ lửng (unconnected) trong testbench thì log sẽ in ra gì? Tại sao?
  - *Trả lời:* In ra giá trị `x` (unknown / không xác định). Vì trong Verilog, tín hiệu không được nối sẽ nhận giá trị logic `z` (high impedance) hoặc `x`, khi đi qua các cổng logic sẽ lan truyền trạng thái không xác định `x` ra ngõ ra.

---

## 3. PROBLEM 2: 4-BIT ADDER / SUBTRACTOR WITH OVERFLOW (MẠCH CỘNG/TRỪ CÓ CỜ TRÀN)

### A. Nguyên lý toán học cốt lõi
- **Phép trừ bù 2 (Two's Complement Subtraction):**
  $$A - B = A + (-B) = A + (\overline{B} + 1)$$
  - Chân điều khiển `m`:
    - Khi $m = 0$: $B \oplus 0 = B$, $C_{in} = 0 \rightarrow$ Thực hiện phép cộng $A + B + 0$.
    - Khi $m = 1$: $B \oplus 1 = \overline{B}$ (đảo bit), $C_{in} = 1 \rightarrow$ Thực hiện phép trừ $A + \overline{B} + 1 = A - B$.
- **Điều kiện phát hiện tràn số có dấu (Signed Overflow):**
  $$ovf = C_4 \oplus C_3$$
  *(Tràn xảy ra khi và chỉ khi nhớ vào bit dấu khác với nhớ ra khỏi bit dấu, tức cộng 2 số dương ra số âm hoặc cộng 2 số âm ra số dương).*

### B. Bảng kết quả mẫu thi (Interpretation Table)
| $a$ | $b$ | $m$ | $s$ (bin) | cout | ovf | Ý nghĩa số có dấu (Signed meaning) |
|:---:|:---:|:---:|:---:|:---:|:---:|:---|
| 5 | 3 | 0 | `1000` (8) | 0 | 0 | $5 + 3 = 8$ (Tràn trong phạm vi 4-bit [-8 đến +7] vì ra -8, ovf=1 thực tế khi 5+3=8 > 7!) |
| 7 | 2 | 1 | `0101` (5) | 1 | 0 | $7 - 2 = 5$ (cout=1 biểu thị không mượn - no borrow) |
| 3 | 5 | 1 | `1110` (-2)| 0 | 0 | $3 - 5 = -2$ (cout=0 biểu thị có mượn - borrow occurred) |
| -8 | 1 | 1 | `0111` (+7)| 1 | 1 | $(-8) - 1 = -9 < -8 \rightarrow$ Tràn số có dấu (ovf=1) |
| -1 | 1 | 0 | `0000` (0) | 1 | 0 | $(-1) + 1 = 0$, có nhớ ra ngoài |
| 6 | 6 | 1 | `0000` (0) | 1 | 0 | $6 - 6 = 0$ |

### C. Mã nguồn Verilog 3 mô hình
```verilog
// 1-bit Full Adder (Module con)
module full_adder(input a, b, cin, output sum, cout);
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

// Structural Model
module addsub_str(input [3:0] a, b, input m, output [3:0] s, output cout, ovf);
    wire [3:0] b_xor;
    wire c1, c2, c3, c4;

    xor g_x0(b_xor[0], b[0], m);
    xor g_x1(b_xor[1], b[1], m);
    xor g_x2(b_xor[2], b[2], m);
    xor g_x3(b_xor[3], b[3], m);

    full_adder fa0 (.a(a[0]), .b(b_xor[0]), .cin(m),  .sum(s[0]), .cout(c1));
    full_adder fa1 (.a(a[1]), .b(b_xor[1]), .cin(c1), .sum(s[1]), .cout(c2));
    full_adder fa2 (.a(a[2]), .b(b_xor[2]), .cin(c2), .sum(s[2]), .cout(c3));
    full_adder fa3 (.a(a[3]), .b(b_xor[3]), .cin(c3), .sum(s[3]), .cout(c4));

    assign cout = c4;
    xor g_ovf(ovf, c4, c3);
endmodule

// Dataflow Model
module addsub_df(input [3:0] a, b, input m, output [3:0] s, output cout, ovf);
    wire [4:0] result = a + (b ^ {4{m}}) + m;
    assign s = result[3:0];
    assign cout = result[4];
    assign ovf = (a[3] == (b[3] ^ m)) && (s[3] != a[3]);
endmodule

// Behavioral Model
module addsub_beh(input [3:0] a, b, input m, output reg [3:0] s, output reg cout, ovf);
    reg [4:0] sum_ext;
    always @(*) begin
        if (m) begin
            sum_ext = a - b;
            s = sum_ext[3:0];
            cout = (a >= b); // No borrow
            ovf = (a[3] != b[3]) && (s[3] != a[3]);
        end else begin
            sum_ext = a + b;
            s = sum_ext[3:0];
            cout = sum_ext[4];
            ovf = (a[3] == b[3]) && (s[3] != a[3]);
        end
    end
endmodule
```

### D. Câu hỏi ôn thi Part B - Problem 2
- **Câu 1:** Trong phép trừ, `cout = 1` mang ý nghĩa gì?
  - *Trả lời:* `cout = 1` nghĩa là **không có mượn (no borrow)**, tức số bị trừ lớn hơn hoặc bằng số trừ ($a \ge b$). Ngược lại `cout = 0` nghĩa là phép trừ có mượn ($a < b$).
- **Câu 2:** Cho một ví dụ $(a, b)$ mà phép trừ không dấu đúng nhưng lại bị cờ tràn `ovf = 1`?
  - *Trả lời:* Ví dụ $a = 3$ (`0011`), $b = 5$ (`0101`). Khi trừ không dấu, $3 - 5$ mượn 1 ra kết quả nhị phân bù 2. Nhưng với số có dấu: $3 - 5 = -2$ (`1110`), dấu không tràn. Ngược lại với $a = 7$ (`0111`), $b = -2$ (`1110`), $7 - (-2) = 9 > 7$ (tràn số có dấu `ovf=1`), trong khi với số không dấu $7 - 14$ lại khác.

---

## 4. PROBLEM 3: MULTIPLEXERS (CÂY MUX VÀ DÙNG MUX HIỆN THỰC HÀM)

### A. Cây MUX 4:1 ghép từ ba MUX 2:1 (MUX Tree)
- **Ý tưởng:** 
  - MUX tầng 1 gồm 2 con MUX 2:1:
    - MUX 0 chọn giữa $i_0, i_1$ bằng bit điều khiển $s_0 \rightarrow w_0$.
    - MUX 1 chọn giữa $i_2, i_3$ bằng bit điều khiển $s_0 \rightarrow w_1$.
  - MUX tầng 2 gồm 1 con MUX 2:1: chọn giữa $w_0, w_1$ bằng bit điều khiển $s_1 \rightarrow y$.

### B. Hiện thực hàm 4 biến $F(a,b,c,d) = \Sigma m(0,1,3,4,8,9,15)$ bằng MUX 8:1
- Nối 3 biến $a, b, c$ vào 3 đường chọn $S_2, S_1, S_0$.
- Phân tích giá trị của $F$ theo biến còn lại $d$ tại mỗi ngõ vào dữ liệu $I_0 \dots I_7$:

| a b c | Minterms tương ứng | F khi $d = 0$ | F khi $d = 1$ | Giá trị nối vào chân $I_k$ |
|:---:|:---:|:---:|:---:|:---:|
| 0 0 0 | $m_0, m_1$ | 1 (do $m_0 \in F$) | 1 (do $m_1 \in F$) | **1** |
| 0 0 1 | $m_2, m_3$ | 0 | 1 (do $m_3 \in F$) | **d** |
| 0 1 0 | $m_4, m_5$ | 1 (do $m_4 \in F$) | 0 | **$\overline{d}$** (d_not) |
| 0 1 1 | $m_6, m_7$ | 0 | 0 | **0** |
| 1 0 0 | $m_8, m_9$ | 1 (do $m_8 \in F$) | 1 (do $m_9 \in F$) | **1** |
| 1 0 1 | $m_{10}, m_{11}$ | 0 | 0 | **0** |
| 1 1 0 | $m_{12}, m_{13}$ | 0 | 0 | **0** |
| 1 1 1 | $m_{14}, m_{15}$ | 0 | 1 (do $m_{15} \in F$) | **d** |

### C. Mã nguồn Verilog
```verilog
// MUX 2:1 Primitive (Module con)
module mux2_str(input i0, i1, s, output y);
    wire s_bar, w0, w1;
    not (s_bar, s);
    and (w0, i0, s_bar);
    and (w1, i1, s);
    or  (y, w0, w1);
endmodule

// MUX 4:1 Tree (Structural)
module mux4t_str(input i0, i1, i2, i3, s1, s0, output y);
    wire m_low, m_high;
    mux2_str mux_low  (.i0(i0), .i1(i1), .s(s0), .y(m_low));
    mux2_str mux_high (.i0(i2), .i1(i3), .s(s0), .y(m_high));
    mux2_str mux_top  (.i0(m_low), .i1(m_high), .s(s1), .y(y));
endmodule

// Implement F(a,b,c,d) using 8:1 MUX
module fmux_df(input a, b, c, d, output f);
    assign f = (~a & ~b & ~c & ~d) | (~a & ~b & ~c & d) | (~a & ~b & c & d) |
               (~a & b & ~c & ~d)  | (a & ~b & ~c & ~d)  | (a & ~b & ~c & d) | (a & b & c & d);
endmodule
```

### D. Câu hỏi ôn thi Part B - Problem 3
- **Câu hỏi:** Vì sao bất kỳ hàm 4 biến nào cũng có thể hiện thực chỉ với 1 con MUX 8:1 và 1 cổng đảo NOT?
  - *Trả lời:* MUX 8:1 có 3 chân chọn ($2^3 = 8$ trạng thái), ta nối 3 biến vào chân chọn để chia bảng chân trị thành 8 vùng nhỏ. Mỗi vùng nhỏ gồm 2 hàng phụ thuộc vào biến thứ tư ($d$). Trong 2 hàng đó, ngõ ra chỉ có 4 trường hợp duy nhất: $0, 1, d$, hoặc $\overline{d}$. Do đó, chỉ cần cấp $0, 1, d$ hoặc qua 1 cổng NOT ($\overline{d}$) vào các ngõ dữ liệu là hiện thực được mọi hàm 4 biến mà không cần thêm cổng logic nào khác.

---

## 5. PROBLEM 4: 8:3 PRIORITY ENCODER (BỘ MÃ HÓA ƯU TIÊN 8 SANG 3)

### A. Bảng chân trị rút gọn (Condensed Truth Table)
- Bit $d_7$ có độ ưu tiên cao nhất, $d_0$ thấp nhất.
- Ngõ ra $v = 1$ khi có ít nhất 1 ngõ vào tích cực. Nếu không có ngõ vào nào bật ($d = 00000000$) thì $v = 0$ và $y = 000$.

| d7 | d6 | d5 | d4 | d3 | d2 | d1 | d0 | y2 | y1 | y0 | v |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:-:|
| 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | **0** |
| 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | **1** |
| 0 | 0 | 0 | 0 | 0 | 0 | 1 | x | 0 | 0 | 1 | **1** |
| 0 | 0 | 0 | 0 | 0 | 1 | x | x | 0 | 1 | 0 | **1** |
| 0 | 0 | 0 | 0 | 1 | x | x | x | 0 | 1 | 1 | **1** |
| 0 | 0 | 0 | 1 | x | x | x | x | 1 | 0 | 0 | **1** |
| 0 | 0 | 1 | x | x | x | x | x | 1 | 0 | 1 | **1** |
| 0 | 1 | x | x | x | x | x | x | 1 | 1 | 0 | **1** |
| 1 | x | x | x | x | x | x | x | 1 | 1 | 1 | **1** |

### B. Phương trình logic rút gọn
- $v = d_7 + d_6 + d_5 + d_4 + d_3 + d_2 + d_1 + d_0$
- $y_2 = d_7 + d_6 + d_5 + d_4$
- $y_1 = d_7 + d_6 + \overline{d}_5 \cdot \overline{d}_4 \cdot d_3 + \overline{d}_5 \cdot \overline{d}_4 \cdot d_2$
- $y_0 = d_7 + \overline{d}_6 \cdot d_5 + \overline{d}_6 \cdot \overline{d}_4 \cdot d_3 + \overline{d}_6 \cdot \overline{d}_4 \cdot \overline{d}_2 \cdot d_1$

### C. Mã nguồn Verilog
```verilog
// Behavioral Model (Dùng chuỗi if-else if kiểm tra độ ưu tiên)
module prienc8_beh(input [7:0] d, output reg [2:0] y, output reg v);
    always @(*) begin
        v = 1'b1;
        if      (d[7]) y = 3'b111;
        else if (d[6]) y = 3'b110;
        else if (d[5]) y = 3'b101;
        else if (d[4]) y = 3'b100;
        else if (d[3]) y = 3'b011;
        else if (d[2]) y = 3'b010;
        else if (d[1]) y = 3'b001;
        else if (d[0]) y = 3'b000;
        else begin
            y = 3'b000;
            v = 1'b0; // No active inputs
        end
    end
endmodule
```

### D. Câu hỏi ôn thi Part B - Problem 4
- **Câu hỏi:** Tại sao bộ mã hóa thông thường (normal encoder) sẽ cho mã sai khi $d = \text{`0010\_0100`}$? Bộ mã hóa ưu tiên của bạn sẽ cho ra gì?
  - *Trả lời:* Bộ mã hóa thông thường giả định chỉ có đúng 1 ngõ vào được bật tại một thời điểm (one-hot). Khi $d = \text{`0010\_0100`}$, cả $d_5=1$ và $d_2=1$ cùng bật, bộ mã hóa thường sẽ OR các ngõ ra lại tạo ra mã sai ($5 \text{ OR } 2 = 101_2 \text{ OR } 010_2 = 111_2 = 7$). Bộ mã hóa ưu tiên sẽ chọn bit cao nhất là $d_5$, cho ra ngõ ra đúng là $y = 101_2$ (5) và $v = 1$.

---

## 6. PROBLEM 5: D FLIP-FLOP CÓ RESET ĐỒNG BỘ VÀ ENABLE

### A. Nguyên lý & Bảng trạng thái kế tiếp
- **Reset đồng bộ (Synchronous Reset):** Reset chỉ có tác dụng tại thời điểm xảy ra cạnh lên của xung nhịp (`posedge clk`). Dù `rst = 1`, nếu chưa có xung clock thì $Q$ vẫn giữ nguyên.
- **Phương trình trạng thái kế tiếp:**
  $$Q(t+1) = D_{next} = \overline{rst} \cdot (en \cdot D + \overline{en} \cdot Q)$$

### B. Mã nguồn Verilog
```verilog
// Leaf cell DFF (không reset)
module dff(input d, clk, output reg q);
    always @(posedge clk) q <= d;
endmodule

// Structural Model: Dùng logic tổ hợp tạo D_next đưa vào DFF
module dffre_str(input d, en, rst, clk, output q);
    wire not_rst, not_en, w1, w2, mux_out, dn;
    not (not_rst, rst);
    not (not_en, en);
    and (w1, d, en);
    and (w2, q, not_en);
    or  (mux_out, w1, w2);
    and (dn, mux_out, not_rst);
    dff dff_inst (.d(dn), .clk(clk), .q(q));
endmodule

// Behavioral Model (Cách chuẩn nhất khi viết mạch tuần tự)
module dffre_beh(input d, en, rst, clk, output reg q);
    always @(posedge clk) begin
        if (rst)
            q <= 1'b0;      // Reset có độ ưu tiên cao nhất
        else if (en)
            q <= d;         // Nạp dữ liệu khi enable bật
        // else q giữ nguyên giá trị
    end
endmodule
```

### C. Câu hỏi ôn thi Part B - Problem 5
- **Câu 1:** Phân biệt danh sách độ nhạy (sensitivity list) của reset đồng bộ và bất đồng bộ?
  - *Đồng bộ:* `always @(posedge clk)` (chỉ có clock trong danh sách).
  - *Bất đồng bộ:* `always @(posedge clk or posedge rst)` (tín hiệu rst nằm ngay trong danh sách cạnh kích hoạt).
- **Câu 2:** Vì sao trong khối `always` tuần tự theo xung clock bắt buộc phải dùng phép gán non-blocking `<=`, không được dùng `=`?
  - *Trả lời:* Phép gán `=` là blocking, thực hiện tuần tự từng dòng; nếu 2 Flip-Flop mắc nối tiếp ($FF_1 \rightarrow FF_2$) gán bằng `=`, $FF_2$ sẽ nhận ngay giá trị mới của $FF_1$ trong cùng 1 chu kỳ clock, làm mạch biến thành thanh ghi 1 tầng thay vì thanh ghi dịch (shift register). Phép gán non-blocking `<=` cập nhật đồng thời tất cả các thanh ghi tại cạnh clock, phản ánh đúng bản chất phần cứng vật lý song song.

---

## 7. PROBLEM 6: MOD-6 COUNTER WITH ENABLE AND TERMINAL COUNT (BỘ ĐẾM MOD-6)

### A. Chu trình đếm & Bảng trạng thái
- Đếm từ $0 \rightarrow 1 \rightarrow 2 \rightarrow 3 \rightarrow 4 \rightarrow 5 \rightarrow 0 \dots$ (khi $en = 1$).
- Khi đếm tới 5 (`101`): Chân cờ báo kết thúc `tc = 1`.
- Trạng thái 6 (`110`) và 7 (`111`) là trạng thái thừa (Don't care `x`).

| Hiện tại ($Q_2 Q_1 Q_0$) | Kế tiếp ($D_2 D_1 D_0$) | Terminal Count ($tc$) |
|:---:|:---:|:---:|
| 000 (0) | 001 (1) | 0 |
| 001 (1) | 010 (2) | 0 |
| 010 (2) | 011 (3) | 0 |
| 011 (3) | 100 (4) | 0 |
| 100 (4) | 101 (5) | 0 |
| 101 (5) | 000 (0) | **1** |
| 110 (6) | xxx | x |
| 111 (7) | xxx | x |

### B. Phương trình tối ưu qua K-Map
- $D_0 = \overline{Q}_0$
- $D_1 = \overline{Q}_2 \cdot (Q_1 \oplus Q_0)$
- $D_2 = Q_2 \cdot \overline{Q}_0 + Q_1 \cdot Q_0$
- $tc = Q_2 \cdot \overline{Q}_1 \cdot Q_0$ (tức trạng thái 5)

### C. Mã nguồn Verilog (Behavioral Model)
```verilog
module mod6_beh(input clk, rst, en, output reg [2:0] q, output tc);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 3'b000;
        else if (en) begin
            if (q == 3'd5)
                q <= 3'b000;
            else
                q <= q + 1'b1;
        end
    end
    assign tc = (q == 3'd5);
endmodule
```

### D. Câu hỏi ôn thi Part B - Problem 6
- **Câu hỏi:** Nếu nhiễu làm bộ đếm rơi vào trạng thái 6 (`110`), trạng thái kế tiếp sẽ là gì? Mạch có tự khởi động lại được không (self-starting)?
  - *Trả lời:* Dựa vào phương trình logic tối ưu, từ trạng thái `110`, ngõ vào $D$ sẽ tính ra trạng thái kế tiếp là `001` (1) hoặc `000` (0), lập tức quay trở lại chu trình đếm hợp lệ $0 \dots 5$. Vì vậy bộ đếm có tính chất **tự khởi động lại (self-starting)**, không bao giờ bị kẹt vĩnh viễn ở trạng thái treo.

---

## 8. TỔNG KẾT 10 CÂU HỎI LÝ THUYẾT ĐI THI (PART C - 13 ĐIỂM)

1. **Khác biệt giữa 3 mô hình Verilog:**
   - *Structural:* Nối các linh kiện vật lý bằng dây `wire` (`and g1(w, a, b); or g2(y, w, c);`).
   - *Dataflow:* Mô tả dòng dữ liệu bằng biểu thức Boolean `assign` (`assign y = (a & b) | c;`).
   - *Behavioral:* Mô tả thuật toán bằng khối thủ tục `always` (`always @(*) y = (a & b) | c;`).
2. **Biến gán trong `always` bắt buộc phải là `reg`, có phải luôn là Flip-Flop không?**
   - Không! `reg` trong Verilog chỉ là từ khóa cú pháp quy định kiểu biến giữ giá trị trong khối thủ tục. Nếu khối `always @(*)` mô tả đủ mọi nhánh (như mạch tổ hợp), phần cứng sinh ra hoàn toàn là các cổng logic thuần túy, KHÔNG hề có Flip-Flop.
3. **Unintended Latch (Latch ngoài ý muốn) là gì?**
   - Là hiện tượng phần cứng tự động sinh ra một chốt Latch giữ trạng thái cũ do trong khối `always @(*)` thiếu nhánh `else` hoặc thiếu `default` trong `case`.
   - *Sửa:* Luôn gán giá trị mặc định ở đầu khối `always` hoặc viết đủ mọi nhánh `if-else`.
4. **Phân biệt `=` (Blocking) và `<=` (Non-blocking):**
   - `=` thực hiện tuần tự, chặn các lệnh sau cho tới khi lệnh hiện tại xong $\rightarrow$ Dùng cho mạch tổ hợp `always @(*)`.
   - `<=` thực hiện song song, tất cả các gán được cập nhật đồng thời khi kết thúc bước mô phỏng $\rightarrow$ Dùng cho mạch tuần tự `always @(posedge clk)`.
5. **Ý nghĩa của `x` và `z` trong mô phỏng:**
   - `x` (Unknown): Tín hiệu không xác định (do xung đột 2 driver lái cùng 1 dây, hoặc Flip-Flop chưa được reset).
   - `z` (High Impedance): Trở kháng cao / hở mạch (do ngõ ra Tri-state buffer bị ngắt, hoặc dây bị bỏ lửng không cắm).
6. **Tại sao module Testbench không có cổng (no ports)?**
   - Vì Testbench là tầng cao nhất (top-level simulation wrapper), nó đóng vai trò máy tạo tín hiệu và đo đạc bên ngoài, không kết nối với bất kỳ mạch cha nào khác. Inputs của DUT nối với `reg` để testbench gán giá trị, outputs nối với `wire` để DUT lái tín hiệu ra.
7. **Công dụng của `$dumpfile` và `$dumpvars`:**
   - Dùng để ghi toàn bộ sự thay đổi của các tín hiệu ra file VCD (Value Change Dump). Nếu quên khai báo, trình mô phỏng sẽ không xuất được dạng sóng (EPWave sẽ trống trơn).
8. **Khác biệt cốt lõi giữa Latch và Flip-Flop:**
   - *Latch:* Nhạy theo mức (Level-sensitive), ngõ ra thông suốt theo ngõ vào khi Clock ở mức cao.
   - *Flip-Flop:* Nhạy theo cạnh (Edge-triggered), chỉ chốt dữ liệu tại khoảnh khắc chuyển mức (cạnh lên `posedge` hoặc cạnh xuống `negedge`).
9. **So sánh Decoder và Demultiplexer (DEMUX):**
   - Decoder $2:4$ có chân Enable ($E$) có thể dùng làm DEMUX $1:4$ bằng cách đưa dữ liệu vào chân $E$, còn 2 chân địa chỉ làm đường chọn ngõ ra.
10. **Lỗi trong code MUX mẫu:**
    - Code mẫu: `always @(s or i0 or i1) if (s) y = i0; else y = i1;` $\rightarrow$ Bị ngược logic chọn thông thường (khi $s=0$ phải chọn $i_0$, $s=1$ chọn $i_1$). Testbench tự động so sánh ngõ ra với biểu thức chuẩn sẽ lập tức phát hiện mismatch và báo lỗi `FAIL`.

---

## 9. PART A: WARM-UP TUTORIAL & PHÂN TÍCH TESTBENCH (15 ĐIỂM)

Mỗi bài tập trong Part A yêu cầu trả lời câu hỏi: *Dòng code nào trong testbench quyết định PASS hay FAIL, so sánh với cái gì và tại sao?*

| Bài tập | Dòng code quyết định PASS/FAIL | So sánh với cái gì? | Tại sao dòng này quyết định PASS/FAIL? |
|---|---|---|---|
| **Ex. 1: Logic gates** | `if (y !== exp) err = err + 1;` | Các biểu thức Boolean vàng (`a & b`, `a \| b`, `a ^ b`...) | Toán tử `!==` (case inequality) kiểm tra 4-trạng thái (0, 1, `x`, `z`). Nếu cổng sai logic hoặc chân bị hở (`z`/`x`), testbench bắt lỗi và tăng `err`. Mạch chỉ PASS khi `err == 0`. |
| **Ex. 3: Full adder** | `if ({cout, sum} !== a + b + cin) err = err + 1;` | Tổng số học 2-bit unsigned `a + b + cin` của simulator | Ghép `{cout, sum}` thành vector 2-bit ($2 \times cout + sum$). So sánh trực tiếp với phép cộng số học kiểm tra đồng thời cả bit nhớ lẫn bit tổng qua tất cả 8 tổ hợp ngõ vào. |
| **Ex. 8: 4:1 MUX** | `if (y !== exp_data) err = err + 1; // exp_data = d[sel]` | Phần tử mảng `d[sel]` trỏ bằng chỉ số kênh chọn | MUX chuyển mạch dữ liệu ngõ vào tương ứng ra $y$. Trong testbench, truy xuất mảng `d[sel]` là mô hình hành vi lý tưởng. Quét hết 64 tổ hợp đảm bảo các kênh không bị nhiễu chéo hay đảo cực. |
| **Ex. 16: 3:8 Decoder** | `if (y !== (en ? (1 << a) : 8'b0)) err = err + 1;` | Biểu thức dịch bit one-hot `(1 << a)` khi `en=1` | Giải mã kích hoạt duy nhất 1 bit tích cực tại vị trí `a`. Phép dịch bit tạo mẫu one-hot chuẩn. Nếu có nhiều hơn 1 đường bật hoặc chân enable không khóa ngõ ra, điều kiện so sánh lập tức báo lỗi. |
| **Ex. 19: JK Flip-Flop** | `if (q !== q_exp) err = err + 1; // sau @(posedge clk) #1` | Phương trình đặc trưng $Q_{\text{next}} = J\overline{Q} + \overline{K}Q$ | Mạch tuần tự kích hoạt theo sườn xung. Đánh giá sau trễ `#1` cho phép tín hiệu vượt qua trễ truyền lan. Testbench duyệt qua cả 4 chế độ (Hold, Reset, Set, Toggle) tại mỗi sườn `posedge clk`. |
| **Ex. 22: BCD Counter** | `if (q !== exp_cnt) err = err + 1; // exp_cnt: 0..9` | Chuỗi đếm modulo-10 lý tưởng ($0 \to 1 \dots \to 9 \to 0$) | Bộ đếm BCD bắt buộc quay vòng về 0 khi chạm 9, không được rơi vào dải bất hợp lệ $10 \dots 15$. So sánh sau mỗi chu kỳ clock đảm bảo mạch tăng đúng nhịp và reset đồng bộ chính xác. |

---

## 10. BONUS SOLUTIONS (+10 ĐIỂM)

### Bonus 1: BCD-to-7-Segment Decoder (Common Cathode) (+5 pts)
- **Thiết kế:** Màn hình Cathode chung (1 = thanh LED sáng). Bus ngõ ra: `seg = {a, b, c, d, e, f, g}`.
- **Quy tắc giải mã:**
  - Ngõ vào $0 \dots 9$: Hiển thị chữ số thập phân tương ứng.
  - Ngõ vào bất hợp lệ $10 \dots 15$: Tắt toàn bộ 7 đoạn (blanking: `7'b0000000`).
- **Phương trình tối giản qua bìa Karnaugh (K-map):**
  - $\text{seg\_a} = (\overline{A} \cdot C) + (\overline{A} \cdot B \cdot D) + (A \cdot \overline{B} \cdot \overline{C}) + (\overline{B} \cdot \overline{D}) + (\overline{A} \cdot B \cdot \overline{D}) + (\overline{A} \cdot \overline{B} \cdot D)$
  - $\text{seg\_g} = (\overline{A} \cdot B \cdot \overline{C}) + (\overline{A} \cdot \overline{B} \cdot C) + (\overline{A} \cdot C \cdot \overline{D}) + (A \cdot \overline{B} \cdot \overline{C}) + (\overline{A} \cdot B \cdot \overline{D})$
- **EDA Playground Link:** https://edaplayground.com/x/Z6mV

### Bonus 2: 00–59 Seconds Counter with Roll-Over (+5 pts)
- **Kiến trúc:** Ghép tầng đồng bộ 2 khối đếm:
  - Khối hàng đơn vị: Bộ đếm BCD Mod-10 (`bcd_beh`, đếm từ $0 \dots 9$), chạy liên tục theo clock.
  - Khối hàng chục: Bộ đếm Mod-6 (`mod6_beh`, đếm từ $0 \dots 5$), chân enable nối với cờ tràn hàng đơn vị: `tens_en = units_tc`.
- **Cơ chế chuyển tiếp & Roll-over:**
  - Khi hàng đơn vị đếm tới 9 $\to$ `units_tc = 1` kích hoạt hàng chục tăng 1 đơn vị tại sườn clock kế tiếp.
  - Khi counter đạt giá trị 59 (hàng chục = 5, hàng đơn vị = 9) $\to$ Xung clock thứ 60 tự động đưa cả hai khối về 00 (`roll_over = 1`).
- **Mô phỏng:** Chạy 130 chu kỳ clock trên EDA Playground, kiểm tra trọn vẹn hơn 2 phút hoạt động liên tục.
- **EDA Playground Link:** https://edaplayground.com/x/i_Ur

---

## 11. BẢNG TỔNG HỢP 14 LINK EDA PLAYGROUND & HỒ SƠ NỘP BÀI

### Bảng 14 Link Share EDA Playground chính thức:
| Phần | Bài tập | Chủ đề | Share Link | Kết quả |
|---|---|---|---|:---:|
| **Part A** | Ex 1 | Logic gates | https://edaplayground.com/x/mTbw | PASS (Errors = 0) |
| **Part A** | Ex 3 | Full adder | https://edaplayground.com/x/n_PK | PASS (Errors = 0) |
| **Part A** | Ex 8 | 4:1 multiplexer | https://edaplayground.com/x/n_YAh | PASS (Errors = 0) |
| **Part A** | Ex 16 | 3:8 decoder | https://edaplayground.com/x/9HS5 | PASS (Errors = 0) |
| **Part A** | Ex 19 | JK flip-flop | https://edaplayground.com/x/i_SP | PASS (Errors = 0) |
| **Part A** | Ex 22 | BCD counter | https://edaplayground.com/x/AMzr | PASS (Errors = 0) |
| **Part B** | Problem 1 | Seat-belt controller | https://edaplayground.com/x/jJVP | PASS (Errors = 0) |
| **Part B** | Problem 2 | 4-bit adder/subtractor | https://edaplayground.com/x/8Fxj | PASS (Errors = 0) |
| **Part B** | Problem 3 | MUX tree & 8:1 MUX | https://edaplayground.com/x/hjEf | PASS (Errors = 0) |
| **Part B** | Problem 4 | 8:3 priority encoder | https://edaplayground.com/x/i_UK | PASS (Errors = 0) |
| **Part B** | Problem 5 | DFF sync reset & enable | https://edaplayground.com/x/qDaJ | PASS (Errors = 0) |
| **Part B** | Problem 6 | Mod-6 counter | https://edaplayground.com/x/TADF | PASS (Errors = 0) |
| **Bonus** | Bonus 1 | BCD-to-7-segment | https://edaplayground.com/x/Z6mV | PASS (Errors = 0) |
| **Bonus** | Bonus 2 | 00–59 Seconds counter | https://edaplayground.com/x/i_Ur | PASS (Errors = 0) |

### Hồ sơ nộp bài chính thức trên máy:
1. **File Báo cáo PDF:** [`DSD_HW3_EEEEIU22093.pdf`](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_EEEEIU22093.pdf) (46 trang, đầy đủ Part A, B, C, Bonus, Appendix B & C).
2. **File Nén Mã Nguồn ZIP:** [`DSD_HW3_EEEEIU22093.zip`](file:///C:/THIS%20PC/My%20PC/DSD/DSD_HW3_EEEEIU22093.zip) (40 tệp: 22 file code Verilog `.sv` có header MSSV `EEEEIU22093`, 17 ảnh waveform/log và file PDF đính kèm).
