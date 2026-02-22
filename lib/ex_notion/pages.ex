defmodule ExNotion.Pages do
  @moduledoc """
  Notion Pages API.
  """

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Page

  @spec get(Client.t(), String.t()) :: {:ok, Page.t()} | {:error, Error.t()}
  def get(%Client{} = client, page_id) when is_binary(page_id) do
    case Client.get(client, "/v1/pages/#{page_id}") do
      {:ok, body} -> {:ok, Page.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec create(Client.t(), map() | keyword()) :: {:ok, Page.t()} | {:error, Error.t()}
  def create(%Client{} = client, params) do
    case Client.post(client, "/v1/pages", normalize_payload(params)) do
      {:ok, body} -> {:ok, Page.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec update(Client.t(), String.t(), map() | keyword()) :: {:ok, Page.t()} | {:error, Error.t()}
  def update(%Client{} = client, page_id, params) when is_binary(page_id) do
    case Client.patch(client, "/v1/pages/#{page_id}", normalize_payload(params)) do
      {:ok, body} -> {:ok, Page.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec archive(Client.t(), String.t()) :: {:ok, Page.t()} | {:error, Error.t()}
  def archive(%Client{} = client, page_id) when is_binary(page_id) do
    update(client, page_id, %{archived: true})
  end

  @spec get_property(Client.t(), String.t(), String.t(), map() | keyword()) ::
          {:ok, map()} | {:error, Error.t()}
  def get_property(%Client{} = client, page_id, property_id, params \\ %{})
      when is_binary(page_id) and is_binary(property_id) do
    Client.get(client, "/v1/pages/#{page_id}/properties/#{property_id}", params)
  end

  defp normalize_payload(payload) when is_map(payload), do: payload
  defp normalize_payload(payload) when is_list(payload), do: Enum.into(payload, %{})
  defp normalize_payload(nil), do: %{}
  defp normalize_payload(payload), do: payload
end
