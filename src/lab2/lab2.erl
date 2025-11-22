-module(lab2).

-export([less_than/2,grt_eq_than/2,qs/1,random_elems/3,compare_speeds/3]).


less_than(List, Arg) ->
  [X || X <- List, Arg > X].

grt_eq_than(List, Arg) ->
  [X || X <- List, Arg =< X].

qs([])->[];
qs([Pivot|Tail]) ->
  qs( less_than(Tail,Pivot) ) ++ [Pivot] ++ qs( grt_eq_than(Tail,Pivot) ) .


random_elems(N, Min, Max) ->
  [rand:uniform(N) || _ <-lists:seq(Min,Max)].

compare_speeds(List, Fun1, Fun2) ->
  {T1,_} = timer:tc(Fun1, [List]),
  {T2,_} = timer:tc(Fun2, [List]),
  io:format("Fun1 execution time: ~p ms~n", [T1]),
  io:format("Fun2 execution time: ~p ms~n", [T2]).




P1 = {"Name", date(), [{"pm10", 12.24},{"pm1",23.35}]}.
P2 = {"Name", date(), [{"pm10", 12.23},{"pm1",23.30}]}.
P3 = {"Name", date(), [{"pm10", 12.21},{"pm1",23.36}]}.
PL = [P1,P2,P3].


