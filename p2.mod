set Av{i in 1..5};
set Slot{j in 1..6};
set Pistas{k in 1..4};

param llegada{Av};  
param hora_limite{Av};  
param coste_adicional{Av};  
param llegada_limite{Slot};  
param disponibilidad{Slot, Pistas}, binary;  

var x {i in Av, j in Slot, k in Pistas}, binary;  


minimize z:
    sum{i in Av, j in Slot, k in Pistas} (coste_adicional[i] * ((llegada_limite[j] - hora_limite[i]) * x[i,j,k]));


s.t. restrict1 {i in Av}:
    sum{j in Slot, k in Pistas} x[i,j,k] = 1;


s.t. restrict2 {i in Av, j in Slot}:
    llegada[i] <= llegada_limite[j];


s.t. restrict3 {j in Slot, k in Pistas}:
    sum{i in Av} x[i,j,k] <= 1;


s.t. restrict4 {j in Slot, k in Pistas}:
    sum{i in Av} x[i,j,k] <= disponibilidad[j,k];

solve;

display z;
