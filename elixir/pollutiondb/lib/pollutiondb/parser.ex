defmodule Pollutiondb.Parser do


  def readStationsFromFile(readPartial \\ false) do
    data = readDataFromFile(readPartial)

    # Dodaj stacje
    stations_results =
      identifyStations(data)
      |> Enum.map(fn {{lon, lat}, index} ->
        Pollutiondb.Station.add("Station " <> Integer.to_string(index + 1), lon, lat)
      end)

    readings_results =
      parseReadings(data)
      |> Enum.map(fn reading ->
        Pollutiondb.Repo.insert(reading)
      end)

    {stations_results, readings_results}
  end

  defp identifyStations(data) do
    data
    |> Enum.map(fn {_datetime, {lon, lat}, _value, _type} -> {lon, lat} end)
    |> Enum.uniq()
    |> Enum.with_index()
  end

  defp parseReadings(data) do
    data
    |> Enum.map(fn {datetime_tuple, {lon, lat}, value, type} ->
      datetime = tuple_to_datetime(datetime_tuple)
      %Pollutiondb.Reading{
        datetime: datetime,
        type: type,
        value: value,
        station: Pollutiondb.Station.find_by_location(lon, lat) |> List.first()
      }
    end)
    end
  defp parseReadings(data) do
    data
    |> Enum.map(fn {datetime, {lon, lat}, value, type} ->
      %Pollutiondb.Reading{
        datetime: datetime,
        type: type,
        value: value,
        station: Pollutiondb.Station.find_by_location(lon, lat) |> List.first()
      }
    end)
  end

  defp tuple_to_datetime({{year, month, day}, {hour, min, sec, _ms}}) do
    {:ok, naive} = NaiveDateTime.new(year, month, day, hour, min, sec)
    DateTime.from_naive!(naive, "Etc/UTC")
  end

  defp parseLine(line) do
    parsed = Parse.parseline(line)
    {
      parsed.datetime,
      parsed.cords,
      parsed.value,
      parsed.type
    }
  end

  defp readDataFromFile(false) do
    readDataFromPath("C:\\Users\\Dell\\Desktop\\pollution_50k.csv\\AirlyData-ALL-50k.csv")
  end

  defp readDataFromPath(path) do
    path
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(&parseLine/1)
  end
end
