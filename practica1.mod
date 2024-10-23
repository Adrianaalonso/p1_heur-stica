set aviones := 1..5
set j := 1..3
var x{i in aviones, j in 1..3} >= 0
set sitios_avion :={(1,90),(2,120),(3,200),(4,150),(5,190)}
set capacidad_tot :={(1,1700),(2,2700),(3,1300),(4,1700),(5,2000)}
var min_leisure :=20
var min_business :=10

maximize z:
    sum{i in aviones} (19*x[i,1]+ 49*x[i,2]+ 69*x[i,3]);

s.t. restrict1 {i in aviones}: 
    x[i,1] + x[i,2] + x[i,3] <= sitios_avion[i];
s.t. restrict2 {i in aviones}: 
    x[i,1] + 20 * x[i,2] + 40 * x[i,3] <= capacidad_tot[i];
s.t. restrict3 {i in aviones}: 
    x[i,2] >= min_leisure;
s.t. restrict4 {i in aviones}: 
    x[i,3] >= min_business;