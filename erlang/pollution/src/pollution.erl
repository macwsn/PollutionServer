-module(pollution).

-export([
  create_monitor/0, add_station/3, remove_value/4, add_value/5,
  get_one_value/4, get_station_min/3, get_daily_mean/3,
  get_maximum_gradient_stations/1, get_moving_mean/4
]).

-record(monitor, {stations = #{}, measurements = #{}}).

create_monitor() ->
  #monitor{}.

add_station(Name, {X, Y}, Monitor) when is_number(X), is_number(Y) ->
  Stations = Monitor#monitor.stations,
  case maps:is_key(Name, Stations) of
    true -> {error, station_already_exists};
    false ->
      case coords_exist({X, Y}, Stations) of
        true -> {error, coordinates_already_used};
        false ->
          NewStations = Stations#{Name => {X, Y}},
          {ok, Monitor#monitor{stations = NewStations}}  % <<< Wrap in `{ok, ...}`
      end
  end;
add_station(_, _, _) -> {error, invalid_coordinates}.  % <<< Catch-all clause


float_equal(A, B) -> abs(A - B) < 0.00001.

coords_exist({X, Y}, Stations) ->
  lists:any(
    fun({_, {NX, NY}}) -> float_equal(NX, X) andalso float_equal(NY, Y) end,
    maps:to_list(Stations)
  ).

find_station(Monitor, {X, Y}) ->
  case lists:any(fun({_, {SLat, SLon}}) -> {SLat, SLon} =:= {X, Y} end,
    maps:to_list(Monitor#monitor.stations)) of
    true -> {X, Y};
    false -> {error, station_not_found}
  end;
find_station(Monitor, Name) ->
  case maps:find(Name, Monitor#monitor.stations) of
    {ok, Coords} -> Coords;
    error -> {error, station_not_found}
  end.

add_value(Station, Date, Type, Value, Monitor) ->
  case find_station(Monitor, Station) of
    {error, _} = E -> E;
    {X, Y} ->
      Key = {X, Y, Date, Type},
      Measurements = Monitor#monitor.measurements,
      case maps:find(Key, Measurements) of
        {ok, _} -> {error, value_already_exists};
        error -> Monitor#monitor{measurements = Measurements#{Key => Value}}
      end
  end.

remove_value(Station, Date, Type, Monitor) ->
  case find_station(Monitor, Station) of
    {error, _} = E -> E;
    {X, Y} ->
      Key = {X, Y, Date, Type},
      Measurements = Monitor#monitor.measurements,
      case maps:find(Key, Measurements) of
        {ok, _} -> Monitor#monitor{measurements = maps:remove(Key, Measurements)};
        error -> {error, value_not_found}
      end
  end.

get_one_value(Station, Date, Type, Monitor) ->
  case find_station(Monitor, Station) of
    {error, _} = E -> E;
    {X, Y} ->
      Key = {X, Y, Date, Type},
      case maps:find(Key, Monitor#monitor.measurements) of
        {ok, Value} -> Value;
        error -> {error, value_not_found}
      end
  end.

get_station_min(Station, Type, Monitor) ->
  case find_station(Monitor, Station) of
    {error, _} = E -> E;
    {X, Y} ->
      Values = [V || {{MX, MY, _Date, MType}, V} <- maps:to_list(Monitor#monitor.measurements),
        {X, Y} =:= {MX, MY}, MType =:= Type],
      case Values of
        [] -> {error, no_values};
        _ -> lists:min(Values)
      end
  end.

get_daily_mean(Type, Date, Monitor) ->
  Values = [V || {{_X, _Y, {MDate, _Time}, MType}, V} <- maps:to_list(Monitor#monitor.measurements),
    MDate =:= Date, MType =:= Type],
  case Values of
    [] -> {error, no_values};
    _ -> lists:sum(Values) / length(Values)
  end.

get_maximum_gradient_stations(Monitor) ->
  StationsList = maps:to_list(Monitor#monitor.stations),
  case StationsList of
    [] -> {error, no_stations};
    [_] -> {error, not_enough_stations};
    _ ->
      AllPairs = [{S1, S2} || S1 <- StationsList, S2 <- StationsList, S1 /= S2],
      Gradients = calculate_gradients(AllPairs, Monitor),
      case lists:sort(fun({_, G1}, {_, G2}) -> G1 > G2 end, Gradients) of
        [] -> {error, no_gradients};
        [MaxGradient | _] -> MaxGradient
      end
  end.

calculate_gradients(StationPairs, Monitor) ->
  lists:filtermap(
    fun({{Name1, {X1, Y1}}, {Name2, {X2, Y2}}}) ->
      case {get_all_measurements(Name1, Monitor), get_all_measurements(Name2, Monitor)} of
        {[], _} -> false;
        {_, []} -> false;
        {M1, M2} ->
          CommonTypes = find_common_measurement_types(M1, M2),
          case CommonTypes of
            [] -> false;
            _ ->
              Distance = calculate_distance({X1, Y1}, {X2, Y2}),
              MaxGradient = calculate_max_gradient(M1, M2, CommonTypes, Distance),
              {{Name1, Name2}, MaxGradient}
          end
      end
    end,
    StationPairs
  ).

get_all_measurements(StationName, Monitor) ->
  case find_station(Monitor, StationName) of
    {error, _} -> [];
    {X, Y} ->
      [{{Type, Date}, Value} ||
        {{MX, MY, Date, Type}, Value} <- maps:to_list(Monitor#monitor.measurements),
        {X, Y} =:= {MX, MY}]
  end.

find_common_measurement_types(M1, M2) ->
  Types1 = lists:usort([Type || {{Type, _}, _} <- M1]),
  Types2 = lists:usort([Type || {{Type, _}, _} <- M2]),
  lists:filter(fun(T) -> lists:member(T, Types2) end, Types1).

calculate_max_gradient(M1, M2, Types, Distance) ->
  lists:max([
    abs(Value1 - Value2) / Distance ||
    Type <- Types,
    {_, Value1} <- find_measurements_by_type(M1, Type),
    {_, Value2} <- find_measurements_by_type(M2, Type)
  ]).

find_measurements_by_type(Measurements, Type) ->
  [{Date, Value} || {{T, Date}, Value} <- Measurements, T =:= Type].

calculate_distance({X1, Y1}, {X2, Y2}) ->
  DX = X2 - X1,
  DY = Y2 - Y1,
  math:sqrt(DX*DX + DY*DY).

get_moving_mean({X, Y}, Date, Type, Monitor) ->
  case find_station(Monitor, {X, Y}) of
    {error, _} = E -> E;
    _ ->
      Measurements = get_measurements_for_station({X, Y}, Date, Type, Monitor),
      case Measurements of
        [] -> {error, "No measurements found"};
        _ ->
          WeightedSum = calculate_weighted_sum(Measurements, Date),
          TotalWeight = calculate_total_weight(Measurements, Date),
          WeightedSum / TotalWeight
      end
  end.

get_measurements_for_station({X, Y}, {Year, Month, Day}, Type, Monitor) ->
  EndDate = {{Year, Month, Day}, {23, 59, 59}},
  maps:fold(
    fun({MX, MY, MDate, MType}, Value, Acc) ->
      case {X, Y} =:= {MX, MY} andalso
        MType =:= Type andalso
        is_same_day(MDate, {Year, Month, Day}) andalso
        is_within_24h(MDate, EndDate) of
        true -> [{MDate, Value} | Acc];
        false -> Acc
      end
    end,
    [],
    Monitor#monitor.measurements
  ).

is_same_day({{Y, M, D}, _}, {Y, M, D}) -> true;
is_same_day(_, _) -> false.

is_within_24h(DateTime, EndDateTime) ->
  calendar:datetime_to_gregorian_seconds(EndDateTime) -
    calendar:datetime_to_gregorian_seconds(DateTime) =< 86400.

calculate_weighted_sum(Measurements, {Year, Month, Day}) ->
  EndDateTime = {{Year, Month, Day}, {23, 59, 59}},
  lists:sum(
    [Value * calculate_weight(MDate, EndDateTime) ||
      {MDate, Value} <- Measurements]
  ).

calculate_total_weight(Measurements, {Year, Month, Day}) ->
  EndDateTime = {{Year, Month, Day}, {23, 59, 59}},
  lists:sum(
    [calculate_weight(MDate, EndDateTime) ||
      {MDate, _} <- Measurements]
  ).

calculate_weight(DateTime, EndDateTime) ->
  HoursDiff = (calendar:datetime_to_gregorian_seconds(EndDateTime) -
    calendar:datetime_to_gregorian_seconds(DateTime)) / 3600,
  max(1, 24 - HoursDiff).
