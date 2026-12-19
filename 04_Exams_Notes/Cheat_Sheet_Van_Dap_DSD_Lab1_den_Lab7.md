# ⚡ Cheat Sheet Vấn Đáp DSD — Lab 1 → Lab 7 (Bản Siêu Ngắn)

> **Học viên:** Nguyễn Hồng Hải Nguyên (`EEEEIU22093`)  
> **Mục tiêu:** Ôn nhanh từng bài nhỏ để vấn đáp trực tiếp với ThS. Võ Minh Thành trên kit **DE2-115** (Thứ Năm `03/12/2026`).  
> *(File này sẽ được bổ sung dần sau mỗi Lab để cuối buổi xuất ra Word `.docx` cầm tay đi thi.)*

---

## 📘 LAB 1 — Mạch Tổ Hợp Cơ Bản (7 bài nhỏ)

### 1. Nạp board DE2-115 (`Exp 4: Lab1.sof`)
- **File nạp:** `C:\DSD_Lab\Lab1\Quartus_Code\output_files\Lab1.sof`
- **Gạt công tắc (`SW`):** Gạt lên = `1`, xuống = `0` (trọng số trái $\rightarrow$ phải: `8 - 4 - 2 - 1`)
  - `SW[3:0]` = số **A** (4-bit)
  - `SW[7:4]` = số **B** (4-bit)
  - `SW[8]` = bit nhớ đầu vào **Cin**
- **Xem đèn xanh (`LEDG`):**
  - `LEDG[3:0]` = tổng **Sum**
  - `LEDG[4]` = bit nhớ đầu ra **Cout**
- **Ví dụ test nhanh:** `A = 2` (`SW1=1`), `B = 3` (`SW5=1, SW4=1`), `Cin = 0` (`SW8=0`) $\rightarrow$ `Sum = 5` (`0101`: `LEDG2` và `LEDG0` sáng).

### 2. Tóm tắt 7 bài nhỏ & Câu trả lời mẫu khi thầy hỏi
| Bài | Tên | Mô phỏng / Board | Câu trả lời 1 dòng cho thầy |
|---|---|---|---|
| **Exp 1** | All Basic Gates | Mô phỏng | 7 cổng cơ bản: `AND, OR, NOT, NAND, NOR, XOR, XNOR`. |
| **Exp 2** | Half Adder | Mô phỏng | Cộng **2 bit** (`a + b`) $\rightarrow$ `Sum = a ^ b`, `Carry = a & b` (**không** có `Cin`). |
| **Exp 3** | Full Adder | Mô phỏng | Cộng **3 bit** (`a + b + Cin`) $\rightarrow$ có `Cin` và `Cout`. |
| **Exp 4** | 4-bit Ripple Carry Adder | **Nạp DE2-115** | Ghép **4 Full Adder** nối đuôi; chậm ở 32-bit vì phải **đợi Carry truyền qua 32 tầng**. Muốn nhanh hơn dùng **Carry Lookahead Adder (CLA)**. |
| **Exp 5** | 2:1 MUX | Mô phỏng | Chọn 1 trong 2 ngõ vào (`sel=0` chọn `d0`, `sel=1` chọn `d1`). |
| **Exp 6** | 4:1 MUX | Mô phỏng | Chọn 1 trong 4 ngõ vào bằng `sel[1:0]`; trong `case` phải có **`default`** để **không sinh Latch**. |
| **Exp 7** | 16:1 MUX | Mô phỏng | Ghép từ **5 con 4:1 MUX** (tầng 1: 4 con gom 16 $\rightarrow$ 4; tầng 2: 1 con gom 4 $\rightarrow$ 1). |

---
*(Đang cập nhật tiếp Lab 2 → Lab 7...)*
