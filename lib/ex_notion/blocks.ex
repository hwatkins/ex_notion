defmodule ExNotion.Blocks do
  @moduledoc """
  Notion Blocks API.
  """

  alias ExNotion.Block
  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Pagination

  @spec get(Client.t(), String.t()) :: {:ok, Block.t()} | {:error, Error.t()}
  def get(%Client{} = client, block_id) when is_binary(block_id) do
    case Client.get(client, "/v1/blocks/#{block_id}") do
      {:ok, body} -> {:ok, Block.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec children(Client.t(), String.t(), map() | keyword()) ::
          {:ok, [Block.t()]} | {:error, Error.t()}
  def children(%Client{} = client, block_id, params \\ %{}) when is_binary(block_id) do
    case Pagination.all_pages(client, :get, "/v1/blocks/#{block_id}/children", params) do
      {:ok, blocks} -> {:ok, Enum.map(blocks, &Block.from_map/1)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec append(Client.t(), String.t(), [map()], map() | keyword()) ::
          {:ok, [Block.t()]} | {:error, Error.t()}
  def append(%Client{} = client, block_id, children, opts \\ %{})
      when is_binary(block_id) and is_list(children) do
    payload =
      opts
      |> normalize_payload()
      |> Map.put(:children, children)

    case Client.patch(client, "/v1/blocks/#{block_id}/children", payload) do
      {:ok, body} -> {:ok, extract_results(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec update(Client.t(), String.t(), map() | keyword()) ::
          {:ok, Block.t()} | {:error, Error.t()}
  def update(%Client{} = client, block_id, params) when is_binary(block_id) do
    case Client.patch(client, "/v1/blocks/#{block_id}", normalize_payload(params)) do
      {:ok, body} -> {:ok, Block.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec delete(Client.t(), String.t()) :: {:ok, Block.t()} | {:error, Error.t()}
  def delete(%Client{} = client, block_id) when is_binary(block_id) do
    case Client.delete(client, "/v1/blocks/#{block_id}") do
      {:ok, body} -> {:ok, Block.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  defp extract_results(%{"results" => results}) when is_list(results),
    do: Enum.map(results, &Block.from_map/1)

  defp extract_results(%{results: results}) when is_list(results),
    do: Enum.map(results, &Block.from_map/1)

  defp extract_results(_), do: []

  defp normalize_payload(payload) when is_map(payload), do: payload
  defp normalize_payload(payload) when is_list(payload), do: Enum.into(payload, %{})
  defp normalize_payload(nil), do: %{}
  defp normalize_payload(payload), do: payload
end
