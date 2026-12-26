# Fulgurguard

A Simulink model of a solar power system hit by lightning. It has two stages of surge arresters, a supercapacitor and a relay that disconnects the inverter.

**This is work in progress. The simulation doesn't yet show that the protection works.**

![Power from the solar array at each voltage](figures/solar-power-curve.png)

## What works

- **The solar array model is realistic.** It peaks at 3.04 kW, and the chosen load draws 98.6% of that.
- **The supercapacitor is large enough on paper.** It can release 117 J between the two relay limits. Feeding the load for 5 ms takes 15 J.

## What needs fixing

The solar voltage should return to about 190 V after the surge. It settles near 2.5 V instead, while the first arrester keeps passing about 14 A.

![Solar voltage falls to about 2.5 V and stays there](figures/solar-voltage.png)

The likely cause is that the arrester never returns to high resistance, so it short-circuits the array. Other open points:

- The arresters are simple variable resistors, not models of real parts.
- The surge is 1 kA. A severe direct strike can reach 100 kA.
- The note inside the model gives different relay limits from `parameters.m`.

## Run it

You need MATLAB R2026a with Simulink and Simscape.

1. Run `parameters.m`.
2. Run `run_model.m` to simulate and save the results.
3. Run `solar_operating_point.m` and `capacitor_sizing.m` for the design checks.
