# BomberMan – FPGA Game

A fully functional Bomberman-style game developed in **SystemVerilog** on an **FPGA** as part of a digital design laboratory at the Technion.

The project combines digital logic design, hardware integration, real-time graphics and finite state machines.

## Features

- **Real-time graphics** on a 640 × 480 VGA display
- **PS/2 keyboard controls** for player movement and bomb placement
- **Timed explosions** that destroy walls and change the maze
- **Collision detection** for walls, enemies and mines
- **On-screen score, lives and countdown timer** with dedicated win and loss screens
- **Sound effects** for gameplay events

## Hardware Design

| Component | Implementation |
| --- | --- |
| [Finite state machines](RTL/VGA/Controller.sv) | Separate controllers manage player movement, bomb mechanics and game state. |
| [Collision detection](RTL/VGA/smileyBitMap.sv#L61-L90) | Pixel overlap signals a collision. An edge code identifies the side of the player that made contact. |
| [Fixed-point arithmetic](RTL/VGA/smiley_move.sv) | Integer calculations track the player’s position with 1/64-pixel precision. |
| [Graphics rendering](RTL/VGA/objects_mux.sv) | A priority multiplexer selects the visible color when bitmap layers overlap. |
| [Timing logic](RTL/VGA/bomb_placement.sv) | Counter pulses control the bomb fuse and explosion duration. Player movement updates once per frame. |

## Technologies

| Category | Technology |
| --- | --- |
| HDL | SystemVerilog |
| Development | Intel Quartus Prime |
| Hardware | FPGA |
| Display | VGA |
| Input | PS/2 keyboard |

## Running the Project

1. Restore [`project_final.1.qar`](project_final.1.qar) in Quartus Prime.
2. Verify the FPGA device and pin assignments for your board.
3. Compile the project and program the FPGA.
4. Connect a VGA display and a PS/2 keyboard.
