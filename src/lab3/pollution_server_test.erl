%%%-------------------------------------------------------------------
%%% @author Dell
%%% @copyright (C) 2025, <COMPANY>
%%% @doc
%%%
%%% @end
%%% Created : 15. kwi 2025 22:23
%%%-------------------------------------------------------------------
-module(pollution_server_test).
-author("Dell").


-include_lib("eunit/include/eunit.hrl").

%% Helper functions to communicate with the server
call(Message) ->
    pollution_server ! {Message, self()},
    receive
        Response -> Response
    after 1000 ->
        timeout
    end.

%% Setup and teardown functions
setup() ->
    pollution_server:start().

cleanup(_) ->
    pollution_server:stop().

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
create_monitor_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
add_station_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertMatch({error, _}, call({add_station, "Stacja 1", {1,1}})),
            ?assertMatch({error, _}, call({add_station, "Stacja 1", {2,2}})),
            ?assertMatch({error, _}, call({add_station, "Stacja 2", {1,1}}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
add_value_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 46.3})),

            timer:sleep(1100),
            Time2 = calendar:local_time(),
            ?assertEqual(ok, call({add_value, {1,1}, Time2, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, {1,1}, Time2, "PM1", 46.3})),
            ?assertEqual(ok, call({add_value, {1,1}, {{2023,3,27},{11,16,10}}, "PM10", 46.3}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
add_value_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertMatch({error, _}, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertMatch({error, _}, call({add_value, "Stacja 1", Time, "PM10", 36.3})),
            ?assertMatch({error, _}, call({add_value, {1,1}, Time, "PM10", 46.3})),
            ?assertMatch({error, _}, call({add_value, {1,1}, Time, "PM10", 36.3}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
add_value_non_existing_station_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertMatch({error, _}, call({add_value, "Stacja 2", calendar:local_time(), "PM10", 46.3})),
            ?assertMatch({error, _}, call({add_value, {1,2}, calendar:local_time(), "PM10", 46.3}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
remove_value_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 46.3})),

            ?assertEqual(ok, call({remove_value, "Stacja 1", Time, "PM10"})),
            ?assertEqual(ok, call({remove_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
remove_value_and_add_back_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 46.3})),

            ?assertEqual(ok, call({remove_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10"})),
            ?assertEqual(ok, call({add_value, {1,1}, {{2023,3,27},{11,16,9}}, "PM10", 46.3}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
remove_value_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 46.3})),

            ?assertMatch({error, _}, call({remove_value, "Stacja 1", Time, "PM25"})),
            ?assertMatch({error, _}, call({remove_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10"})),
            ?assertMatch({error, _}, call({remove_value, {1,2}, Time, "PM10"})),
            ?assertMatch({error, _}, call({remove_value, "Stacja 2", Time, "PM10"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_one_value_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 36.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 26.3})),

            ?assertEqual(46.3, call({get_one_value, "Stacja 1", Time, "PM10"})),
            ?assertEqual(36.3, call({get_one_value, "Stacja 1", Time, "PM1"})),
            ?assertEqual(46.3, call({get_one_value, {1,1}, Time, "PM10"})),
            ?assertEqual(26.3, call({get_one_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_one_value_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            Time = calendar:local_time(),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM10", 46.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", Time, "PM1", 36.3})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,9}}, "PM10", 26.3})),

            ?assertMatch({error, _}, call({get_one_value, "Stacja 1", Time, "PM25"})),
            ?assertMatch({error, _}, call({get_one_value, {1,1}, Time, "PM25"})),
            ?assertMatch({error, _}, call({get_one_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10"})),
            ?assertMatch({error, _}, call({get_one_value, "Stacja 2", Time, "PM1"})),
            ?assertMatch({error, _}, call({get_one_value, {1,2}, Time, "PM10"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_station_mean_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,11}}, "PM10", 20})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,12}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,13}}, "PM10", 20})),

            ?assertEqual(15.0, call({get_station_mean, "Stacja 1", "PM10"})),
            ?assertEqual(15.0, call({get_station_mean, {1,1}, "PM10"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_station_mean_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertMatch({error, _}, call({get_station_mean, "Stacja 1", "PM10"})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 10})),
            ?assertMatch({error, _}, call({get_station_mean, "Stacja 1", "PM25"})),
            ?assertMatch({error, _}, call({get_station_mean, "Stacja 2", "PM25"}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_daily_mean_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertEqual(ok, call({add_station, "Stacja 2", {2,2}})),
            ?assertEqual(ok, call({add_station, "Stacja 3", {3,3}})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,27},{11,16,11}}, "PM10", 20})),
            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,12}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,27},{11,16,13}}, "PM10", 20})),

            ?assertEqual(15.0, call({get_daily_mean, "PM10", {2023,3,27}})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,14}}, "PM25", 100})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,27},{11,16,15}}, "PM25", 220})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,28},{11,16,16}}, "PM10", 2000})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,28},{11,16,17}}, "PM10", 3000})),

            ?assertEqual(ok, call({add_value, "Stacja 3", {{2023,3,27},{11,16,18}}, "PM10", 1234})),

            ?assertEqual(258.8, call({get_daily_mean, "PM10", {2023,3,27}}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_daily_mean_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),
            ?assertEqual(ok, call({add_station, "Stacja 2", {2,2}})),
            ?assertMatch({error, _}, call({get_daily_mean, "PM10", {2023,3,27}})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,27},{11,16,11}}, "PM10", 20})),

            ?assertMatch({error, _}, call({get_daily_mean, "PM25", {2023,3,27}})),
            ?assertMatch({error, _}, call({get_daily_mean, "PM10", {2023,3,29}}))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_maximum_gradient_stations_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {0,0}})),
            ?assertEqual(ok, call({add_station, "Stacja 2", {10,0}})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 10})),
            ?assertEqual(ok, call({add_value, "Stacja 2", {{2023,3,27},{11,16,10}}, "PM10", 60})),

            MaxGradient = call(get_maximum_gradient_stations),
            ?assertMatch({{"Stacja 1", "Stacja 2"}, _}, MaxGradient),
            {_, Gradient} = MaxGradient,
            ?assertEqual(5.0, Gradient)
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_maximum_gradient_stations_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertMatch({error, _}, call(get_maximum_gradient_stations)),

            ?assertEqual(ok, call({add_station, "Stacja 1", {0,0}})),
            ?assertMatch({error, _}, call(get_maximum_gradient_stations))
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_moving_mean_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),

            Now = calendar:local_time(),
            {Date, _} = Now,

            OneHourAgo = subtract_hours(Now, 1),
            TwoHoursAgo = subtract_hours(Now, 2),

            ?assertEqual(ok, call({add_value, "Stacja 1", Now, "PM10", 30})),
            ?assertEqual(ok, call({add_value, "Stacja 1", OneHourAgo, "PM10", 20})),
            ?assertEqual(ok, call({add_value, "Stacja 1", TwoHoursAgo, "PM10", 10})),

            Result = call({get_moving_mean, {1,1}, Date, "PM10"}),
            ?assert(is_float(Result)),
            ?assert(Result > 20.0 andalso Result < 30.0)
        end}.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
get_moving_mean_fail_test() ->
    {setup,
        fun setup/0,
        fun cleanup/1,
        fun(_) ->
            ?assertEqual(ok, call(create_monitor)),
            ?assertEqual(ok, call({add_station, "Stacja 1", {1,1}})),

            Date = {2023, 3, 27},
            ?assertMatch({error, _}, call({get_moving_mean, {1,1}, Date, "PM10"})),

            ?assertEqual(ok, call({add_value, "Stacja 1", {{2023,3,27},{11,16,10}}, "PM10", 30})),
            ?assertMatch({error, _}, call({get_moving_mean, {2,2}, Date, "PM10"})),
            ?assertMatch({error, _}, call({get_moving_mean, {1,1}, {2023, 3, 28}, "PM10"}))
        end}.

% Helper function to subtract hours from datetime
subtract_hours({{Year, Month, Day}, {Hour, Min, Sec}}, Hours) ->
    Seconds = calendar:datetime_to_gregorian_seconds({{Year, Month, Day}, {Hour, Min, Sec}}),
    calendar:gregorian_seconds_to_datetime(Seconds - Hours * 3600).