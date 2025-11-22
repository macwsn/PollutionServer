-module(calc).

-export([sample_measurements/0,number_of_readings/2,calculate_max/2,calculate_mean/2]).

sample_measurements() ->
  [
    #{
      station => "Stacja A",
      datetime => {2025, 3, 17},
      values => #{pm10 => 40, pm25 => 25, temp => 12.3}
    },
    #{
      station => "Stacja A",
      datetime => {2025, 3, 18},
      values => #{pm10 => 50, pm25 => 30, temp => 14.2}
    },
    #{
      station => "Stacja B",
      datetime => {2025, 3, 17},
      values => #{pm10 => 35, temp => 10.0}
    },
    #{
      station => "Stacja B",
      datetime => {2025, 3, 19},
      values => #{pm10 => 45, pm25 => 20, temp => 16.0}
    },
    #{
      station => "Stacja C",
      datetime => {2025, 3, 18},
      values => #{pm10 => 12, pm25 => 28, temp => 14.8}
    },
    #{
      station => "Stacja C",
      datetime => {2025, 3, 19},
      values => #{pm10 => 55, pm25 => 35}
    }
  ].

number_of_readings(Readings, Date) ->
  FilteredReadings = lists:filter(fun(R) -> maps:get(datetime, R) == Date end, Readings),
  length(FilteredReadings).

calculate_max(Readings, Type) ->
  case Type of
    Type when (Type /= pm10) andalso (Type /= temp) andalso (Type /= pm25) ->
      error; %% Walidacja
    _ ->
      validated_max(Readings, Type)
  end.

validated_max(Readings, Type) ->
  _Val = lists:map(fun(Map) -> maps:get(values, Map, #{}) end, Readings),

  _Types = lists:map(fun(Map) -> maps:get(Type, Map, undefined) end, _Val),

  ValidTypes = lists:filter(fun(X) -> X /= undefined end, _Types),

  case ValidTypes of
    [] ->error;
    _ -> lists:max(ValidTypes)
  end.

calculate_mean(Readings, Type) ->
  case Type of
    Type when (Type /= pm10) andalso (Type /= temp) andalso (Type /= pm25) ->
      error; %% Walidacja
    _ ->
      validated_mean(Readings, Type)
  end.

validated_mean(Readings, Type) ->
  _Val = lists:map(fun(Map) -> maps:get(values, Map, #{}) end, Readings),

  _Types = lists:map(fun(Map) -> maps:get(Type, Map, undefined) end, _Val),

  ValidTypes = lists:filter(fun(X) -> X /= undefined end, _Types),


  case ValidTypes of
    [] ->error;
    _ -> lists:sum(ValidTypes) / length(ValidTypes)
  end.
