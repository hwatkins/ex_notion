defmodule ExNotion.Databases do
  @moduledoc """
  Notion Databases API.
  """

  alias ExNotion.Client
  alias ExNotion.Database
  alias ExNotion.Error

  @spec get(Client.t(), String.t()) :: {:ok, Database.t()} | {:error, Error.t()}
  def get(%Client{} = client, database_id) when is_binary(database_id) do
    case Client.get(client, "/v1/databases/#{database_id}") do
      {:ok, body} -> {:ok, Database.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec query(Client.t(), String.t(), map() | keyword()) :: {:ok, map()} | {:error, Error.t()}
  def query(%Client{} = client, database_id, opts \\ %{}) when is_binary(database_id) do
    case Client.post(client, "/v1/databases/#{database_id}/query", normalize_payload(opts)) do
      {:ok, %{} = body} -> {:ok, body}
      {:ok, body} -> {:ok, %{results: body}}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec create(Client.t(), map() | keyword()) :: {:ok, Database.t()} | {:error, Error.t()}
  def create(%Client{} = client, params) do
    case Client.post(client, "/v1/databases", normalize_payload(params)) do
      {:ok, body} -> {:ok, Database.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec update(Client.t(), String.t(), map() | keyword()) ::
          {:ok, Database.t()} | {:error, Error.t()}
  def update(%Client{} = client, database_id, params) when is_binary(database_id) do
    case Client.patch(client, "/v1/databases/#{database_id}", normalize_payload(params)) do
      {:ok, body} -> {:ok, Database.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp normalize_payload(payload) when is_map(payload), do: payload
  defp normalize_payload(payload) when is_list(payload), do: Enum.into(payload, %{})
  defp normalize_payload(nil), do: %{}
  defp normalize_payload(payload), do: payload
end
