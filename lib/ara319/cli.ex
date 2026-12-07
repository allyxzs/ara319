defmodule Ara319.CLI do
  @moduledoc """
  Ponto de entrada da ARA 319 (escript).

  Uso:
      ./ara319                       abre o chat interativo
      ./ara319 "2*(3+4)^2"           calcula uma expressão e sai
      ./ara319 --arquivo contas.txt  avalia uma expressão por linha do arquivo
  """

  @banner """
   █████╗ ██████╗  █████╗     ██████╗  ██╗ █████╗
  ██╔══██╗██╔══██╗██╔══██╗    ╚════██╗███║██╔══██╗
  ███████║██████╔╝███████║     █████╔╝╚██║╚██████║
  ██╔══██║██╔══██╗██╔══██║    ╚═══██╗ ██║ ╚═══██║
  ██║  ██║██║  ██║██║  ██║    ██████╔╝ ██║ █████╔╝
  ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝    ╚═════╝  ╚═╝ ╚═════╝
    Agente matemática em Elixir — expressões, equações,
    derivadas, integrais, matrizes e estatística.
  """

  def main(args) do
    case args do
      [] -> repl()
      ["--arquivo", path] -> batch(path)
      [expr] -> IO.puts(elem(Ara319.Agent.handle(expr), 0))
      _ -> IO.puts("uso: ara319 [\"expressão\" | --arquivo lista.txt]")
    end
  end

  defp repl do
    IO.puts(@banner)
    IO.puts("Digite \"ajuda\" para ver tudo que eu sei fazer, ou \"sair\" para encerrar.")
    repl_loop()
  end

  defp repl_loop do
    case IO.gets("\nara319 › ") do
      :eof ->
        :ok

      {:error, _} ->
        :ok

      line ->
        {reply, status} = Ara319.Agent.handle(line)
        if reply != "", do: IO.puts(reply)
        if status == :exit, do: :ok, else: repl_loop()
    end
  end

  defp batch(path) do
    case File.read(path) do
      {:error, _} ->
        IO.puts(:stderr, "não consegui abrir #{path}")
        System.halt(1)

      {:ok, content} ->
        content
        |> String.split("\n")
        |> Enum.each(fn line ->
          line = String.trim(line)

          unless line == "" or String.starts_with?(line, "#") do
            {reply, _} = Ara319.Agent.handle(line)
            IO.puts(line)
            IO.puts(reply)
          end
        end)
    end
  end
end
