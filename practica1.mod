/* Definición de sets */
set PLANES;  
set FEES;    

/* Definición de parámetros */
param seats_plane{PLANES};  /* Asientos disponibles en cada avión */
param capacity_plane{PLANES}; /* Capacidad de equipaje en cada avión */
param min_business;  
param min_leisure;   
param price{FEES};   /* Precios de los tickets para cada tipo */
param weight{FEES};  /* Peso del equipaje permitido para cada tipo de ticket */
param proportion;    /* Proporción mínima de tickets de tipo F1 */

/* Variable de decisión */
/* Número de tickets vendidos de cada tipo para cada avión */
var tickets{PLANES, FEES} >= 0, integer;  

/* Función Objetivo: Maximizar el beneficio */
maximize profit:
    sum{i in PLANES, j in FEES} price[j] * tickets[i, j];  

/* Restricciones, la descripción extensa está en la memoria */
s.t. num_max_tickets {i in PLANES}: 
    sum{j in FEES} tickets[i, j] <= seats_plane[i];  /* La suma de todos los tickets vendidos no puede exceder los asientos disponibles en cada avión */

s.t. capacity_max {i in PLANES}: 
    sum{j in FEES} weight[j] * tickets[i, j] <= capacity_plane[i];  /* La suma del peso del equipaje de todos los tickets vendidos no puede exceder la capacidad de equipaje del avión */

s.t. min_leisure_tickets {i in PLANES}: 
    tickets[i, "F2"] >= min_leisure;  /* Debe venderse al menos un número mínimo de tickets de leisure (F2) en cada avión */

s.t. min_business_tickets {i in PLANES}: 
    tickets[i, "F3"] >= min_business;  /* Debe venderse al menos un número mínimo de tickets de business (F3) en cada avión */

s.t. min_proportion_tickets:
    sum{i in PLANES} tickets[i, "F1"] >= proportion * (sum{i in PLANES} tickets[i, "F1"] + sum{i in PLANES} tickets[i, "F2"] + sum{i in PLANES} tickets[i, "F3"]);  /* La suma de tickets de tipo F1 debe ser al menos una proporción del total de tickets vendidos */


solve;

display profit; 