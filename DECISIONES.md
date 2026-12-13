# Decisiones de Diseño (ADR) — Proyecto 2: Mundo Chiquito en Prolog

Este documento registra las decisiones arquitectónicas y de implementación del proyecto en formato ADR (Contexto, Opciones consideradas, Decisión, Consecuencias).

---

## ADR-01: Unicidad de ternas, orden lexicográfico y manejo de copias en `mundo_chiquito/0`

- **Autor:** Stefano Casale (`19-10114`)
- **Módulo:** `nucleo.pl` (`compatibles/2`, `terna/3`, `mundo_chiquito/0`, `puentes/3`)

### Contexto
En *Mundo Chiquito*, una terna válida `terna(M, P, B)` requiere un mostro `M` en la mano, un puente `P` en el mazo compatible con `M`, y un buscado `B` en el mazo compatible con `P`. Además, una carta puede aparecer simultáneamente en la mano y en el mazo (por ejemplo `kyubey` en `mazos/mitakihara.pl`), lo que habilita ternas donde `B == M` (`terna(kyubey, mami, kyubey)`). Al mismo tiempo, `mundo_chiquito/0` debe imprimir todas las ternas **sin repetidos** y en **orden lexicográfico**.

Si no se hace nada para deduplicar ni ordenar:
1. **Duplicados por múltiples copias o hechos repetidos:** Si un mazo tuviera más de un hecho `en_mano/1` o `en_mazo/2` para la misma carta (o múltiples definiciones en un mazo inválido), `terna(M, P, B)` tendría éxito múltiples veces con los mismos tres átomos.
2. **Duplicados por múltiples caminos o reordenamiento:** En Prolog el orden de salida depende del orden de las cláusulas en la base de conocimiento (`en_mano/1`, `en_mazo/2`), no del orden lexicográfico.
3. **Ternas reflexivas o conjuros:** Sin `A \== B` y sin ligar explícitamente `mostro/4`, un mostro podría emparejarse consigo mismo o un conjuro podría colarse como puente/buscado.

### Opciones reales consideradas
1. **Opción A (`findall/3` + `sort/2` sobre términos `M-P-B`, y conteo exacto en `compatibles/2`):**
   - `terna(M, P, B)` consulta `en_mano(M)`, `en_mazo(P, _)`, `compatibles(M, P)`, `en_mazo(B, _)`, `compatibles(P, B)`.
   - `compatibles(A, B)` liga `mostro/4` para ambos, exige `A \== B` y verifica que la suma de coincidencias de nivel, atributo y poder sea exactamente `1`.
   - `mundo_chiquito/0` recolecta `findall(M-P-B, terna(M, P, B), Ts0)` y aplica `sort(Ts0, Ts)` antes de imprimir con `format/2`.
2. **Opción B (`setof/3` con disyunción de respaldo para lista vacía):**
   - `setof/3` ordena y elimina repetidos, pero **falla** si no existen ternas (por ejemplo, si la mano está vacía), obligando a envolverlo con `(setof(...) -> true ; Ts = [])`.
3. **Opción C (Formatear cada terna a `string` y aplicar `sort/2` sobre strings):**
   - Funciona para ordenar alfabéticamente, pero mezcla presentación con lógica y es menos idiomático que ordenar el término compuesto `M-P-B`.

### Decisión
Se eligió la **Opción A**: `findall(M-P-B, terna(M, P, B), Ts0)` seguido de `sort(Ts0, Ts)` en `mundo_chiquito/0` (y análogo en `puentes/3`), combinando `en_mano(M)` con `en_mazo(B, _)` en `terna/3`.

### Consecuencias
- **Positivas:**
  - `sort/2` elimina cualquier terna duplicada y ordena por `M`, luego `P`, luego `B` en orden estándar de átomos (lexicográfico).
  - `findall/3` nunca falla cuando hay 0 ternas: produce `[]` y `mundo_chiquito/0` termina con `true` sin imprimir nada.
  - Al verificar `en_mazo(B, _)` en `terna/3`, `B == M` solo es posible si `M` tiene al menos una copia en el mazo (respetando la regla de copias sin depender del valor numérico `K` de copias para repetir salidas).
- **Negativas / Compensaciones:**
  - El uso de `mismo_num/3` y `mismo_atomo/3` inicialmente generaba un *choicepoint* en `compatibles/2`; se resolvió añadiendo cortes verdes documentados en los casos mutuamente excluyentes (`X =:= Y` vs `X =\= Y`, `X == Y` vs `X \== Y`).

---

## ADR-02: Representación de la frontera y terminación en `cadena_minima/3` (BFS)

- **Autor:** Stefano Casale (`19-10114`)
- **Módulo:** `busqueda.pl` (`cadena_minima/3`, `amplitud/4`)

### Contexto
`cadena_minima(X, Y, Cadena)` debe encontrar el camino más corto de mostros del catálogo entre `X` y `Y` usando búsqueda en anchura (BFS), y debe **terminar siempre**, incluso en grafos con ciclos densos o cuando `Y` es inalcanzable desde `X`.

### Opciones reales consideradas
1. **Opción A (Cola de caminos invertidos + lista global `Vistos`):**
   - Cada elemento de la cola es un camino invertido `[Actual | Resto]`, y se mantiene una lista global `Vistos` con todos los nodos ya descubiertos/encolados.
2. **Opción B (Cola de caminos con chequeo de visitados solo por camino, `\+ member(Sig, [Actual | Resto])`):**
   - Más corta de escribir, pero en grafos densos permite que múltiples caminos alcancen el mismo nodo en distintos niveles o ramas, causando explosión combinatoria.
3. **Opción C (Cola por diferencia de listas `Cola-Fin` + `Vistos` global):**
   - Logra encolado `O(1)`, pero a costa de manipular variables libres en la estructura de la cola.

### Decisión
Se eligió la **Opción A** (estilo `amplitud/4` de la Clase 9) con un corte rojo documentado en la cláusula meta de `amplitud/4`.

### Consecuencias
- **Positivas:**
  - Garantiza terminación en `O(V + E)`: el conjunto de mostros del catálogo es finito y cada nodo entra en `Vistos` como máximo una vez; si `Y` es inalcanzable, la cola se vacía y el predicado falla limpiamente.
  - El corte rojo al alcanzar `[[Y | Resto] | _]` evita que, ante backtracking, el BFS siga expandiendo caminos de mayor longitud que ya no serían mínimos.
- **Negativas / Compensaciones:**
  - `append(Cola, Hijos, Cola2)` es lineal en el tamaño de la cola, pero completamente despreciable para tamaños de catálogo de mazos estándar (~15–100 cartas).

---

## ADR-03: Recolección de errores y uso de la negación en Prolog

- **Autora:** Nazareth Colmenarez (`20-10017`)
- **Módulo:** `validacion.pl` (`error_mazo/1`, `errores_mazo/1`, `mazo_valido/0`)

### Contexto

Un mazo puede presentar varios errores al mismo tiempo. Por ejemplo, una carta puede tener un nivel inválido mientras otra tiene una cantidad incorrecta de copias.

El programa debe detectar todos los errores, eliminar los repetidos y devolver una lista vacía cuando el mazo sea válido.

También es necesario utilizar correctamente la negación por fallo para comprobar si una carta pertenece al catálogo.

### Opciones reales consideradas

1. **Opción A (`findall/3` y `sort/2`):**
   - Definir una regla para cada tipo de error.
   - Recoger todas las soluciones mediante `findall/3`.
   - Ordenar los resultados y eliminar duplicados mediante `sort/2`.

2. **Opción B (`setof/3`):**
   - Permite obtener directamente una lista ordenada sin duplicados.
   - Cuando no existen soluciones, el predicado falla y requiere un tratamiento adicional para devolver una lista vacía.

3. **Opción C (Validación secuencial):**
   - Comprobar cada restricción y detenerse al encontrar un error.
   - Esta alternativa dificulta informar todos los problemas del mazo en una sola consulta.

### Decisión

Se eligió la opción A. Cada cláusula de `error_mazo/1` representa un tipo de error diferente. Mediante el mecanismo de backtracking de Prolog se obtienen las distintas soluciones.

El predicado `errores_mazo/1` utiliza `findall(E, error_mazo(E), Es0)` para reunir todos los errores y posteriormente aplica `sort(Es0, Es)` para ordenarlos y eliminar duplicados.

El predicado `mazo_valido/0` comprueba que la lista de errores esté vacía mediante `errores_mazo([])`.

Para detectar cartas desconocidas, primero se obtiene el nombre de una carta mediante `en_mazo(N, _)` o `en_mano(N)` y posteriormente se verifica `\+ en_catalogo(N)`.

Si se aplicara la negación con la variable N libre, Prolog comprobaría si existe alguna carta en el catálogo. Si encuentra una, la negación falla, impidiendo identificar correctamente las cartas desconocidas.

Por esta razón, las variables necesarias para estas comprobaciones deben estar instanciadas antes de aplicar la negación.

### Consecuencias

- **Positivas:**
  - Se detectan varios errores en una misma consulta.
  - Los resultados quedan ordenados y sin duplicados.
  - Un mazo válido produce una lista vacía.
  - Se pueden agregar nuevas reglas sin modificar el mecanismo de recolección.

- **Negativas / Compensaciones:**
  - `findall/3` almacena todas las soluciones antes de ordenarlas.
  - `sort/2` requiere un procesamiento adicional.
  - El orden de las operaciones que utilizan negación debe respetarse para evitar resultados incorrectos.

### Verificación

Se comprobó que `mitakihara.pl` y `olimpo.pl` producen una lista vacía de errores. Con `invalido_validacion.pl` se detectaron los nueve errores esperados.

---

## ADR-04: Precedencia de operadores en la gramática DCG

- **Autora:** Nazareth Colmenarez (`20-10017`)
- **Módulo:** `consultas.pl` (`leer_consulta/2`, `cond_o//1`, `cond_y//1`, `cond_no//1`, `cond_simple//1`)

### Contexto

El proyecto requiere reconocer consultas escritas en español y convertirlas en términos de Prolog.

Una dificultad aparece cuando una consulta contiene varios operadores lógicos. Por ejemplo:

`cartas con nivel 1 o nivel 2 y atributo luz`

La consulta debe interpretarse como:

`cartas(nivel = 1 o (nivel = 2 y atributo = luz))`

Esto requiere respetar la prioridad de los operadores, donde `no` tiene mayor prioridad que `y`, y `y` tiene mayor prioridad que `o`.

### Opciones reales consideradas

1. **Opción A (Gramática dividida en niveles de precedencia):**
   - Crear reglas independientes para cada operador lógico.
   - Organizar las llamadas según su prioridad.
   - Utilizar recursión por la derecha.

2. **Opción B (Una sola regla para todos los operadores):**
   - Permite escribir una gramática más corta.
   - Puede generar interpretaciones ambiguas y dificultar el control de la precedencia.

3. **Opción C (Recursión por la izquierda):**
   - Permite expresar algunas construcciones de manera natural.
   - Puede provocar recursión infinita en una DCG convencional de Prolog antes de consumir la entrada.

### Decisión

Se eligió la opción A y se dividió la gramática en cuatro niveles:

- `cond_o//1` reconoce las disyunciones.
- `cond_y//1` reconoce las conjunciones.
- `cond_no//1` reconoce las negaciones.
- `cond_simple//1` reconoce las comparaciones entre características y valores.

Cada nivel llama al siguiente para reconocer las condiciones de mayor prioridad. De esta manera, las conjunciones se agrupan antes que las disyunciones y la negación se aplica a la condición correspondiente.

Se utilizó recursión por la derecha para mantener la asociatividad definida por los operadores del proyecto.

La recursión por la izquierda ocurre cuando una regla comienza llamándose a sí misma antes de consumir algún elemento de la entrada. Como Prolog ejecuta los objetivos de izquierda a derecha, esta situación puede generar llamadas recursivas indefinidas.

En la implementación realizada, las llamadas recursivas consumen previamente una parte de la entrada. Por ejemplo, la regla de negación consume la palabra `no` antes de volver a reconocer otra negación.

Además, el texto se convierte a minúsculas y se divide en palabras antes de aplicar la gramática. Esto permite manejar espacios adicionales, números y las variantes `cuántas` y `cuantas`.

### Consecuencias

- **Positivas:**
  - Se respeta la precedencia de los operadores.
  - Se evita la recursión infinita causada por recursión izquierda.
  - Las condiciones reconocidas pueden reutilizarse directamente en `cartas/2`.
  - Cada nivel de la gramática puede probarse de manera independiente.

- **Negativas / Compensaciones:**
  - La gramática requiere más reglas.
  - Incorporar operadores con otras prioridades puede requerir nuevos niveles.
  - El reconocimiento puede explorar alternativas mediante backtracking.

### Verificación

Se realizaron pruebas con consultas simples y compuestas, negaciones, precedencia de operadores, espacios adicionales, mayúsculas y palabras con tilde.

También se comprobó el rechazo de consultas con estructuras no reconocidas y características inexistentes.

---s
