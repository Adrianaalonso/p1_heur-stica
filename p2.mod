set PLANES;
set SLOT;
set LANE;

set available_slot_1;
set available_slot_2;
set available_slot_3;
set available_slot_4;

param consecutive_slots{SLOT} symbolic;
param previous_slot{SLOT} symbolic;

param slot_start{SLOT};
param programmed_arrival{PLANES};
param additional_cost{PLANES};
param arrival_limit_time{PLANES};

param T := 10000; # Ajuste de T para ser consistente con el primer modelo

var does_plane_arrive{PLANES, SLOT, LANE} binary;
set is_it_available := {j in SLOT: j < card(SLOT)};

set lane_availability{k in LANE} :=
    if k == "L1" then available_slot_1
    else if k == "L2" then available_slot_2
    else if k == "L3" then available_slot_3
    else available_slot_4;

minimize cost:
    sum{i in PLANES, j in SLOT, k in LANE} ((slot_start[j] - programmed_arrival[i]) * additional_cost[i] * does_plane_arrive[i,j,k]);

s.t. restrict1{i in PLANES}:
    sum{j in SLOT, k in LANE} does_plane_arrive[i,j,k] = 1;

s.t. restrict2{j in SLOT, k in LANE}:
    sum{i in PLANES} does_plane_arrive[i,j,k] <= 1;

s.t. restrict3{i in PLANES, j in SLOT, k in LANE}:
    slot_start[j] <= arrival_limit_time[i] + T * (1 - does_plane_arrive[i,j,k]);

s.t. restrict4{i in PLANES, j in SLOT, k in LANE}:
    slot_start[j] >= programmed_arrival[i] - T * (1 - does_plane_arrive[i,j,k]);

s.t. restrict5{i in PLANES, j in SLOT, k in LANE: consecutive_slots[j] != j and previous_slot[j] != j}:
    does_plane_arrive[i,j,k] + sum{m in PLANES: m != i} (does_plane_arrive[m, consecutive_slots[j], k] + does_plane_arrive[m, previous_slot[j], k]) <= 1;

s.t. restrict6{i in PLANES, j in SLOT, k in LANE}:
    does_plane_arrive[i,j,k] <= (if j in lane_availability[k] then 1 else 0);

solve;
display cost;
