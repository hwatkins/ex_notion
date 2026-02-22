defmodule ExNotion.Comments do
  @moduledoc """
  Notion Comments API.
  """

  alias ExNotion.Client
  alias ExNotion.Comment
  alias ExNotion.Error
  alias ExNotion.Pagination

  @spec list(Client.t(), map() | keyword()) :: {:ok, [Comment.t()]} | {:error, Error.t()}
  def list(%Client{} = client, params \\ %{}) do
    case Pagination.all_pages(client, :get, "/v1/comments", params) do
      {:ok, comments} -> {:ok, Enum.map(comments, &Comment.from_map/1)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec create(Client.t(), map() | keyword()) :: {:ok, Comment.t()} | {:error, Error.t()}
  def create(%Client{} = client, params) do
    case Client.post(client, "/v1/comments", normalize_payload(params)) do
      {:ok, body} -> {:ok, Comment.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp normalize_payload(payload) when is_map(payload), do: payload
  defp normalize_payload(payload) when is_list(payload), do: Enum.into(payload, %{})
  defp normalize_payload(nil), do: %{}
  defp normalize_payload(payload), do: payload
end
