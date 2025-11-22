defmodule Parse do
  def parseline(linestring) do
    [datetime, type, value, id, name, cords] = String.split(linestring, ";")

    %{
      name: name,
      value: String.to_float(value),
      type: type,
      cords: cords
             |> String.split(",")
             |> Enum.map(&String.to_float/1)
             |> List.to_tuple(),
      id: String.to_integer(id),
      datetime: {
        datetime
        |> String.slice(0..9)
        |> String.split("-")
        |> Enum.map(&String.to_integer/1)
        |> List.to_tuple(),
        datetime
        |> String.split("Z")
        |> hd()
        |> String.slice(11..24)
        |> String.replace(".", ":")
        |> String.split(":")
        |> Enum.map(&String.to_integer/1)
        |> List.to_tuple()
      }
    }
  end
end
