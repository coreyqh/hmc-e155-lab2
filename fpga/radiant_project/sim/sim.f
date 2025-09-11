-L work
-reflib pmi_work
-reflib ovi_ice40up


"C:/Users/chickson/workspace/hmc-e155-lab2/fpga/src/lab2_top.sv" 
"C:/Users/chickson/workspace/hmc-e155-lab2/fpga/src/seven_seg_dec.sv" 
"C:/Users/chickson/workspace/hmc-e155-lab2/fpga/sim/lab2_tb_sim.sv" 
-sv
-optionset VOPTDEBUG
+noacc+pmi_work.*
+noacc+ovi_ice40up.*

-vopt.options
  -suppress vopt-7033
-end

-gui
-top lab2_tb_sim
-vsim.options
  -suppress vsim-7033,vsim-8630,3009,3389
-end

-do "view wave"
-do "add wave /*"
-do "run -all"
