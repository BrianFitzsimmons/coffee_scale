
# Coffee Scale and Timer
This is a System Verilog Design for a Coffee Scale and Timer.
The scale weighs beans, espresso, or pour over coffees accurate
to the tenth of a gram. The timer functions to aid in brewing.
It can be started, paused, and reset independently. The timer
also starts as your shot beggins pulling or your pour over starts
brewing.

## Features
- Weight shown in tenths of gram, up to 999.9g 
- Colon indicates negative weight value
- Scale On/Off/Tare button

- Brew timer up to 59:59
- Timer Start/Pause/Reset button

## Status
Working:
    Timer:
    - Start, Pause, Reset
    Scale:
    - Gram Readout
    - Positive, Negative Values
    - On, Off, Tare

In Progress:
    Timer:
    - Auto start function not implemented yet
    Scale:
    - Accurate Weight Calibration (currently acurate within ~5g)
    - Smoothing of values to decrease jitter (currently ranges ~0.5g)

## Controls
| Short Press        | Long Press (1+ second) |
Timer Button:
| Start/Pause        | Reset to 00:00         |
Scale Button:
| Displays On / OFF  | Tare                   |

## Hardware
- Tang Nano 9K FPGA
- 2x TM1637 4-digit 7-segment displays
- 4x HX711 1kg load cells
- 3D-printed enclosure

### Wiring
![Wiring diagram](docs/wiring_diagram.svg)

## How It Works


### Design Decisions
[2-3 short paragraphs. Good candidates:]
- [Fixed-point calibration: multiply, then shift by 16, instead of dividing]
- [Writing the TM1637 driver from scratch]
- [One button module that separates short and long presses]

## Build and Flash
1. [Clone the repo]
2. [Open fpga_project/fpga_project.gprj in GOWIN]
3. [Synthesize, place and route, program]

## Calibration
[Method, reference weight, and how to change cal_factor_lp]
[Table: known weight vs. measured weight]

## What I Learned
[Optional: the hardest bug, and what you'd do differently]

## License
[Name of the license in LICENSE]