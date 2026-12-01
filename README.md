# Airline Revenue and Runway Scheduling – Linear Programming (AMPL)

Integer linear programming models written in **AMPL** for the **Heuristics and Optimization** course at Universidad Carlos III de Madrid.

## Part 1 – Ticket allocation (`part-1.mod`, `part-1.dat`)

Decides how many tickets of each fare type (standard, leisure, business) to sell on each plane to **maximise revenue**, subject to:

- seat and baggage capacity per plane
- minimum leisure and business tickets per plane
- a minimum share of standard fares across the fleet

## Part 2 – Landing slots and runways (`part-2.mod`, `part-2.dat`)

Extends the model to assign each plane a **landing slot and runway**, maximising ticket revenue minus **delay costs**, subject to:

- one slot per plane and at most one plane per slot and runway
- each plane landing between its scheduled and latest arrival time
- no planes in consecutive slots on the same runway, and runway availability

`p2.mod` / `p2.dat` contain an alternative version of the combined model.

## How to run

Open the `.mod` and `.dat` files in AMPL (or GLPK/MathProg) and solve with an integer solver such as CPLEX, Gurobi or GLPK.

## Author

Adriana Alonso Casado – Universidad Carlos III de Madrid.
