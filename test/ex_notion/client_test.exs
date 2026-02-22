defmodule ExNotion.ClientTest do
  use ExUnit.Case, async: true

  alias ExNotion.Client
  alias ExNotion.Error

  describe "new/2" do
    test "builds a client with defaults" do
      client = Client.new("ntn_secret_abc")

      assert client.token == "ntn_secret_abc"
      assert client.version == "2022-06-28"
      assert client.base_url == "https://api.notion.com"
    end

    test "allows overriding version and base url" do
      client =
        Client.new("ntn_secret_abc",
          version: "2022-06-28",
          base_url: "https://notion.test"
        )

      assert client.version == "2022-06-28"
      assert client.base_url == "https://notion.test"
    end
  end

  describe "get/3" do
    test "returns ok tuple on successful response and sends required headers" do
      caller = self()

      adapter = fn request ->
        send(caller, {:request, request})
        {request, Req.Response.json(%{ok: true})}
      end

      client =
        Client.new("ntn_secret_abc",
          req_options: [adapter: adapter, retry: false],
          base_url: "https://api.notion.test"
        )

      assert {:ok, %{"ok" => true}} = Client.get(client, "/v1/users/me")

      assert_receive {:request, request}
      assert request.method == :get
      assert URI.to_string(request.url) == "https://api.notion.test/v1/users/me"
      assert request.headers["authorization"] == ["Bearer ntn_secret_abc"]
      assert request.headers["notion-version"] == ["2022-06-28"]
      assert request.headers["content-type"] == ["application/json"]
    end

    test "returns structured error for notion api failures" do
      adapter = fn request ->
        response = %Req.Response{
          status: 429,
          headers: %{"retry-after" => ["2"]},
          body: %{"code" => "rate_limited", "message" => "Rate limit reached."}
        }

        {request, response}
      end

      client =
        Client.new("ntn_secret_abc",
          req_options: [adapter: adapter, retry: false],
          base_url: "https://api.notion.test"
        )

      assert {:error,
              %Error{
                status: 429,
                code: "rate_limited",
                message: "Rate limit reached.",
                retry_after: 2
              }} = Client.get(client, "/v1/users/me")
    end

    test "wraps transport failures" do
      adapter = fn request ->
        {request, %Req.TransportError{reason: :timeout}}
      end

      client =
        Client.new("ntn_secret_abc",
          req_options: [adapter: adapter, retry: false],
          base_url: "https://api.notion.test"
        )

      assert {:error, %Error{code: "transport_error", status: nil}} =
               Client.get(client, "/v1/users/me")
    end
  end
end
