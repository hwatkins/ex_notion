defmodule ExNotion.User do
  @moduledoc """
  Notion user object.
  """

  @type t :: %__MODULE__{
          object: String.t() | nil,
          id: String.t() | nil,
          name: String.t() | nil,
          avatar_url: String.t() | nil,
          type: String.t() | nil,
          person: map() | nil,
          bot: map() | nil
        }

  defstruct [:object, :id, :name, :avatar_url, :type, :person, :bot]

  @spec from_map(map()) :: t()
  def from_map(map) when is_map(map) do
    %__MODULE__{
      object: fetch(map, :object),
      id: fetch(map, :id),
      name: fetch(map, :name),
      avatar_url: fetch(map, :avatar_url),
      type: fetch(map, :type),
      person: fetch(map, :person),
      bot: fetch(map, :bot)
    }
  end

  defp fetch(map, key) when is_atom(key) do
    string_key = Atom.to_string(key)

    if Map.has_key?(map, string_key) do
      Map.get(map, string_key)
    else
      Map.get(map, key)
    end
  end
end
