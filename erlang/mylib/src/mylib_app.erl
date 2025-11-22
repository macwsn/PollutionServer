-module(mylib_app).

-behaviour(application).

-export([start/2, stop/1,f/0]).

start(_StartType, _StartArgs) ->
    mylib_sup:start_link().

stop(_State) ->
    ok.
f() -> ok.

%% internal functions
