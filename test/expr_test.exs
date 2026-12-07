defmodule Ara319.ExprTest do
  use ExUnit.Case, async: true

  alias Ara319.Expr

  test "precedência: multiplicação antes da soma" do
    assert Expr.eval("2+3*4") == {:ok, 14.0}
  end

  test "parênteses mudam a ordem" do
    assert Expr.eval("(2+3)*4") == {:ok, 20.0}
  end

  test "potência é associativa à direita: 2^3^2 = 512" do
    assert Expr.eval("2^3^2") == {:ok, 512.0}
  end

  test "funções e constantes" do
    assert {:ok, v} = Expr.eval("sin(pi/2)")
    assert_in_delta v, 1.0, 1.0e-9
    assert Expr.eval("sqrt(16)+log(100)") == {:ok, 6.0}
    assert Expr.eval("2*(3+4)^2") == {:ok, 98.0}
  end

  test "variável x com eval_at" do
    assert Expr.eval_at("x^2-4", 3) == {:ok, 5.0}
  end

  test "erros em português" do
    assert {:error, msg} = Expr.eval("1/0")
    assert msg =~ "zero"
    assert {:error, _} = Expr.eval("foo(1)")
    assert {:error, _} = Expr.eval("x+1")
  end
end
