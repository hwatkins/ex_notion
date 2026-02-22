defmodule ExNotion.Block do
  @moduledoc """
  Notion block object.
  """

  @type t :: %__MODULE__{
          object: String.t() | nil,
          id: String.t() | nil,
          parent: map() | nil,
          type: String.t() | nil,
          has_children: boolean() | nil,
          archived: boolean() | nil,
          in_trash: boolean() | nil,
          created_time: String.t() | nil,
          last_edited_time: String.t() | nil,
          created_by: map() | nil,
          last_edited_by: map() | nil,
          data: map() | nil
        }

  defstruct [
    :object,
    :id,
    :parent,
    :type,
    :has_children,
    :archived,
    :in_trash,
    :created_time,
    :last_edited_time,
    :created_by,
    :last_edited_by,
    :data
  ]

  @spec from_map(map()) :: t()
  def from_map(map) when is_map(map) do
    type = fetch(map, :type)

    %__MODULE__{
      object: fetch(map, :object),
      id: fetch(map, :id),
      parent: fetch(map, :parent),
      type: type,
      has_children: fetch(map, :has_children),
      archived: fetch(map, :archived),
      in_trash: fetch(map, :in_trash),
      created_time: fetch(map, :created_time),
      last_edited_time: fetch(map, :last_edited_time),
      created_by: fetch(map, :created_by),
      last_edited_by: fetch(map, :last_edited_by),
      data: fetch_type_data(map, type)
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

  defp fetch_type_data(map, type) when is_binary(type) do
    if Map.has_key?(map, type) do
      Map.get(map, type)
    else
      Map.get(map, fetch_existing_atom(map, type))
    end
  end

  defp fetch_type_data(_map, _type), do: nil

  defp fetch_existing_atom(map, key) do
    case to_existing_atom(key) do
      nil -> nil
      atom -> if(Map.has_key?(map, atom), do: atom, else: nil)
    end
  end

  defp to_existing_atom(key) do
    String.to_existing_atom(key)
  rescue
    ArgumentError -> nil
  end
end
