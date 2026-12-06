# Mission Digital Twin of a Low-Observable Flying-Wing UAV with Satellite Communications

A gated, end-to-end digital twin of a jet flying-wing UAV. One parameter set drives everything: the 3D airframe, the CFD meshes, the aerodynamic database, the flight dynamics, the satellite links along a mission and a first-order signature model.

![The airframe, rendered from the parametric model](docs/figures/hero.jpg)

![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-orange) ![Blender](https://img.shields.io/badge/Blender-5.2-blue) ![SU2](https://img.shields.io/badge/SU2-8.6-green) ![Status](https://img.shields.io/badge/status-research%20overview-lightgrey)

> **About this repository.** This is the public overview of an ongoing research project. It presents the problem, the system model, the research framework and verified qualitative results. Dimensions, mass properties, aerodynamic coefficients, link parameters, mission routes, signature data and the full source are withheld. For collaboration, peer review or access, contact ikhlas.sabilly@gmail.com.

**Companion repositories:**

| Repository | Focus |
|---|---|
| [uav-cfd-euler-to-rans-laptop](https://github.com/billy-opticsatcom/uav-cfd-euler-to-rans-laptop) | Euler → RANS workflow and viscous-drag calibration |
| [uav-satcom-multihop-adsb](https://github.com/billy-opticsatcom/uav-satcom-multihop-adsb) | GEO bent-pipe, relay-UAV and ADS-B connectivity |
| [po-rcs-radar-detection-toolkit](https://github.com/billy-opticsatcom/po-rcs-radar-detection-toolkit) | Physical-optics RCS and detection range (canonical targets) |
| [prism-layer-mesher](https://github.com/billy-opticsatcom/prism-layer-mesher) | Open-source prism boundary layers for SU2 (MIT) |

## The problem

A long-endurance jet UAV has to:
- fly efficiently at high subsonic speed;
- stay controllable without a tail;
- keep a satellite link to its ground station for hours, beyond line of sight;
- be hard to detect.

These requirements fight each other:

- **Shape vs aerodynamics.** Edge alignment and a blended, tailless body reduce the signature. They also give a wing that trims with its own trailing-edge elevons, and that trim costs lift-to-drag ratio.
- **Aerodynamics vs mission.** Drag sets range and loiter time. The trimmed angle of attack sets the airframe attitude, and the attitude sets where the satellite antennas can see.
- **Mission vs links and exposure.** The route and the loiter pattern decide both the link margins (geometry, weather at the gateway) and how long the aircraft is exposed to a radar.

Answering these in separate tools hides how they interact. This project builds them into one digital thread, where a change to the airframe flows through to every analysis automatically.

![Turntable of the airframe model](docs/figures/turntable.gif)

## The model

```mermaid
flowchart TB
    subgraph DEFINE["① DEFINE"]
        direction LR
        spec["Mission and spec<br/>requirements, frames,<br/>acceptance criteria · Gate 0"] --> params["params.py<br/>single source of truth, read by every tool<br/>locked / derived / assumed"]
    end
    subgraph GEOMETRY["② GEOMETRY · Blender"]
        direction LR
        oml["Parametric OML loft<br/>watertight, symmetric<br/>Gate 1"] --> detail["Detail, controls, apertures<br/>LO edge alignment<br/>Gate 2"] --> zones["Materials and EM zones<br/>coatings, antennas<br/>Gate 3"] --> exports["Validated exports<br/>CFD shell · RCS shell + zones<br/>antenna masks · mass props · Gate 4"]
    end
    subgraph ANALYSE["③ ANALYSE · SU2 · AVL · MATLAB"]
        direction LR
        aero["Aerodynamics<br/>SU2 Euler sweeps · AVL / VSPAERO<br/>wall-resolved RANS on a laptop"] --> db["Aero database<br/>trim and modes<br/>RANS-calibrated viscous drag"]
        db -->|"attitude, α(t)"| sat["SatCom links along the route<br/>attitude, blockage, P.618, DVB-S2"]
        db -->|"attitude, α(t)"| rcs["Signature and detection<br/>physical optics · radar range eq."]
    end
    subgraph DECIDE["④ DECIDE"]
        direction LR
        trades["Mission trades<br/>loiter altitude, racetrack,<br/>stand-off vs exposure"] --> log["Decision log<br/>observation → experiment → rule<br/>open items tracked to closure"]
    end
    DEFINE --> GEOMETRY --> ANALYSE --> DECIDE
    DECIDE -.->|"feedback: trim study → OML revision, whole thread re-run"| GEOMETRY
```

| Layer | What is modelled |
|---|---|
| Requirements | A specification table in which every value is tagged *measured*, *locked*, *derived* or *assumed*. Each assumption has an entry in the decision log |
| Geometry | A parametric outer mould line in Blender (Python): ogive forebody, swept wing, aligned trailing edges, intakes, exhaust deck and control surfaces. It is watertight and symmetric, and is checked against reference silhouettes |
| Exports | Shells for CFD and RCS, material and EM zones, antenna positions with airframe blockage masks, and mass properties. Each export is validated before any analysis reads it |
| Aerodynamics | SU2 Euler sweeps over Mach and α, cross-checked with AVL and VSPAERO, plus wall-resolved Spalart–Allmaras RANS on a laptop |
| Aero database | Euler lift and moment, with viscous drag calibrated on the RANS solutions and elevon effects from vortex-lattice data |
| Flight dynamics | Trim at cruise, loiter and approach, a static-margin band, and linear longitudinal and lateral modes |
| Links | Attitude-dependent antenna visibility, Ku/Ka and L-band GEO bent-pipe budgets with ITU-R P.618 weather, DVB-S2 adaptive coding, and relay-UAV and line-of-sight hops |
| Signature | Monostatic physical-optics RCS with coatings, turned into detection range by the radar range equation along the route |

**Design principles:**
- **One source of truth.** A single parameter module is imported by Blender, the exporters and the MATLAB analyses. No number is typed twice.
- **Gated stages.** No stage reads anything that has not passed the previous stage's checks.
- **Geometry changes propagate.** When the trim study called for reflex camber, the airframe was re-lofted, and every export, mesh and analysis was re-run from the new shape in one chain.
- **Visual and analysis models stay separate.** The renders and the analysis shells come from the same parameters. Neither depends on the other.

![Renders from the same model: in flight, on the ramp, exploded](docs/figures/renders_strip.jpg)

## Research framework

The twin was built in ten stages. Each stage answers one design question and must pass its checks and a review gate before the next begins. [docs/FRAMEWORK.md](docs/FRAMEWORK.md) describes the method in detail.

| Stage | Design question |
|---|---|
| 0. Design review | Which features of the reference drawings can be trusted, and what must change to meet the mission? |
| 1. Scene and frames | How do the drawing axes, the Blender frame and the flight-mechanics body axes map onto each other? |
| 2. Outer mould line | Can one parametric loft reproduce the planform and the sections, and stay watertight? |
| 3. Detail | Where do the controls, intakes, apertures and panel lines go without breaking edge alignment? |
| 4. Materials and EM zones | Which surface treatment goes where, and where do the antennas sit? |
| 5. Exports | Do the CFD, RCS, antenna and mass-property exports match the model they came from? |
| 6. Aerodynamics | What are lift, drag and moment over the flight envelope, and how far can an inviscid solution be trusted? |
| 7. Flight dynamics | Can the aircraft trim and stay stable at every mission point, and at what cost in L/D? |
| 8. Satellite links | Which links close along the mission, at what rate, through tropical weather and the aircraft's own attitude? |
| 9. Signature and exposure | How does the route geometry trade stand-off against exposure time? |

## Verified results (qualitative)

Acceptance criteria were fixed before each stage and met.

- **The geometry closes.** The parametric outer mould line is watertight and symmetric, and matches the reference silhouettes to a fraction of a percent of body length. Every export is checked against the model it came from (areas, volumes, mass properties).
- **Tailless trim drove a shape change.** Trimming the original airframe at cruise needed so much trailing-edge-up elevon that the trimmed L/D was about half the untrimmed value. A reflex and washout study chose an aft-camber change. The airframe was re-lofted, and the whole thread re-ran from the new shape. The generic demo below shows the mechanism.
- **The inviscid drag needed a correction rule.** The Euler solutions carry spurious drag at low lift. A correction rule (taken where there is no wave drag, and never applied to transonic sets) keeps it from contaminating the database.
- **RANS raised the drag, and the result held up.** Wall-resolved RANS gave noticeably more viscous drag than the flat-plate estimate, most of it as pressure drag aft on the body.
  - A second numerical scheme gave more drag, not less. Tripling the near-wall prism stack changed the drag by about 2 %.
  - The database was re-based on RANS, and the trimmed L/D fell at every flight mode (dashboard, right).
  - At approach, the calibration reproduces RANS at the trim point. There is no stall and no pitch-up up to 20° α: leading-edge vortex lift takes over.
- **Near the equator, the airframe does not get in the way of the satellites.** The geostationary arc is nearly overhead, and the dorsal antennas keep line of sight through every turn of the loiter pattern. Weather at the gateway, not the aircraft's attitude, limits the high-rate return link.
- **The analysis found an open propulsion issue.** With realistic viscous drag, the thrust available at the initial cruise altitude does not cover the drag at take-off weight. This needs an engine deck, not more aerodynamics, and is tracked as an open item.
- **Engineering quality.**
  - Every stage has automated checks: manifold and symmetry tests, export round-trips, physics identities such as plate and sphere RCS against analytic values, and solver convergence criteria.
  - A decision log records each change with the observation and the experiment behind it.

![Normalised mission dashboard](docs/figures/mission_dashboard.png)

*Left: mission profile by phase. Centre: achievable return-link rate relative to its target along the mission. The dips are the turns of the loiter pattern. Right: trimmed L/D by flight mode before and after the RANS calibration, normalised. Absolute values are withheld.*

## Runnable demo

[`demo/demo_tailless_trim.m`](demo/demo_tailless_trim.m) uses a simple linear model to reproduce the question that changed the airframe: why a flying wing needs reflex camber. It compares a cambered, a mildly reflexed and a reflexed section over a range of static margins. It uses base MATLAB only, and its numbers are generic textbook values, not those of the study.

```matlab
cd demo
demo_tailless_trim
```

![Demo output](docs/figures/demo_tailless_trim.png)

A cambered section trims with several degrees of trailing-edge-up elevon. That elevon removes lift, so the wing flies at a higher α and pays induced and elevon drag. In the demo, trimmed L/D falls to well under half its untrimmed value. Reflex brings the trim deflection close to zero and recovers most of that L/D.

## What is public and what is withheld

| Public in this repository | Withheld (available on request) |
|---|---|
| Problem statement and system model | Full Blender, Python and MATLAB source and the test suite |
| Research framework and design questions | Dimensions, mass properties and the parameter table |
| Qualitative, verified outcomes | Aerodynamic database, trim and mode results |
| Renders and normalised figures | Antenna, link-budget and weather parameters; mission routes |
| Generic educational demo | Signature data, coating models and detection results |
| | Decision log, gate reports, validation reports and the technical report |

## Repository structure

```
.
├── README.md
├── LICENSE                      All rights reserved (see below)
├── CITATION.cff                 How to cite this work
├── docs/
│   ├── FRAMEWORK.md             Research method and design questions
│   └── figures/                 Renders and normalised figures
└── demo/
    └── demo_tailless_trim.m     Generic, self-contained demonstration
```

## Citation

If this work informs your research, please cite it using the metadata in [CITATION.cff](CITATION.cff) (GitHub shows a *Cite this repository* button), or:

> I. Sabilly, *Mission Digital Twin of a Low-Observable Flying-Wing UAV with Satellite Communications*, research repository, 2026.

## Contact

Interested in collaboration, peer review, or access to the full model and results?

- Email: ikhlas.sabilly@gmail.com
- GitHub: open an issue in this repository

Please describe your affiliation and intended use.

## License

Copyright © 2026 Ikhlas Sabilly. All rights reserved. You may view this repository on GitHub. Copying, modifying, redistributing or using its contents, including the figures and demo code, requires prior written permission. See [LICENSE](LICENSE).
