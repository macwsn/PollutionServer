-module(pollution_gen_server).
-behaviour(gen_server).

%% API
-export([start_link/0]).
-export([
    add_station/2, add_value/4, remove_value/3,
    get_one_value/3, get_station_min/2, get_daily_mean/2, get_moving_mean/3
]).

%% gen_server callbacks
-export([init/1, handle_call/3, handle_cast/2, terminate/2, crash/0]).

-define(SERVER, ?MODULE).

-record(pollution_gen_server_state, {}).

%%%===================================================================
%%% Spawning and gen_server implementation
%%%===================================================================

start_link() ->
    gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

init([]) ->
    {ok, pollution:create_monitor()}.

%%%===================================================================
%%% handle_call
%%%===================================================================

handle_call({get_one_value, Station, Date, Type}, _From, State) ->
    case pollution:get_one_value(Station, Date, Type, State) of
        {error, Reason} ->
            print_error(Reason),
            {reply, {error, Reason}, State};
        Result ->
            {reply, Result, State}
    end;

handle_call({get_daily_mean, Type, Date}, _From, State) ->
    case pollution:get_daily_mean(Type, Date, State) of
        {error, Reason} ->
            print_error(Reason),
            {reply, {error, Reason}, State};
        Result ->
            {reply, Result, State}
    end;

handle_call({get_station_min, Station, Type}, _From, State) ->
    case pollution:get_station_min(Station, Type, State) of
        {error, Reason} ->
            print_error(Reason),
            {reply, {error, Reason}, State};
        Result ->
            {reply, Result, State}
    end;

handle_call({get_moving_mean, {X, Y}, Date, Type}, _From, State) ->
    case pollution:get_moving_mean({X, Y}, Date, Type, State) of
        {error, Reason} ->
            print_error(Reason),
            {reply, {error, Reason}, State};
        Result ->
            {reply, Result, State}
    end;

handle_call(_, _From, State) ->
    {reply, {error, unknown_call_argument}, State}.

%%%===================================================================
%%% handle_cast
%%%===================================================================

handle_cast({add_station, Name, Coordinates}, State) ->
    case pollution:add_station(Name, Coordinates, State) of
        {ok, NewState} ->
            {noreply, NewState};
        {error, Reason} ->
            print_error(Reason),
            {noreply, State}
    end;

handle_cast({add_value, StationId, DateTime, Type, Value}, State) ->
    case pollution:add_value(StationId, DateTime, Type, Value, State) of
        {ok, NewState} ->
            {noreply, NewState};
        {error, Reason} ->
            print_error(Reason),
            {noreply, State}
    end;

handle_cast({remove_value, StationId, DateTime, Type}, State) ->
    case pollution:remove_value(StationId, DateTime, Type, State) of
        {ok, NewState} ->
            {noreply, NewState};
        {error, Reason} ->
            print_error(Reason),
            {noreply, State}
    end;

handle_cast(_, State) ->
    print_error(unknown_cast_argument),
    {noreply, State}.

%%%===================================================================
%%% API wrappers
%%%===================================================================

add_station(Name, Coordinates) ->
    gen_server:cast(?SERVER, {add_station, Name, Coordinates}).

add_value(StationId, DateTime, Type, Value) ->
    gen_server:cast(?SERVER, {add_value, StationId, DateTime, Type, Value}).

remove_value(StationId, DateTime, Type) ->
    gen_server:cast(?SERVER, {remove_value, StationId, DateTime, Type}).

get_one_value(StationId, DateTime, Type) ->
    gen_server:call(?SERVER, {get_one_value, StationId, DateTime, Type}).

get_daily_mean(Type, Date) ->
    gen_server:call(?SERVER, {get_daily_mean, Type, Date}).

get_station_min(Station, Type) ->
    gen_server:call(?SERVER, {get_station_min, Station, Type}).

get_moving_mean({X, Y}, Date, Type) ->
    gen_server:call(?SERVER, {get_moving_mean, {X, Y}, Date, Type}).

%%%===================================================================
%%% Helpers
%%%===================================================================

print_error(Reason) ->
    ok.

crash() ->
    exit(crash_test).

terminate(Reason, State) ->
    ok.
