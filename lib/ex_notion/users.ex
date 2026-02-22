defmodule ExNotion.Users do
  @moduledoc """
  Notion Users API.
  """

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Pagination
  alias ExNotion.User

  @spec me(Client.t()) :: {:ok, User.t()} | {:error, Error.t()}
  def me(%Client{} = client) do
    case Client.get(client, "/v1/users/me") do
      {:ok, body} -> {:ok, User.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec get(Client.t(), String.t()) :: {:ok, User.t()} | {:error, Error.t()}
  def get(%Client{} = client, user_id) when is_binary(user_id) do
    case Client.get(client, "/v1/users/#{user_id}") do
      {:ok, body} -> {:ok, User.from_map(body)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  @spec list(Client.t(), map() | keyword()) :: {:ok, [User.t()]} | {:error, Error.t()}
  def list(%Client{} = client, params \\ %{}) do
    case Pagination.all_pages(client, :get, "/v1/users", params) do
      {:ok, users} -> {:ok, Enum.map(users, &User.from_map/1)}
      {:error, %Error{} = error} -> {:error, error}
    end
  end
end
