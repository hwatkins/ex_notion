defmodule ExNotion.UsersTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Error
  alias ExNotion.User
  alias ExNotion.Users

  describe "me/1" do
    test "returns the authenticated user struct" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})

        response =
          Req.Response.json(%{
            object: "user",
            id: "user-1",
            name: "Ada",
            avatar_url: "https://example.com/ada.png",
            type: "person",
            person: %{email: "ada@example.com"}
          })

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok,
              %User{
                id: "user-1",
                name: "Ada",
                avatar_url: "https://example.com/ada.png",
                type: "person",
                person: %{"email" => "ada@example.com"}
              }} = Users.me(client)

      assert_receive {:request, request}
      assert URI.to_string(request.url) == "https://api.notion.test/v1/users/me"
    end
  end

  describe "get/2" do
    test "returns a user by id" do
      adapter = fn request ->
        response =
          Req.Response.json(%{object: "user", id: "user-2", name: "Grace", type: "person"})

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:ok, %User{id: "user-2", name: "Grace"}} = Users.get(client, "user-2")
    end
  end

  describe "list/2" do
    test "returns all users from cursor pagination" do
      adapter = fn request ->
        query = URI.decode_query(request.url.query || "")

        response =
          case Map.get(query, "start_cursor") do
            nil ->
              Req.Response.json(%{
                results: [%{object: "user", id: "user-1", name: "Ada", type: "person"}],
                has_more: true,
                next_cursor: "cursor-2"
              })

            "cursor-2" ->
              Req.Response.json(%{
                results: [%{object: "user", id: "user-2", name: "Grace", type: "person"}],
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

      assert {:ok, [%User{id: "user-1"}, %User{id: "user-2"}]} = Users.list(client)
    end

    test "bubbles pagination errors" do
      adapter = fn request ->
        response = %Req.Response{
          status: 500,
          headers: %{},
          body: %{"code" => "internal_server_error", "message" => "Something failed."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          base_url: "https://api.notion.test",
          req_options: [adapter: adapter, retry: false]
        )

      assert {:error, %Error{status: 500, code: "internal_server_error"}} = Users.list(client)
    end
  end
end
