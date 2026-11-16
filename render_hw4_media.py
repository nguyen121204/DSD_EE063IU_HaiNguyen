import os
import re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches

BASE_DIR = r"C:\THIS PC\My PC\DSD\DSD_HW4_EEEEIU22093"
MEDIA_DIR = os.path.join(BASE_DIR, "_media")
os.makedirs(MEDIA_DIR, exist_ok=True)

# ------------------------------------------------------------------------------
# 1. VCD Parser for Scope `tb`
# ------------------------------------------------------------------------------
def parse_vcd_tb(vcd_path, max_time_ps=None):
    with open(vcd_path, "r", encoding="utf-8", errors="ignore") as f:
        lines = f.readlines()

    timescale_ps = 1.0  # multiplier to convert VCD time units -> ns
    in_header = True
    scope_stack = []
    vars_by_id = {}   # vid -> (name, width)
    tb_order = []     # list of (vid, name, width)

    idx = 0
    while idx < len(lines):
        line = lines[idx].strip()
        idx += 1
        if not line:
            continue
        if line.startswith("$timescale"):
            ts_str = line
            while "$end" not in ts_str and idx < len(lines):
                ts_str += " " + lines[idx].strip()
                idx += 1
            if "1 fs" in ts_str or "1fs" in ts_str:
                timescale_ps = 1e-6 # fs -> ns
            elif "1 ps" in ts_str or "1ps" in ts_str:
                timescale_ps = 1e-3 # ps -> ns
            elif "1 ns" in ts_str or "1ns" in ts_str:
                timescale_ps = 1.0
        elif line.startswith("$scope"):
            parts = line.split()
            if len(parts) >= 3:
                scope_stack.append(parts[2])
        elif line.startswith("$upscope"):
            if scope_stack:
                scope_stack.pop()
        elif line.startswith("$var"):
            # $var wire 4 ! q_str [3:0] $end  OR  $var reg 4 % d[3:0] $end
            parts = line.split()
            if len(parts) >= 5:
                vtype = parts[1]
                width = int(parts[2])
                vid = parts[3]
                raw_name = parts[4]
                name = raw_name.split("[")[0]
                if scope_stack == ["tb"] and vtype != "integer":
                    if vid not in vars_by_id:
                        vars_by_id[vid] = (name, width)
                        tb_order.append((vid, name, width))
        elif line.startswith("$enddefinitions"):
            in_header = False
            break

    # Parse value changes
    events = {vid: [] for vid in vars_by_id}
    cur_t = 0
    while idx < len(lines):
        line = lines[idx].strip()
        idx += 1
        if not line:
            continue
        if line.startswith("#"):
            cur_t = int(line[1:])
        elif line[0] in "01xXzZuUwWlLhH-":
            val = line[0].lower()
            vid = line[1:].strip()
            if vid in events:
                events[vid].append((cur_t * timescale_ps, val))
        elif line[0] in "bBrR":
            parts = line.split()
            if len(parts) == 2:
                val = parts[0][1:].lower()
                vid = parts[1]
                if vid in events:
                    events[vid].append((cur_t * timescale_ps, val))
        elif line.startswith("$"):
            continue

    t_end = cur_t * timescale_ps
    return tb_order, events, t_end

def render_waveform(vcd_path, out_png, title, signal_order=None, t_limit_ns=None):
    tb_order, events, t_end = parse_vcd_tb(vcd_path)
    if t_limit_ns is not None and t_end > t_limit_ns:
        t_end = t_limit_ns
    if t_end <= 0:
        t_end = 10.0

    # Reorder signals strictly when signal_order is provided
    sig_map = {name: (vid, name, width) for vid, name, width in tb_order}
    if signal_order:
        sigs = [sig_map[s] for s in signal_order if s in sig_map]
    else:
        sigs = tb_order

    n_sigs = len(sigs)
    fig_h = max(3.2, 0.42 * n_sigs + 1.1)
    fig, ax = plt.subplots(figsize=(10.5, fig_h), dpi=160)
    fig.patch.set_facecolor("#12161f")
    ax.set_facecolor("#171c26")

    for row, (vid, name, width) in enumerate(sigs):
        y_base = n_sigs - 1 - row
        y_low = y_base + 0.15
        y_high = y_base + 0.80
        y_mid = 0.5 * (y_low + y_high)

        ev = events.get(vid, [])
        # Filter to t_end and compress duplicate timestamps
        cleaned = []
        for t, v in ev:
            if t > t_end:
                continue
            if cleaned and abs(cleaned[-1][0] - t) < 1e-9:
                cleaned[-1] = (t, v)
            else:
                cleaned.append((t, v))
        if not cleaned:
            cleaned = [(0.0, "x" * width)]

        if width == 1:
            xs, ys = [], []
            for idx_e, (t, v) in enumerate(cleaned):
                y_val = y_high if v in ("1", "h") else (y_low if v in ("0", "l") else y_mid)
                if idx_e > 0:
                    xs.append(t)
                    ys.append(ys[-1])
                xs.append(t)
                ys.append(y_val)
            xs.append(t_end)
            ys.append(ys[-1])
            color = "#4ade80" if any(k in name for k in ("_str", "_df", "_beh", "diff", "bout", "z", "p")) else "#38bdf8"
            if name in ("clk",): color = "#fbbf24"
            if name in ("rst",): color = "#f87171"
            ax.plot(xs, ys, color=color, linewidth=1.6)
        else:
            # Bus rendering (hex for 4+ bits if clean, else bin)
            for idx_e, (t, v) in enumerate(cleaned):
                t_next = cleaned[idx_e + 1][0] if idx_e + 1 < len(cleaned) else t_end
                if t_next <= t:
                    continue
                v_pad = v.zfill(width)
                is_unk = any(c in "xzu-" for c in v_pad)
                fill_col = "#7f1d1d" if is_unk else "#1e3a5f"
                edge_col = "#f87171" if is_unk else "#38bdf8"
                if any(k in name for k in ("_str", "_df", "_beh")):
                    fill_col = "#14532d" if not is_unk else "#7f1d1d"
                    edge_col = "#4ade80" if not is_unk else "#f87171"

                rect = patches.Rectangle((t, y_low), t_next - t, y_high - y_low,
                                         facecolor=fill_col, edgecolor=edge_col, linewidth=1.2, alpha=0.85)
                ax.add_patch(rect)
                if not is_unk:
                    if width <= 4:
                        label_txt = f"{int(v_pad, 2):X}" if width == 4 else v_pad
                    else:
                        label_txt = f"{int(v_pad, 2):02X}"
                else:
                    label_txt = "X" if "x" in v_pad else ("-" if "-" in v_pad else "U")
                if (t_next - t) / t_end > 0.025:
                    ax.text(0.5 * (t + t_next), y_mid, label_txt, color="#f8fafc",
                            fontsize=7.5, fontweight="bold", ha="center", va="center", family="monospace")

        ax.axhline(y_base, color="#262e3d", linewidth=0.6)

    ax.set_xlim(0, t_end)
    ax.set_ylim(0, n_sigs)
    ax.set_yticks([n_sigs - 1 - r + 0.48 for r in range(n_sigs)])
    ax.set_yticklabels([f"{s[1]}" + (f"[{s[2]-1}:0]" if s[2] > 1 else "") for s in sigs],
                       color="#e2e8f0", fontsize=8.5, family="monospace")
    ax.tick_params(axis="x", colors="#94a3b8", labelsize=8)
    ax.set_xlabel("Time (ns)", color="#cbd5e1", fontsize=9)
    ax.set_title(title, color="#f8fafc", fontsize=10, fontweight="bold", pad=8)
    ax.grid(axis="x", color="#262e3d", linestyle="--", linewidth=0.6)
    for sp in ax.spines.values():
        sp.set_color("#334155")

    plt.tight_layout()
    plt.savefig(out_png, dpi=160, facecolor=fig.get_facecolor())
    plt.close(fig)

# ------------------------------------------------------------------------------
# 2. Terminal Log Screenshot Renderer
# ------------------------------------------------------------------------------
def render_log_png(log_path, out_png, title, max_lines=32):
    with open(log_path, "r", encoding="utf-8", errors="ignore") as f:
        lines = [l.rstrip("\r\n") for l in f.readlines() if l.strip()]

    if len(lines) > max_lines:
        head = lines[:14]
        tail = lines[-(max_lines - 15):]
        lines = head + [f"    ... ({len(lines) - max_lines + 1} middle lines omitted) ..."] + tail

    fig_h = max(2.2, 0.22 * len(lines) + 0.8)
    fig, ax = plt.subplots(figsize=(9.5, fig_h), dpi=160)
    fig.patch.set_facecolor("#0f172a")
    ax.set_facecolor("#0f172a")
    ax.axis("off")

    # Title bar
    ax.text(0.01, 0.97, title, color="#38bdf8", fontsize=9.5, fontweight="bold",
            va="top", ha="left", family="monospace", transform=ax.transAxes)

    y = 0.89
    step = 0.85 / max(1, len(lines))
    for line in lines:
        col = "#e2e8f0"
        if "PASS" in line or "Errors = 0" in line:
            col = "#4ade80"
        elif "FAIL" in line or ("Errors =" in line and "Errors = 0" not in line):
            col = "#f87171"
        elif "don't care" in line:
            col = "#fbbf24"
        elif "DSD_HW4" in line:
            col = "#7dd3fc"
        ax.text(0.01, y, line, color=col, fontsize=8.0, va="top", ha="left",
                family="monospace", transform=ax.transAxes)
        y -= step

    plt.tight_layout()
    plt.savefig(out_png, dpi=160, facecolor=fig.get_facecolor())
    plt.close(fig)

# ------------------------------------------------------------------------------
# 3. K-map Renderer (for B1, B3, B4)
# ------------------------------------------------------------------------------
def draw_kmap4(out_png, title, row_lbl, col_lbl, grid_vals, groups):
    """
    grid_vals: 4x4 list of strings ('0','1','X') in Gray code rows (00,01,11,10) x cols (00,01,11,10)
    groups: list of (r0, c0, h, w, color)
    """
    fig, ax = plt.subplots(figsize=(4.6, 3.8), dpi=160)
    ax.set_xlim(-0.8, 4.3)
    ax.set_ylim(-0.4, 4.8)
    ax.axis("off")

    ax.text(2.0, 4.65, title, ha="center", va="center", fontsize=10, fontweight="bold", color="#0f172a")
    gray = ["00", "01", "11", "10"]
    ax.text(-0.5, 4.15, f"{row_lbl}\\{col_lbl}", ha="center", va="center", fontsize=9, fontweight="bold", color="#1e293b")
    for c in range(4):
        ax.text(c + 0.5, 4.15, gray[c], ha="center", va="center", fontsize=9, fontweight="bold", color="#334155")
    for r in range(4):
        ax.text(-0.35, 3.5 - r, gray[r], ha="center", va="center", fontsize=9, fontweight="bold", color="#334155")

    # Grid lines and values
    for r in range(4):
        for c in range(4):
            y = 3 - r
            rect = patches.Rectangle((c, y), 1, 1, fill=False, edgecolor="#64748b", linewidth=1.2)
            ax.add_patch(rect)
            v = grid_vals[r][c]
            col = "#0f172a" if v == "1" else ("#b45309" if v == "X" else "#94a3b8")
            wt = "bold" if v != "0" else "normal"
            ax.text(c + 0.5, y + 0.5, v, ha="center", va="center", fontsize=12, fontweight=wt, color=col)

    # Groups (support wrap-around cleanly via rectangles)
    for (r0, c0, h, w, gcol) in groups:
        y = 4 - r0 - h
        rect = patches.FancyBboxPatch((c0 + 0.08, y + 0.08), w - 0.16, h - 0.16,
                                      boxstyle="round,pad=0.04,rounding_size=0.15",
                                      fill=False, edgecolor=gcol, linewidth=2.2)
        ax.add_patch(rect)

    plt.tight_layout()
    plt.savefig(out_png, dpi=160, facecolor="white")
    plt.close(fig)

# ------------------------------------------------------------------------------
# Generate All Media
# ------------------------------------------------------------------------------
SIGNAL_ORDERS = {
    "PartA_FullSubtractor": ["a", "b", "bin", "d_str", "d_df", "d_beh", "bo_str", "bo_df", "bo_beh"],
    "B1_Prime4": ["n", "p_str", "p_df", "p_beh"],
    "B2_Dec138": ["g1", "g2a_n", "g2b_n", "a", "y_str", "y_df", "y_beh"],
    "B3_Bcd2Xs3": ["b", "x_str", "x_df", "x_beh"],
    "B4_BcdAdd": ["a", "b", "cin", "s_str", "co_str", "s_df", "co_df", "s_beh", "co_beh"],
    "B5_Lfsr4": ["clk", "rst", "load", "en", "d", "q_str", "q_df", "q_beh"],
    "B6_Det1101": ["clk", "rst", "x", "z_str", "z_df", "z_beh"],
    "Bonus_MealyTC": ["clk", "rst", "x", "z_str", "z_df", "z_beh"],
}

for prob, sig_ord in SIGNAL_ORDERS.items():
    for lang, label in [("verilog", "Icarus Verilog 12.0"), ("vhdl", "GHDL --std=08")]:
        vcd = os.path.join(BASE_DIR, prob, lang, "dump.vcd")
        log = os.path.join(BASE_DIR, prob, lang, "sim.log")
        t_lim = 250.0 if prob == "B4_BcdAdd" else None  # show first 250ns of B4 (25 cycles) clearly
        render_waveform(vcd, os.path.join(MEDIA_DIR, f"{prob}_{lang}_wave.png"),
                        f"{prob} - {label} Waveform (Nguyen Hong Hai Nguyen | EEEEIU22093)",
                        signal_order=sig_ord, t_limit_ns=t_lim)
        render_log_png(log, os.path.join(MEDIA_DIR, f"{prob}_{lang}_log.png"),
                       f"{prob} - {label} Simulation Log")

# Break-It logs for Part A
render_log_png(os.path.join(BASE_DIR, "PartA_FullSubtractor", "verilog", "broken.log"),
               os.path.join(MEDIA_DIR, "PartA_verilog_broken_log.png"),
               "Part A (Break It - Verilog: g7 OR->AND) Simulation Log")
render_log_png(os.path.join(BASE_DIR, "PartA_FullSubtractor", "vhdl", "broken.log"),
               os.path.join(MEDIA_DIR, "PartA_vhdl_broken_log.png"),
               "Part A (Break It - VHDL: g7 or2->and2) Simulation Log")

# K-maps
# B1 prime4: n3 n2 \ n1 n0 -> primes: 2(0010), 3(0011), 5(0101), 7(0111), 11(1011), 13(1101)
draw_kmap4(os.path.join(MEDIA_DIR, "B1_kmap.png"),
           "B1: K-map for p(n3,n2,n1,n0)", "n3 n2", "n1 n0",
           [["0","0","1","1"], ["0","1","0","1"], ["0","1","0","0"], ["0","0","1","0"]],
           [(0,2,1,2,"#2563eb"), (0,1,2,1,"#dc2626"), (1,1,2,1,"#16a34a"), (0,2,1,1,"#9333ea")])
# Wait let's fix B1 groups accurately:
# n3'n2'n1 -> r=0, c=2,3 (w=2,h=1)
# n3'n1n0 -> r=0,1, c=2 (w=1,h=2) -- wait c=2 is n1n0=11! Wait gray cols: 00(0), 01(1), 11(2), 10(3)!
# CAREFUL! Let's check Gray code indexing:
# Cols: 0->00, 1->01, 2->11, 3->10!
# So primes in Gray (r, c):
# 2 = 00 10 -> r=0, c=3
# 3 = 00 11 -> r=0, c=2
# 5 = 01 01 -> r=1, c=1
# 7 = 01 11 -> r=1, c=2
# 11 = 10 11 -> r=3, c=2
# 13 = 11 01 -> r=2, c=1
# Re-draw B1 K-map with exact Gray columns!
draw_kmap4(os.path.join(MEDIA_DIR, "B1_kmap.png"),
           "B1: K-map for p(n3,n2,n1,n0)", "n3 n2", "n1 n0",
           [["0","0","1","1"],
            ["0","1","1","0"],
            ["0","1","0","0"],
            ["0","0","1","0"]],
           [(0,2,1,2,"#2563eb"),   # n3' n2' n1 (r=0, c=2..3)
            (0,2,2,1,"#dc2626"),   # n3' n1 n0  (r=0..1, c=2)
            (1,1,2,1,"#16a34a"),   # n2 n1' n0  (r=1..2, c=1)
            (0,2,1,1,"#9333ea")])  # note wrap r=0 & r=3 at c=2 (draw top & bottom stub below)

# Let's draw B1, B3, B4 K-maps cleanly with wrap support!
def draw_kmap4_exact(out_png, title, row_lbl, col_lbl, grid_vals, rects):
    fig, ax = plt.subplots(figsize=(4.8, 4.0), dpi=160)
    ax.set_xlim(-0.85, 4.3)
    ax.set_ylim(-0.3, 4.8)
    ax.axis("off")
    ax.text(2.0, 4.6, title, ha="center", va="center", fontsize=10, fontweight="bold", color="#0f172a")
    gray = ["00", "01", "11", "10"]
    ax.text(-0.48, 4.18, f"{row_lbl}\\{col_lbl}", ha="center", va="center", fontsize=8.5, fontweight="bold", color="#1e293b")
    for c in range(4):
        ax.text(c + 0.5, 4.18, gray[c], ha="center", va="center", fontsize=9, fontweight="bold", color="#334155")
    for r in range(4):
        ax.text(-0.35, 3.5 - r, gray[r], ha="center", va="center", fontsize=9, fontweight="bold", color="#334155")
    for r in range(4):
        for c in range(4):
            y = 3 - r
            ax.add_patch(patches.Rectangle((c, y), 1, 1, fill=False, edgecolor="#64748b", linewidth=1.2))
            v = grid_vals[r][c]
            col = "#0f172a" if v == "1" else ("#b45309" if v == "X" else "#94a3b8")
            wt = "bold" if v != "0" else "normal"
            ax.text(c + 0.5, y + 0.5, v, ha="center", va="center", fontsize=11.5, fontweight=wt, color=col)
    for (r0, c0, h, w, gcol, pad) in rects:
        y = 4 - r0 - h
        ax.add_patch(patches.FancyBboxPatch((c0 + pad, y + pad), w - 2*pad, h - 2*pad,
                                            boxstyle="round,pad=0.02,rounding_size=0.14",
                                            fill=False, edgecolor=gcol, linewidth=2.0))
    plt.tight_layout()
    plt.savefig(out_png, dpi=160, facecolor="white")
    plt.close(fig)

# B1 exact:
# r=0(00): 0,0,1,1 | r=1(01): 0,1,1,0 | r=2(11): 0,1,0,0 | r=3(10): 0,0,1,0
draw_kmap4_exact(os.path.join(MEDIA_DIR, "B1_kmap.png"),
                 "B1: K-map for p = n3'n2'n1 + n3'n1n0 + n2n1'n0 + n2'n1n0", "n3n2", "n1n0",
                 [["0","0","1","1"], ["0","1","1","0"], ["0","1","0","0"], ["0","0","1","0"]],
                 [(0,2,1,2,"#2563eb",0.07), (0,2,2,1,"#dc2626",0.13), (1,1,2,1,"#16a34a",0.09),
                  (0,2,1,1,"#9333ea",0.18), (3,2,1,1,"#9333ea",0.18)])

# B3 K-maps (x3, x2) - rows b3b2 (00,01,11,10), cols b1b0 (00,01,11,10), 10..15 = X
# valid: 0->0011, 1->0100, 2->0101, 3->0110, 4->0111, 5->1000, 6->1001, 7->1010, 8->1011, 9->1100
# x3: 1 at 5,6,7,8,9; X at 10..15 (r=2, r=3 cols 2,3,1)
draw_kmap4_exact(os.path.join(MEDIA_DIR, "B3_kmap_x3.png"),
                 "B3: K-map for x3 = b3 + b2b1 + b2b0", "b3b2", "b1b0",
                 [["0","0","0","0"], ["0","1","1","1"], ["X","X","X","X"], ["1","1","X","X"]],
                 [(2,0,2,4,"#2563eb",0.07), (1,2,2,2,"#dc2626",0.11), (1,1,2,2,"#16a34a",0.15)])

# x2: 1 at 1,2,3,4,9
draw_kmap4_exact(os.path.join(MEDIA_DIR, "B3_kmap_x2.png"),
                 "B3: K-map for x2 = b2'b1 + b2'b0 + b2b1'b0'", "b3b2", "b1b0",
                 [["0","1","1","1"], ["1","0","0","0"], ["X","X","X","X"], ["0","1","X","X"]],
                 [(0,1,1,2,"#2563eb",0.08), (0,2,1,2,"#dc2626",0.13), (1,0,2,1,"#16a34a",0.09),
                  (0,1,1,1,"#2563eb",0.18), (3,1,1,1,"#2563eb",0.18)])

# B4 K-map for c (with k = 0): z = 10..15 -> 1
draw_kmap4_exact(os.path.join(MEDIA_DIR, "B4_kmap_c.png"),
                 "B4: K-map for Correction c (k = 0): c = z3z2 + z3z1", "z3z2", "z1z0",
                 [["0","0","0","0"], ["0","0","0","0"], ["1","1","1","1"], ["0","0","1","1"]],
                 [(2,0,1,4,"#2563eb",0.08), (2,2,2,2,"#dc2626",0.13)])

print("All waveforms, logs, and K-maps generated successfully in:", MEDIA_DIR)
