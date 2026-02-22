defmodule ExNotion.BlockBuilderTest do
  use ExUnit.Case, async: true

  alias ExNotion.BlockBuilder

  describe "text blocks" do
    test "builds paragraph and heading blocks" do
      paragraph = BlockBuilder.paragraph("Hello world")
      heading = BlockBuilder.heading_1("Title")

      assert paragraph.object == "block"
      assert paragraph.type == "paragraph"

      assert get_in(paragraph, [:paragraph, :rich_text, Access.at(0), :text, :content]) ==
               "Hello world"

      assert heading.object == "block"
      assert heading.type == "heading_1"
      assert get_in(heading, [:heading_1, :rich_text, Access.at(0), :text, :content]) == "Title"
    end

    test "builds todo, bullet, and code blocks" do
      todo = BlockBuilder.to_do("Ship it", checked: true)
      bullet = BlockBuilder.bulleted_list_item("Point")
      code = BlockBuilder.code("IO.puts(\"hello\")", language: "elixir")

      assert todo.type == "to_do"
      assert todo.to_do.checked
      assert get_in(todo, [:to_do, :rich_text, Access.at(0), :text, :content]) == "Ship it"

      assert bullet.type == "bulleted_list_item"

      assert get_in(bullet, [:bulleted_list_item, :rich_text, Access.at(0), :text, :content]) ==
               "Point"

      assert code.type == "code"
      assert code.code.language == "elixir"

      assert get_in(code, [:code, :rich_text, Access.at(0), :text, :content]) ==
               "IO.puts(\"hello\")"
    end
  end

  describe "utility blocks" do
    test "builds divider and callout blocks" do
      divider = BlockBuilder.divider()
      callout = BlockBuilder.callout("!", "Important")

      assert divider == %{
               object: "block",
               type: "divider",
               divider: %{}
             }

      assert callout.type == "callout"
      assert callout.callout.icon == %{type: "emoji", emoji: "!"}
      assert get_in(callout, [:callout, :rich_text, Access.at(0), :text, :content]) == "Important"
    end
  end
end
