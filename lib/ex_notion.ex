defmodule ExNotion do
  @moduledoc """
  Elixir client for the Notion REST API.
  """

  alias ExNotion.Client

  @spec new_client(String.t(), keyword()) :: Client.t()
  def new_client(token, opts \\ []), do: Client.new(token, opts)
end
