defmodule Ara319.StatsTest do
  use ExUnit.Case, async: true

  alias Ara319.Stats

  @classic [2, 4, 4, 4, 5, 5, 7, 9]

  test "estatística do conjunto clássico" do
    assert Stats.mean(@classic) == {:ok, 5.0}
    assert Stats.median(@classic) == {:ok, 4.5}
    assert Stats.mode(@classic) == {:ok, [4]}
    assert {:ok, sd} = Stats.stddev(@classic)
    assert_in_delta sd, 2.0, 1.0e-9
  end

  test "mdc, mmc, fatorial e fibonacci" do
    assert Stats.gcd(48, 18) == 6
    assert Stats.lcm(4, 6) == 12
    assert Stats.factorial(5) == {:ok, 120}
    assert Stats.fib(10) == {:ok, 55}
    assert {:error, _} = Stats.factorial(21)
  end

  test "primalidade e primos" do
    assert Stats.prime?(97)
    refute Stats.prime?(100)
    assert Stats.prime?(319) == false
    assert Stats.primes_up_to(10) == [2, 3, 5, 7]
  end

  test "319 é um número feliz" do
    assert Stats.happy?(319)
    refute Stats.happy?(4)
  end
end
