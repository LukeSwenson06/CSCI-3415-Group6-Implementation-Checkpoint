:- module main.
:- interface.
:- import_module io.
:- pred main(io::di, io::uo) is det.
:- implementation.
:- import_module int, list.

:- type pass_type ---> day_pass ; annual_pass ; no_pass.
:- type difficulty ---> easy ; moderate ; hard.

% Disjunction (OR): either pass is acceptable.
:- pred valid_pass(pass_type::in) is semidet.
valid_pass(Pass) :-
    ( Pass = day_pass ; Pass = annual_pass ).

% Conjunction (AND) and if-then-else: both goals must succeed.
:- pred hike_decision(int::in, pass_type::in, string::out) is det.
hike_decision(Rating, Pass, Decision) :-
    ( if (Rating >= 7, valid_pass(Pass)) then
        Decision = "Join hike"
    else
        Decision = "Skip hike"
    ).

% Negation: succeeds when valid_pass fails.
:- pred missing_pass(pass_type::in) is semidet.
missing_pass(Pass) :- not valid_pass(Pass).

% Logical switch: select a result by matching a constructor.
:- pred trail_name(difficulty::in, string::out) is det.
trail_name(easy, "Lake trail").
trail_name(moderate, "Forest trail").
trail_name(hard, "Mountain trail").

% Recursion and list pattern matching: repeat until the list is empty.
:- pred check_group(list(int)::in, pass_type::in, io::di, io::uo) is det.
check_group([], _, !IO).
check_group([Rating | Rest], Pass, !IO) :-
    hike_decision(Rating, Pass, Decision),
    io.write_string(Decision, !IO), io.nl(!IO),
    check_group(Rest, Pass, !IO).

main(!IO) :-
    io.write_string("Hikers:\n", !IO),
    check_group([8, 5, 9], day_pass, !IO),
    ( if missing_pass(no_pass) then
        io.write_string("Pass required\n", !IO)
    else
        io.write_string("Pass accepted\n", !IO)
    ),
    trail_name(moderate, Trail),
    io.write_string(Trail, !IO), io.nl(!IO).
