defmodule ExNotion.Page do
  @moduledoc """
  Notion page object.
  """

  @type t :: %__MODULE__{
          object: String.t() | nil,
          id: String.t() | nil,
          created_time: String.t() | nil,
          last_edited_time: String.t() | nil,
          created_by: map() | nil,
          last_edited_by: map() | nil,
          cover: map() | nil,
          icon: map() | nil,
          parent: map() | nil,
          archived: boolean() | nil,
          in_trash: boolean() | nil,
          properties: map() | nil,
          url: String.t() | nil,
          public_url: String.t() | nil
        }

  defstruct [
    :object,
    :id,
    :created_time,
    :last_edited_time,
    :created_by,
    :last_edited_by,
    :cover,
    :icon,
    :parent,
    :archived,
    :in_trash,
    :properties,
    :url,
    :public_url
  ]

  @spec from_map(map()) :: t()
  def from_map(map) when is_map(map) do
    %__MODULE__{
      object: fetch(map, :object),
      id: fetch(map, :id),
      created_time: fetch(map, :created_time),
      last_edited_time: fetch(map, :last_edited_time),
      created_by: fetch(map, :created_by),
      last_edited_by: fetch(map, :last_edited_by),
      cover: fetch(map, :cover),
      icon: fetch(map, :icon),
      parent: fetch(map, :parent),
      archived: fetch(map, :archived),
      in_trash: fetch(map, :in_trash),
      properties: fetch(map, :properties),
      url: fetch(map, :url),
      public_url: fetch(map, :public_url)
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
