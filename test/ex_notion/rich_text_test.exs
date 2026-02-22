defmodule ExNotion.RichTextTest do
  use ExUnit.Case, async: true

  alias ExNotion.RichText

  describe "text/2" do
    test "builds a plain rich text object" do
      result = RichText.text("Hello")

      assert result == %{
               type: "text",
               text: %{content: "Hello"},
               annotations: %{
                 bold: false,
                 italic: false,
                 strikethrough: false,
                 underline: false,
                 code: false,
                 color: "default"
               }
             }
    end

    test "supports annotations and links" do
      result =
        RichText.text("Important",
          bold: true,
          italic: true,
          color: "red",
          link: "https://example.com"
        )

      assert result.type == "text"
      assert result.text == %{content: "Important", link: %{url: "https://example.com"}}
      assert result.annotations.bold
      assert result.annotations.italic
      assert result.annotations.color == "red"
    end
  end

  describe "mention helpers" do
    test "builds a page mention" do
      assert RichText.mention_page("page-1") == %{
               type: "mention",
               mention: %{page: %{id: "page-1"}},
               annotations: %{
                 bold: false,
                 italic: false,
                 strikethrough: false,
                 underline: false,
                 code: false,
                 color: "default"
               }
             }
    end

    test "builds a user mention" do
      assert RichText.mention_user("user-1") == %{
               type: "mention",
               mention: %{user: %{id: "user-1"}},
               annotations: %{
                 bold: false,
                 italic: false,
                 strikethrough: false,
                 underline: false,
                 code: false,
                 color: "default"
               }
             }
    end

    test "builds a date mention" do
      assert RichText.mention_date("2025-03-01") == %{
               type: "mention",
               mention: %{date: %{start: "2025-03-01"}},
               annotations: %{
                 bold: false,
                 italic: false,
                 strikethrough: false,
                 underline: false,
                 code: false,
                 color: "default"
               }
             }
    end
  end
end
