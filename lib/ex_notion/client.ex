defmodule ExNotion.Client do
  @moduledoc """
  Core HTTP client for Notion REST API requests.
  """

  alias ExNotion.Error

  @default_base_url "https://api.notion.com"
  @default_version "2022-06-28"

  @type t :: %__MODULE__{
          token: String.t(),
          version: String.t(),
          base_url: String.t(),
          req_options: keyword()
        }

  defstruct [:token, :version, :base_url, req_options: []]

  @spec new(String.t(), keyword()) :: t()
  def new(token, opts \\ []) when is_binary(token) and is_list(opts) do
    %__MODULE__{
      token: token,
      version: Keyword.get(opts, :version, @default_version),
      base_url: Keyword.get(opts, :base_url, @default_base_url),
      req_options: Keyword.get(opts, :req_options, [])
    }
  end

  @spec get(t(), String.t(), map() | keyword()) :: {:ok, term()} | {:error, Error.t()}
  def get(%__MODULE__{} = client, path, params \\ %{}) do
    request(client, :get, path, params)
  end

  @spec post(t(), String.t(), map() | keyword()) :: {:ok, term()} | {:error, Error.t()}
  def post(%__MODULE__{} = client, path, body \\ %{}) do
    request(client, :post, path, body)
  end

  @spec patch(t(), String.t(), map() | keyword()) :: {:ok, term()} | {:error, Error.t()}
  def patch(%__MODULE__{} = client, path, body \\ %{}) do
    request(client, :patch, path, body)
  end

  @spec delete(t(), String.t(), map() | keyword()) :: {:ok, term()} | {:error, Error.t()}
  def delete(%__MODULE__{} = client, path, params \\ %{}) do
    request(client, :delete, path, params)
  end

  defp request(%__MODULE__{} = client, method, path, payload) do
    request_options =
      [
        method: method,
        url: build_url(client.base_url, path),
        headers: headers(client)
      ]
      |> maybe_put_payload(method, payload)
      |> Keyword.merge(client.req_options)

    case Req.request(request_options) do
      {:ok, %Req.Response{status: status} = response} when status in 200..299 ->
        {:ok, normalize_body(response.body)}

      {:ok, %Req.Response{} = response} ->
        {:error, Error.from_response(response)}

      {:error, reason} ->
        {:error, Error.transport(reason)}
    end
  end

  defp maybe_put_payload(options, method, payload) when method in [:get, :delete] do
    if payload in [%{}, []] do
      options
    else
      Keyword.put(options, :params, payload)
    end
  end

  defp maybe_put_payload(options, _method, payload) do
    Keyword.put(options, :json, payload || %{})
  end

  defp headers(%__MODULE__{} = client) do
    [
      {"authorization", "Bearer #{client.token}"},
      {"notion-version", client.version},
      {"content-type", "application/json"}
    ]
  end

  defp build_url(base_url, path) do
    %URI{path: base_path} = URI.parse(base_url)
    merged_path = Path.join(base_path || "/", path)

    base_url
    |> URI.parse()
    |> Map.put(:path, merged_path)
    |> URI.to_string()
  end

  defp normalize_body(nil), do: %{}
  defp normalize_body(body), do: body
end
