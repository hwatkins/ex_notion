defmodule ExNotion.PagesTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.Page
  alias ExNotion.Pages

  describe "get/2" do
    test "returns a page struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "page",
            id: "page-1",
            archived: false,
            in_trash: false,
            url: "https://notion.so/page-1",
            properties: %{Name: %{type: "title"}}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Page{id: "page-1", object: "page", archived: false}} =
               Pages.get(client, "page-1")
    end
  end

  describe "create/2" do
    test "creates and returns a page struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "page",
            id: "page-new",
            archived: false,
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
        parent: %{database_id: "db-1"},
        properties: %{Name: %{title: [%{text: %{content: "New page"}}]}}
      }

      assert {:ok, %Page{id: "page-new"}} = Pages.create(client, params)
    end
  end

  describe "update/3" do
    test "updates and returns a page struct" do
      adapter = fn request ->
        response = Req.Response.json(%{object: "page", id: "page-1", archived: false})
        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Page{id: "page-1"}} = Pages.update(client, "page-1", %{archived: false})
    end
  end

  describe "archive/2" do
    test "patches archived true" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})
        response = Req.Response.json(%{object: "page", id: "page-1", archived: true})
        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Page{id: "page-1", archived: true}} = Pages.archive(client, "page-1")

      assert_receive {:request, request}
      assert request.method == :patch
      assert URI.to_string(request.url) == "https://api.notion.test/v1/pages/page-1"
      assert decode_body(request.body) == %{"archived" => true}
    end

    test "bubbles errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 404,
          headers: %{},
          body: %{"code" => "object_not_found", "message" => "Could not find page."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 404, code: "object_not_found"}} =
               Pages.archive(client, "missing")
    end
  end

  describe "get_property/3" do
    test "returns raw property payload" do
      adapter = fn request ->
        response =
          Req.Response.json(%{object: "list", results: [%{id: "prop-item-1"}], has_more: false})

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %{"object" => "list", "results" => [%{"id" => "prop-item-1"}]}} =
               Pages.get_property(client, "page-1", "title")
    end
  end

  defp decode_body(body) when is_binary(body), do: Jason.decode!(body)
  defp decode_body(body) when is_list(body), do: body |> IO.iodata_to_binary() |> Jason.decode!()
  defp decode_body(body), do: body
end
