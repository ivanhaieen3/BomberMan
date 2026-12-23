# BomberMan on FPGA

**SystemVerilog · Intel Quartus · 640 × 480 VGA · PS/2 keyboard**

A real-time arcade game built on an FPGA for a digital design lab at the Technion. The player navigates a maze, places timed bombs, and dodges a ghost and mines. Destroying eight walls earns the 80 points needed to win.

My work focused on **player movement, collision response, and bomb timing**. One design challenge tied all three together. The display scans one pixel at a time, but a player touching a wall should trigger just one response per frame.

[Explore the RTL](RTL/VGA) · [View the top-level schematic](RTL/VGA/TOP_VGA_DEMO_KBD.bdf) · [Quartus project archive](project_final.1.qar)

## How the hardware detects a collision

The VGA controller broadcasts the current pixel coordinates. Each object independently decides whether to draw at that location. When the player and a wall both request the same pixel, the collision logic detects an overlap. A separate priority multiplexer chooses the color shown on screen.

```mermaid
flowchart TD
    V["VGA pixel coordinates"] --> P["Player bitmap"]
    V --> W["Wall map"]
    P -->|Draw request| C["Collision detection"]
    W -->|Draw request| C
    P -->|Edge code| M["Movement FSM"]
    C -->|Hit| M
    M -->|Position| P
    P -->|Color and request| R["RGB priority mux"]
    W -->|Color and request| R
    R --> D["VGA display"]
```

**Example · Moving right into a wall**

1. The [player bitmap](RTL/VGA/smileyBitMap.sv#L61-L90) uses an 8 × 8 lookup table to identify which part of the 32 × 32 sprite is being drawn. A pixel on the right edge carries the code `0010`.
2. On a collision, the [movement controller](RTL/VGA/smiley_move.sv#L134-L185) checks the edge code and the direction of travel. If the player is moving right, it reverses the horizontal velocity.
3. The controller waits for the next frame before updating position. This keeps adjacent overlapping pixels from triggering repeated responses during the same scan.

## Design highlights

| Feature | Hardware implementation |
| --- | --- |
| [Player movement](RTL/VGA/smiley_move.sv) | Fixed-point coordinates retain 1/64-pixel precision between frames. The display receives integer coordinates. |
| [Bomb timing](RTL/VGA/bomb_placement.sv) | A rising-edge detector turns a held key into a single placement event. A four-state controller handles the fuse, explosion, and mine trigger. |
| [Game control](RTL/VGA/Controller.sv) | The controller tracks score, checks lives and time, and selects the win or loss state. An initialization flag delays these checks for one clock cycle after reset. |
| [Display layers](RTL/VGA/objects_mux.sv) | A priority mux combines the maze, sprites, explosions, hearts, score, and timer into one RGB output. |

## Run on hardware

1. Clone the repository and open Intel Quartus Prime.
2. Choose **Project → Restore Archived Project** and select [project_final.1.qar](project_final.1.qar).
3. Check the target FPGA and pin assignments against your board, then compile the restored project.
4. Connect a VGA monitor and PS/2 keyboard. Use the Quartus Programmer to load the compiled design onto the FPGA.

Use the directional keys to move and **Enter** to place a bomb. Watch the timer and remaining lives while clearing the maze.

---

This project builds on Technion laboratory materials. The RTL files retain the original source credits.
