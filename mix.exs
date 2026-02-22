defmodule ExNotion.MixProject do
  use Mix.Project

  def project do
    [
      app: :ex_notion,
      version: "0.1.0",
      elixir: "~> 1.18",
      description: description(),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      preferred_cli_env: preferred_cli_env(),
      dialyzer: dialyzer(),
      package: package(),
      source_url: "https://github.com/hwatkins/ex_notion",
      homepage_url: "https://github.com/hwatkins/ex_notion"
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:req, "~> 0.5"},
      {:jason, "~> 1.4"},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev], runtime: false}
    ]
  end

  defp aliases do
    [
      ci: ["format --check-formatted", "credo --strict", "test"],
      "ci.fast": ["format --check-formatted", "test"]
    ]
  end

  defp preferred_cli_env do
    [
      ci: :test,
      "ci.fast": :test
    ]
  end

  defp dialyzer do
    [
      ignore_warnings: ".dialyzer_ignore.exs",
      plt_file: {:no_warn, "priv/plts/project.plt"}
    ]
  end

  defp description do
    "Elixir client library for the Notion REST API."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/hwatkins/ex_notion"
      }
    ]
  end
end
