defmodule ExNotion.Pagination do
  @moduledoc """
  Cursor-based pagination helper for Notion list endpoints.
  """

  alias ExNotion.Client
  alias ExNotion.Error

  @type method :: :get | :post | :patch | :delete
  @type params :: map() | keyword()

  @spec all_pages(Client.t(), method(), String.t(), params()) ::
          {:ok, [term()]} | {:error, Error.t()}
  def all_pages(%Client{} = client, method, path, params \\ %{})
      when method in [:get, :post, :patch, :delete] do
    do_all_pages(client, method, path, normalize_params(params), nil, [])
  end

  defp do_all_pages(client, method, path, params, cursor, pages) do
    payload = with_cursor(params, cursor)

    case request(client, method, path, payload) do
      {:ok, body} ->
        results = extract_results(body)
        has_more = extract_has_more(body)
        next_cursor = extract_next_cursor(body)
        pages = [results | pages]

        if has_more and not is_nil(next_cursor) do
          do_all_pages(client, method, path, params, next_cursor, pages)
        else
          {:ok, pages |> Enum.reverse() |> List.flatten()}
        end

      {:error, %Error{} = error} ->
        {:error, error}
    end
  end

  defp request(client, :get, path, payload), do: Client.get(client, path, payload)
  defp request(client, :post, path, payload), do: Client.post(client, path, payload)
  defp request(client, :patch, path, payload), do: Client.patch(client, path, payload)
  defp request(client, :delete, path, payload), do: Client.delete(client, path, payload)

  defp normalize_params(nil), do: %{}
  defp normalize_params(params), do: params

  defp with_cursor(params, nil), do: params

  defp with_cursor(params, cursor) when is_list(params) do
    Keyword.put(params, :start_cursor, cursor)
  end

  defp with_cursor(params, cursor) when is_map(params) do
    key = if Map.has_key?(params, "start_cursor"), do: "start_cursor", else: :start_cursor
    Map.put(params, key, cursor)
  end

  defp extract_results(%{"results" => results}) when is_list(results), do: results
  defp extract_results(%{results: results}) when is_list(results), do: results
  defp extract_results(_body), do: []

  defp extract_has_more(%{"has_more" => has_more}) when is_boolean(has_more), do: has_more
  defp extract_has_more(%{has_more: has_more}) when is_boolean(has_more), do: has_more
  defp extract_has_more(_body), do: false

  defp extract_next_cursor(%{"next_cursor" => cursor}), do: cursor
  defp extract_next_cursor(%{next_cursor: cursor}), do: cursor
  defp extract_next_cursor(_body), do: nil
end
