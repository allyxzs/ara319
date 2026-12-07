defmodule Ara319.MatrixTest do
  use ExUnit.Case, async: true

  alias Ara319.Matrix

  test "parse de [[1,2],[3,4]]" do
    assert Matrix.parse("[[1,2],[3,4]]") == {:ok, [[1.0, 2.0], [3.0, 4.0]]}
    assert {:error, _} = Matrix.parse("1,2,3,4")
  end

  test "multiplicação de matrizes" do
    assert {:ok, m} = Matrix.mul([[1.0, 2.0], [3.0, 4.0]], [[5.0, 6.0], [7.0, 8.0]])
    assert m == [[19.0, 22.0], [43.0, 50.0]]
  end

  test "determinante" do
    assert {:ok, d} = Matrix.det([[1.0, 2.0], [3.0, 4.0]])
    assert_in_delta d, -2.0, 1.0e-9
  end

  test "inversa vezes original volta à identidade" do
    {:ok, a} = Matrix.parse("[[1,2],[3,4]]")
    {:ok, inv} = Matrix.inverse(a)
    {:ok, id} = Matrix.mul(a, inv)
    assert_in_delta hd(hd(id)), 1.0, 1.0e-9
    assert_in_delta id |> List.last() |> List.last(), 1.0, 1.0e-9
  end

  test "matriz singular não tem inversa" do
    assert {:error, _} = Matrix.inverse([[1.0, 2.0], [2.0, 4.0]])
  end

  test "sistema linear" do
    assert {:ok, [x, y]} = Matrix.solve([[2.0, 1.0], [1.0, 3.0]], [5.0, 10.0])
    assert_in_delta x, 1.0, 1.0e-9
    assert_in_delta y, 3.0, 1.0e-9
  end
end
