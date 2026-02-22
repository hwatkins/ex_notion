defmodule ExNotion.PaginationTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Pagination

  describe "all_pages/4" do
    test "returns results from a single page response" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            results: [%{"id" => "u1"}, %{"id" => "u2"}],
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

      assert {:ok, [%{"id" => "u1"}, %{"id" => "u2"}]} =
               Pagination.all_pages(client, :get, "/v1/users", %{})
    end

    test "follows next_cursor across multiple pages" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})

        query = URI.decode_query(request.url.query || "")

        response =
          case Map.get(query, "start_cursor") do
            nil ->
              Req.Response.json(%{
                results: [%{"id" => "u1"}],
                has_more: true,
                next_cursor: "cursor-2"
              })

            "cursor-2" ->
              Req.Response.json(%{
                results: [%{"id" => "u2"}],
                has_more: false,
                next_cursor: nil
              })
          end

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, [%{"id" => "u1"}, %{"id" => "u2"}]} =
               Pagination.all_pages(client, :get, "/v1/users", %{page_size: 100})

      assert_receive {:request, first_request}
      assert URI.decode_query(first_request.url.query || "") == %{"page_size" => "100"}

      assert_receive {:request, second_request}

      assert URI.decode_query(second_request.url.query || "") == %{
               "page_size" => "100",
               "start_cursor" => "cursor-2"
             }
    end

    test "returns the first error encountered while fetching a later page" do
      adapter = fn request ->
        query = URI.decode_query(request.url.query || "")

        response =
          case Map.get(query, "start_cursor") do
            nil ->
              Req.Response.json(%{
                results: [%{"id" => "u1"}],
                has_more: true,
                next_cursor: "cursor-2"
              })

            "cursor-2" ->
              %Req.Response{
                status: 500,
                headers: %{},
                body: %{"code" => "internal_server_error", "message" => "Something failed."}
              }
          end

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error,
              %Error{status: 500, code: "internal_server_error", message: "Something failed."}} =
               Pagination.all_pages(client, :get, "/v1/users", %{})
    end
  end
end
