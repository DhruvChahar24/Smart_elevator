#### 🚀 Smart Elevator Controller (Verilog HDL)



###### 📌 Description



The Smart Elevator Controller is a digital design project implemented using Verilog HDL.

It simulates the working of a multi-floor elevator system using synchronous logic and a Finite State Machine (FSM).



This project demonstrates core digital design concepts such as:



Sequential and combinational logic



State machine modeling



Floor tracking using counters



Direction control (UP / DOWN / IDLE)



Reset and clock-driven operations



Testbench-based verification



The design is fully synthesizable and suitable for FPGA implementation.



###### 🎯 Project Objectives



Design a multi-floor elevator controller using Verilog



Implement FSM-based control logic



Track elevator position using a counter



Process floor requests efficiently



Verify functionality using simulation



###### ⚙️ Features



Multi-floor support (configurable)



Direction control logic



Floor request handling



Reset initialization



Clock-synchronous design



Complete Testbench verification



Synthesizable RTL code



###### 🏗️ Working Principle



On reset, the elevator initializes to the ground floor.



When a floor request is received:



If requested floor > current floor → Elevator moves UP



If requested floor < current floor → Elevator moves DOWN



The elevator stops when the requested floor is reached.



If no request is present, the system remains in IDLE state.



###### 📂 Repository Structure

```

smart-elevator-controller/

│

├── smart\_elevator\_controller.v   # Main RTL module (Elevator FSM \& Control Logic)

├── smart\_elevator\_tb.v           # Testbench for simulation and verification

├── simulation\_results/           # Waveform screenshots (optional)

└── README.md                     # Project documentation



```

###### 🛠️ Technologies Used



Verilog HDL



Finite State Machine (FSM)



Digital Electronics Design



FPGA Simulation Tools (ModelSim / Xilinx Vivado)



###### ▶ How to Run the Project



Open the project in Vivado or ModelSim.



Add the following files:



smart\_elevator\_controller.v



smart\_elevator\_tb.v



Compile the design.



Run the testbench simulation.



Observe waveform outputs for:



Clock



Reset



Current floor



Direction



Movement behavior



###### 📈 Future Improvements



Door open/close timing control



Emergency stop feature



Priority scheduling algorithm



Multiple elevator system



FPGA hardware deployment



###### 👨‍💻 Author



Dhruv Chahar

Electronics \& Communication Engineering

