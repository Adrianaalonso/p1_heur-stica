/* Definición de sets */
set PLANES;  
set FEES;
set SLOT; 
set LANE;    

/* Definición de parámetros */
param seats_plane{PLANES};  /* Asientos disponibles en cada avión */
param capacity_plane{PLANES}; /* Capacidad de equipaje en cada avión */
param min_business; 
param min_leisure;   
param price{FEES};/* Precios de los tickets para cada tipo */
param weight{FEES};/* Peso del equipaje permitido para cada tipo de ticket */
param proportion;/* Proporción mínima de tickets de tipo F1 */
param consecutive_slots{SLOT} symbolic; /* posiciona cada slot con el siguiente slot consecutivo */
param previous_slot{SLOT} symbolic; /* posiciona cada slot con el slot anterior */
param slot_start{SLOT}; /* Hora de inicio de cada slot */
param programmed_arrival{PLANES}; /* Hora de llegada programada para cada avión */
param additional_cost{PLANES}; /* Coste adicional asociado con el tiempo de espera de cada avión */
param arrival_limit_time{PLANES}; /* Hora límite de llegada para cada avión */
param T; 

/* Variable de decisión */
/* Número de tickets vendidos de cada tipo para cada avión */
var tickets{PLANES, FEES} >= 0, integer;  

/* Slots disponibles para cada pista */
set available_slot_1; 
set available_slot_2; 
set available_slot_3; 
set available_slot_4; 




/* Variable de decisión binaria que indica un avión i está asignado a un slot j y a un pista k */
var does_plane_arrive{PLANES, SLOT, LANE} binary;

/* Conjunto para definir slots disponibles */
set is_it_available := {j in SLOT: j < card(SLOT)};

/* Conjunto que situa cada pista con los slots disponibles para ese pista */
set lane_availability := 
    setof{k in LANE, j in SLOT: 
        (k == "L1" and j in available_slot_1) or 
        (k == "L2" and j in available_slot_2) or 
        (k == "L3" and j in available_slot_3) or 
        (k == "L4" and j in available_slot_4)} (k, j);

/* Función Objetivo: Maximizar el beneficio */
maximize profit:
    (sum{i in PLANES, j in FEES} price[j] * tickets[i, j])-(sum {i in PLANES, j in SLOT, k in LANE} 
        ((slot_start[j] - programmed_arrival[i]) * additional_cost[i] * does_plane_arrive[i, j, k]));  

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

/* Restricción 1: Cada avión debe asignarse exactamente a un único slot y un único pista. */
s.t. assign_each_plane_once {i in PLANES}:
    sum {j in SLOT, k in LANE} does_plane_arrive[i, j, k] = 1;

/* 
Restricción 2: Solo un avión puede estar asignado a cada slot y pista.*/
s.t. single_plane_per_slot_lane {j in SLOT, k in LANE}:
    sum {i in PLANES} does_plane_arrive[i, j, k] <= 1;

/* Restricción 3: Limita la hora de inicio del slot para cada avión al límite superior de llegada.*/
s.t. upper_arrival_limit {i in PLANES, j in SLOT, k in LANE}:
    slot_start[j] <= arrival_limit_time[i] + T * (1 - does_plane_arrive[i, j, k]);

/* Restricción 4: Limita la hora de inicio del slot para cada avión al límite inferior de llegada.*/
s.t. lower_arrival_limit {i in PLANES, j in SLOT, k in LANE}:
    slot_start[j] >= programmed_arrival[i] - T * (1 - does_plane_arrive[i, j, k]);

/* Restricción 5: Evita asignaciones en slots consecutivos para la misma pista.*/
s.t. avoid_consecutive_assignments {i in PLANES, j in SLOT, k in LANE: 
    consecutive_slots[j] != j && previous_slot[j] != j}:
    does_plane_arrive[i, j, k] + 
    sum {m in PLANES: m != i} (does_plane_arrive[m, consecutive_slots[j], k] 
                              + does_plane_arrive[m, previous_slot[j], k]) <= 1;

/* Restricción 6: Restringe la asignación de slots a aquellos que están disponibles en cada pista.*/
s.t. respect_lane_availability {i in PLANES, j in SLOT, k in LANE}:
    does_plane_arrive[i, j, k] <= if (k, j) in lane_availability then 1 else 0;

solve;

display profit; 