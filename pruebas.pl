% Pruebas unitarias (plunit) del Proyecto 2 (CI-3661, Sep-Dic 2026).
% Ejecutar con:
%     swipl -g run_tests -t halt pruebas.pl
:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_mitakihara :- cargar_mazo('mazos/mitakihara.pl').
cargar_invalido   :- cargar_mazo('mazos/invalido_validacion.pl').
cargar_olimpo     :- cargar_mazo('mazos/olimpo.pl').

cadena_valida([_]).
cadena_valida([A, B | R]) :- compatibles(A, B), cadena_valida([B | R]).

:- begin_tests(nucleo_stefano, [setup(cargar_mitakihara)]).

test(compatibles_exacto) :-
    compatibles(madoka, mami),
    \+ compatibles(madoka, nagisa).

test(compatibles_no_reflexivo, [fail]) :-
    compatibles(madoka, madoka).

test(terna_con_copia_y_sin_conjuros, [nondet]) :-
    terna(kyubey, mami, kyubey),
    \+ terna(_, mundo_chiquito, _),
    \+ terna(_, _, contrato).

test(puentes_sin_solucion) :-
    puentes(madoka, nagisa, Ps),
    Ps == [].

test(mundo_chiquito_mano_vacia) :-
    retractall(user:en_mano(_)),
    with_output_to(string(S), mundo_chiquito),
    S == "".

:- end_tests(nucleo_stefano).

:- begin_tests(busqueda_stefano, [setup(cargar_mitakihara)]).

test(cadena_desconocido_falla, [fail]) :-
    cadena_minima(madoka, inexistente, _).

test(cadena_con_ciclos_termina, [nondet]) :-
    cadena_minima(kyubey, walpurgis, C),
    C = [kyubey | _],
    last(C, walpurgis),
    cadena_valida(C),
    length(C, 4).

test(cadena_grafo_desconectado_falla, [fail]) :-
    retractall(user:mostro(_, _, _, _)),
    assertz(user:mostro(a, 1, luz, 100)),
    assertz(user:mostro(b, 2, agua, 200)),
    cadena_minima(a, b, _).

:- end_tests(busqueda_stefano).

:- begin_tests(archivo_y_mazo_propio).

test(ida_y_vuelta_utf8, [setup(cargar_mitakihara)]) :-
    findall(M-P-B, terna(M, P, B), T1), sort(T1, ST1),
    tmp_file(mazo_utf8, F),
    guardar_mazo(F),
    cargar_mazo(F),
    conjuro('semilla_de_aflicción'),
    en_mazo('semilla_de_aflicción', 2),
    findall(M-P-B, terna(M, P, B), T2), sort(T2, ST2),
    ST1 == ST2.

test(mazo_propio_olimpo, [setup(cargar_olimpo)]) :-
    findall(M-P-B, terna(M, P, B), L0),
    sort(L0, L),
    length(L, N),
    N >= 6,
    cadena_minima(solis, kronos, C),
    C == [solis, aether, kronos].

:- end_tests(archivo_y_mazo_propio).

% Pruebas de validacion (Nazareth Colmenarez).
:- begin_tests(validacion_nazareth).

test(mazo_correcto, [setup(cargar_mitakihara)]) :-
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

% Pruebas del evaluador de consultas (Nazareth Colmenarez).
:- begin_tests(consultas_nazareth).

test(consulta_compuesta, [setup(cargar_mitakihara)]) :-
    cartas(nivel > 5 y no atributo = oscuridad, L),
    L == [kyoko, madoka, mami, oktavia, sayaka].

test(disyuncion, [setup(cargar_mitakihara)]) :-
    cartas(nivel = 1 o nivel = 12, L),
    L == [kyubey, walpurgis].

test(sin_duplicados, [setup(cargar_mitakihara)]) :-
    cartas(atributo = luz o atributo = luz, L),
    L == [kyubey, madoka, mami].

test(comparacion_invalida, [setup(cargar_mitakihara)]) :-
    cartas(atributo > luz, L),
    L == [].

test(valor_no_numerico, [setup(cargar_mitakihara)]) :-
    cartas(nivel < agua, L),
    L == [].

test(sin_resultados, [setup(cargar_mitakihara)]) :-
    cartas(nivel > 12, L),
    L == [].

:- end_tests(consultas_nazareth).

% Pruebas de reconocimiento de consultas en espanol (Nazareth Colmenarez).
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
