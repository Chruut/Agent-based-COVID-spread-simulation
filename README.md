# Agent-Based Virus Spread Simulation in a Classroom


<img width="704" height="344" alt="sim_v2" src="https://github.com/user-attachments/assets/2185280e-77ed-4649-90db-981347a2fe0f" />


## Overview

This project implements a simple **agent-based model (ABM)** in R to simulate the spread of an infectious disease within a classroom setting. Each student is represented as an agent assigned to a fixed seat, and infection spreads probabilistically based on spatial proximity.

The repository contains two scripts:

* `covid_simulation.R`: Main simulation script (functional prototype)
* `customization_concept.R`: Conceptual extension and alternative setup (incomplete)

---
<img width="854" height="446" alt="soffice bin_88C5U842uN" src="https://github.com/user-attachments/assets/a6350d0c-f065-4099-b459-493761f8b183" />

## Features

* Fixed seating arrangement in a classroom grid
* Distance-based infection mechanism
* Stochastic transmission model
* Configurable epidemiological parameters
* Basic compartment tracking (S, E, I, R)

---

## Model Description

### Agents

Each student is modeled with:

* `StudentNr`: Unique identifier
* `X`, `Y`: Seat coordinates (grid-based)
* `State`: Infection state (`S`, `I`, etc.)
* `Mixing`: Random mixing factor (currently unused in infection logic)

---

### Infection Mechanism

For each agent:

1. Distances to all other agents are computed using Euclidean distance.
2. Agents within a threshold distance (`t_inf`) are considered contacts.
3. The probability of infection is:

[
p_{\text{inf}} = 1 - (1 - \beta)^{n_{\text{exp}}}
]

where:

* ( \beta ): transmission probability per contact
* ( n_{\text{exp}} ): number of infected neighbors

4. संक्रमण occurs via a Bernoulli trial (`rbinom`).

---

### Parameters (Tesground.R)

| Parameter    | Description                                          |
| ------------ | ---------------------------------------------------- |
| `Seats`      | Total number of seats                                |
| `SeatRows`   | Number of seat rows                                  |
| `Xdist`      | Distance between seats in a row (meters)             |
| `Ydist`      | Distance between rows (meters)                       |
| `attendants` | Number of students                                   |
| `t_inf`      | Infection distance threshold                         |
| `beta`       | Transmission probability                             |
| `inf_0`      | Initial number of infected agents                    |
| `nTime1`     | Number of time steps (currently only partially used) |

---

## How to Run

### Requirements

* R (≥ 3.6 recommended)
* No additional packages required (uses base R)

### Execution

Run the main script:

```r
source("Tesground.R")
```

This will:

1. Initialize the classroom and students
2. Randomly assign initial infections
3. Compute one iteration of infection spread
4. Output counts of S, E, I, R states

---

## Output

The simulation produces a data frame:

```r
Output
```

Containing counts of:

* `S`: Susceptible
* `E`: Exposed (currently unused)
* `I`: Infected
* `R`: Recovered (currently unused)

for two time steps:

* Initial state
* After one infection update

---

## Limitations

* Only **one iteration** of infection is implemented
* No full SEIR progression (E and R states unused)
* No recovery or time dynamics
* No visualization included
* Self-infection exclusion is noted but not implemented
* Mixing parameter not integrated into transmission

---

## Role of `Pseudocode_agent-based model.R`

This script outlines:

* A generalized agent-based framework
* Random seat allocation
* Distance matrix construction

However, it is **not fully functional** due to:

* Inconsistent seat indexing
* Missing infection loop
* Incomplete integration with transmission logic

---

## Possible Extensions

* Multi-step simulation loop
* Full SEIR model transitions
* Incorporation of breaks and dynamic mixing
* Visualization of infection spread
* Calibration with empirical data
* Exclusion of self-contact in distance calculations

---

## References

* Keeling, M. J., & Rohani, P. (2008). *Modeling Infectious Diseases in Humans and Animals*. Princeton University Press.
* Grimm, V., & Railsback, S. F. (2005). *Individual-based Modeling and Ecology*. Princeton University Press.
* Diekmann, O., Heesterbeek, H., & Britton, T. (2013). *Mathematical Tools for Understanding Infectious Disease Dynamics*. Princeton University Press.

---
