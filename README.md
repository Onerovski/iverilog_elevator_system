This repository contains a robust, FSM-based elevator control system designed and verified using Verilog HDL. The project demonstrates a modular and parameterized hardware architecture suitable for FPGA implementation.
 Project Overview

This Hardware IP implements a sophisticated controller for a 3-floor lift system. It manages vertical movement, door operations, and priority-based request handling using a synchronous sequential logic approach.
Key Features:

    Three-Block FSM Architecture: Separation of Next State Logic, State Memory, and Output Logic for maximum reliability and synthesis efficiency.

    Parameterized Design: The floor count is easily scalable via the NUM_FLOORS parameter.

    Synchronous Operation: Integrated with global clk and rst signals for stable hardware performance.

    Priority Request Handling: Intelligent logic to manage simultaneous internal (cabin) and external (hallway) calls.

    Safety Interlocks: Hard-wired prevention of motor activation while the door is in the DOOR_OPEN state.
  Digital Design Architecture

The controller operates based on a Finite State Machine (FSM) with four primary states:

    IDLE (00): Elevator is stationary, waiting for requests.

    MOVING_UP (01): Motor active in upward direction.

    MOVING_DOWN (10): Motor active in downward direction.

    DOOR_OPEN (11): Arrival at target floor, passengers boarding/exiting.

1. Compile the design and testbench
iverilog -o lift_sim lift_fsm.v tb_lift_fsm.v

# 2. Run the simulation to generate VCD file
vvp lift_sim

# 3. View waveforms in GTKWave
gtkwave lift_fsm.vcd
