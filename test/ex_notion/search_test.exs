defmodule ExNotion.SearchTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Search

  describe "query/2 and query/3" do
    test "searches with a text query" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})

        response =
          Req.Response.json(%{
            object: "list",
            results: [%{object: "page", id: "page-1"}],
            has_more: false,
            next_cursor: nil
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %{"object" => "list", "results" => [%{"id" => "page-1"}]}} =
               Search.query(client, "test term")

      assert_receive {:request, request}
      assert request.method == :post
      assert URI.to_string(request.url) == "https://api.notion.test/v1/search"
      assert decode_body(request.body) == %{"query" => "test term"}
    end

    test "merges query text and options" do
      adapter = fn request ->
        response =
          Req.Response.json(%{object: "list", results: [], has_more: false, next_cursor: nil})

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      opts = %{
        filter: %{property: "object", value: "page"},
        sort: %{timestamp: "last_edited_time", direction: "descending"}
      }

      assert {:ok, %{"results" => []}} = Search.query(client, "docs", opts)
    end

    test "bubbles errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 401,
          headers: %{},
          body: %{"code" => "unauthorized", "message" => "Unauthorized."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 401, code: "unauthorized"}} = Search.query(client, "docs")
    end
  end

  defp decode_body(body) when is_binary(body), do: Jason.decode!(body)
  defp decode_body(body) when is_list(body), do: body |> IO.iodata_to_binary() |> Jason.decode!()
  defp decode_body(body), do: body
end
