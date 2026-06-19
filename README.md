#SALVAGE ROVER
A salvaged iphone becomes the brain of a low cost autonomous rover using its LiDAR , cameras and neural engine to navigate and fetch all on the device. Turning e-waste into robotics

#PROBLEM
Commercial assistive and monile manipulation robots cost thousands of dollars.However , the exact sensors needed to build them are already sitting unused inside millions of thrown away flagship iphones 

#IDEA
Recovering that hardware froma single salvaged iphone and pair it with around $70 of shelf parts enabling me to rebuild the core cpabilty of a robot that would have costed way more .The phone becomes the brain and the cheap hardware that would have been thrown out becomes the body 

#HOW IT WORKS
Brain- a salvaged iphone 14 pro, it has depth sensing , object detection,navigation and decision making that all runns on the devices without any cloud or internet.
Controller - an ESP32 that receives commands from the phone over bluetooth and drives the motor and the arm
Body - a 4WD chassis with a servo arm for fetching 

The data flows in one direction , it senses and decides on the iphone and sends a command over bluetooth with the ESP#2 acting on motors and servos

#WHY IT MATTERS 
cost collapse + accesibility + e-waste reuse. World class robotic sensors are being thrown away inisde old phones and this project ends up turning one into a working robot.

#BUILD ROADMAP
Phase 1 - Live LiDAR depth map on the phone 
Phase 2 - Phone commands a motor over bluetooth
Phase 3 -Manually drive the rover from the phone 
Phase 4 - Rover navigates a room autonomously 
Phase 5 - Voice commanded object fetch 

#TECH STACK
IOS - Swift, SwiftUI, ARKit , Vision,Core ML, Core Bluetooth
Firmware: ESP32(Arduino C++) , BLE
Hardware - TB6612 motor driver ,4WD chassis , PcA9685 servo driver 

#MATERIALS
iphone 14 pro(salvaged) - its the brain 
ESP32 dev board - receives commands and drives hardware
TB6612 motor driver - the power stage for the motors
4WD chassis kit - frames, motors and wheels
Battery pack + phone mount - power and mounting

#DESIGN NOTES
Zero network dependence at runtime as all the perception and control is run on device and the phone talks to the ESP32 over bluetooth .No WIFI or internet needed to operate it.
The iphone is repurposed whole so it is paired camera/ LiDAR/Neural Engine all keep working.
