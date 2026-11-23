// DSD Lab 3 Homework (Midterm HW) - Exercise A5
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A5_pos_nor.v ---
// A5 - Product of sums with NOR gates only (book Example 3.1)
//      z1 = (x1 + x2')(x2 + x3 + x4')(x1' + x3' + x4)
module pos_nor (input x1, x2, x3, x4, output z1);
  wire x1n, x2n, x3n, x4n, s1, s2, s3;
  nor i1 (x1n, x1, x1);
  nor i2 (x2n, x2, x2);
  nor i3 (x3n, x3, x3);
  nor i4 (x4n, x4, x4);
  nor t1 (s1, x1, x2n);
  nor t2 (s2, x2, x3, x4n);
  nor t3 (s3, x1n, x3n, x4);
  nor t4 (z1, s1, s2, s3);
endmodule
