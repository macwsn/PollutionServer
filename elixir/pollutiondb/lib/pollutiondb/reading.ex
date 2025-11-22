defmodule Pollutiondb.Reading do
  use Ecto.Schema
  require Ecto.Query

  schema "readings" do
    field :datetime, :utc_datetime
    field :type, :string
    field :value, :float

    belongs_to :station, Pollutiondb.Station
  end

  def get_all() do
    Pollutiondb.Repo.all(Pollutiondb.Reading)
    |> Pollutiondb.Repo.preload(:station)
  end

  def add(reading) do
    Pollutiondb.Repo.insert(reading)
  end
  def add_now(station, type, value) do
    add(%Pollutiondb.Reading{
      station: station, type: type, value: value,
      datetime: DateTime.utc_now |> DateTime.truncate(:second)
    })
  end

  def add(station, date, time, type, value) do
    with {:ok, naive_datetime} <- NaiveDateTime.new(date, time),
         {:ok, datetime} <- DateTime.from_naive(naive_datetime, "Etc/UTC") do
      add(%Pollutiondb.Reading{
        station: station,
        type: type,
        value: value,
        datetime: DateTime.truncate(datetime, :second)
      })
    else
      _error -> {:error, :invalid_datetime}
    end
  end

  @spec add(integer(), String.t(), {float(), float()}) :: {:ok, Station.t()} | {:error, term()}
  def add(id, name, {lat, lon}) do
    case Pollutiondb.Repo.get(Station, id) do
      nil ->
        %Pollutiondb.Station{id: id, name: name, lat: lat, lon: lon}
        |> Pollutiondb.Repo.insert()

      station ->
        {:ok, station}
    end
  end
  def findByDate(date) do
    minDateTime = DateTime.new!(date, ~T[00:00:00])
    maxDateTime = DateTime.add(minDateTime, 24*60*60, :second)
    Ecto.Query.from(
      r in Pollutiondb.Reading,
      where: ^minDateTime <= r.datetime,
      where: r.datetime <= ^maxDateTime
    )
    |> Pollutiondb.Repo.all
  end

end