set PLANES;
set SLOTS;
set RUNWAYS;

param llegada{PLANES};  
param hora_limite{PLANES};  
param coste_adicional{PLANES};  
param llegada_limite{SLOTS};  
param disponibilidad{SLOTS, RUNWAYS}, binary;  

param M := 10000;  # Un valor suficientemente grande para las restricciones

var x {i in PLANES, j in SLOTS, k in RUNWAYS}, binary;  

minimize z:
    sum{i in PLANES, j in SLOTS, k in RUNWAYS} 
    (coste_adicional[i] * (max(0, llegada_limite[j] - hora_limite[i]) * x[i,j,k]));

s.t. restrict1 {i in PLANES}:
    sum{j in SLOTS, k in RUNWAYS} x[i,j,k] = 1;

s.t. restrict2 {i in PLANES, j in SLOTS, k in RUNWAYS}:
    llegada[i] <= llegada_limite[j] + M * (1 - x[i,j,k]);

s.t. restrict3 {j in SLOTS, k in RUNWAYS}:
    sum{i in PLANES} x[i,j,k] <= 1;

s.t. restrict4 {j in SLOTS, k in RUNWAYS}:
    sum{i in PLANES} x[i,j,k] <= disponibilidad[j,k];

s.t. restrict5 {j in 1..card(SLOTS)-1, k in RUNWAYS}:
    sum{i in PLANES} (x[i,j,k] + x[i,j+1,k]) <= 1;

solve;

display z;
