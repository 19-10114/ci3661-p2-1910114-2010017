% Pruebas unitarias (plunit) del Proyecto 2 (CI-3661, Sep-Dic 2026).
% Ejecutar con:
%     swipl -g run_tests -t halt pruebas.pl
:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_mitakihara :- cargar_mazo('mazos/mitakihara.pl').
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
