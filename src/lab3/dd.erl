
-module(dd).
-export([rand_locs/1,find_closest/2,find_for_person/2]).

rand_locs(N) -> [{rand:uniform(1000),rand:uniform(1000)} || _ <- lists:seq(1,N)].

dist({X1,Y1},{X2,Y2})->math:sqrt((X1-X2)*(X1-X2) + (Y1-Y2)*(Y1-Y2)).

find_for_person(Ploc,Sloc) ->
  lists:min([{dist(Ploc,SL),{Ploc,SL}} || SL <- Sloc]).

find_closest(Ploc,Sloc)->
  lists:min([find_for_person(PL,Sloc) || PL <- Ploc]).

find_for_person(Ploc,Sloc,ParentPID) ->
  ParentPID ! find_for_person(Ploc,Sloc).

find_closest_con(Ploc,Sloc)->
  PIDs = [spawn(?MODULE,find_for_person,[PL,Sloc,self()]) || PL <- Ploc],
  lists:min([receive D -> D end || _ <- PIDs]).
