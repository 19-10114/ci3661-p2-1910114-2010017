# Registro de Uso de Inteligencia Artificial (`IA.md`)

Este documento detalla cómo se utilizó asistencia de IA durante el desarrollo del Proyecto 2, qué decisiones se tomaron en conjunto y cómo se verificó el código generado.

---

## Parte de Stefano Casale (`19-10114`)

### Herramienta utilizada
- Agente de programación en IDE (Antigravity / Gemini) guiado por las diapositivas de las Clases 8–11 de CI-3661 y las reglas del enunciado `proyecto2.pdf`.

### Actividades asistidas y verificación
1. **Arquitectura y división de trabajo sin dependencias:**
   - Se evaluaron opciones de modularización en SWI-Prolog (módulos cerrados `:- module` vs. fachada `mundo_chiquito.pl` con `ensure_loaded/1`). Se optó por la fachada con `ensure_loaded/1` para mantener visibilidad global de `mostro/4`, `conjuro/1`, `en_mazo/2`, `en_mano/1` y operadores `op/3` en `plunit` sin fricción entre módulos.
2. **Implementación de `nucleo.pl`, `busqueda.pl` y `archivo.pl`:**
   - Se diseñó `compatibles/2` mediante conteo exacto de coincidencias (0/1) sin cortes rojos; tras correr `plunit`, se detectó un *choicepoint* en `mismo_num/3` y `mismo_atomo/3`, corregido agregando cortes verdes documentados.
   - Se implementó `cadena_minima/3` con BFS y lista global `Vistos` para evitar explosión combinatoria en grafos con ciclos.
   - Se implementó `cargar_mazo/1` y `guardar_mazo/1` usando `open/4` con `encoding(utf8)` y formato `~q.~n` para soportar átomos con acentos (`'semilla_de_aflicción'`) en Windows y Linux.
3. **Mazo propio (`mazos/olimpo.pl`) y pruebas (`pruebas.pl`):**
   - Se diseñó el mazo temático `olimpo.pl` (12 mostros, 3 conjuros, 8 ternas válidas) y 10 pruebas `plunit`.
   - Durante la ejecución local de `swipl -g run_tests -t halt pruebas.pl` se detectó que `plunit` aísla los tests en submódulos (`plunit_...`), por lo que `retractall(en_mano(_))` debía calificarse como `user:en_mano(_)` y `user:mostro/4`.

---

## Parte de Nazareth Colmenarez (`20-10017`)
### Herramienta utilizada
- ChatGPT de OpenAI como herramienta de apoyo para la  explicación y revisión del código en SWI-Prolog.
### Actividades asistidas y verificación

1. **Implementación de `validacion.pl`:**
   - Se analizó el uso de la negación por fallo (`\+`), asegurando que las variables estuvieran instanciadas antes de realizar las comprobaciones.
   - Se verificó que `mitakihara.pl` y `olimpo.pl` no presentaran errores y que `invalido_validacion.pl` produjera los nueve errores esperados.

2. **Implementación del evaluador de consultas (`consultas.pl`):**
   - Se revisó el uso de `=../2` y `call/3` para interpretar las comparaciones.

3. **Implementación de la gramática DCG:**
   - Se verificó el reconocimiento de consultas con mayúsculas, espacios adicionales, tildes y condiciones compuestas mediante `leer_consulta/2`.

4. **Pruebas automatizadas y documentación:**
   - Se realizaron verificaciones incrementales durante el desarrollo y se contrastaron los resultados con los ejemplos y pruebas públicas del proyecto.
