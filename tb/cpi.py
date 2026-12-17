import csv, collections, pathlib
rows = csv.reader(open(pathlib.Path(__file__).parents[1] / "sim_build" / "cycles.csv"))
c = collections.defaultdict(dict)
for design, prog, cyc in rows:
    c[design][prog] = int(cyc)
base = c["single_cycle"]
for d in ("rtl", "rtl_branch"):
    common = [p for p in base if p in c[d] and not p.startswith("dir_")]
    cpi = sum(c[d][p] for p in common) / sum(base[p] for p in common)
    print(f"{d:11s} CPI={cpi:.3f} over {len(common)} rv32ui tests")
    for p in ("ld_st", "lw", "beq", "jalr"):          # the ones row 2 should affect
        if p in common: print(f"    {p:6s} {c[d][p] / base[p]:.3f}")