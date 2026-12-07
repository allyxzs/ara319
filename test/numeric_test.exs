defmodule Ara319.NumericTest do
  use ExUnit.Case, async: true

  alias Ara319.Numeric

  test "derivada de x^2 em 3 é 6" do
    assert {:ok, d} = Numeric.derivative(fn x -> x * x end, 3)
    assert_in_delta d, 6.0, 1.0e-4
  end

  test "integral de x^2 de 0 a 3 é 9" do
    assert {:ok, area} = Numeric.integral(fn x -> x * x end, 0, 3)
    assert_in_delta area, 9.0, 1.0e-6
  end

  test "resolve 2x+3=7" do
    assert {:ok, x} = Numeric.solve("2x+3=7")
    assert_in_delta x, 2.0, 1.0e-9
  end

  test "as duas raízes de x^2-4=0" do
    assert {:ok, x} = Numeric.solve("x^2-4=0", 1.0)
    assert_in_delta x, 2.0, 1.0e-9
    assert {:ok, x} = Numeric.solve("x^2-4=0", -1.0)
    assert_in_delta x, -2.0, 1.0e-9
  end
end
