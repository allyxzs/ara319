defmodule Ara319.Stats do
  @moduledoc """
  Estatística descritiva e teoria dos números da ARA 319.

  Tudo com `Enum` — sem loops, sem índices, sem mutação.
  """

  @doc "Média aritmética."
  def mean([]), do: {:error, "lista vazia"}
  def mean(xs), do: {:ok, Enum.sum(xs) / length(xs)}

  @doc "Mediana."
  def median([]), do: {:error, "lista vazia"}

  def median(xs) do
    sorted = Enum.sort(xs)
    n = length(sorted)

    {:ok,
     if rem(n, 2) == 1 do
       Enum.at(sorted, div(n, 2))
     else
       (Enum.at(sorted, div(n, 2) - 1) + Enum.at(sorted, div(n, 2))) / 2
     end}
  end

  @doc "Moda — devolve a lista de valores mais frequentes."
  def mode([]), do: {:error, "lista vazia"}

  def mode(xs) do
    freq = Enum.frequencies(xs)
    best = freq |> Map.values() |> Enum.max()

    {:ok, freq |> Enum.filter(fn {_v, c} -> c == best end) |> Enum.map(&elem(&1, 0)) |> Enum.sort()}
  end

  @doc "Variância populacional."
  def variance([]), do: {:error, "lista vazia"}

  def variance(xs) do
    with {:ok, m} <- mean(xs) do
      {:ok, xs |> Enum.map(&((&1 - m) * (&1 - m))) |> Enum.sum() |> Kernel./(length(xs))}
    end
  end

  @doc "Desvio padrão populacional."
  def stddev(xs) do
    with {:ok, v} <- variance(xs), do: {:ok, :math.sqrt(v)}
  end

  @doc "Máximo divisor comum (Euclides)."
  def gcd(a, 0), do: abs(a)
  def gcd(a, b), do: gcd(b, rem(a, b))

  @doc "Mínimo múltiplo comum."
  def lcm(0, _), do: 0
  def lcm(_, 0), do: 0
  def lcm(a, b), do: div(abs(a * b), gcd(a, b))

  @doc "Fatorial (até 20!, limite do int64)."
  def factorial(n) when n < 0, do: {:error, "fatorial não definido para #{n}"}
  def factorial(n) when n > 20, do: {:error, "fatorial de #{n} estoura int64 (máximo: 20!)"}
  def factorial(n), do: {:ok, Enum.reduce(1..max(n, 1), 1, &*/2)}

  @doc "Primalidade (teste 6k±1)."
  def prime?(n) when n < 2, do: false
  def prime?(2), do: true
  def prime?(3), do: true
  def prime?(n) when rem(n, 2) == 0 or rem(n, 3) == 0, do: false

  def prime?(n) do
    limit = :math.sqrt(n) |> trunc()

    not Enum.any?(Stream.iterate(5, &(&1 + 6)) |> Enum.take_while(&(&1 <= limit)), fn i ->
      rem(n, i) == 0 or rem(n, i + 2) == 0
    end)
  end

  @doc "Primos até n, por crivo de Eratóstenes."
  def primes_up_to(n) when n < 2, do: []

  def primes_up_to(n) do
    sieve = Map.new(2..n, &{&1, true})

    sieve =
      Enum.reduce(2..trunc(:math.sqrt(n)), sieve, fn i, acc ->
        if acc[i] do
          Enum.reduce(Stream.iterate(i * i, &(&1 + i)) |> Enum.take_while(&(&1 <= n)), acc, fn j, a ->
            Map.put(a, j, false)
          end)
        else
          acc
        end
      end)

    sieve |> Enum.filter(fn {_k, v} -> v end) |> Enum.map(&elem(&1, 0)) |> Enum.sort()
  end

  @doc "Fibonacci (até 92, limite do int64)."
  def fib(n) when n < 0, do: {:error, "Fibonacci não definido para #{n}"}
  def fib(n) when n > 92, do: {:error, "Fibonacci de #{n} estoura int64 (máximo: 92)"}
  def fib(0), do: {:ok, 0}
  def fib(1), do: {:ok, 1}

  def fib(n) do
    {:ok, Enum.reduce(2..n, {0, 1}, fn _, {a, b} -> {b, a + b} end) |> elem(1)}
  end

  @doc "319 é um número feliz? Soma os quadrados dos dígitos até chegar em 1 (ou repetir)."
  def happy?(n) do
    happy?(n, MapSet.new())
  end

  defp happy?(1, _seen), do: true

  defp happy?(n, seen) do
    if MapSet.member?(seen, n) do
      false
    else
      next =
        n
        |> Integer.digits()
        |> Enum.map(&(&1 * &1))
        |> Enum.sum()

      happy?(next, MapSet.put(seen, n))
    end
  end
end
