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
