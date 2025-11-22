
-module(test2).

-export([f/1,testRecord/0]).

-record(grupa,{nazwa,licznosc,stan=aktywa}).

f(N)->N.

testRecord()->
  Grupa1 = #grupa{nazwa="Gruppa 1",licznosc=12},
  Grupa2 = #grupa{nazwa="Gruppa 2",licznosc=7,stan=0},

  io:format(Grupa1#grupa.licznosc),
  io:format(Grupa2#grupa.licznosc).