# \## Overview

# This project is a Bomberman-style game implemented in \*\*SystemVerilog\*\* and deployed on an \*\*FPGA\*\*.  

# The game renders in real-time through a \*\*VGA output\*\* and uses a \*\*keyboard interface\*\* for control.  

# It includes a grid/map, moving objects, bombs/explosions, hazards, a score/lives HUD, and win/lose screens.

# 

# \## Gameplay / Logic

# \- \*\*Grid-based map:\*\* The world is drawn as a tile/grid scene (background + walls/objects).

# \- \*\*Movement + collisions:\*\* The player moves around the map while collision logic prevents walking through walls/blocked tiles.

# \- \*\*Bomb mechanics:\*\* The player can place a bomb; after a short delay it triggers an \*\*explosion\*\* that affects nearby tiles/objects.

# \- \*\*Destructible elements:\*\* Some walls/objects can be destroyed by explosions (map changes during the game).

# \- \*\*Enemies / hazards:\*\* Moving hazards (e.g., ghost/mines) interact with the player via collision/hit logic.

# \- \*\*HUD:\*\* On-screen display for \*\*hearts\*\*, \*\*score\*\*, and a \*\*timer\*\*.

# \- \*\*Game states:\*\* Normal gameplay plus dedicated \*\*WIN\*\* and \*\*GAME OVER\*\* screens.

# \- \*\*Audio:\*\* Sound effects for game start, bomb placement, explosions, and win/lose events .

# 

# \## Technologies Used

# \- \*\*SystemVerilog\*\*

# \- \*\*Quartus\*\*

# \- \*\*VGA Controller\*\* (real-time display)

# \- \*\*PS/2 Keyboard\*\* interface (input)

# 

# \## Project Structure (main modules)

# \- `TOP\_VGA\_DEMO\_KBD` – Top-level integration (VGA + keyboard + game)

# \- `VGA\_Controller.sv` – VGA timing + pixel coordinates

# \- `objects\_mux.sv` – Layer/object composition into final RGB

# \- `matrix\_display.sv` – Map/grid rendering (walls/explosions/mines, etc.)

# \- `bomb\_placement.sv` – Bomb placement + timing trigger

# \- `hit.sv` / `hit\_detect` – Collision \& hit detection

# \- `hearts\_display.sv`, `score\_display.sv`, `score\_value.sv`, `timerbitmap.sv` – HUD

# \- `win\_display.sv`, `game\_over\_display.sv` – End screens

# \- `one\_sec\_counter.sv` – Timing pulses (delays, countdowns)

# 

# \## How to Run

# 1\. Open the project in \*\*Quartus\*\*

# 2\. Compile

# 3\. Program the FPGA

# 4\. Connect a VGA display + keyboard input (per your board wiring)



