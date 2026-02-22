defmodule ExNotionTest do
  use ExUnit.Case

  test "new_client/2 delegates to ExNotion.Client.new/2" do
    client = ExNotion.new_client("ntn_secret_abc")

    assert client.token == "ntn_secret_abc"
    assert client.version == "2022-06-28"
  end
end
