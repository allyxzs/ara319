defmodule Ara319.Expr do
  @moduledoc """
  Avaliador de expressões da ARA 319.

  Gramática (descida recursiva, como a matemática manda):

      expr  := termo (('+' | '-') termo)*
      termo := fator (('*' | '/' | '%') fator)*
      fator := base ('^' fator)?          # potência associativa à direita
      base  := número | variável | função '(' expr ')' | '(' expr ')' | '-' base

  Funções: sin cos tan asin acos atan sinh cosh tanh log ln sqrt abs exp.
  Constantes: pi, e. Variável: x (só com `eval_at/3`).

  Retorna `{:ok, valor}` ou `{:error, mensagem_em_português}`.
  """

  @functions %{
    "sin" => &:math.sin/1,
    "cos" => &:math.cos/1,
    "tan" => &:math.tan/1,
    "asin" => &:math.asin/1,
    "acos" => &:math.acos/1,
    "atan" => &:math.atan/1,
    "sinh" => &:math.sinh/1,
    "cosh" => &:math.cosh/1,
    "tanh" => &:math.tanh/1,
    "log" => &:math.log10/1,
    "ln" => &:math.log/1,
    "sqrt" => &:math.sqrt/1,
    "abs" => &abs/1,
    "exp" => &:math.exp/1
  }

  @doc "Avalia uma expressão sem variável, ex.: `eval(\"2*(3+4)^2\")`."
  def eval(expr), do: eval_at(expr, 0.0, false)

  @doc "Avalia uma expressão com x valendo `x`, ex.: `eval_at(\"x^2-4\", 3)`."
  def eval_at(expr, x, has_x \\ true)
  def eval_at(expr, x, has_x) when is_binary(expr) do
    with {:ok, tokens} <- tokenize(expr),
         {:ok, value, []} <- parse_expr(tokens, x, has_x) do
      {:ok, value}
    else
      {:ok, _value, [tok | _]} -> {:error, "símbolo inesperado depois da expressão: #{show(tok)}"}
      {:error, _} = err -> err
    end
  end

  # ------------------------------------------------------------------
  # Tokenização
  # ------------------------------------------------------------------

  defp tokenize(str) do
    tokens =
      Regex.scan(~r/\d+\.?\d*|\.\d+|[A-Za-z]+|[+\-*\/\^%(),=]/, str)
      |> List.flatten()
      |> Enum.map(fn
        "+" -> {:op, "+"}
        "-" -> {:op, "-"}
        "*" -> {:op, "*"}
        "/" -> {:op, "/"}
        "%" -> {:op, "%"}
        "^" -> {:op, "^"}
        "(" -> {:lparen}
        ")" -> {:rparen}
        "," -> {:comma}
        "=" -> {:op, "="}
        tok ->
          case Float.parse(tok) do
            {num, ""} -> {:num, num}
            :error -> {:ident, String.downcase(tok)}
          end
      end)

    {:ok, tokens}
  end

  defp show({:num, n}), do: "#{n}"
  defp show({:ident, s}), do: s
  defp show({:op, s}), do: s
  defp show({:lparen}), do: "("
  defp show({:rparen}), do: ")"
  defp show({:comma}), do: ","

  # ------------------------------------------------------------------
  # Parser — cada função consome tokens e devolve {:ok, valor, resto}
  # ------------------------------------------------------------------

  defp parse_expr(tokens, x, has_x) do
    with {:ok, value, rest} <- parse_term(tokens, x, has_x) do
      parse_expr_rest(value, rest, x, has_x)
    end
  end

  defp parse_expr_rest(acc, [{:op, "+"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_term(rest, x, has_x),
         do: parse_expr_rest(acc + v, rest2, x, has_x)
  end

  defp parse_expr_rest(acc, [{:op, "-"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_term(rest, x, has_x),
         do: parse_expr_rest(acc - v, rest2, x, has_x)
  end

  defp parse_expr_rest(acc, rest, _x, _has_x), do: {:ok, acc, rest}

  defp parse_term(tokens, x, has_x) do
    with {:ok, value, rest} <- parse_factor(tokens, x, has_x) do
      parse_term_rest(value, rest, x, has_x)
    end
  end

  defp parse_term_rest(acc, [{:op, "*"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_factor(rest, x, has_x),
         do: parse_term_rest(acc * v, rest2, x, has_x)
  end

  defp parse_term_rest(acc, [{:op, "/"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_factor(rest, x, has_x) do
      if v == 0.0 do
        {:error, "divisão por zero"}
      else
        parse_term_rest(acc / v, rest2, x, has_x)
      end
    end
  end

  defp parse_term_rest(acc, [{:op, "%"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_factor(rest, x, has_x),
         do: parse_term_rest(:math.fmod(acc, v), rest2, x, has_x)
  end

  defp parse_term_rest(acc, rest, _x, _has_x), do: {:ok, acc, rest}

  defp parse_factor(tokens, x, has_x) do
    with {:ok, base, rest} <- parse_base(tokens, x, has_x) do
      case rest do
        [{:op, "^"} | rest2] ->
          with {:ok, exp, rest3} <- parse_factor(rest2, x, has_x),
               do: {:ok, :math.pow(base, exp), rest3}

        _ ->
          {:ok, base, rest}
      end
    end
  end

  defp parse_base([{:op, "-"} | rest], x, has_x) do
    with {:ok, v, rest2} <- parse_base(rest, x, has_x), do: {:ok, -v, rest2}
  end

  defp parse_base([{:op, "+"} | rest], x, has_x), do: parse_base(rest, x, has_x)

  defp parse_base([{:lparen} | rest], x, has_x) do
    with {:ok, v, [{:rparen} | rest2]} <- parse_expr(rest, x, has_x) do
      {:ok, v, rest2}
    else
      {:ok, _v, _} -> {:error, "esperava ')'"}
      err -> err
    end
  end

  defp parse_base([{:num, n} | rest], _x, _has_x), do: {:ok, n, rest}

  defp parse_base([{:ident, "pi"} | rest], _x, _has_x), do: {:ok, :math.pi(), rest}
  defp parse_base([{:ident, "e"} | rest], _x, _has_x), do: {:ok, :math.exp(1), rest}

  defp parse_base([{:ident, "x"} | rest], x, true), do: {:ok, x, rest}
  defp parse_base([{:ident, "x"} | _], _x, false),
    do: {:error, "a variável x não tem valor nesta expressão"}

  defp parse_base([{:ident, name} | [{:lparen} | rest]], x, has_x) do
    case Map.fetch(@functions, name) do
      {:ok, fun} ->
        with {:ok, v, [{:rparen} | rest2]} <- parse_expr(rest, x, has_x) do
          {:ok, fun.(v), rest2}
        else
          {:ok, _v, _} -> {:error, "esperava ')' após argumento de #{name}"}
          err -> err
        end

      :error ->
        {:error, "função ou constante desconhecida: #{name}"}
    end
  end

  defp parse_base([{:ident, name} | _], _x, _has_x),
    do: {:error, "função ou constante desconhecida: #{name}"}

  defp parse_base([], _x, _has_x), do: {:error, "expressão vazia"}
  defp parse_base([tok | _], _x, _has_x), do: {:error, "símbolo inesperado: #{show(tok)}"}
end
