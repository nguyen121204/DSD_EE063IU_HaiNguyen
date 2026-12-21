// DSD Lab 3 Homework (Midterm HW) - Exercise A4
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A4_range_detect.v ---
// A4 - Range detector (book Example 3.2): z1 = 1 when 3 < N <= 8 or 10 <= N < 15
//      N = x1 x2 x3 x4 (x1 = MSB).  z1 = x1'x2 + x2x3' + x1x4' + x1x2'x3   (Equation 3.1)
//      Implementation: NAND-NAND (sum of products with NAND gates only)
module range_detect (input x1, x2, x3, x4, output z1);
  wire x1n, x2n, x3n, x4n, t1, t2, t3, t4;
  nand i1 (x1n, x1, x1);
  nand i2 (x2n, x2, x2);
  nand i3 (x3n, x3, x3);
  nand i4 (x4n, x4, x4);
  nand p1 (t1, x1n, x2);
  nand p2 (t2, x2, x3n);
  nand p3 (t3, x1, x4n);
  nand p4 (t4, x1, x2n, x3);
  nand s1 (z1, t1, t2, t3, t4);
endmodule
