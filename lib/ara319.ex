defmodule Ara319 do
  @moduledoc """
  ARA 319 — agente matemática em Elixir.

  O número 319 é um **número feliz**: some os quadrados dos dígitos,
  repita, e você sempre chega em 1:

      319 → 3² + 1² + 9² = 91 → 82 → 68 → 100 → 1 ✨

  Ele também é `11 × 29` — dois primos que, juntos, fazem algo maior.
  É exatamente assim que Elixir funciona: peças pequenas e imutáveis,
  combinadas por pipes, virando algo maior que a soma das partes.

  A agente entende português e resolve matemática de verdade:

      iex> Ara319.Agent.handle("2*(3+4)^2")
      {"🧮 2*(3+4)^2 = 98", :ok}

      iex> Ara319.Agent.handle("resolver 2x+3=7")
      {"✅ 2x+3=7  →  x = 2", :ok}

  Para conversar no terminal, compile e rode:

      mix escript.build
      ./ara319
  """

  @doc "Versão da ARA 319."
  def version, do: "0.1.0"
end
