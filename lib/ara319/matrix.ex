defmodule Ara319.Matrix do
  @moduledoc """
  Matrizes da ARA 319: soma, produto, transposta, determinante,
  inversa (Gauss-Jordan) e sistemas lineares (Gauss).

  Matrizes são listas de listas de floats — imutáveis, como tudo
  em Elixir. Nada é modificado no lugar: cada passo devolve uma
  matriz nova.
  """

  @type t :: [[float()]]

  @doc "Constrói uma matriz a partir de texto \"[[1,2],[3,4]]\"."
  def parse(text) do
    clean = String.replace(text, " ", "")

    cond do
      not String.starts_with?(clean, "[[") or not String.ends_with?(clean, "]]") ->
        {:error, "matriz deve estar no formato [[1,2],[3,4]]"}

      true ->
        inner = clean |> String.slice(2..-3//1)

        rows =
          inner
          |> String.split("],[")
          |> Enum.map(fn row ->
            row |> String.split(",") |> Enum.map(&parse_number/1)
          end)

        if Enum.any?(rows, &(&1 == :error)) or
             Enum.any?(rows, fn r -> Enum.any?(r, &(&1 == :error)) end) do
          {:error, "valor inválido na matriz"}
        else
          cols = rows |> hd() |> length()

          if Enum.any?(rows, &(length(&1) != cols)) do
            {:error, "todas as linhas precisam ter o mesmo tamanho"}
          else
            {:ok, rows}
          end
        end
    end
  end

  defp parse_number(s) do
    case Float.parse(s) do
      {v, ""} -> v
      _ -> :error
    end
  end

  @doc "Soma duas matrizes de mesma dimensão."
  def add(a, b) do
    if dims(a) != dims(b) do
      {:error, "dimensões incompatíveis para soma: #{show_dims(a)} e #{show_dims(b)}"}
    else
      {:ok,
       Enum.zip_with(a, b, fn ra, rb -> Enum.zip_with(ra, rb, &(&1 + &2)) end)}
    end
  end

  @doc "Multiplica duas matrizes (colunas de A = linhas de B)."
  def mul(a, b) do
    {_ra, ca} = dims(a)
    {rb, _cb} = dims(b)

    if ca != rb do
      {:error, "não é possível multiplicar #{show_dims(a)} por #{show_dims(b)}"}
    else
      bt = transpose(b)

      {:ok,
       Enum.map(a, fn row ->
         Enum.map(bt, fn col ->
           Enum.zip_with(row, col, &(&1 * &2)) |> Enum.sum()
         end)
       end)}
    end
  end

  @doc "Transposta."
  def transpose(m) do
    m |> List.zip() |> Enum.map(&Tuple.to_list/1)
  end

  @doc "Determinante por eliminação de Gauss com pivoteamento parcial."
  def det(m) do
    {n, cols} = dims(m)

    if n != cols do
      {:error, "determinante exige matriz quadrada, recebi #{show_dims(m)}"}
    else
      case eliminate(m) do
        {:ok, upper, sign} ->
          diag = upper |> Enum.with_index() |> Enum.map(fn {row, i} -> Enum.at(row, i) end)
          {:ok, sign * Enum.product(diag)}

        {:error, _} = err ->
          err
      end
    end
  end

  @doc "Inversa por Gauss-Jordan sobre a matriz aumentada [A | I]."
  def inverse(m) do
    {n, cols} = dims(m)

    cond do
      n != cols ->
        {:error, "inversa exige matriz quadrada, recebi #{show_dims(m)}"}

      true ->
        identity = for i <- 0..(n - 1), do: for(j <- 0..(n - 1), do: if(i == j, do: 1.0, else: 0.0))
        aug = Enum.zip_with(m, identity, &(&1 ++ &2))

        case gauss_jordan(aug, n) do
          {:ok, reduced} -> {:ok, Enum.map(reduced, &Enum.drop(&1, n))}
          {:error, _} = err -> err
        end
    end
  end

  @doc "Resolve A·x = b. Devolve a lista-solução."
  def solve(a, b) do
    {n, cols} = dims(a)

    cond do
      n != cols ->
        {:error, "o sistema precisa de matriz quadrada, recebi #{show_dims(a)}"}

      length(b) != n ->
        {:error, "o vetor b precisa ter #{n} elementos"}

      true ->
        aug = Enum.zip_with(a, b, &(&1 ++ [&2]))

        case eliminate(aug) do
          {:ok, upper, _sign} -> {:ok, back_substitute(upper)}
          {:error, _} = err -> err
        end
    end
  end

  @doc "Imprime a matriz com 4 casas decimais."
  def format(m) do
    m
    |> Enum.map(fn row ->
      "[" <> Enum.map_join(row, "  ", &:io_lib.format("~8.4f", [&1]) |> to_string()) <> "]"
    end)
    |> Enum.join("\n")
  end

  # ------------------------------------------------------------------
  # Eliminação de Gauss (pivoteamento parcial) — devolve triangular
  # ------------------------------------------------------------------

  defp eliminate(m) do
    n = length(m)
    eliminate_step(m, 0, n, 1.0)
  end

  defp eliminate_step(m, col, n, sign) when col >= n, do: {:ok, m, sign}

  defp eliminate_step(m, col, n, sign) do
    pivot =
      (col..(n - 1))
      |> Enum.max_by(fn r -> abs(Enum.at(Enum.at(m, r), col)) end)

    pivot_val = m |> Enum.at(pivot) |> Enum.at(col)

    if abs(pivot_val) < 1.0e-12 do
      {:ok, m, 0.0}
    else
      {m, sign} =
        if pivot != col do
          {swap_rows(m, pivot, col), -sign}
        else
          {m, sign}
        end

      pivot_row = Enum.at(m, col)

      m =
        Enum.with_index(m)
        |> Enum.map(fn
          {row, i} when i <= col ->
            row

          {row, _i} ->
            f = Enum.at(row, col) / Enum.at(pivot_row, col)
            Enum.zip_with(row, pivot_row, fn a, b -> a - f * b end)
        end)

      eliminate_step(m, col + 1, n, sign)
    end
  end

  defp swap_rows(m, i, j) do
    ri = Enum.at(m, i)
    rj = Enum.at(m, j)
    m |> List.replace_at(i, rj) |> List.replace_at(j, ri)
  end

  defp back_substitute(upper) do
    n = length(upper)
    back_substitute(upper, n - 1, List.duplicate(0.0, n))
  end

  defp back_substitute(_upper, -1, xs), do: xs

  defp back_substitute(upper, i, xs) do
    row = Enum.at(upper, i)
    rhs = List.last(row)

    sum =
      (i + 1)..(length(upper) - 1)//1
      |> Enum.reduce(0.0, fn k, acc -> acc + Enum.at(row, k) * Enum.at(xs, k) end)

    x = (rhs - sum) / Enum.at(row, i)
    back_substitute(upper, i - 1, List.replace_at(xs, i, x))
  end

  # Gauss-Jordan: reduz a matriz aumentada até a identidade à esquerda.
  defp gauss_jordan(aug, n) do
    gauss_jordan_step(aug, 0, n)
  end

  defp gauss_jordan_step(aug, col, n) when col >= n, do: {:ok, aug}

  defp gauss_jordan_step(aug, col, n) do
    pivot =
      (col..(n - 1))
      |> Enum.max_by(fn r -> abs(Enum.at(Enum.at(aug, r), col)) end)

    pivot_val = aug |> Enum.at(pivot) |> Enum.at(col)

    if abs(pivot_val) < 1.0e-12 do
      {:error, "matriz singular — não possui inversa"}
    else
      aug = if pivot != col, do: swap_rows(aug, pivot, col), else: aug
      pivot_row = Enum.at(aug, col)
      d = Enum.at(pivot_row, col)
      pivot_row = Enum.map(pivot_row, &(&1 / d))
      aug = List.replace_at(aug, col, pivot_row)

      aug =
        Enum.with_index(aug)
        |> Enum.map(fn
          {_row, i} when i == col -> pivot_row
          {row, _i} ->
            f = Enum.at(row, col)
            Enum.zip_with(row, pivot_row, fn a, b -> a - f * b end)
        end)

      gauss_jordan_step(aug, col + 1, n)
    end
  end

  defp dims(m), do: {length(m), m |> hd() |> length()}
  defp show_dims(m), do: (fn {r, c} -> "#{r}x#{c}" end).(dims(m))
end
