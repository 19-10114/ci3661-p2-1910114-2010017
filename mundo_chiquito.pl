:- encoding(utf8).
% Archivo principal del Proyecto 2: Mundo Chiquito en Prolog (CI-3661).
% Autores:
%   - Stefano Casale (19-10114)
%   - Nazareth Colmenarez (20-10017)

% Base de conocimiento dinámica compartida por todos los submódulos.
:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

% Operadores de consulta (precedencia exacta del enunciado).
:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% Carga de submódulos de Stefano (validacion y consultas se añaden al integrar).
:- ensure_loaded([nucleo, busqueda, archivo]).
