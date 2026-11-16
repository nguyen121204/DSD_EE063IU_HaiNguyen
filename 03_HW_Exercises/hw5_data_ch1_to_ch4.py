# -*- coding: utf-8 -*-
"""
Homework 5 Data for Chapters 1 to 4 (Examples 1 to 25)
Student: Nguyen Hong Hai Nguyen (EEEEIU22093)
"""

DATA_CH1_TO_CH4 = [
    # ---------------- Chapter 1: Flip-Flops, Registers and Latches ----------------
    {
        "num": 1,
        "title": "D Flip-Flop with Positive-Edge Clock and Synchronous Set",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 16,
        "question": "Why does the synchronous set appear as an OR gate in front of D? Derive D = S + d from the function table.",
        "answer": (
            "The function table of a D flip-flop with positive-edge clock and synchronous set is defined as follows:\n"
            "  * When S = 1: Next state Q+ = 1, regardless of the data input d.\n"
            "  * When S = 0: Next state Q+ = d, matching the data input.\n\n"
            "Derivation of the excitation equation:\n"
            "The next-state equation can be written using minterms:\n"
            "  D_next = S * 1 + S' * d = S + S' * d\n"
            "Applying the Boolean absorption theorem (A + A'B = A + B), we simplify:\n"
            "  D_next = S + d\n\n"
            "Hardware synthesis justification:\n"
            "In physical hardware, this equation synthesizes into a 2-input OR gate whose inputs are S and d, "
            "with its output feeding directly into the D input of a standard positive-edge triggered D flip-flop. "
            "Because the set command S travels through the data path into the D input rather than through dedicated "
            "asynchronous set/preset transistors, it only takes effect upon the arrival of an active rising clock edge "
            "(posedge clk). This is the hallmark of synchronous behavior, preventing race conditions and asynchronous hazards."
        ),
        "code_snippet": (
            "module flop_ss_gate (input clk, input d, input s, output q);\n"
            "  wire dnext;\n"
            "  or  g_or (dnext, s, d);              // next-state logic: D = S + d\n"
            "  dff_gate u_ff (.clk(clk), .d(dnext), .q(q));\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0] = d, SW[1] = s, KEY[0] = clk (manual edge), LEDR[0] = q (D-FF output)"
    },
    {
        "num": 2,
        "title": "D Flip-Flop with Positive-Edge Clock and Clock Enable",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 20,
        "question": "Explain why gating the clock (clk AND ce) is bad practice and how the feedback mux solves it.",
        "answer": (
            "Gating the clock using combinational logic (e.g., clk_gated = clk & ce) is strictly prohibited in "
            "professional RTL design for three critical reasons:\n"
            "1. Clock Skew: Introducing logic gates into the clock path adds propagation delay, causing significant "
            "clock skew between gated and non-gated flip-flops, frequently causing hold-time violations.\n"
            "2. Glitches and Hazards: If the enable signal `ce` transitions while `clk` is high, any glitch on `ce` "
            "propagates directly as false clock edges, corrupting register contents.\n"
            "3. Clock Distribution Constraints: Gated clocks cannot utilize the FPGA's dedicated low-skew global clock "
            "routing networks (such as GCLK buffers in Altera/Cyclone IV).\n\n"
            "How the feedback multiplexer solves the problem:\n"
            "The flip-flop clock input remains connected directly to the pristine, continuous global clock tree (`clk`). "
            "Clock gating is replaced by data feedback gating: a 2:1 multiplexer is inserted at the D input:\n"
            "  D_next = ce ? d : q\n"
            "When ce = 1, new data `d` is loaded at the next clock edge. When ce = 0, the multiplexer recirculates the "
            "existing output `q` back to the D input, maintaining the current state indefinitely without disturbing the clock line."
        ),
        "code_snippet": (
            "module flop_ce_gate (input clk, input d, input ce, output q);\n"
            "  wire ce_n, t_new, t_old, dnext;\n"
            "  not g_n  (ce_n, ce);\n"
            "  and g_a1 (t_new, ce,   d);           // take new data when ce = 1\n"
            "  and g_a2 (t_old, ce_n, q);           // hold old state when ce = 0\n"
            "  or  g_o  (dnext, t_new, t_old);      // D = ce·d + ce'·q\n"
            "  dff_gate u_ff (.clk(clk), .d(dnext), .q(q));\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0] = d, SW[1] = ce, KEY[0] = clk (press = edge), LEDR[0] = q"
    },
    {
        "num": 3,
        "title": "4-bit Register with Positive-Edge Clock, Asynchronous Set and Clock Enable",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 24,
        "question": "Which signals are in the sensitivity list and why? What is the priority order of pre, ce and d?",
        "answer": (
            "Sensitivity list analysis:\n"
            "  The procedural block is: `always @(posedge clk or posedge pre)`.\n"
            "  - `clk` (posedge): Required because synchronous operations (sampling data or holding) are triggered by clock rising edges.\n"
            "  - `pre` (posedge): Included because the preset is asynchronous. Whenever `pre` transitions from 0 to 1, the hardware "
            "must immediately force the register to 4'b1111 without waiting for an active clock edge.\n"
            "  - `ce` and `d` are NOT in the sensitivity list because they are synchronous signals evaluated strictly at clock transitions.\n\n"
            "Priority order:\n"
            "1. Highest Priority: `pre` (Asynchronous Preset). Because it is checked first (`if (pre)`), asserting `pre = 1` overrides all other inputs.\n"
            "2. Second Priority: `ce` (Clock Enable). Checked synchronously in `else if (ce)`; when `pre = 0`, `ce` determines whether `d` is sampled.\n"
            "3. Lowest Priority: `d` (Data Input). Only loaded when `pre = 0`, `ce = 1`, and a rising clock edge occurs."
        ),
        "code_snippet": (
            "module reg4_aset_ce_behav (input clk, input [3:0] d, input ce, input pre,\n"
            "                           output reg [3:0] q);\n"
            "  always @(posedge clk or posedge pre)\n"
            "  begin\n"
            "    if (pre)       q <= 4'b1111;       // highest: asynchronous preset\n"
            "    else if (ce)   q <= d;             // second: synchronous load\n"
            "  end\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[3:0] = d, SW[4] = ce, KEY[1] = pre (pressed = 1), KEY[0] = clk, LEDR[3:0] = q, HEX0 = q"
    },
    {
        "num": 4,
        "title": "D Latch with Positive Gate",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 28,
        "question": "Why does an always block with an if and no else infer a latch? Write Q(next) for the gated D latch.",
        "answer": (
            "Latch inference explanation:\n"
            "In combinational synthesis (`always @*`), an output net must be explicitly assigned a value for every possible "
            "combination of inputs. When an `if` construct specifies an assignment under condition G = 1 (`if (g) q <= d;`) "
            "but provides no corresponding `else` branch for G = 0, the synthesis tool must preserve the previous state of `q`. "
            "Since standard combinational gates cannot store state without feedback, the tool infers a level-sensitive D latch "
            "with G as the enable terminal.\n\n"
            "Excitation equation of the gated D latch:\n"
            "  Q(next) = G * D + G' * Q\n"
            "  - When G = 1: Q(next) = 1 * D + 0 * Q = D (Transparent mode: output follows input immediately).\n"
            "  - When G = 0: Q(next) = 0 * D + 1 * Q = Q (Opaque / Storage mode: output latches and retains previous value)."
        ),
        "code_snippet": (
            "module latch_p_dataflow (input g, input d, output q);\n"
            "  assign q = g ? d : q;                // Q(next) = G·D + G'·Q (feedback)\n"
            "endmodule\n"
            "module latch_p_behav (input g, input d, output reg q);\n"
            "  always @(g or d) if (g) q <= d;      // incomplete if infers a latch\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0] = d, SW[1] = g, LEDR[0] = q (no clock used)"
    },
    {
        "num": 5,
        "title": "D Latch with Positive Gate and Asynchronous Clear",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 32,
        "question": "Explain how CLR' blocks the set path in the NAND latch so that clear has priority.",
        "answer": (
            "In a 4-NAND gated latch core, the cross-coupled NAND pair is governed by internal active-low control wires "
            "S_n (set request) and R_n (reset request). Setting the latch requires S_n = 0 and R_n = 1.\n\n"
            "When asynchronous clear `clr` is asserted (clr = 1), its complement `clr_n = ~clr = 0` is fed as an input "
            "into the NAND gate generating the set request:\n"
            "  S_n = ~(d & g & clr_n)\n"
            "By the fundamental property of a NAND gate, any 0 input unconditionally forces the output to 1:\n"
            "  S_n = ~(d & g & 0) = ~0 = 1\n"
            "This forces S_n high, completely preventing a set request from asserting. Simultaneously, `clr = 1` drives "
            "the reset path, forcing R_n active. Therefore, `clr_n` effectively blocks and disables the set path, guaranteeing "
            "that the clear operation takes absolute hardware priority over both data `d` and gate `g`."
        ),
        "code_snippet": (
            "module latch_clr_behav (input g, input d, input clr, output reg q);\n"
            "  always @(g or d or clr)\n"
            "  begin\n"
            "    if (clr)       q <= 1'b0;          // clear has absolute priority\n"
            "    else if (g)    q <= d;\n"
            "  end\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0] = d, SW[1] = g, SW[2] = clr, LEDR[0] = q (SW2 up forces LED off)"
    },
    {
        "num": 6,
        "title": "4-bit Latch with Inverted Gate and Asynchronous Preset",
        "chapter": "Chapter 1: Flip-Flops, Registers and Latches",
        "tut_page": 36,
        "question": "Where does the inverter for the active-low gate appear in the gate-level circuit? Compare with a 74HC373.",
        "answer": (
            "Location of the gate inverter:\n"
            "In an active-low gated latch (`g_n`), the circuit is transparent when g_n = 0 and latches when g_n = 1. "
            "In the gate-level structural implementation, a physical NOT gate (inverter) is connected directly to the primary "
            "input terminal `g_n` to generate internal signal `g = ~g_n`. This internal signal `g` then fans out to drive the "
            "gate enable pins of all 4 individual 1-bit latch cells.\n\n"
            "Comparison with the commercial 74HC373 octal transparent latch:\n"
            "  * Latch Enable Polarity: The 74HC373 uses an active-HIGH Latch Enable (LE), which is transparent when LE = 1, "
            "whereas Example 6 uses an active-low gate `g_n`.\n"
            "  * Tri-state Outputs: The 74HC373 incorporates an active-low Output Enable (OE_n) controlling high-impedance (3-state) "
            "output buffers for bus interfacing. Example 6 drives outputs continuously without a 3-state stage.\n"
            "  * Preset/Reset: Example 6 incorporates an asynchronous preset input (`pre`), whereas standard 74HC373 latches "
            "omit preset/clear in favor of high packaging density."
        ),
        "code_snippet": (
            "module latch4_invg_apre_behav (input [3:0] d, input g_n, input pre, output reg [3:0] q);\n"
            "  always @(d or g_n or pre)\n"
            "  begin\n"
            "    if (pre)       q <= 4'b1111;       // async preset to all 1s\n"
            "    else if (!g_n) q <= d;             // active-low gate transparent\n"
            "  end\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[3:0] = d, SW[4] = g_n (active low), SW[5] = pre, LEDR[3:0] = q, HEX0 = q"
    },

    # ---------------- Chapter 2: Tri-State Buffers ----------------
    {
        "num": 7,
        "title": "Tri-State Element Using a Combinational Process (always block)",
        "chapter": "Chapter 2: Tri-State Buffers",
        "tut_page": 41,
        "question": "What is the difference between z and x? Why can a bufif0 not be built from AND/OR gates?",
        "answer": (
            "Difference between 'z' and 'x' in Verilog:\n"
            "  * `z` (High-Impedance): Represents an electrically disconnected, floating pin where the output driver is turned off "
            "(open-circuit). The net has high impedance, allowing other drivers on a shared bus to assert logic levels without contention.\n"
            "  * `x` (Unknown / Contention): Represents an indeterminate logic state, typically indicating bus contention (two active drivers "
            "simultaneously driving conflicting logic 0 and 1 onto the same wire), an uninitialized register, or a timing violation.\n\n"
            "Why `bufif0` cannot be built from AND/OR gates:\n"
            "Standard CMOS AND, OR, and NOT gates feature complementary push-pull output stages (PMOS pull-up to VDD, NMOS pull-down to GND). "
            "They strictly drive either a low-impedance 0 or low-impedance 1; they can never physically disconnect themselves from the output node. "
            "A tri-state buffer (`bufif0`) requires dedicated transmission gates or pass-transistor logic where both PMOS and NMOS transistors "
            "can be turned off simultaneously, floating the output terminal."
        ),
        "code_snippet": (
            "module tristate_proc (input i, input t, output reg o);\n"
            "  always @(i or t)\n"
            "  begin\n"
            "    if (!t) o = i;                     // active-low enable: driven\n"
            "    else    o = 1'bz;                  // disabled: high impedance (z)\n"
            "  end\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0] = i, SW[1] = t, LEDR[0] = o, LEDG[0] = driver enabled (~t)"
    },
    {
        "num": 8,
        "title": "Tri-State Element Using a Concurrent Assignment (shared-bus application)",
        "chapter": "Chapter 2: Tri-State Buffers",
        "tut_page": 44,
        "question": "List the four resolution cases of two drivers on one wire (0/1/z combinations) and their results.",
        "answer": (
            "When two tri-state drivers (Driver A and Driver B) are tied to a common resolved net (`wire`), Verilog's wire resolution "
            "table produces the following four fundamental interaction cases:\n"
            "1. Case 1: Driver A = z, Driver B = 0  -->  Resolved Output = 0\n"
            "   (Driver A is floating/off; Driver B cleanly controls the bus).\n"
            "2. Case 2: Driver A = z, Driver B = 1  -->  Resolved Output = 1\n"
            "   (Driver A is floating/off; Driver B cleanly controls the bus).\n"
            "3. Case 3: Driver A = z, Driver B = z  -->  Resolved Output = z\n"
            "   (Both drivers are disabled; the shared bus is completely floating in high-impedance state).\n"
            "4. Case 4: Driver A = 0, Driver B = 1 (or vice versa)  -->  Resolved Output = x\n"
            "   (Bus Contention / Collision: Both drivers are actively on and driving contradictory voltages. In simulation this resolves "
            "to unknown `x`; in physical silicon, this causes a low-resistance short between VDD and GND, producing high shoot-through current "
            "and potential hardware damage)."
        ),
        "code_snippet": (
            "module tristate_bus (input ia, input ta, input ib, input tb, inout bus_wire);\n"
            "  assign bus_wire = (!ta) ? ia : 1'bz; // Driver A\n"
            "  assign bus_wire = (!tb) ? ib : 1'bz; // Driver B\n"
            "endmodule"
        ),
        "fpga_mapping": "SW[0]=ia, SW[1]=ta, SW[2]=ib, SW[3]=tb, LEDR[0]=bus, LEDG[0]=A active, LEDG[1]=B active"
    },

    # ---------------- Chapter 3: Counters and Accumulators ----------------
    {
        "num": 9,
        "title": "4-bit Unsigned Up Counter with Asynchronous Clear",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 49,
        "question": "Derive D0..D3 of the up counter from the toggle rule. Why is this called a synchronous counter?",
        "answer": (
            "Toggle rule derivation:\n"
            "In an unsigned binary up counter, a bit toggles on the active clock edge if and only if all lower-order bits are 1.\n"
            "Using the XOR relation for toggle (Q+ = Q ^ T):\n"
            "  * Bit 0: Toggles on every clock cycle: D0 = Q0 ^ 1 = Q0'\n"
            "  * Bit 1: Toggles when Q0 = 1:          D1 = Q1 ^ Q0\n"
            "  * Bit 2: Toggles when Q1 & Q0 = 1:     D2 = Q2 ^ (Q1 & Q0)\n"
            "  * Bit 3: Toggles when Q2 & Q1 & Q0 = 1: D3 = Q3 ^ (Q2 & Q1 & Q0)\n\n"
            "Why it is called a synchronous counter:\n"
            "It is designated synchronous because all four flip-flops share the EXACT same clock signal (`clk`). "
            "State transitions occur simultaneously on the active clock edge across all bits, eliminating the cumulative "
            "propagation ripple delays and transient output glitches characteristic of asynchronous (ripple) counters."
        ),
        "code_snippet": (
            "module cnt_up_aclr_behav (input clk, input clr, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge clr)\n"
            "    if (clr) q <= 4'b0000;\n"
            "    else     q <= q + 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk (press = count), KEY[1] = clr (hold to clear), HEX0 = q, LEDR[3:0] = q"
    },
    {
        "num": 10,
        "title": "4-bit Unsigned Down Counter with Synchronous Set",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 54,
        "question": "Derive the borrow chain for down counting. Why are all outputs x until the first set?",
        "answer": (
            "Borrow chain derivation for down counting:\n"
            "In a binary down counter, bit `i` must toggle if and only if all preceding bits Q[i-1..0] are equal to 0 "
            "(requiring a borrow from bit `i`).\n"
            "  * B0 = 1 (Bit 0 toggles every cycle)\n"
            "  * B1 = Q0' (Bit 1 toggles when Q0 = 0)\n"
            "  * B2 = Q0' & Q1' (Bit 2 toggles when Q0 = 0 and Q1 = 0)\n"
            "  * B3 = Q0' & Q1' & Q2' (Bit 3 toggles when bits 0, 1, 2 are all 0)\n"
            "The next-state input is D_i = Q_i ^ B_i.\n\n"
            "Why outputs are 'x' initially:\n"
            "In standard Verilog four-valued logic simulation, registers default to the uninitialized state `x` at time t = 0. "
            "Because this counter has no asynchronous reset, its next state logic is dependent on `q - 1`. Since `x - 1 = x`, "
            "the flip-flops remain unknown until an explicit synchronous set condition (`s = 1`) occurs on a rising clock edge, "
            "loading a known deterministic value (4'b1111)."
        ),
        "code_snippet": (
            "module cnt_down_sset_behav (input clk, input s, output reg [3:0] q);\n"
            "  always @(posedge clk)\n"
            "    if (s) q <= 4'b1111;               // synchronous set initializes x\n"
            "    else   q <= q - 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = s (set = 1), HEX0 = q, LEDR[3:0] = q"
    },
    {
        "num": 11,
        "title": "4-bit Unsigned Up Counter with Asynchronous Load from Primary Input",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 58,
        "question": "Why does an asynchronous load with variable data need both set and reset per flip-flop?",
        "answer": (
            "An asynchronous load operation forces each flip-flop into a specific state determined by the external data bus `d[i]` "
            "immediately upon the assertion of the `load` signal, bypassing the clock.\n"
            "Because the input data `d[i]` is arbitrary and can be either 0 or 1:\n"
            "  - If d[i] == 1: The flip-flop must be asynchronously PRESET (forced to 1).\n"
            "  - If d[i] == 0: The flip-flop must be asynchronously CLEARED (forced to 0).\n"
            "Since a single asynchronous pin can only force a flip-flop in one fixed direction (either to 0 or to 1), every individual "
            "flip-flop must be equipped with BOTH an asynchronous set (preset) and an asynchronous reset (clear) terminal, driven by "
            "conditional logic: `set_i = load & d[i]` and `rst_i = load & ~d[i]`."
        ),
        "code_snippet": (
            "module cnt_up_aload_behav (input clk, input load, input [3:0] d, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge load)\n"
            "    if (load) q <= d;                  // async load variable data\n"
            "    else      q <= q + 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = load, SW[3:0] = d, HEX0 = q, HEX4 = d"
    },
    {
        "num": 12,
        "title": "4-bit Unsigned Up Counter with Synchronous Load of a Constant",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 62,
        "question": "Show how the constant 1010 simplifies the load multiplexer to OR / AND-NOT gates.",
        "answer": (
            "When synchronously loading an arbitrary variable `d[i]`, a full 2:1 multiplexer is required per bit:\n"
            "  D_i = sload ? d[i] : count_next[i]\n"
            "However, when loading the fixed constant 1010 (binary 4'b1010: bit 3 = 1, bit 2 = 0, bit 1 = 1, bit 0 = 0):\n"
            "  * For bits where constant is 1 (Bits 3 and 1):\n"
            "    D_i = sload ? 1 : count_next[i] = sload | count_next[i]\n"
            "    The full 2:1 multiplexer reduces to a single 2-input OR gate!\n"
            "  * For bits where constant is 0 (Bits 2 and 0):\n"
            "    D_i = sload ? 0 : count_next[i] = (~sload) & count_next[i]\n"
            "    The multiplexer simplifies to a single 2-input AND-NOT gate!\n"
            "This optimization reduces gate count by over 60% compared to a general-purpose load multiplexer."
        ),
        "code_snippet": (
            "module cnt_up_sload_const_behav (input clk, input sload, output reg [3:0] q);\n"
            "  always @(posedge clk)\n"
            "    if (sload) q <= 4'b1010;           // constant load optimizes to gates\n"
            "    else       q <= q + 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = sload, HEX0 = q"
    },
    {
        "num": 13,
        "title": "4-bit Unsigned Up Counter with Asynchronous Clear and Clock Enable",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 66,
        "question": "Why is the enable ANDed into every toggle term? How do counters cascade with this trick?",
        "answer": (
            "Toggle qualification by clock enable:\n"
            "In an enabled counter, state incrementation must only occur when both the clock edge arrives AND `ce = 1`. "
            "In gate-level implementation, the toggle condition for each bit is:\n"
            "  T_i = ce & Q0 & Q1 & ... & Q[i-1]\n"
            "By ANDing `ce` into every toggle product term, asserting `ce = 0` forces all T_i = 0 simultaneously. "
            "Since D_i = Q_i ^ T_i, this forces D_i = Q_i ^ 0 = Q_i, freezing the entire counter in its current state without gating the clock.\n\n"
            "Cascading multiple counter stages:\n"
            "The terminal count (carry-out) of stage N is generated as `co = ce & (q == MAX)`. "
            "To cascade to the next stage, this `co` output is directly connected to the `ce` input of stage N+1. "
            "Stage N+1 advances by exactly one count only in the clock cycle when stage N wraps around, maintaining a single "
            "synchronous clock domain across all cascaded digits."
        ),
        "code_snippet": (
            "module cnt_up_aclr_ce_behav (input clk, input clr, input ce, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge clr)\n"
            "    if (clr)     q <= 4'b0000;\n"
            "    else if (ce) q <= q + 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = clr, SW[0] = ce, HEX0 = q"
    },
    {
        "num": 14,
        "title": "4-bit Unsigned Up/Down Counter with Asynchronous Clear",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 70,
        "question": "Explain how A = Q XNOR up_down unifies up and down counting in one AND chain.",
        "answer": (
            "Unification of carry and borrow chains via XNOR:\n"
            "In up-counting, bit `i` toggles when all lower bits are 1 (Carry condition: Q[i-1..0] = 1).\n"
            "In down-counting, bit `i` toggles when all lower bits are 0 (Borrow condition: ~Q[i-1..0] = 1).\n"
            "Define the intermediate signal A_i = Q_i XNOR up_down:\n"
            "  * When up_down = 1 (Up count): A_i = Q_i XNOR 1 = Q_i. The enable chain computes Q0 & Q1 & ...\n"
            "  * When up_down = 0 (Down count): A_i = Q_i XNOR 0 = ~Q_i. The enable chain computes ~Q0 & ~Q1 & ...\n"
            "By inserting a single XNOR gate per bit before the carry chain, the exact same serial AND chain is repurposed "
            "to propagate carries during up-counting and borrows during down-counting, eliminating duplicate arithmetic logic."
        ),
        "code_snippet": (
            "module cnt_updown_aclr_behav (input clk, input clr, input up_down, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge clr)\n"
            "    if (clr)         q <= 4'b0000;\n"
            "    else if (up_down) q <= q + 1'b1;\n"
            "    else             q <= q - 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = clr, SW[0] = up_down (1=up, 0=down), HEX0 = q"
    },
    {
        "num": 15,
        "title": "4-bit Signed Up Counter with Asynchronous Reset",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 74,
        "question": "Why is the hardware of the signed counter identical to the unsigned one? When does overflow occur?",
        "answer": (
            "Hardware equivalence:\n"
            "In two's complement binary arithmetic, addition is mathematically isomorphic to unsigned modular addition. "
            "Incrementing a 4-bit binary vector `q + 1'b1` produces the exact same bit transitions regardless of whether the bit pattern "
            "is interpreted as unsigned (0 to 15) or signed two's complement (-8 to +7). Therefore, the synthesized gate netlist "
            "(flip-flops and XOR/AND incrementer logic) is 100% identical.\n\n"
            "Occurrence of signed overflow:\n"
            "A 4-bit two's complement counter spans the range -8 (4'b1000) to +7 (4'b0111). "
            "Signed arithmetic overflow occurs on the transition from +7 to +8: incrementing 4'b0111 produces 4'b1000. "
            "In two's complement, 4'b1000 represents -8, meaning the counter abruptly wrapped from maximum positive to minimum negative. "
            "Overflow condition: `V = ~q[3] & (q_next[3])` (sign bit unexpectedly flips from 0 to 1 upon incrementing a positive number)."
        ),
        "code_snippet": (
            "module cnt_signed_up_behav (input clk, input rst, output reg signed [3:0] q);\n"
            "  always @(posedge clk or posedge rst)\n"
            "    if (rst) q <= 4'sd0;\n"
            "    else     q <= q + 1'sd1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = rst, HEX0 = magnitude |q|, LEDG[0] = sign bit (1=negative)"
    },
    {
        "num": 16,
        "title": "4-bit Up Counter with Asynchronous Reset and Modulo Maximum (parameterised)",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 78,
        "question": "Why is the template with MAX = 16 just an ordinary 4-bit counter? Why is % expensive in hardware?",
        "answer": (
            "Why MAX = 16 is an ordinary counter:\n"
            "A 4-bit binary register naturally overflows and rolls over from 15 (4'b1111) to 0 (4'b0000) when incremented, "
            "inherently performing modulo-16 arithmetic. Therefore, specifying `MAX = 16` requires zero additional comparator logic; "
            "the rollover condition is completely free in hardware.\n\n"
            "Why the modulo operator (%) is expensive in synthesis:\n"
            "The Verilog modulus operator `%` represents general integer remainder division. Unless the divisor is an exact power of 2 "
            "(which simplifies to bit masking), synthesizing `q % MAX` infers a complete combinational divider array (subtractors and multiplexers). "
            "This consumes dozens of logic elements (LUTs) and introduces huge propagation delays. In contrast, an explicit comparator "
            "`if (q == MAX - 1) q <= 0; else q <= q + 1;` synthesizes into a single equality comparator gate."
        ),
        "code_snippet": (
            "module cnt_mod_max #(parameter MAX = 10) (input clk, input rst, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge rst)\n"
            "    if (rst)          q <= 4'd0;\n"
            "    else if (q == MAX-1) q <= 4'd0;    // efficient comparator rollover\n"
            "    else              q <= q + 1'b1;\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = rst, HEX0 = q (0..9 when parameterised as decade counter)"
    },
    {
        "num": 17,
        "title": "4-bit Unsigned Up Accumulator with Asynchronous Clear",
        "chapter": "Chapter 3: Counters and Accumulators",
        "tut_page": 83,
        "question": "Explain generate and propagate in the full adder. What happens to the carry out of bit 3?",
        "answer": (
            "Generate and Propagate definitions:\n"
            "  * Generate (G_i = A_i & B_i): A full adder stage generates a carry-out of 1 unconditionally whenever both inputs are 1, "
            "irrespective of the incoming carry.\n"
            "  * Propagate (P_i = A_i ^ B_i): When exactly one input is 1, the adder stage propagates any incoming carry-in directly to the carry-out (C_{out} = C_{in}).\n\n"
            "Fate of the carry-out of bit 3:\n"
            "In an accumulator, the register holds the running sum $S_{new} = S_{old} + D$. If the sum exceeds the 4-bit capacity ($> 15$), "
            "a carry-out is generated from bit 3 ($C_4$). Because the accumulator register is only 4 bits wide, this carry-out is discarded, "
            "resulting in unsigned modular accumulation modulo 16 ($2^4$). In processor datapaths, this carry-out is typically routed to a status register (Carry Flag)."
        ),
        "code_snippet": (
            "module accum_up_aclr_behav (input clk, input clr, input [3:0] d, output reg [3:0] q);\n"
            "  always @(posedge clk or posedge clr)\n"
            "    if (clr) q <= 4'b0000;\n"
            "    else     q <= q + d;               // accumulates input d\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = clr, SW[3:0] = d, HEX0 = q, HEX4 = d"
    },

    # ---------------- Chapter 4: Shift Registers ----------------
    {
        "num": 18,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Serial In and Serial Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 88,
        "question": "Why must the shift be written with non-blocking assignments? What does tmp << 1 put into bit 0?",
        "answer": (
            "Why non-blocking assignments (<=) are mandatory:\n"
            "Non-blocking assignments evaluate their right-hand sides concurrently and update register variables in the Non-Blocking "
            "Assignment (NBA) region of the event queue. This accurately models physical flip-flops that simultaneously sample their inputs "
            "at the rising clock edge before updating their outputs. If blocking assignments (`=`) were used sequentially in a loop "
            "(`tmp[1] = tmp[0]; tmp[2] = tmp[1]; ...`), data would ripple completely through all 8 stages within a single simulation delta cycle, "
            "collapsing the 8-bit shift register into a single wire.\n\n"
            "What `tmp << 1` puts into bit 0:\n"
            "The Verilog left-shift operator `<<` shifts all bits to the left and zero-fills the least significant position. "
            "Therefore, `tmp << 1` unconditionally inserts a logic 0 into bit 0. To properly incorporate the serial input bit `si`, "
            "concatenation must be used: `tmp <= {tmp[6:0], si};`."
        ),
        "code_snippet": (
            "module sreg_siso_behav (input clk, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk)\n"
            "    tmp <= {tmp[6:0], si};             // non-blocking shift concatenation\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = si, LEDG[0] = so, LEDR[7:0] = tmp (debug port)"
    },
    {
        "num": 19,
        "title": "8-bit Shift-Left Register, Negative-Edge Clock, Clock Enable, Serial In and Serial Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 92,
        "question": "With clk = ~KEY[0], on which action of the button does a negedge register shift - press or release?",
        "answer": (
            "Button mechanics on the Altera DE2 board:\n"
            "The push-buttons (KEY[3:0]) are active-LOW hardware circuits with pull-up resistors:\n"
            "  * Unpressed state: KEY[0] = 1  -->  clk = ~KEY[0] = ~1 = 0 (logic low).\n"
            "  * Pressed state:   KEY[0] = 0  -->  clk = ~KEY[0] = ~0 = 1 (logic high).\n\n"
            "Clock edge timing:\n"
            "  - When the user PRESSES KEY[0]: `clk` transitions from 0 to 1 (RISING edge).\n"
            "  - When the user RELEASES KEY[0]: `clk` transitions from 1 to 0 (FALLING / NEGATIVE edge).\n"
            "Since the register is sensitive to `negedge clk` (`always @(negedge clk)`), the shift operation occurs strictly upon the **RELEASE** action of the push-button."
        ),
        "code_snippet": (
            "module sreg_negedge_ce_behav (input clk, input ce, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(negedge clk)\n"
            "    if (ce) tmp <= {tmp[6:0], si};     // shifts on falling clock edge\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk (release shifts), SW[0] = si, SW[1] = ce, LEDG[0] = so, LEDR[7:0] = tmp"
    },
    {
        "num": 20,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Asynchronous Clear, Serial In and Serial Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 96,
        "question": "Compare the reset structure of Examples 18 and 20. Why does the template of Example 18 have no reset?",
        "answer": (
            "Comparison of reset structures:\n"
            "  * Example 18: Uninitialized register (`always @(posedge clk)`). Flip-flops power up with unassigned values (simulation `x`). "
            "To reach a known deterministic state, it requires shifting in 8 valid bits over 8 consecutive clock cycles.\n"
            "  * Example 20: Asynchronous active-low reset (`always @(posedge clk or negedge clr)`). Asserting `clr = 0` triggers dedicated "
            "hardware reset pins, immediately zeroing all 8 flip-flops simultaneously in 0 ns without requiring a clock.\n\n"
            "Why Example 18 omits reset:\n"
            "Many high-speed data-streaming pipelines (such as DSP delay lines and serial communication shift registers) deliberately omit "
            "reset networks to save silicon routing area and reduce capacitive load on flip-flop control pins. Because the shift register "
            "is continuously flushed with incoming serial data, it becomes completely initialized after 8 clock cycles anyway."
        ),
        "code_snippet": (
            "module sreg_aclr_behav (input clk, input clr, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk or negedge clr)\n"
            "    if (!clr) tmp <= 8'h00;            // dedicated async clear\n"
            "    else      tmp <= {tmp[6:0], si};\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = clr (active low), SW[0] = si, LEDG[0] = so, LEDR[7:0] = tmp"
    },
    {
        "num": 21,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Synchronous Set, Serial In and Serial Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 100,
        "question": "Why does the synchronous set need one OR gate per stage?",
        "answer": (
            "In synchronous set, asserting `s = 1` must force every flip-flop to logic 1 at the next rising clock edge, overriding the shifting serial data.\n"
            "For every individual bit stage `i` (from bit 0 to bit 7), the next-state input equation is:\n"
            "  D_i = s ? 1 : D_shift[i] = s | D_shift[i]\n"
            "Because this Boolean function is implemented across all 8 independent flip-flop inputs, physical synthesis requires an OR gate in front of the D input "
            "of every single stage (8 OR gates total). Whenever `s = 1`, all 8 OR gates evaluate to 1, guaranteeing that the entire byte is synchronously preset to 8'hFF."
        ),
        "code_snippet": (
            "module sreg_sset_behav (input clk, input s, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk)\n"
            "    if (s) tmp <= 8'hFF;               // synchronous set requires 8 OR gates\n"
            "    else   tmp <= {tmp[6:0], si};\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = si, SW[1] = s, LEDG[0] = so, LEDR[7:0] = tmp"
    },
    {
        "num": 22,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Serial In and Parallel Out (SIPO)",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 104,
        "question": "After how many clocks is a full byte available on po? Which bit arrives in po[7]?",
        "answer": (
            "Number of clocks required:\n"
            "In a Serial-In Parallel-Out (SIPO) shift register, data is shifted one bit per clock cycle. To load a complete 8-bit byte from the serial stream, "
            "exactly **8 clock cycles** are required.\n\n"
            "Destination of the first bit:\n"
            "Since the register shifts left (`tmp <= {tmp[6:0], si};`), serial data enters at the least significant bit (`tmp[0]`) and shifts one position to the left on each subsequent clock edge.\n"
            "  * Clock 1: Bit d0 resides in tmp[0].\n"
            "  * Clock 2: Bit d0 shifts to tmp[1].\n"
            "  * ...\n"
            "  * Clock 8: Bit d0 has shifted through all 7 internal stages and arrives at the most significant bit `po[7]`.\n"
            "Thus, the very FIRST serial bit sent arrives in `po[7]`, and the last serial bit sent resides in `po[0]`."
        ),
        "code_snippet": (
            "module sreg_sipo_behav (input clk, input si, output [7:0] po);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk)\n"
            "    tmp <= {tmp[6:0], si};\n"
            "  assign po = tmp;                     // all 8 bits available in parallel\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = si, LEDR[7:0] = po, HEX1-HEX0 = po"
    },
    {
        "num": 23,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Asynchronous Parallel Load, Serial In and Serial Out (PISO)",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 108,
        "question": "Why is an asynchronous parallel load discouraged on FPGAs?",
        "answer": (
            "Reasons why asynchronous parallel load is strongly discouraged in FPGA design:\n"
            "1. Architectural Incompatibility: Standard FPGA Logic Elements (such as Altera Cyclone IV LEs) feature flip-flops with a single shared asynchronous clear/preset "
            "line per Logic Array Block (LAB). They do not support independent, per-bit asynchronous set and clear driven by variable parallel data.\n"
            "2. Hazard-Prone Emulation: To emulate asynchronous load, synthesis tools must construct combinational feedback latch loops around the flip-flops. "
            "These latch loops create severe timing hazards, race conditions, and unconstrained timing paths that cannot be verified by Static Timing Analysis (TimeQuest).\n"
            "3. Superior Alternative: Synchronous parallel load (`always @(posedge clk) if (load) q <= d; else ...`) synthesizes cleanly into dedicated 2:1 multiplexers "
            "with zero timing penalties and full testability."
        ),
        "code_snippet": (
            "module sreg_piso_aload_behav (input clk, input load, input [7:0] d, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk or posedge load)\n"
            "    if (load) tmp <= d;                // async load is problematic on FPGAs\n"
            "    else      tmp <= {tmp[6:0], si};\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, KEY[1] = load, SW[0] = si, SW[17:10] = d, LEDG[0] = so, LEDR[7:0] = tmp"
    },
    {
        "num": 24,
        "title": "8-bit Shift-Left Register, Positive-Edge Clock, Synchronous Parallel Load, Serial In and Serial Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 112,
        "question": "Draw the mux + flip-flop bit-slice. How would you extend it to a universal shift register (74HC194)?",
        "answer": (
            "Bit-slice architecture:\n"
            "Each bit-slice contains a 2:1 multiplexer driving a D flip-flop:\n"
            "  D_next[i] = sload ? d[i] : q[i-1]   (for i > 0, and D_next[0] = sload ? d[0] : si).\n"
            "The multiplexer selects between parallel input data `d[i]` (when sload = 1) and the shifted serial data from the neighboring flip-flop (when sload = 0).\n\n"
            "Extension to a 74HC194 Universal Shift Register:\n"
            "Replace the 2:1 multiplexer with a 4:1 multiplexer controlled by a 2-bit mode select `s[1:0]`:\n"
            "  - s = 2'b00 (Hold):        D_next[i] = q[i]\n"
            "  - s = 2'b01 (Shift Right): D_next[i] = q[i+1] (with D_next[7] = SR_IN)\n"
            "  - s = 2'b10 (Shift Left):  D_next[i] = q[i-1] (with D_next[0] = SL_IN)\n"
            "  - s = 2'b11 (Parallel Load): D_next[i] = d[i]\n"
            "This provides complete multi-mode universal functionality on a single synchronous clock domain."
        ),
        "code_snippet": (
            "module sreg_sload_behav (input clk, input sload, input [7:0] d, input si, output so);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk)\n"
            "    if (sload) tmp <= d;               // clean 2:1 mux synchronous load\n"
            "    else       tmp <= {tmp[6:0], si};\n"
            "  assign so = tmp[7];\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[1] = sload, SW[0] = si, SW[17:10] = d, LEDG[0] = so, LEDR[7:0] = tmp"
    },
    {
        "num": 25,
        "title": "8-bit Shift-Left/Shift-Right Register, Positive-Edge Clock, Serial In and Parallel Out",
        "chapter": "Chapter 4: Shift Registers",
        "tut_page": 116,
        "question": "Explain the port-width bug of the template (output po). What does Verilog do with the extra bits?",
        "answer": (
            "Explanation of the port-width bug:\n"
            "In the original course tutorial template, the module header declares `output po;` without specifying an explicit bit range `[7:0]`. "
            "Under IEEE Verilog standards, an un-dimensioned port identifier defaults implicitly to a **1-bit scalar net** (`wire po`). "
            "However, the internal registered signal is declared as an 8-bit vector: `reg [7:0] tmp;` with continuous assignment `assign po = tmp;`.\n\n"
            "How Verilog handles width mismatches:\n"
            "Verilog performs automatic, silent truncation on assigning an 8-bit vector to a 1-bit wire. It connects only the least significant bit "
            "(`po = tmp[0]`) and silently drops the upper 7 bits (`tmp[7:1]`). Consequently, the parallel output port transmits only 1 bit instead of a full byte.\n\n"
            "The fix:\n"
            "Declare the output port with explicit vector range: `output [7:0] po;`."
        ),
        "code_snippet": (
            "module sreg_bidir_behav (input clk, input left_right, input si, output [7:0] po);\n"
            "  reg [7:0] tmp;\n"
            "  always @(posedge clk)\n"
            "    if (left_right) tmp <= {tmp[6:0], si}; // shift left\n"
            "    else            tmp <= {si, tmp[7:1]}; // shift right\n"
            "  assign po = tmp;                     // corrected 8-bit output port\n"
            "endmodule"
        ),
        "fpga_mapping": "KEY[0] = clk, SW[0] = si, SW[1] = left_right (1=left, 0=right), LEDR[7:0] = po"
    }
]

print(f"Loaded {len(DATA_CH1_TO_CH4)} items for Chapters 1-4.")
