set AV;  /* Conjunto de aviones */
set ST;  /* Conjunto de slots */
set PT;  /* Conjunto de pistas */

/* Parámetros */
param HA{AV};  /* Hora de aterrizaje */
param RT{ST};  /* Tiempo de aterrizaje */
param L{AV};   /* Hora límite de aterrizaje */
param C{AV};   /* Coste adicional por retraso */
param disponibilidad{ST, PT}, binary;  /* Disponibilidad de slots y pistas */
param M := 10000;  /* Un valor suficientemente grande */

/* Variables */
var aterrizaje_correcto_o_no{AV, ST, PT}, binary;  /* Variable binaria que indica si un avión aterriza en un slot y pista específicos */
var retraso{AV} >= 0;  /* Variable que representa el retraso en minutos para cada avión */

/* Función objetivo: minimizar el coste total de los retrasos */
minimize coste_total_retrasos: 
    sum{i in AV} C[i] * retraso[i];

/* Restricciones */
s.t. avion_aterrizado{i in AV}: 
    sum{j in ST, k in PT} aterrizaje_correcto_o_no[i, j, k] = 1;  /* Cada avión debe aterrizar en exactamente un slot y pista */

s.t. capacidad_maxima_slot {j in ST, k in PT}: 
    sum{i in AV} aterrizaje_correcto_o_no[i, j, k] <= 1;  /* Un slot y pista no pueden ser asignados a más de un avión */

/* Restricción para asegurar que el slot asignado esté libre */
s.t. slot_libre {i in AV, j in ST, k in PT}:
    aterrizaje_correcto_o_no[i, j, k] <= disponibilidad[j, k];  /* Un avión solo puede aterrizar en un slot y pista si están disponibles */

/* Restricción 4: El inicio del slot de aterrizaje debe ser igual o posterior a la hora de llegada del avión */
s.t. horario_aterrizaje_inicio {i in AV, j in ST, k in PT}:
    RT[j] * aterrizaje_correcto_o_no[i, j, k] >= HA[i] * aterrizaje_correcto_o_no[i, j, k];

/* Restricción 5: El inicio del slot de aterrizaje debe ser menor o igual a la hora límite de aterrizaje */
s.t. horario_aterrizaje_limite {i in AV, j in ST, k in PT}:
    RT[j] * aterrizaje_correcto_o_no[i, j, k] <= L[i] * aterrizaje_correcto_o_no[i, j, k];

/* Cálculo del retraso: El retraso es la diferencia entre la hora del slot asignado y la hora de llegada */
s.t. calcular_retraso {i in AV}:
    retraso[i] >= sum{j in ST, k in PT} (RT[j] - HA[i]) * aterrizaje_correcto_o_no[i, j, k];

/* Resolver el modelo */
solve;

/* Mostrar resultados */
display coste_total_retrasos, aterrizaje_correcto_o_no;
