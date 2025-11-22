-module(test).

-export([f/0,f/1,fa/1,sl/1]).
f()->2.

f(abc)->
  io:format("Hi~n"),
  hi;

f(N)->
  Z=42+N,
  Z.

fa(1) -> 1;
fa(N) -> fa(N-1) * N.

sl([]) -> 0;
sl([H|T])-> H + sl(T).

