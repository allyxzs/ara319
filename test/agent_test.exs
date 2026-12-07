defmodule Ara319.AgentTest do
  use ExUnit.Case, async: true

  alias Ara319.Agent

  test "expressão direta" do
    {reply, :ok} = Agent.handle("2*(3+4)^2")
    assert reply =~ "98"
  end

  test "equação" do
    {reply, :ok} = Agent.handle("resolver 2x+3=7")
    assert reply =~ "x = 2"
  end

  test "matriz" do
    {reply, :ok} = Agent.handle("matriz det [[1,2],[3,4]]")
    assert reply =~ "-2"
  end

  test "primos e fibonacci" do
    {reply, :ok} = Agent.handle("primos 10")
    assert reply =~ "2 3 5 7"
    {reply, :ok} = Agent.handle("fib 10")
    assert reply =~ "55"
  end

  test "número feliz" do
    {reply, :ok} = Agent.handle("feliz 319")
    assert reply =~ "feliz"
  end

  test "não entendi" do
    {reply, :ok} = Agent.handle("banana")
    assert reply =~ "Não entendi"
  end

  test "sair encerra" do
    {_reply, :exit} = Agent.handle("sair")
  end
end
