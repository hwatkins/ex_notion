defmodule ExNotion.BlockBuilder do
  @moduledoc """
  Helpers for building common Notion block payloads.
  """

  alias ExNotion.RichText

  @spec paragraph(String.t() | map() | [map()]) :: map()
  def paragraph(content) do
    %{
      object: "block",
      type: "paragraph",
      paragraph: %{rich_text: rich_text(content)}
    }
  end

  @spec heading_1(String.t() | map() | [map()]) :: map()
  def heading_1(content) do
    %{
      object: "block",
      type: "heading_1",
      heading_1: %{rich_text: rich_text(content)}
    }
  end

  @spec bulleted_list_item(String.t() | map() | [map()]) :: map()
  def bulleted_list_item(content) do
    %{
      object: "block",
      type: "bulleted_list_item",
      bulleted_list_item: %{rich_text: rich_text(content)}
    }
  end

  @spec to_do(String.t() | map() | [map()], keyword()) :: map()
  def to_do(content, opts \\ []) do
    %{
      object: "block",
      type: "to_do",
      to_do: %{
        rich_text: rich_text(content),
        checked: Keyword.get(opts, :checked, false)
      }
    }
  end

  @spec code(String.t() | map() | [map()], keyword()) :: map()
  def code(content, opts \\ []) do
    %{
      object: "block",
      type: "code",
      code: %{
        rich_text: rich_text(content),
        language: Keyword.get(opts, :language, "plain text")
      }
    }
  end

  @spec divider() :: map()
  def divider do
    %{
      object: "block",
      type: "divider",
      divider: %{}
    }
  end

  @spec callout(String.t() | map(), String.t() | map() | [map()]) :: map()
  def callout(icon, content) do
    %{
      object: "block",
      type: "callout",
      callout: %{
        rich_text: rich_text(content),
        icon: icon(icon)
      }
    }
  end

  defp rich_text(content) when is_binary(content), do: [RichText.text(content)]
  defp rich_text(content) when is_map(content), do: [content]
  defp rich_text(content) when is_list(content), do: content

  defp icon(%{} = icon), do: icon
  defp icon(emoji) when is_binary(emoji), do: %{type: "emoji", emoji: emoji}
end
