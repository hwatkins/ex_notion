defmodule ExNotion.Comment do
  @moduledoc """
  Notion comment object.
  """

  @type t :: %__MODULE__{
          object: String.t() | nil,
          id: String.t() | nil,
          parent: map() | nil,
          discussion_id: String.t() | nil,
          rich_text: list() | nil,
          created_time: String.t() | nil,
          last_edited_time: String.t() | nil,
          created_by: map() | nil
        }

  defstruct [
    :object,
    :id,
    :parent,
    :discussion_id,
    :rich_text,
    :created_time,
    :last_edited_time,
    :created_by
  ]

  @spec from_map(map()) :: t()
  def from_map(map) when is_map(map) do
    %__MODULE__{
      object: fetch(map, :object),
      id: fetch(map, :id),
      parent: fetch(map, :parent),
      discussion_id: fetch(map, :discussion_id),
      rich_text: fetch(map, :rich_text),
      created_time: fetch(map, :created_time),
      last_edited_time: fetch(map, :last_edited_time),
      created_by: fetch(map, :created_by)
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
