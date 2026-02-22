defmodule ExNotion.RichText do
  @moduledoc """
  Helpers for building Notion rich text payloads.
  """

  @type annotations :: %{
          bold: boolean(),
          italic: boolean(),
          strikethrough: boolean(),
          underline: boolean(),
          code: boolean(),
          color: String.t()
        }

  @default_annotations %{
    bold: false,
    italic: false,
    strikethrough: false,
    underline: false,
    code: false,
    color: "default"
  }

  @spec text(String.t(), keyword()) :: map()
  def text(content, opts \\ []) when is_binary(content) and is_list(opts) do
    link = Keyword.get(opts, :link)

    %{
      type: "text",
      text: text_object(content, link),
      annotations: annotations(opts)
    }
  end

  @spec mention_page(String.t(), keyword()) :: map()
  def mention_page(page_id, opts \\ []) when is_binary(page_id) and is_list(opts) do
    mention(%{page: %{id: page_id}}, opts)
  end

  @spec mention_user(String.t(), keyword()) :: map()
  def mention_user(user_id, opts \\ []) when is_binary(user_id) and is_list(opts) do
    mention(%{user: %{id: user_id}}, opts)
  end

  @spec mention_date(String.t(), keyword()) :: map()
  def mention_date(start_date, opts \\ []) when is_binary(start_date) and is_list(opts) do
    mention(%{date: %{start: start_date}}, opts)
  end

  defp mention(data, opts) do
    %{
      type: "mention",
      mention: data,
      annotations: annotations(opts)
    }
  end

  defp text_object(content, nil), do: %{content: content}
  defp text_object(content, url) when is_binary(url), do: %{content: content, link: %{url: url}}

  defp annotations(opts) do
    Enum.reduce(@default_annotations, @default_annotations, fn {key, default}, acc ->
      Map.put(acc, key, Keyword.get(opts, key, default))
    end)
  end
end
