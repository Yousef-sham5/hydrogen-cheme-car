# Wildcard: A Hydrogen Fuel Cell Chem-E-Car

## Overview

Wildcard is a hydrogen fuel cell car built by a four-person team at the American University of the Middle East (AUM) for the AIChE Chem-E-Car Competition, calendar year 2026. In this competition, the car must stop as close as possible to a target distance that is only announced on the day of the race, and the stop has to be controlled by a chemical reaction. I was the team captain.

The car runs on a Horizon H-12 PEM fuel cell and **stops when its hydrogen runs out**, so its distance is set by how much hydrogen is loaded before the run. This repo holds:

1. **A MATLAB calibration script** (`matlab/h2_distance_calibration.m`) that turns a target distance into the volume of hydrogen to load, using two methods.
2. **The calibration data** from 6 runs (`data/calibration_runs.csv`).
3. **A summary of the car's design and safety case**, taken from the team's Engineering Design Package (EDP).
4. **My AIChE Chem-E-Car safety training certificate** (`certificates/`).

**Key results**

- Distance is close to linear in the hydrogen loaded: **0.180 m per mL of H₂** (R² = 0.987, RMSE 0.19 m, n = 6, 50 to 75 mL H₂).
- For a 12 m target, the script calls for **56.0 mL of H₂ (44.0 mL water level)** from the linear fit and 56.4 mL from interpolation. The two methods are 0.4 mL apart.
- Falling 3 m short on a first run means loading about **16.7 mL more H₂** on the second (3 m ÷ 0.180 m/mL). This is the answer the EDP gives to AIChE's "3 m short" safety question.
- The car's highest pressure is **0.23 psig** (water head), well below the 5 psig limit for pressure cars, and the worst-case hydrogen release stays below ¼ of hydrogen's lower flammable limit.

![Wildcard, left view](images/car/left.jpg)

## How the car works

| Part | Details |
|---|---|
| Power | Horizon H-12 PEM fuel cell driving four geared DC motors |
| Chassis | 4WD acrylic two-plate chassis with brass standoffs, plus a 3D-printed PLA upper platform |
| Hydrogen storage | 100 mL glass media bottle (GL45 cap with two tubing ports) |
| Fluid system | Elevated water tank, 3 mm and 6 mm silicone tubing, and a pinch valve |
| Hydrogen supply | Made off the car by a HydroFill Pro electrolyser and carried in a HydroStik Pro |
| Wiring | Soldered leads with banana plugs (no alligator clips, which the rules don't allow) |

**Start.** Before the run, hydrogen from the HydroStik is loaded into the glass bottle, pushing out water. At the start line, the pinch valve is opened. Water flows down from the elevated tank into the bottle and pushes the hydrogen into the fuel cell.

**Propulsion.** The fuel cell turns hydrogen and oxygen from the air into electricity:

```
Anode:    H₂ → 2H⁺ + 2e⁻
Cathode:  ½O₂ + 2H⁺ + 2e⁻ → H₂O
Overall:  H₂ + ½O₂ → H₂O
```

**Stop.** When the hydrogen in the bottle is used up, the fuel cell stops making current and the car coasts to a stop. Loading more hydrogen makes the car go further, so the water level left in the 100 mL bottle (H₂ = 100 − water) is the setting that controls distance.

| Top | Bottom | Right |
|---|---|---|
| ![Top](images/car/top.jpg) | ![Bottom](images/car/bottom.jpg) | ![Right](images/car/right.jpg) |
| **Front** | **Back** | **Left** |
| ![Front](images/car/front.jpg) | ![Back](images/car/back.jpg) | ![Left](images/car/left.jpg) |

## Distance calibration

**Data.** Six runs on 07 Dec 2026, all with the same 45° start, at four water levels (two of them repeated):

| Water level (mL) | H₂ loaded (mL) | Stopping distance (m) |
|---|---|---|
| 25 | 75 | 15.25, 15.55 |
| 37.5 | 62.5 | 13.40 |
| 40 | 60 | 12.40, 12.80 |
| 50 | 50 | 10.93 |

**Method.** `h2_distance_calibration.m` takes a target distance and works out the hydrogen to load in two ways:

1. **Piecewise linear interpolation.** Repeat runs at the same water level are averaged first (`unique` + `accumarray`), because `interp1` needs one distance per volume. The script then interpolates hydrogen volume as a function of distance between neighbouring averaged points.
2. **Linear least-squares fit.** `polyfit` fits a straight line to all six raw runs, and the script solves the line for the target distance.

It prints both answers and plots the calibration curve with the target point.

![Calibration curve](figures/calibration_curve.png)

*Figure 1. Stopping distance against hydrogen loaded, with the straight-line fit and the interpolation through the averaged points. The square marks the script's default 12 m target. The figure uses the same data and fits as the MATLAB script.*

**Output for the default 12 m target:**

```
Target Distance: 12.00 m
--- Direct Interpolation ---
Required H2 Volume: 56.41 mL
Target Water Level: 43.59 mL

--- Linear Trendline Fit ---
Required H2 Volume: 56.04 mL
Target Water Level: 43.96 mL
```

**Why two methods.** The linear fit uses every run, so a single noisy run moves it less, and it gives one simple number (0.180 m/mL) for adjusting between runs. Interpolation follows the local shape of the data without assuming a straight line. When the two agree, as they do at 12 m, the answer is more trustworthy.

**Limits.**

- Six runs from one day and one start setup. PEM fuel cell output varies with temperature and membrane hydration, so the line should be checked again on race day.
- The data covers 50 to 75 mL of H₂ (about 10.9 to 15.6 m). Outside that range, both methods are extrapolating (`interp1` is called with `'extrap'`).
- The two repeated levels differ by 0.30 m and 0.40 m, which shows the size of the run-to-run scatter.

### Running it

Open `matlab/h2_distance_calibration.m` in MATLAB, set `target_distance` (in metres), and run. It uses only base MATLAB functions (no toolboxes needed).

## Safety case (from the EDP)

| Check | Result |
|---|---|
| Highest pressure | Water column ρgh = 1000 × 9.81 × 0.16 m = 1,570 Pa = **0.23 psig** (< 5 psig, so not a pressure car) |
| Bottle heated to 50 °C with all valves closed | (14.7 + 0.23) × 323/298 = 16.18 psia = **1.48 psig** (< 5 psig) |
| H₂ leaving the fuel cell unreacted | 0.18 L/min H₂ into 135 L/min of air = **0.13 vol%** (< 1 vol%, ¼ of the 4% LFL) |
| Whole 100 mL bottle released | Needs only about 10 L of air to dilute below 1 vol% |
| Capital cost | $727.73 for the car and chemicals; **$2,026.73** including the HydroFill Pro, counted as a donated item (< $3,500 limit) |

**Hazards and controls.** Hydrogen fire: leak check before every run (mark the water level and wait 2 minutes), nitrogen purge of the fuel cell, and no ignition sources at the table. Glass rupture: bottle held in a 3D-printed sleeve and never pressurised. Electrical shorts: insulated banana-plug terminals. Water leaks: tubing inspected and filled over a spill tray.

**Emergency shutdown.** Close the pinch valve, then lift the car and unplug the motor lead from the fuel cell.

**Waste.** Only distilled water. It is pH-checked (6 to 9) and goes into the aqueous waste stream. The car has no student-made batteries.

## Safety training certificate

AIChE Academy **ELA199: AIChE's ChemE Car Safety Course**, awarded 19 Nov 2026. Every competitor must pass this course with a score of at least 80%.

[![ELA199 certificate](certificates/AIChE_ELA199_ChemE_Car_Safety_Course_Yousef_Shamsaldeen.png)](certificates/AIChE_ELA199_ChemE_Car_Safety_Course_Yousef_Shamsaldeen.pdf)

## Repository layout

```
matlab/h2_distance_calibration.m   calibration script (interpolation + linear fit)
data/calibration_runs.csv          the 6 calibration runs
figures/calibration_curve.png      Figure 1
images/car/                        top, bottom, left, right, front and back views
certificates/                      ELA199 safety course certificate (PDF + PNG)
```

## Acknowledgements

Built at AUM with faculty advisor Dr. Eldhose Iype. The fuel cell and hydrogen equipment are made by Horizon Educational.
