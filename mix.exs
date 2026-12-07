defmodule Ara319.MixProject do
  use Mix.Project

  def project do
    [
      app: :ara319,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: [],
      escript: [main_module: Ara319.CLI],
      description: "ARA 319 — agente matemática em Elixir. Expressões, equações, derivadas, integrais, matrizes e estatística, conversando em português.",
      package: [licenses: ["MIT"]]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end
end
