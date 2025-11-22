-module(pollution_value_collector_gen_statem).
-behaviour(gen_statem).

%% API
-export([start_link/0, stop/0]).
%% User API
-export([set_station/1, add_value/2, add_value/3, store_data/0]).
%% gen_statem callbacks
-export([init/1, callback_mode/0, terminate/3]).

-define(SERVER, ?MODULE).

-record(state, {
  monitor,
  station_id = none,
  new_readings = []
}).

-record(reading, {
  type,
  value,
  date_time
}).

%%%===================================================================
%%% Helpers
%%%===================================================================

print_error(Error_message) ->
  io:format("ERROR: ~p~n", [Error_message]),
  ok.

%%%===================================================================
%%% API
%%%===================================================================

start_link() ->
  Monitor = pollution:create_monitor(),
  gen_statem:start_link({local, ?SERVER}, ?MODULE, Monitor, []).

stop() ->
  gen_statem:stop(?SERVER).

%%%===================================================================
%%% gen_statem callbacks
%%%===================================================================

init(Monitor) ->
  {ok, station_not_set, #state{monitor = Monitor}}.

callback_mode() ->
  handle_event_function.

terminate(Reason, StateName, State) ->
  io:format("ERROR: ~p~n", [Reason]),
  io:format("In state: ~p~n", [StateName]),
  io:format("With data stored: ~p~n", [State]),
  ok.

%%%===================================================================
%%% User-facing API functions
%%%===================================================================

set_station(StationId) ->
  gen_statem:cast(?SERVER, {set_station, StationId}).

add_value(Type, Value) ->
  add_value(Type, Value, calendar:local_time()).

add_value(Type, Value, DateTime) ->
  gen_statem:cast(?SERVER, {add_value, Type, Value, DateTime}).

store_data() ->
  gen_statem:cast(?SERVER, store_data).

%%%===================================================================
%%% States
%%%===================================================================

%% STATE: station_not_set
station_not_set(cast, {set_station, StationId}, #state{monitor = Monitor} = State) ->
  case pollution:get_station(StationId, Monitor) of
    {error, ErrorMessage} ->
      print_error(ErrorMessage),
      {keep_state_and_data};
    _Station ->
      {next_state, station_set, State#state{station_id = StationId}}
  end;

station_not_set(_, _, State) ->
  {keep_state_and_data, State}.

%% STATE: station_set
station_set(cast, {add_value, Type, Value, DateTime}, #state{new_readings = Readings} = State) ->
  NewReading = #reading{type = Type, value = Value, date_time = DateTime},
  UpdatedReadings = [NewReading | Readings],
  {keep_state, State#state{new_readings = UpdatedReadings}};

station_set(cast, store_data, #state{station_id = StationId, new_readings = Readings, monitor = Monitor}) ->
  commit_data(Readings, StationId, Monitor),
  {next_state, station_not_set, #state{monitor = Monitor}};

station_set(_, _, State) ->
  {keep_state_and_data, State}.

%%%===================================================================
%%% Internal helpers
%%%===================================================================

commit_data([], _StationId, _Monitor) ->
  ok;

commit_data([#reading{date_time = DT, type = Type, value = Val} | Tail], StationId, Monitor) ->
  case pollution:add_value(StationId, DT, Type, Val, Monitor) of
    {error, ErrorMessage} ->
      print_error(ErrorMessage),
      commit_data(Tail, StationId, Monitor);
    NewMonitor ->
      commit_data(Tail, StationId, NewMonitor)
  end.
