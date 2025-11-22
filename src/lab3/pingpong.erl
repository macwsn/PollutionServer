-module(pingpong).

-export([stop/0,play/1,start/0,ping_loop/0,pong_loop/0]).

stop()->
  ping ! stop,
  pong ! stop.

start() ->
  register(ping,spawn(?MODULE, ping_loop, [])),
  register(pong,spawn(?MODULE, pong_loop, [])).

ping_loop() ->
  receive
    stop -> ok;
    0 ->
      io:format("ping 0~n"),
      ping_loop();
    N ->
      timer:sleep(200),
      io:format("ping N = ~w~n",[N]),
      pong ! N-1,
      ping_loop()
    after 5000 ->
      io:format("stop~n")
  end.

pong_loop() ->
  receive
    stop -> ok;
    0 ->
      io:format("pong 0~n"),
    pong_loop();
    N ->
      io:format("pong N = ~w~n",[N]),
      timer:sleep(200),
      ping ! N-1,
      pong_loop()
  after 5000 ->
    io:format("stop~n")
  end.

play(N) ->
  ping ! N.