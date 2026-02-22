`timescale 1ns / 1ps
module smart_elevator_controller (
input clk,
input rst_n,
input [7:0] car_call,
input [6:0] hall_up_call,
input [6:0] hall_down_call,
input obstruction,
input overload,
input maintenance_mode,
output [2:0] floor_display,
output reg motor_up,
output reg motor_down,
output reg motor_stop,
output reg door_open,
output reg door_close,
output reg status_overload,
output reg status_maint
);
reg [2:0] current_floor;
reg [2:0] next_floor;
reg [2:0] floor;


assign floor_display = floor;

always @(posedge clk or negedge rst_n)
begin
    if (!rst_n)
        floor <= 3'd0;
    else begin
        if (motor_up)
            floor <= floor + 1;
        else if (motor_down)
            floor <= floor - 1;
    end
end
wire any_request, current_floor_request;
reg requests_above, requests_below;
reg door_timer_start, door_timer_reset;
wire door_timer_done;
reg park_timer_start;
wire park_timer_done;
reg [2:0] parked_floor = 3'd0;
 
integer i;
reg [7:0] req_all;
always @(*) begin
req_all = car_call;
for (i = 0; i < 7; i = i + 1) begin
req_all[i] = req_all[i] | hall_up_call[i];
end
for (i = 1; i < 8; i = i + 1) begin
req_all[i] = req_all[i] | hall_down_call[i-1];
end
end

assign any_request = |req_all;
assign current_floor_request = req_all[current_floor];
always @(*) begin
requests_above = 0;
for (i = 0; i < 8; i = i + 1) begin
if ((i > current_floor) && req_all[i])
requests_above = 1;
end
end
always @(*) begin
requests_below = 0;
for (i = 0; i < 8; i = i + 1) begin
if ((i < current_floor) && req_all[i])
requests_below = 1;
end
end
reg found;
always @(*) begin
next_floor = current_floor;
found = 0;
if (requests_above) begin
for (i = 0; i < 8; i = i + 1) begin
if ((i > current_floor) && req_all[i] && !found) begin
next_floor = i[2:0];
found = 1;
 
end
end
end
else if (requests_below) begin
for (i = 7; i >= 0; i = i - 1) begin
if ((i < current_floor) && req_all[i] && !found) begin
next_floor = i[2:0];
found = 1;
end
end
end
end
// State encoding using parameters
parameter IDLE = 3'd0;
parameter MOVING_UP = 3'd1;
parameter MOVING_DOWN = 3'd2;
parameter DOOR_OPEN = 3'd3;
parameter WAIT_OVERLOAD = 3'd4;
parameter MAINTENANCE = 3'd5;
reg [2:0] state, next_state;
always @(posedge clk or negedge rst_n) begin
if (!rst_n)
state <= IDLE;
else
state <= next_state;
end
always @(*) begin
next_state = state;
motor_up = 0; motor_down = 0; motor_stop = 1;
door_open = 0; door_close = 1;
status_overload = overload;
status_maint = maintenance_mode;
door_timer_start = 0; door_timer_reset = 0;
park_timer_start = 0;
case (state)
IDLE: begin
park_timer_start = ~any_request;
if (maintenance_mode)
next_state = MAINTENANCE;
 
else if (any_request) begin
if (requests_above)
next_state = MOVING_UP;
else if (requests_below)
next_state = MOVING_DOWN;
end else if (park_timer_done && current_floor != parked_floor) begin
if (current_floor < parked_floor)
next_state = MOVING_UP;
else
next_state = MOVING_DOWN;
end
end
MOVING_UP: begin
motor_up = 1; motor_stop = 0;
if (maintenance_mode)
next_state = MAINTENANCE;
else if (current_floor_request)
next_state = DOOR_OPEN;
else if (!requests_above && requests_below)
next_state = MOVING_DOWN;
else if (!requests_above && !requests_below)
next_state = IDLE;
end
MOVING_DOWN: begin
motor_down = 1; motor_stop = 0;
if (maintenance_mode)
next_state = MAINTENANCE;
else if (current_floor_request)
next_state = DOOR_OPEN;
else if (!requests_below && requests_above)
next_state = MOVING_UP;
else if (!requests_above && !requests_below)
next_state = IDLE;
end
DOOR_OPEN: begin
door_open = 1; door_close = 0;
motor_stop = 1;
door_timer_start = 1;
door_timer_reset = obstruction | current_floor_request;
if (overload)
 
next_state = WAIT_OVERLOAD;
else if (door_timer_done) begin
if (requests_above)
next_state = MOVING_UP;
else if (requests_below)
next_state = MOVING_DOWN;
else
next_state = IDLE;
end
end
WAIT_OVERLOAD: begin
door_open = 1; door_close = 0;
if (!overload)
next_state = DOOR_OPEN;
end
MAINTENANCE: begin
motor_stop = 1;
door_close = 1;
if (!maintenance_mode)
next_state = IDLE;
end
default: next_state = IDLE;
endcase
end
always @(posedge clk or negedge rst_n) begin
if (!rst_n)
current_floor <= 3'd0; // Reset to ground floor
else if (!motor_stop) // Elevator is moving
current_floor <= next_floor; // Update to new target floor
else
current_floor <= current_floor; // Stay on current floor
end
door_timer #(.TIMEOUT(25'd5000000)) u_door_timer (
.clk(clk),
.rst_n(rst_n),
.start(door_timer_start),
.reset(door_timer_reset),
.done(door_timer_done)
);
 
park_timer #(.TIMEOUT(25'd20000000)) u_park_timer (
.clk(clk),
.rst_n(rst_n),
.start(park_timer_start),
.done(park_timer_done)
);
endmodule
`timescale 1ns / 1ps
module door_timer #(parameter TIMEOUT = 25'd5000000) (
input clk,
input rst_n,
input start,
input reset,
output reg done
);
reg [24:0] counter;
always @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
counter <= 0; done <= 0;
end else if (reset) begin
counter <= 0; done <= 0;
end else if (start) begin
if (counter < TIMEOUT) begin
counter <= counter + 1;
done <= 0;
end else
done <= 1;
end else begin
counter <= 0; done <= 0;
end
end
endmodule
`timescale 1ns / 1ps
module park_timer #(parameter TIMEOUT = 25'd20000000) (
input clk,
input rst_n,
input start,
output reg done
);
reg [24:0] counter;
 
always @(posedge clk or negedge rst_n) begin
if (!rst_n) begin
counter <= 0; done <= 0;
end else if (start) begin
if (counter < TIMEOUT) begin
counter <= counter + 1;
done <= 0;
end else
done <= 1;
end else begin
counter <= 0; done <= 0;
end
end
endmodule