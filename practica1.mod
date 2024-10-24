/*set tarifas y aviones*/
set PLANES;
set FEES;
/*parámetros*/
param sitios_avion{i in 1..5};
param capacity_avion{i in 1..5};
param min_business :=10;
param min_leisure :=20;

var x{i in 1..5, j in 1..3} >= 0, integer;

maximize z:
    sum{i in aviones} (19*x[i,1]+ 49*x[i,2]+ 69*x[i,3]);

s.t. restrict1 {i in aviones}: 
    x[i,1] + x[i,2] + x[i,3] <= sitios_avion[i];
s.t. restrict2 {i in aviones}: 
    x[i,1] + 20 * x[i,2] + 40 * x[i,3] <= capacity_avion[i];
s.t. restrict3 {i in aviones}: 
    x[i,2] >= min_leisure;
s.t. restrict4 {i in aviones}: 
    x[i,3] >= min_business;
s.t. restrict5:
    sum{i in aviones} x[i,1] - 0.6 * (sum{i in aviones} x[i,1] + sum{i in aviones} x[i,2] + sum{i in aviones} x[i,3]) >= 0;

solve;

display z;