`timescale 1ns / 1ps

module tb_lift_fsm();

    // Parameters
    parameter NUM_FLOORS = 3;
    
    // Inputs
    reg clk;
    reg rst;
    reg [NUM_FLOORS-1:0] inside_req;
    reg [NUM_FLOORS-2:0] up_req;
    reg [NUM_FLOORS-2:0] down_req;

    // Outputs 
    wire motor_up;
    wire motor_down;
    wire door_open;
    wire [$clog2(NUM_FLOORS)-1:0] current_floor;
    wire [1:0] state;
    wire up;
    wire down;

    // Calling the Unit Under Test
    lift_fsm #(
        .NUM_FLOORS(NUM_FLOORS)
    ) uut (
        .clk(clk), 
        .rst(rst), 
        .inside_req(inside_req), 
        .up_req(up_req), 
        .down_req(down_req), 
        .motor_up(motor_up), 
        .motor_down(motor_down), 
        .door_open(door_open), 
        .current_floor(current_floor), 
        .state(state), 
        .up(up), 
        .down(down)
    );

    // Clock Generation 
    always #5 clk = ~clk;

    // Test Scenarios
    initial begin

        $dumpfile("lift_fsm.vcd");
        $dumpvars(0, uut);

        // Initial Values
        clk = 0;
        rst = 1;
        inside_req = 0;
        up_req = 0;
        down_req = 0;

        // Reset Procedure
        #20;
        rst = 0;
        $display("System Reset, Starting Floor: %0d ", current_floor);

        // SCENARIO 1: Moving from Floor 0 to Floor 2
        #10;
        inside_req[2] = 1; // Floor 2 button is pressed
        #10;
        inside_req[2] = 0; // Button released
        $display("Scenario 1: A request was sent to Floor 2 from inside.");
        
        // Wait for the elevator to move
        wait(current_floor == 2);
        wait(state == 2'b11); // Wait until it reaches DOOR_OPEN state
        $display("The elevator has reached Floor 2 and the door has opened.");
        
        #40; // Simulate the door's open duration

        // SCENARIO 2: A passenger wishing to go up from Floor 1
        #20;
        up_req[1] = 1; // Floor 1, Up call
        #10;
        up_req[1] = 0;
        $display("Scenario 2: An external call was made from Floor 1 in the upward direction.");

        wait(current_floor == 1);
        wait(state == 2'b11);
        $display("The elevator arrived at Floor 1 and the doors opened.");

        #40;

        // SCENARIO 3: Return to Floor 0
        #20;
        inside_req[0] = 1;
        #10;
        inside_req[0] = 0;
        $display("Scenario 3: A request to return to Floor 0 was issued.");

        wait(current_floor == 0);
        wait(state == 2'b11);
        $display("The elevator returned to Floor 0.");

        #50;
        
        // SCENARIO 4: Intermediate Stop Test (stopping at Floor 1 while traveling from 0 to 2)
        #10;
        inside_req[2] = 1; 
        #20;
        // A request for Floor 1 arrives just before the elevator reaches Floor 1
        inside_req[1] = 1;
        #10;
        inside_req[1] = 0;
        inside_req[2] = 0;
        
        $display("Scenario 4: A request for Floor 1 was added while traveling to Floor 2.");

        wait(current_floor == 1 && state == 2'b11);
        $display("The elevator stopped at Floor 1, the intermediate stop.");
        
        wait(state == 2'b01); // Wait for it to resume movement
        $display("The elevator continues to Floor 2.");

        wait(current_floor == 2 && state == 2'b11);
        $display("The elevator reached its final destination, Floor 2.");

        #100;
        $display(" All Tests Completed ");
        $finish;
    end

    // Monitoring
    initial begin
        $monitor("Time: %0t | Floor: %0d | State: %b | Motor: U%b D%b | Door: %b", 
                  $time, current_floor, state, motor_up, motor_down, door_open);
    end

endmodule