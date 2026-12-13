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

*(Las ADRs de `errores_mazo/1` y `leer_consulta/2` — DCG serán redactadas por Nazareth Colmenarez `20-10017` e integradas en el cierre del proyecto).*
