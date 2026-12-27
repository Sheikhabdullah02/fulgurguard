# Fulgurguard: solar surge protection in Simulink

A Simulink model of a solar power system hit by lightning. It has two stages of surge arresters, a supercapacitor and a relay that disconnects the inverter.

![Array and inverter voltage after a 5 kA surge](figures/surge-recovery.png)

## What I found

**The first design short-circuited the solar array.** In the Simulink model the array falls to about 2.5 V after the surge and stays there. Its arrester is a simple variable resistor that never switches off, so it keeps passing about 14 A.

**With a realistic arrester curve, the array recovers.** `surge_recovery.m` solves the same circuit again with arresters that stop conducting once the surge has passed:

| Surge | Array peak | Inverter peak | Array 50 ms later |
|---|---|---|---|
| 1 kA | 290 V | 195 V | 191.8 V |
| 5 kA | 596 V | 205 V | 193.4 V |
| 10 kA | 613 V | 210 V | 194.4 V |
| 20 kA | 629 V | 215 V | 195.7 V |

**A bypass diode is needed too.** Without one, the cable makes the array swing to about -540 V after a 5 kA surge. The script includes the diode.

Before the surge the array runs at 191.3 V. The inverter side stays below the relay's 223.2 V limit every time, so the relay never needs to disconnect it.

## The rest of the design

- **Solar array:** peaks at 3.04 kW, and the chosen load draws 98.6% of that.
- **Supercapacitor:** it can release 117 J between the two relay limits. Feeding the load for 5 ms takes 15 J.

![Power from the solar array at each voltage](figures/solar-power-curve.png)

## Limits

- `fulgurguard.slx` still holds the first arresters. The corrected ones are in `surge_recovery.m` only.
- The arrester values are typical, not taken from a real part, and the inductance of its leads is left out. Real peaks would be higher.
- 20 kA is a nearby strike. A severe direct strike can reach 100 kA, which this does not cover.
- The note inside the Simulink model gives different relay limits from `parameters.m`.

## Run it

The corrected simulation runs in MATLAB, or in the free Octave:

```bash
octave surge_recovery.m
```

The Simulink model needs MATLAB R2026a with Simulink and Simscape.

1. Run `parameters.m`.
2. Run `run_model.m` to simulate and save the results.
3. Run `solar_operating_point.m` and `capacitor_sizing.m` for the design checks.
