defmodule ExNotion.DatabasesTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Database
  alias ExNotion.Databases
  alias ExNotion.Error

  describe "get/2" do
    test "returns a database struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "database",
            id: "db-1",
            title: [%{plain_text: "Tasks"}],
            properties: %{Status: %{type: "status"}},
            url: "https://notion.so/db-1"
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Database{id: "db-1", object: "database", url: "https://notion.so/db-1"}} =
               Databases.get(client, "db-1")
    end
  end

  describe "query/3" do
    test "posts query options and returns raw list response" do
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

      opts = %{
        filter: %{property: "Status", status: %{equals: "Done"}},
        sorts: [%{property: "Created", direction: "descending"}],
        page_size: 10
      }

      assert {:ok, %{"object" => "list", "results" => [%{"id" => "page-1", "object" => "page"}]}} =
               Databases.query(client, "db-1", opts)

      assert_receive {:request, request}
      assert request.method == :post
      assert URI.to_string(request.url) == "https://api.notion.test/v1/databases/db-1/query"

      assert decode_body(request.body) == %{
               "filter" => %{"property" => "Status", "status" => %{"equals" => "Done"}},
               "page_size" => 10,
               "sorts" => [%{"direction" => "descending", "property" => "Created"}]
             }
    end
  end

  describe "create/2" do
    test "creates and returns a database struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "database",
            id: "db-new",
            title: [%{plain_text: "Backlog"}],
            properties: %{Name: %{type: "title"}}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      params = %{
        parent: %{type: "page_id", page_id: "page-1"},
        title: [%{type: "text", text: %{content: "Backlog"}}],
        properties: %{Name: %{title: %{}}}
      }

      assert {:ok, %Database{id: "db-new"}} = Databases.create(client, params)
    end
  end

  describe "update/3" do
    test "updates and returns a database struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "database",
            id: "db-1",
            title: [%{plain_text: "Updated Tasks"}],
            properties: %{Status: %{type: "status"}}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      params = %{title: [%{type: "text", text: %{content: "Updated Tasks"}}]}

      assert {:ok, %Database{id: "db-1"}} = Databases.update(client, "db-1", params)
    end

    test "bubbles client errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 404,
          headers: %{},
          body: %{"code" => "object_not_found", "message" => "Could not find database."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 404, code: "object_not_found"}} =
               Databases.update(client, "missing", %{title: []})
    end
  end

  defp decode_body(body) when is_binary(body), do: Jason.decode!(body)
  defp decode_body(body) when is_list(body), do: body |> IO.iodata_to_binary() |> Jason.decode!()
  defp decode_body(body), do: body
end
