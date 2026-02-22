defmodule ExNotion.BlocksTest do
  use ExUnit.Case, async: true

  alias ExNotion.Block
  alias ExNotion.Blocks
  alias ExNotion.Client
  alias ExNotion.Error

  describe "get/2" do
    test "returns a block struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{
            object: "block",
            id: "block-1",
            type: "paragraph",
            has_children: false,
            paragraph: %{rich_text: []}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Block{id: "block-1", type: "paragraph", has_children: false}} =
               Blocks.get(client, "block-1")
    end
  end

  describe "children/3" do
    test "returns all paginated children blocks" do
      adapter = fn request ->
        query = URI.decode_query(request.url.query || "")

        response =
          case Map.get(query, "start_cursor") do
            nil ->
              Req.Response.json(%{
                results: [
                  %{object: "block", id: "child-1", type: "paragraph", has_children: false}
                ],
                has_more: true,
                next_cursor: "cursor-2"
              })

            "cursor-2" ->
              Req.Response.json(%{
                results: [%{object: "block", id: "child-2", type: "to_do", has_children: false}],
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

      assert {:ok, [%Block{id: "child-1"}, %Block{id: "child-2"}]} =
               Blocks.children(client, "block-parent", %{page_size: 100})
    end

    test "bubbles pagination errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 403,
          headers: %{},
          body: %{"code" => "restricted_resource", "message" => "Access denied."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 403, code: "restricted_resource"}} =
               Blocks.children(client, "block-parent")
    end
  end

  describe "append/4" do
    test "appends children and returns appended blocks" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})

        response =
          Req.Response.json(%{
            object: "list",
            results: [%{object: "block", id: "child-new", type: "paragraph", has_children: false}],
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

      children = [%{object: "block", type: "paragraph", paragraph: %{rich_text: []}}]

      assert {:ok, [%Block{id: "child-new", type: "paragraph"}]} =
               Blocks.append(client, "block-parent", children)

      assert_receive {:request, request}
      assert request.method == :patch

      assert URI.to_string(request.url) ==
               "https://api.notion.test/v1/blocks/block-parent/children"

      assert decode_body(request.body) == %{
               "children" => [
                 %{
                   "object" => "block",
                   "paragraph" => %{"rich_text" => []},
                   "type" => "paragraph"
                 }
               ]
             }
    end
  end

  describe "update/3" do
    test "updates and returns a block struct" do
      adapter = fn request ->
        response =
          Req.Response.json(%{object: "block", id: "block-1", type: "to_do", has_children: false})

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Block{id: "block-1", type: "to_do"}} =
               Blocks.update(client, "block-1", %{to_do: %{checked: true}})
    end
  end

  describe "delete/2" do
    test "deletes and returns archived block" do
      adapter = fn request ->
        response =
          Req.Response.json(%{object: "block", id: "block-1", archived: true, type: "paragraph"})

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %Block{id: "block-1", archived: true}} = Blocks.delete(client, "block-1")
    end
  end

  defp decode_body(body) when is_binary(body), do: Jason.decode!(body)
  defp decode_body(body) when is_list(body), do: body |> IO.iodata_to_binary() |> Jason.decode!()
  defp decode_body(body), do: body
end
