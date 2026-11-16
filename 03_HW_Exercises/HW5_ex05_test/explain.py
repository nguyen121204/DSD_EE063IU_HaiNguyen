# Let's inspect the behavior
# In Example 6:
# latch4_ng_pre_dataflow:
# assign q = pre ? 4'b1111 : (~g ? d : q);
# When g is active-low:
# When g=0: latch is TRANSPARENT (follows d)
# When g=1: latch is OPAQUE (holds q)
#
# At 20 ns -> 30 ns:
# At 20 ns: g=0, d=6, q=6
# At 30 ns: step(0, 1, 4'h9) -> p=0, gv=1, dv=9
# Here g is changing from 0 to 1 (latch is CLOSING to hold 6).
# If d changes to 9 BEFORE g changes to 1, then while g is still 0, the latch is transparent and captures 9!
# Then g becomes 1 and holds 9!
# That is why q_df captured 9!
print("Root cause identified!")
