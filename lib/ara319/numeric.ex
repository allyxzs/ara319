defmodule Ara319.Numeric do
  @moduledoc """
  Cálculo numérico da ARA 319: derivada, integral, Newton e equações.

  Tudo em cima de funções anônimas `fn x -> ... end`, do jeito funcional:
  uma expressão vira função, a função vira derivada, a derivada vira raiz.
  """

  @doc "Derivada numérica f'(x) por diferença central."
  def derivative(fun, x) do
    h = 1.0e-5
    {:ok, (fun.(x + h) - fun.(x - h)) / (2 * h)}
  rescue
    e -> {:error, "não consegui avaliar a função perto de x=#{fmt(x)}: #{inspect(e)}"}
  end

  @doc "Integral definida de a até b pela regra de Simpson (n = 1000)."
  def integral(fun, a, b) do
    n = 1000
    h = (b - a) / n

    sum =
      Enum.reduce(0..n, 0.0, fn i, acc ->
        coef = if i == 0 or i == n, do: 1, else: (if rem(i, 2) == 1, do: 4, else: 2)
        acc + coef * fun.(a + i * h)
      end)

    {:ok, sum * h / 3}
  rescue
    e -> {:error, "não consegui avaliar a função no intervalo: #{inspect(e)}"}
  end

  @doc "Raiz de f(x) = 0 por Newton-Raphson a partir de x0."
  def newton(fun, x0) do
    newton_step(fun, x0, 100)
  end

  defp newton_step(_fun, _x, 0), do: {:error, "não convergiu em 100 iterações"}

  defp newton_step(fun, x, left) do
    fx = fun.(x)

    cond do
      abs(fx) < 1.0e-12 ->
        {:ok, x}

      true ->
        case derivative(fun, x) do
          {:ok, d} when abs(d) < 1.0e-12 ->
            {:error, "derivada quase zero em x=#{fmt(x)} — tente outro chute inicial"}

          {:ok, d} ->
            newton_step(fun, x - fx / d, left - 1)

          {:error, _} = err ->
            err
        end
    end
  end

  @doc """
  Resolve "esquerda=direita" para x, ex.: `solve("2x+3=7")` → `{:ok, 2.0}`.

  Aceita multiplicação implícita (`2x` vira `2*x`) e tenta dois chutes
  iniciais (1 e -1) para encontrar raízes dos dois lados.
  """
  def solve(equation, guess \\ 1.0) do
    clean = equation |> String.replace(" ", "") |> insert_implicit_mult()

    {left, right} =
      case String.split(clean, "=", parts: 2) do
        [l, r] -> {l, r}
        [l] -> {l, "0"}
      end

    # f(x) = esquerda - direita; a raiz de f é a solução.
    fun = fn x ->
      {:ok, a} = Ara319.Expr.eval_at(left, x)
      {:ok, b} = Ara319.Expr.eval_at(right, x)
      a - b
    end

    try do
      newton(fun, guess)
    rescue
      _ -> {:error, "não consegui avaliar a equação perto do chute inicial"}
    end
  end

  @doc "Resolve tentando os chutes 1 e -1; devolve a primeira raiz encontrada."
  def solve_any(equation) do
    case solve(equation, 1.0) do
      {:ok, _} = ok -> ok
      {:error, _} -> solve(equation, -1.0)
    end
  end

  # "2x" -> "2*x", "3(x+1)" -> "3*(x+1)", ")(" -> ")*(", "x(" -> "x*("
  defp insert_implicit_mult(str) do
    str
    |> String.replace(~r/(\d)(x|\()/, "\\1*\\2")
    |> String.replace(~r/(\))(x|\()/, "\\1*\\2")
    |> String.replace(~r/(x)(\()/, "\\1*\\2")
  end

  @doc false
  def fmt(v), do: Ara319.Agent.fmt(v)
end
