defmodule ExNotion.CommentsTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Comment
  alias ExNotion.Comments
  alias ExNotion.Error

  describe "list/2" do
    test "returns paginated comment structs" do
      adapter = fn request ->
        query = URI.decode_query(request.url.query || "")

        response =
          case Map.get(query, "start_cursor") do
            nil ->
              Req.Response.json(%{
                results: [
                  %{object: "comment", id: "c-1", rich_text: [], parent: %{type: "page_id"}}
                ],
                has_more: true,
                next_cursor: "cursor-2"
              })

            "cursor-2" ->
              Req.Response.json(%{
                results: [
                  %{object: "comment", id: "c-2", rich_text: [], parent: %{type: "page_id"}}
                ],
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

      assert {:ok, [%Comment{id: "c-1"}, %Comment{id: "c-2"}]} =
               Comments.list(client, %{block_id: "block-1"})
    end

    test "bubbles errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 400,
          headers: %{},
          body: %{"code" => "validation_error", "message" => "Invalid request."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 400, code: "validation_error"}} =
               Comments.list(client, %{block_id: "block-1"})
    end
  end

  describe "create/2" do
    test "creates and returns a comment struct" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})

        response =
          Req.Response.json(%{
            object: "comment",
            id: "c-new",
            rich_text: [%{plain_text: "hello"}],
            parent: %{page_id: "page-1", type: "page_id"}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      params = %{
        parent: %{page_id: "page-1"},
        rich_text: [%{type: "text", text: %{content: "hello"}}]
      }

      assert {:ok, %Comment{id: "c-new"}} = Comments.create(client, params)

      assert_receive {:request, request}
      assert request.method == :post
      assert URI.to_string(request.url) == "https://api.notion.test/v1/comments"
      assert decode_body(request.body)["parent"] == %{"page_id" => "page-1"}
    end
  end

  defp decode_body(body) when is_binary(body), do: Jason.decode!(body)
  defp decode_body(body) when is_list(body), do: body |> IO.iodata_to_binary() |> Jason.decode!()
  defp decode_body(body), do: body
end
