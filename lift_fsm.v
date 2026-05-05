module lift_fsm #(parameter NUM_FLOORS = 3)(
    input clk, rst,
    input  [NUM_FLOORS-1:0] inside_req, 
    input  [NUM_FLOORS-2:0] up_req,     
    input  [NUM_FLOORS-2:0] down_req,   
    output reg motor_up, motor_down, door_open,
    output reg [$clog2(NUM_FLOORS)-1:0] current_floor,
    output [1:0] state,
    output up, down
);

    
    localparam IDLE        = 2'b00,
               MOVING_UP   = 2'b01,
               MOVING_DOWN = 2'b10,
               DOOR_OPEN   = 2'b11;

   
    localparam FLOOR_TIMER_LIMIT = 50; 
    localparam DOOR_TIMER_LIMIT  = 100;

    reg [1:0] present_state, next_state;
    reg [31:0] timer; 
    reg direction_up, direction_down;

    assign state = present_state;
    assign up = direction_up;
    assign down = direction_down;

    reg [NUM_FLOORS-1:0] inside_lat;
    reg [NUM_FLOORS-2:0] up_lat;
    reg [NUM_FLOORS-2:0] down_lat;

    integer i;
    reg any_above, any_below, here_req;

   
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            inside_lat <= 0; up_lat <= 0; down_lat <= 0;
        end else begin
            inside_lat <= inside_lat | inside_req;
            up_lat <= up_lat | up_req;
            down_lat <= down_lat | down_req;

            if (present_state == DOOR_OPEN) begin
                inside_lat[current_floor] <= 0;
                if (current_floor > 0) down_lat[current_floor-1] <= 0;
                if (current_floor < NUM_FLOORS-1) up_lat[current_floor] <= 0;
            end
        end
    end

    
    always @(*) begin
        any_above = 0; any_below = 0; here_req = 0;
        for (i = 0; i < NUM_FLOORS; i = i + 1) begin
            if (i > current_floor && (inside_lat[i] || (i < NUM_FLOORS-1 && up_lat[i]) || (i > 0 && down_lat[i-1])))
                any_above = 1;
            if (i < current_floor && (inside_lat[i] || (i < NUM_FLOORS-1 && up_lat[i]) || (i > 0 && down_lat[i-1])))
                any_below = 1;
        end

        // Should we stay on this floor?
        if (inside_lat[current_floor]) here_req = 1;
        else if (direction_up && up_lat[current_floor]) here_req = 1;
        else if (direction_down && current_floor > 0 && down_lat[current_floor-1]) here_req = 1;
        else if (!any_above && !any_below && (up_lat[current_floor] || (current_floor > 0 && down_lat[current_floor-1]))) here_req = 1;
    end

    
    always @(*) begin
        next_state = present_state;
        case (present_state)
            IDLE: begin
                if (here_req) next_state = DOOR_OPEN;
                else if (any_above) next_state = MOVING_UP;
                else if (any_below) next_state = MOVING_DOWN;
            end
            MOVING_UP: begin
                if (here_req) next_state = DOOR_OPEN;
                else if (!any_above) next_state = IDLE; 
            end
            MOVING_DOWN: begin
                if (here_req) next_state = DOOR_OPEN;
                else if (!any_below) next_state = IDLE; 
            end
            DOOR_OPEN: begin
                if (timer >= DOOR_TIMER_LIMIT) begin
                    if (direction_up && any_above) next_state = MOVING_UP;
                    else if (direction_down && any_below) next_state = MOVING_DOWN;
                    else if (any_above) next_state = MOVING_UP;
                    else if (any_below) next_state = MOVING_DOWN;
                    else next_state = IDLE;
                end
            end
        endcase
    end

    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            present_state <= IDLE;
            current_floor <= 0;
            timer <= 0;
            {direction_up, direction_down} <= 2'b00;
        end else begin
            if (present_state != next_state) begin
                present_state <= next_state;
                timer <= 0;
            end else begin
                timer <= timer + 1;
            end

            if (present_state == MOVING_UP && timer >= FLOOR_TIMER_LIMIT) begin
                current_floor <= current_floor + 1;
                timer <= 0;
            end else if (present_state == MOVING_DOWN && timer >= FLOOR_TIMER_LIMIT) begin
                current_floor <= current_floor - 1;
                timer <= 0;
            end

            if (present_state == MOVING_UP) {direction_up, direction_down} <= 2'b10;
            else if (present_state == MOVING_DOWN) {direction_up, direction_down} <= 2'b01;
            else if (present_state == IDLE && !any_above && !any_below) {direction_up, direction_down} <= 2'b00;
        end
    end

    
    always @(*) begin
        motor_up = (present_state == MOVING_UP);
        motor_down = (present_state == MOVING_DOWN);
        door_open = (present_state == DOOR_OPEN);
    end
endmodule