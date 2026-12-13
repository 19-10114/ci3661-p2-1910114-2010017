:- encoding(utf8).

% Proyecto 2 - Mundo Chiquito
% Autora: Nazareth Colmenarez (20-10017)
% Entorno temporal de pruebas para validacion y consultas.

:- ensure_loaded('mundo_chiquito.pl').

% Carga el mazo de ejemplo del proyecto.
cargar_valido :-
    cargar_mazo('mazos/mitakihara.pl').

% Carga el mazo con errores de validacion.
cargar_invalido :-
    cargar_mazo('mazos/invalido_validacion.pl').

% Modulos desarrollados por Nazareth.
:- use_module(library(plunit)).
:- ensure_loaded('validacion.pl').
:- ensure_loaded('consultas.pl').

% Pruebas automatizadas de validacion.
:- begin_tests(validacion_nazareth).

test(mazo_correcto, [setup(cargar_valido)]) :-
    mazo_valido,
    errores_mazo([]).

test(mazo_incorrecto, [setup(cargar_invalido), fail]) :-
    mazo_valido.

test(nueve_errores, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    length(Es, 9).

test(carta_duplicada, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(duplicada(madoka), Es).

test(nivel_invalido, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(nivel_invalido(walpurgis, 13), Es).

test(poder_invalido, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(poder_invalido(kyubey, 75), Es).

test(atributo_invalido, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(atributo_invalido(homura, tiempo), Es).

test(copias_invalidas, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(copias_invalidas(kyubey, 4), Es),
    memberchk(copias_invalidas(homura, 0), Es).

test(repetida_en_mazo, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(repetida_en_mazo(mami), Es).

test(carta_desconocida, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(desconocida(sayaka), Es).

test(mano_no_mostro, [setup(cargar_invalido)]) :-
    errores_mazo(Es),
    memberchk(mano_no_mostro(contrato), Es).

:- end_tests(validacion_nazareth).

% Pruebas automatizadas del evaluador de consultas.
:- begin_tests(consultas_nazareth).

test(consulta_compuesta, [setup(cargar_valido)]) :-
    cartas(nivel > 5 y no atributo = oscuridad, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].

test(disyuncion, [setup(cargar_valido)]) :-
    cartas(nivel = 1 o nivel = 12, L),
    L == [kyubey, walpurgis].

test(sin_duplicados, [setup(cargar_valido)]) :-
    cartas(atributo = luz o atributo = luz, L),
    L == [kyubey, madoka, mami].

test(comparacion_invalida, [setup(cargar_valido)]) :-
    cartas(atributo > luz, L),
    L == [].

test(valor_no_numerico, [setup(cargar_valido)]) :-
    cartas(nivel < agua, L),
    L == [].

test(sin_resultados, [setup(cargar_valido)]) :-
    cartas(nivel > 12, L),
    L == [].

:- end_tests(consultas_nazareth).

% Pruebas de reconocimiento de consultas en espanol.
:- begin_tests(dcg_nazareth).

test(ternas) :-
    once(leer_consulta("ternas con kyubey", Q)),
    Q == ternas(kyubey).

test(puentes) :-
    once(leer_consulta("puentes de madoka a homura", Q)),
    Q == puentes(madoka, homura).

test(cadena) :-
    once(leer_consulta("cadena de kyubey a walpurgis", Q)),
    Q == cadena(kyubey, walpurgis).

test(precedencia) :-
    once(leer_consulta("cartas con nivel 1 o nivel 2 y atributo luz", Q)),
    Q == cartas(nivel = 1 o (nivel = 2 y atributo = luz)).

test(negacion) :-
    once(leer_consulta("cartas con no atributo oscuridad", Q)),
    Q == cartas(no atributo = oscuridad).

test(mayusculas_espacios) :-
    once(leer_consulta("  CARTAS   CON   NIVEL   7  ", Q)),
    Q == cartas(nivel = 7).

test(con_tilde) :-
    once(leer_consulta("cuántas cartas con atributo luz", Q)),
    Q == cuantas(atributo = luz).

test(sin_tilde) :-
    once(leer_consulta("cuantas cartas con atributo luz", Q)),
    Q == cuantas(atributo = luz).

test(consulta_invalida, [fail]) :-
    leer_consulta("dame todas las cartas", _).

test(caracteristica_invalida, [fail]) :-
    leer_consulta("cartas con velocidad 5", _).

:- end_tests(dcg_nazareth).
