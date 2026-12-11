# Wildcard: A Hydrogen Fuel Cell Chem-E-Car

Wildcard is a hydrogen fuel cell car built by a four-person AUM team for the 2026 AIChE Chem-E-Car Competition, where the car has to stop by a chemical reaction at a distance announced on race day. I was the team captain.

The car stops when its hydrogen runs out, so the distance depends on how much hydrogen is loaded. The MATLAB script in this repo turns a target distance into a hydrogen volume.

![Wildcard, left view](images/car/left.jpg)

## How the car works

A Horizon H-12 PEM fuel cell drives four geared DC motors on a 4WD acrylic chassis. Hydrogen is made off the car by a HydroFill Pro electrolyser, carried in a HydroStik Pro, and loaded into a 100 mL glass bottle, pushing water out. At the start line we open a pinch valve. Water from an elevated tank flows into the bottle and pushes the hydrogen into the fuel cell (H₂ + ½O₂ → H₂O). When the hydrogen is gone the car coasts to a stop.

The water level left in the bottle sets the distance, since H₂ loaded = 100 mL − water level.

| Top | Bottom | Right |
|---|---|---|
| ![Top](images/car/top.jpg) | ![Bottom](images/car/bottom.jpg) | ![Right](images/car/right.jpg) |
| **Front** | **Back** | **Left** |
| ![Front](images/car/front.jpg) | ![Back](images/car/back.jpg) | ![Left](images/car/left.jpg) |

## Distance calibration

Six runs on 07 Dec 2026, all with a 45° start (`data/calibration_runs.csv`):

| Water level (mL) | H₂ loaded (mL) | Stopping distance (m) |
|---|---|---|
| 25 | 75 | 15.25, 15.55 |
| 37.5 | 62.5 | 13.40 |
| 40 | 60 | 12.40, 12.80 |
| 50 | 50 | 10.93 |

`matlab/h2_distance_calibration.m` finds the hydrogen for a target distance in two ways. The first averages repeat runs and interpolates between the averaged points with `interp1`. The second fits a straight line to all six runs with `polyfit`. Distance is close to linear in hydrogen: **0.180 m per mL of H₂** (R² = 0.987).

![Calibration curve](figures/calibration_curve.png)

For the default 12 m target the fit gives **56.0 mL H₂ (44.0 mL water)** and interpolation gives 56.4 mL. If a first run falls 3 m short, the slope says to load about 16.7 mL more H₂.

The data only covers 50 to 75 mL of H₂ (about 11 to 15.6 m), and repeat runs differed by up to 0.4 m, so the line should be checked again on race day.

To run it, open the script in MATLAB, set `target_distance` in metres and run. No toolboxes are needed.

## Safety

The highest pressure in the car is the water column, ρgh = 1000 × 9.81 × 0.16 m = **0.23 psig**, well under the 5 psig limit for pressure cars. If all the hydrogen left the fuel cell unreacted it would be 0.13 vol% in the air passing the car, below ¼ of hydrogen's 4% lower flammable limit. Before each run we purge the fuel cell with nitrogen and leak check the bottle. Total capital cost is $2,026.73, under the $3,500 limit.

My AIChE Academy certificate for **ELA199: AIChE's ChemE Car Safety Course** (awarded 19 Nov 2026) is in `certificates/`.

[![ELA199 certificate](certificates/AIChE_ELA199_ChemE_Car_Safety_Course_Yousef_Shamsaldeen.png)](certificates/AIChE_ELA199_ChemE_Car_Safety_Course_Yousef_Shamsaldeen.pdf)

Faculty advisor: Dr. Eldhose Iype.
