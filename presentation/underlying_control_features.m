:- module main.
:- interface.
:- import_module io.
:- pred main(io::di, io::uo) is det.
:- implementation.
:- import_module int, list, solutions, exception.

:- type pass_type ---> day_pass ; annual_pass ; no_pass.

% Semideterminism: zero or one solution; goal success or failure.
:- pred valid_pass(pass_type::in) is semidet.
valid_pass(Pass) :- ( Pass = day_pass ; Pass = annual_pass ).

% Determinism, modes and unification: bind one output from two inputs.
:- pred hike_decision(int::in, pass_type::in, string::out) is det.
hike_decision(Rating, Pass, Decision) :-
    ( if (Rating >= 7, valid_pass(Pass)) then Decision = "Join hike"
      else Decision = "Skip hike" ).

% Multi: at least one solution. Backtracking can explore alternatives.
:- pred trail(string::out, int::out) is multi.
trail("Lake trail", 3).
trail("Forest trail", 7).
trail("Mountain trail", 9).

% Nondeterminism: zero or more solutions; failed tests trigger backtracking.
% Goal ordering: trail produces Required before the comparison consumes it.
:- pred eligible_trail(int::in, string::out) is nondet.
eligible_trail(Rating, Name) :-
    trail(Name, Required), Rating >= Required.

% Exception handling: reject an invalid rating.
:- pred validate_rating(int::in, string::out) is det.
validate_rating(Rating, Message) :-
    ( if (Rating >= 1, Rating =< 10) then Message = "Valid rating"
      else throw("Invalid rating") ).

% Recursion and I/O state threading.
:- pred print_trails(list(string)::in, io::di, io::uo) is det.
print_trails([], !IO).
print_trails([Name | Rest], !IO) :-
    io.write_string(Name, !IO), io.nl(!IO),
    print_trails(Rest, !IO).

main(!IO) :-
    hike_decision(8, day_pass, Decision),
    io.write_string(Decision, !IO), io.nl(!IO),
    io.write_string("Eligible trails:\n", !IO),
    % Higher-order call: pass a predicate to solutions/2.
    % Collect all solutions; solutions returns them in sorted order.
    solutions.solutions(eligible_trail(8), Trails),
    print_trails(Trails, !IO),
    % Catch an exception from a deterministic predicate.
    exception.try(validate_rating(12), Result),
    ( Result = succeeded(Message), io.write_string(Message, !IO)
    ; Result = exception(_), io.write_string("Invalid rating", !IO)
    ; Result = failed, io.write_string("Rating check failed", !IO)
    ),
    io.nl(!IO).
