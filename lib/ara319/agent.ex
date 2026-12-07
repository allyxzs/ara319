defmodule Ara319.Agent do
  @moduledoc """
  A conversa da ARA 319: comandos em português, respostas em português.

  `handle/1` recebe uma linha e devolve `{resposta, :ok | :exit}`.
  Qualquer linha que não seja um comando é tentada como expressão.
  """

  alias Ara319.{Expr, Matrix, Numeric, Stats}

  @doc "Formata um número sem zeros à toa (até 12 dígitos significativos)."
  def fmt(v) when is_float(v) do
    if v == 0.0 do
      "0"
    else
      s = :io_lib.format("~.12g", [v]) |> to_string() |> String.trim()

      case String.split(s, "e") do
        [mant, exp] -> trim_float(mant) <> "e" <> exp
        [_] -> trim_float(s)
      end
    end
  end

  defp trim_float(s) do
    if String.contains?(s, ".") do
      s |> String.trim_trailing("0") |> String.trim_trailing(".")
    else
      s
    end
  end

  def fmt(v), do: "#{v}"

  @doc "Interpreta uma linha. Devolve `{resposta, :ok}` ou `{resposta, :exit}`."
  def handle(line) do
    line = String.trim(line)

    cond do
      line == "" -> {"", :ok}
      line in ["ajuda", "help", "?"] -> {help_text(), :ok}
      line in ["sair", "exit", "quit"] -> {goodbye(), :exit}
      line == "sobre" -> {about(), :ok}
      String.starts_with?(line, "resolver ") -> solve(String.slice(line, 9..-1//1))
      String.starts_with?(line, "resolva ") -> solve(String.slice(line, 8..-1//1))
      String.starts_with?(line, "derivada ") -> derivative(String.slice(line, 9..-1//1))
      String.starts_with?(line, "integral ") -> integral(String.slice(line, 9..-1//1))
      String.starts_with?(line, "matriz ") -> matrix(String.slice(line, 7..-1//1))
      String.starts_with?(line, "sistema ") -> system(String.slice(line, 8..-1//1))
      String.starts_with?(line, "media ") -> numbers(String.slice(line, 6..-1//1), :mean)
      String.starts_with?(line, "média ") -> numbers(String.slice(line, 6..-1//1), :mean)
      String.starts_with?(line, "mediana ") -> numbers(String.slice(line, 8..-1//1), :median)
      String.starts_with?(line, "moda ") -> numbers(String.slice(line, 5..-1//1), :mode)
      String.starts_with?(line, "desvio ") -> numbers(String.slice(line, 7..-1//1), :stddev)
      String.starts_with?(line, "variancia ") -> numbers(String.slice(line, 10..-1//1), :variance)
      String.starts_with?(line, "variância ") -> numbers(String.slice(line, 10..-1//1), :variance)
      String.starts_with?(line, "primos ") -> primes(String.slice(line, 7..-1//1))
      String.starts_with?(line, "primo ") -> prime?(String.slice(line, 6..-1//1))
      String.starts_with?(line, "fibonacci ") -> fib(String.slice(line, 10..-1//1))
      String.starts_with?(line, "fib ") -> fib(String.slice(line, 4..-1//1))
      String.starts_with?(line, "fatorial ") -> factorial(String.slice(line, 9..-1//1))
      String.starts_with?(line, "mdc ") -> gcd_lcm(String.slice(line, 4..-1//1), :gcd)
      String.starts_with?(line, "mmc ") -> gcd_lcm(String.slice(line, 4..-1//1), :lcm)
      String.starts_with?(line, "feliz ") -> happy(String.slice(line, 6..-1//1))
      true -> expression(line)
    end
  end

  # ------------------------------------------------------------------
  # Comandos
  # ------------------------------------------------------------------

  defp solve(eq) do
    case Numeric.solve_any(eq) do
      {:ok, x} -> {"✅ #{eq}  →  x = #{fmt(x)}", :ok}
      {:error, msg} -> {"❌ Não consegui resolver: #{msg}", :ok}
    end
  end

  defp derivative(arg) do
    case String.split(arg, " em ", parts: 2) do
      [expr, point] ->
        with {x, ""} <- Float.parse(String.trim(point)),
             {:ok, d} <- Numeric.derivative(fn v -> eval_or_raise(expr, v) end, x) do
          {"📈 d/dx(#{expr}) em x = #{fmt(x)}  →  #{fmt(d)}", :ok}
        else
          _ -> {"❌ Use: derivada <expressão em x> em <ponto> — ex.: derivada x^2 em 3", :ok}
        end

      _ ->
        {"❌ Use: derivada <expressão em x> em <ponto> — ex.: derivada x^2 em 3", :ok}
    end
  end

  defp integral(arg) do
    case Regex.run(~r/^(.+?) de (.+?) ate (.+)$/, arg) do
      [_, expr, a_s, b_s] ->
        with {a, ""} <- Float.parse(String.trim(a_s)),
             {b, ""} <- Float.parse(String.trim(b_s)),
             {:ok, area} <- Numeric.integral(fn v -> eval_or_raise(expr, v) end, a, b) do
          {"📊 ∫(#{expr}) de #{fmt(a)} até #{fmt(b)}  →  #{fmt(area)}", :ok}
        else
          _ -> {"❌ Use: integral <expressão em x> de <a> ate <b> — ex.: integral x^2 de 0 ate 3", :ok}
        end

      _ ->
        {"❌ Use: integral <expressão em x> de <a> ate <b> — ex.: integral x^2 de 0 ate 3", :ok}
    end
  end

  defp matrix(arg) do
    cond do
      String.starts_with?(arg, "det ") ->
        with {:ok, m} <- Matrix.parse(String.slice(arg, 4..-1//1)),
             {:ok, d} <- Matrix.det(m) do
          {"🔢 det =\n#{Matrix.format(m)}\n→ #{fmt(d)}", :ok}
        else
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      String.starts_with?(arg, "inv ") ->
        with {:ok, m} <- Matrix.parse(String.slice(arg, 4..-1//1)),
             {:ok, inv} <- Matrix.inverse(m) do
          {"🔢 inversa =\n#{Matrix.format(inv)}", :ok}
        else
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      String.starts_with?(arg, "transp ") ->
        with {:ok, m} <- Matrix.parse(String.slice(arg, 7..-1//1)) do
          {"🔢 transposta =\n#{Matrix.format(Matrix.transpose(m))}", :ok}
        else
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      String.contains?(arg, "+") or String.contains?(arg, "*") ->
        op = if String.contains?(arg, "+"), do: "+", else: "*"
        [left, right] = String.split(arg, op, parts: 2)

        with {:ok, a} <- Matrix.parse(String.trim(left)),
             {:ok, b} <- Matrix.parse(String.trim(right)),
             {:ok, r} <-
               (if op == "+", do: Matrix.add(a, b), else: Matrix.mul(a, b)) do
          {"#{if op == "+", do: "➕ soma", else: "✖️ produto"} =\n#{Matrix.format(r)}", :ok}
        else
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      true ->
        {"❌ Use: matriz det|inv|transp [[...]] ou matriz [[...]] +|* [[...]]", :ok}
    end
  end

  defp system(arg) do
    case String.split(arg, "=", parts: 2) do
      [left, right] ->
        with {:ok, a} <- Matrix.parse(String.trim(left)),
             {:ok, b} <- parse_vector(right),
             {:ok, xs} <- Matrix.solve(a, b) do
          lines =
            xs
            |> Enum.with_index(1)
            |> Enum.map_join("\n", fn {v, i} -> "   x#{i} = #{fmt(v)}" end)

          {"✅ Solução do sistema:\n#{lines}", :ok}
        else
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      _ ->
        {"❌ Use: sistema [[2,1],[1,3]] = [5,10]", :ok}
    end
  end

  defp parse_vector(text) do
    clean = text |> String.replace(["[", "]", " "], "") |> String.trim()

    nums =
      clean
      |> String.split(",")
      |> Enum.map(fn s ->
        case Float.parse(s) do
          {v, ""} -> v
          _ -> :error
        end
      end)

    if Enum.any?(nums, &(&1 == :error)) do
      {:error, "vetor b inválido"}
    else
      {:ok, nums}
    end
  end

  defp numbers(arg, kind) do
    case parse_floats(arg) do
      {:ok, []} ->
        {"❌ Informe números separados por espaço — ex.: media 2 4 4 5 7 9", :ok}

      {:ok, xs} ->
        result =
          case kind do
            :mean -> Stats.mean(xs)
            :median -> Stats.median(xs)
            :mode -> Stats.mode(xs)
            :stddev -> Stats.stddev(xs)
            :variance -> Stats.variance(xs)
          end

        case result do
          {:ok, v} when is_list(v) ->
            {"📉 moda = [#{Enum.map_join(v, ", ", &fmt/1)}]", :ok}

          {:ok, v} ->
            label =
              %{mean: "média", median: "mediana", stddev: "desvio padrão", variance: "variância"}[kind]

            {"📉 #{label} = #{fmt(v)}", :ok}

          {:error, msg} ->
            {"❌ #{msg}", :ok}
        end

      {:error, _} ->
        {"❌ Informe números separados por espaço — ex.: media 2 4 4 5 7 9", :ok}
    end
  end

  defp parse_floats(arg) do
    parts = String.split(arg, ~r/\s+/, trim: true)

    Enum.reduce_while(parts, {:ok, []}, fn s, {:ok, acc} ->
      case Float.parse(s) do
        {v, ""} -> {:cont, {:ok, acc ++ [v]}}
        _ -> {:halt, {:error, s}}
      end
    end)
  end

  defp primes(arg) do
    case Integer.parse(String.trim(arg)) do
      {n, ""} when n >= 2 and n <= 100_000 ->
        list = Stats.primes_up_to(n)
        {"🔍 primos até #{n}: [#{Enum.join(list, " ")}]", :ok}

      _ ->
        {"❌ Use: primos <n> — ex.: primos 50", :ok}
    end
  end

  defp prime?(arg) do
    case Integer.parse(String.trim(arg)) do
      {n, ""} -> {if(Stats.prime?(n), do: "✅ #{n} é primo!", else: "❌ #{n} não é primo."), :ok}
      _ -> {"❌ Use: primo <n> — ex.: primo 97", :ok}
    end
  end

  defp fib(arg) do
    case Integer.parse(String.trim(arg)) do
      {n, ""} ->
        case Stats.fib(n) do
          {:ok, f} -> {"🌀 Fibonacci(#{n}) = #{f}", :ok}
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      _ ->
        {"❌ Use: fib <n> — ex.: fib 10", :ok}
    end
  end

  defp factorial(arg) do
    case Integer.parse(String.trim(arg)) do
      {n, ""} ->
        case Stats.factorial(n) do
          {:ok, f} -> {"❗ #{n}! = #{f}", :ok}
          {:error, msg} -> {"❌ #{msg}", :ok}
        end

      _ ->
        {"❌ Use: fatorial <n> — ex.: fatorial 5", :ok}
    end
  end

  defp gcd_lcm(arg, kind) do
    case String.split(arg, ~r/\s+/, trim: true) do
      [a_s, b_s] ->
        with {a, ""} <- Integer.parse(a_s),
             {b, ""} <- Integer.parse(b_s) do
          if kind == :gcd do
            {"🔢 mdc(#{a}, #{b}) = #{Stats.gcd(a, b)}", :ok}
          else
            {"🔢 mmc(#{a}, #{b}) = #{Stats.lcm(a, b)}", :ok}
          end
        else
          _ -> {"❌ Use: #{kind} <a> <b> — ex.: #{kind} 48 18", :ok}
        end

      _ ->
        {"❌ Use: #{kind} <a> <b> — ex.: #{kind} 48 18", :ok}
    end
  end

  defp happy(arg) do
    case Integer.parse(String.trim(arg)) do
      {n, ""} when n > 0 ->
        if Stats.happy?(n) do
          {"😊 #{n} é um número feliz! Somando os quadrados dos dígitos, sempre chega em 1.", :ok}
        else
          {"😐 #{n} não é um número feliz — os dígitos entram em loop sem chegar em 1.", :ok}
        end

      _ ->
        {"❌ Use: feliz <n> — ex.: feliz 319", :ok}
    end
  end

  defp expression(line) do
    case Expr.eval(line) do
      {:ok, v} -> {"🧮 #{line} = #{fmt(v)}", :ok}
      {:error, _} -> {"🤔 Não entendi. Tente uma expressão como \"2*(3+4)^2\" ou digite \"ajuda\".", :ok}
    end
  end

  # Avalia a expressão em x, levantando erro se falhar (para derivada/integral).
  defp eval_or_raise(expr, x) do
    case Expr.eval_at(expr, x) do
      {:ok, v} -> v
      {:error, msg} -> raise ArgumentError, message: msg
    end
  end

  # ------------------------------------------------------------------
  # Textos
  # ------------------------------------------------------------------

  defp help_text do
    """
    📖 O que a ARA 319 sabe fazer:

      🧮 Expressões:   2*(3+4)^2 · sin(pi/2) · sqrt(144) · log(1000)
                       funções: sin cos tan asin acos atan sinh cosh tanh
                                log ln sqrt abs exp · constantes pi e
      🧩 Equações:     resolver 2x+3=7 · resolver x^2-4=0
      📈 Derivada:     derivada x^2 em 3
      📊 Integral:     integral x^2 de 0 ate 3
      🔢 Matrizes:     matriz det [[1,2],[3,4]]
                       matriz inv [[1,2],[3,4]]
                       matriz transp [[1,2],[3,4]]
                       matriz soma [[1,2],[3,4]] + [[5,6],[7,8]]
                       matriz mult [[1,2],[3,4]] * [[5,6],[7,8]]
      🧮 Sistema:      sistema [[2,1],[1,3]] = [5,10]
      📉 Estatística:  media 2 4 4 5 7 9 · mediana 1 2 3 4 · moda 1 2 2 3
                       desvio 2 4 4 4 5 5 7 9 · variancia 2 4 4 4 5 5 7 9
      🔍 Números:      primos 50 · primo 97 · fib 10 · fatorial 5
                       mdc 48 18 · mmc 4 6 · feliz 319

      🚪 sair — encerra a conversa
    """
  end

  defp about do
    """
    🤖 ARA 319 — agente matemática em Elixir.
    Eu calculo expressões, resolvo equações, derivo, integro, opero matrizes,
    faço estatística e brinco com teoria dos números — e sei dizer se um
    número é feliz. Digite "ajuda" para ver tudo.
    """
  end

  defp goodbye do
    "👋 Até mais! A ARA 319 fica por aqui — quando precisar de matemática, é só chamar. E lembre-se: 319 é um número feliz. 😊"
  end
end
