`timescale 1ns / 1ps
module tb_smart_elevator;
reg clk, rst_n;
reg [7:0] car_call;
reg [6:0] hall_up_call;
reg [6:0] hall_down_call;
reg obstruction;
reg overload;
reg maintenance_mode;
wire motor_up, motor_down, motor_stop;
wire door_open, door_close;
wire [2:0] floor_display;
wire status_overload, status_maint;
// Instantiate DUT
smart_elevator_controller dut (
.clk(clk),
.rst_n(rst_n),
.car_call(car_call),
.hall_up_call(hall_up_call),
.hall_down_call(hall_down_call),
.obstruction(obstruction),
.overload(overload),
.maintenance_mode(maintenance_mode),
.motor_up(motor_up),
.motor_down(motor_down),
 
.motor_stop(motor_stop),
.door_open(door_open),
.door_close(door_close),
.floor_display(floor_display),
.status_overload(status_overload),
.status_maint(status_maint)
);
// Clock generation
initial begin
clk = 0;
forever #5 clk = ~clk; // 100 MHz
end

initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_smart_elevator); 
end

initial begin
// Initialize
rst_n = 0;
car_call = 0;
hall_up_call = 0;
hall_down_call = 0;
obstruction = 0;
overload = 0;
maintenance_mode = 0;
#50;
rst_n = 1;
#50;
// Scenario 1: Up call at floor 3
hall_up_call[2] = 1; // Floor 3
#200;
// Scenario 2: Car call for floor 6
car_call[5] = 1; // Floor 6
#200;
// Scenario 3: Down call at floor 5
hall_down_call[4] = 1; // Floor 5
#300;
// Obstruction during door open
obstruction = 1;
#100;
obstruction = 0;
 
#200;
// Overload simulation
overload = 1;
#150;
overload = 0;
#200;
// Maintenance mode simulation
maintenance_mode = 1;
#300;
maintenance_mode = 0;
#300;
// Scenario 4: Call from floor 7 to go down
hall_down_call[6] = 1; // Floor 7
#500;
// End simulation
$finish;
end
endmodule