defmodule ExNotion.Database do
  @moduledoc """
  Notion database object.
  """

  @type t :: %__MODULE__{
          object: String.t() | nil,
          id: String.t() | nil,
          title: list() | nil,
          description: list() | nil,
          properties: map() | nil,
          parent: map() | nil,
          url: String.t() | nil,
          created_time: String.t() | nil,
          last_edited_time: String.t() | nil,
          created_by: map() | nil,
          last_edited_by: map() | nil,
          archived: boolean() | nil,
          in_trash: boolean() | nil,
          is_inline: boolean() | nil
        }

  defstruct [
    :object,
    :id,
    :title,
    :description,
    :properties,
    :parent,
    :url,
    :created_time,
    :last_edited_time,
    :created_by,
    :last_edited_by,
    :archived,
    :in_trash,
    :is_inline
  ]

  @spec from_map(map()) :: t()
  def from_map(map) when is_map(map) do
    %__MODULE__{
      object: fetch(map, :object),
      id: fetch(map, :id),
      title: fetch(map, :title),
      description: fetch(map, :description),
      properties: fetch(map, :properties),
      parent: fetch(map, :parent),
      url: fetch(map, :url),
      created_time: fetch(map, :created_time),
      last_edited_time: fetch(map, :last_edited_time),
      created_by: fetch(map, :created_by),
      last_edited_by: fetch(map, :last_edited_by),
      archived: fetch(map, :archived),
      in_trash: fetch(map, :in_trash),
      is_inline: fetch(map, :is_inline)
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
