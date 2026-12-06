# Research framework

This document describes *how* the study was carried out: how the problem was broken down, how each design question was answered, and how the results were verified. Numerical values and implementation details are withheld; see the [README](../README.md#what-is-public-and-what-is-withheld).

## 1. Start from requirements, not from a drawing

The study began from a set of reference drawings and a mission. Before any modelling, a design review sorted every feature of the drawings into four categories, and every parameter carries one of these tags:
- **Measured:** scaled from the drawings, with the scaling recorded.
- **Locked:** a deliberate decision.
- **Derived:** computed from other parameters.
- **Assumed:** with a log entry explaining why.

Acceptance criteria were then fixed for each stage as checks the code performs on itself:

| Area | Criterion (form) |
|---|---|
| Geometry | The loft is manifold, outward-oriented, free of self-intersection and mirror-symmetric to a stated tolerance; its silhouettes match the references to a stated fraction of body length |
| Exports | Each exported shell reproduces the model's wetted area, volume and reference quantities within a stated tolerance; mass properties are checked against an independent integration |
| Frames | A test point travels Blender frame → body axes → CFD frame and back without error |
| CFD convergence | Forces settle on a Cauchy criterion; residual drop and iteration counts are reported, never just "converged" |
| Cross-solver agreement | Euler, vortex-lattice and panel-method lift slope and neutral point agree within a stated band, and disagreements are explained |
| Trim | Every mission point trims inside elevon limits at every CG in the band, or the failure is logged as an open item |
| Links | One link budget is hand-checked line by line against the code; DVB-S2 adaptive coding never selects a mode above the available Es/N0 |
| Signature | A flat plate and a sphere reproduce their analytic RCS before any airframe is computed |
| Reproducibility | Every figure regenerates from the saved parameter set and run folders |

## 2. Break the system into gated stages

The twin was built in ten stages (see the table in the README). Each stage reads only the verified outputs of earlier stages. It ends with a review gate: checks passing, a demonstration figure and a short report, before any further work. Errors stay local. A frame error, for example, is caught at the export gate, not discovered later as an unexplained pitching moment.

## 3. One parameter set, two independent paths

- **Analysis path.** The parameter module drives the loft. The loft produces analysis shells (CFD, RCS, antenna masks) through validated exporters. Analyses read only these exports and their metadata.
- **Visual path.** The same loft feeds detailing, materials and renders. The renders never feed the analyses, and the analyses never depend on what is drawn.
- **Run folders.** Every CFD or link run stores its configuration, mesh identity, solver version and log beside its results, so any number can be traced to the geometry revision it came from.
- **Geometry revisions re-run the chain.** When the design changed, a single rebuild chain re-lofted, re-detailed, re-exported and re-meshed. A new version is saved only if every check passes.

## 4. Treat physics as tests

Alongside the acceptance criteria, known results are asserted. For example:
- Lift slope and neutral point from Euler, vortex-lattice and panel methods bracket each other at low α.
- The Euler drag at zero lift and no wave drag should be zero. What remains is numerical, and is handled by an explicit rule.
- Turbulent flat-plate skin friction is the floor of the viscous drag. RANS friction must sit close to it, and the pressure part of the viscous drag must be explained, not fitted away.
- Trim deflection grows with static margin and shrinks with reflex.
- The geostationary elevation angle follows from the site latitude and longitude offset alone.
- Plate and sphere radar cross sections match their closed forms; detection range scales with the fourth root of RCS.

## 5. Record every design change with its evidence

Several assumptions did not survive testing. Each change was written into a decision log stating the observation, the experiment that resolved it and the resulting rule. The questions behind the most important decisions were:

1. **How should reference drawings that disagree be reconciled?** Which view wins, and how is the disagreement carried forward?
2. **What does it cost a flying wing to trim at cruise?** And which change to the airframe (reflex, washout, a different CG) recovers the L/D?
3. **How far can Euler drag be trusted?** What is spurious, what is real wave drag, and what rule separates them?
4. **How much viscous drag does a blended body really have?** Is the RANS excess real or numerical, and how is it carried into the database?
5. **Is there a pitch-up or a stall in the approach range?**
6. **Does the airframe ever block the satellite antennas on the mission?** If so, where and for how long?
7. **Which loiter geometry balances link margin, stand-off and exposure?**

The answers, and the experiments behind them, are part of the withheld material.

## 6. Compare against baselines, never in isolation

| Topic | Compared |
|---|---|
| Aerodynamics | Vortex lattice, panel method, Euler, RANS |
| Numerical scheme | Central (JST) vs upwind (Roe + MUSCL) at the same point |
| Near-wall mesh | Thin vs thick prism stack at the same surface resolution |
| Viscous drag model | Flat-plate build-up vs RANS-calibrated |
| Trim fix | Reflex, washout, combined, CG shift |
| Links | GEO bent pipe vs relay UAV vs direct line of sight; clear sky vs rain at several availabilities |
| Signature | Uncoated vs coated vs a residual-floor sensitivity case |

## 7. Engineering protocol

- **Laptop-scale on purpose.** Every analysis runs on an 8-core laptop with 16 GB of memory. Where a question needs more (formal grid convergence, a finer surface), it is stated as a limit, not hidden.
- **Deterministic and offline.** Everything runs without network access once the public data sets (ITU-R maps) are installed.
- **Verification at three levels.** Checks inside each script, physics identities, and gate reviews of the assembled results.

## 8. Known limitations

- The CFD is first order in surface resolution: no formal grid convergence. RANS is fully turbulent Spalart–Allmaras, and the solutions above about 17° α are qualitative.
- Lift and moment come from Euler; only the drag is calibrated on RANS.
- The engine is not modelled beyond a simple thrust-lapse estimate.
- Link parameters are representative, not operator data.
- The signature model is physical optics without edge diffraction, cavities or antennas, so it is a lower bound nose-on.

These limits define the next steps of the research.
