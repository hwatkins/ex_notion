defmodule ExNotion.Search do
  @moduledoc """
  Notion Search API.
  """

  alias ExNotion.Client
  alias ExNotion.Error

  @spec query(Client.t(), String.t()) :: {:ok, map()} | {:error, Error.t()}
  def query(%Client{} = client, text) when is_binary(text) do
    query(client, text, %{})
  end

  @spec query(Client.t(), map() | keyword()) :: {:ok, map()} | {:error, Error.t()}
  def query(%Client{} = client, payload), do: request(client, normalize_payload(payload))

  @spec query(Client.t(), String.t(), map() | keyword()) :: {:ok, map()} | {:error, Error.t()}
  def query(%Client{} = client, text, opts) when is_binary(text) do
    payload =
      opts
      |> normalize_payload()
      |> Map.put(:query, text)

    request(client, payload)
  end

  defp request(client, payload) do
    case Client.post(client, "/v1/search", payload) do
      {:ok, %{} = body} -> {:ok, body}
      {:ok, body} -> {:ok, %{results: body}}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp normalize_payload(payload) when is_map(payload), do: payload
  defp normalize_payload(payload) when is_list(payload), do: Enum.into(payload, %{})
  defp normalize_payload(nil), do: %{}
  defp normalize_payload(payload), do: payload
end
