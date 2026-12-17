# Out-of-context build of riscv_cpu for the Artix-7, for Fmax and resource numbers.
#
# usage (from the repo root):
#   vivado -mode batch -nojournal -log vivado_out/last.log -source vivado/build.tcl -tclargs <design> <period_ns> [prog]
#   e.g.  ... -tclargs rtl 10.0          (100 MHz baseline)
#         ... -tclargs rtl_branch 6.667  (150 MHz target)
#
# Out-of-context = no pins, no I/O buffers: the numbers are the core's own
# register-to-register timing, which is what the closure log tracks.

if {[llength $argv] < 2} { error "usage: -tclargs <design> <period_ns> \[prog\]" }
set design [lindex $argv 0]
set period [lindex $argv 1]
set prog   [expr {[llength $argv] > 2 ? [lindex $argv 2] : "ld_st"}]
set part   xc7a35tftg256-1

set root [file normalize [file join [file dirname [info script]] ..]]
set out  [file join $root vivado_out "${design}_${period}ns"]
file mkdir $out

# --- sources: package first ----------------------------------------------
set src  [lsort [glob [file join $root $design *.sv]]]
set pkg  [lsearch -all -inline $src *rv_pkg.sv]
set rest [lsearch -all -inline -not $src *rv_pkg.sv]
read_verilog -sv [concat $pkg $rest]

# --- program in the ROM ---------------------------------------------------
# An all-zero ROM lets Vivado delete most of the CPU, so always load a real
# program. ld_st is the largest test (935 words), which also forces a BRAM.
set imem [file join $root tests out "${prog}_imem.hex"]
set dmem [file join $root tests out "${prog}_dmem.hex"]
foreach f [list $imem $dmem] {
  if {![file exists $f]} { error "missing $f: run tests/bare-env/build.sh first" }
}

# --- clock constraint -----------------------------------------------------
set xdc [file join $out clock.xdc]
set fh [open $xdc w]
puts $fh "create_clock -name clk -period $period \[get_ports clk\]"
close $fh
read_xdc -mode out_of_context $xdc

# --- flow -----------------------------------------------------------------
synth_design -top riscv_cpu -part $part -mode out_of_context \
  -generic "IMEM_INIT=\"$imem\"" -generic "DMEM_INIT=\"$dmem\""
report_utilization -file [file join $out util_synth.rpt]

opt_design
place_design
phys_opt_design
route_design

# --- reports --------------------------------------------------------------
report_timing_summary -file [file join $out timing_summary.rpt]
report_timing -setup -max_paths 10 -nworst 1 -path_type full -input_pins \
  -file [file join $out worst_paths.rpt]
report_utilization -file [file join $out util.rpt]
report_utilization -hierarchical -file [file join $out util_hier.rpt]
report_design_analysis -logic_level_distribution -file [file join $out logic_levels.rpt]
write_checkpoint -force [file join $out routed.dcp]

# --- one-line summary -----------------------------------------------------
set p    [lindex [get_timing_paths -setup -max_paths 1] 0]
set wns  [get_property SLACK $p]
set fmax [expr {1000.0 / ($period - $wns)}]
set luts [llength [get_cells -hier -filter {PRIMITIVE_GROUP == LUT}]]
set ffs  [llength [get_cells -hier -filter {PRIMITIVE_GROUP == FLOP_LATCH}]]
set brams [llength [get_cells -hier -filter {PRIMITIVE_GROUP == BLOCKRAM}]]
set line [format "%s  period=%.3f ns  WNS=%.3f ns  Fmax=%.1f MHz  LUT=%d  FF=%d  BRAM=%d  worst: %s -> %s" \
  $design $period $wns $fmax $luts $ffs $brams \
  [get_property STARTPOINT_PIN $p] [get_property ENDPOINT_PIN $p]]
puts "\n===== $line =====\n"
set fh [open [file join $root vivado_out summary.txt] a]
puts $fh "[clock format [clock seconds] -format {%Y-%m-%d %H:%M}]  $line"
close $fh
