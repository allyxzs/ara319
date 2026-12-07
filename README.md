<p align="center">
  <img src="assets/logo.png" alt="ARA 319 — logo" width="240">
</p>

<h1 align="center">ARA 319 — a agente que acha a felicidade nos números</h1>

<p align="center"><i>“Me dá um número. Qualquer número. Eu te digo se ele é feliz.”</i></p>

<p align="center">
  <img src="https://img.shields.io/badge/Elixir-1.14-4E2A8E?style=for-the-badge&logo=elixir&logoColor=white" alt="Elixir 1.14">
  <img src="https://img.shields.io/badge/dependências-zero-2ECC71?style=for-the-badge" alt="zero dependências">
  <img src="https://img.shields.io/badge/testes-27_passando-2ECC71?style=for-the-badge" alt="27 testes passando">
  <img src="https://img.shields.io/badge/idioma-pt--BR-009739?style=for-the-badge" alt="pt-BR">
  <img src="https://img.shields.io/badge/licença-MIT-555555?style=for-the-badge" alt="MIT">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Demonstração animada da ARA 319 no terminal" width="720">
</p>

A **ARA 319** é uma agente matemática escrita em **Elixir**, sem nenhuma
dependência externa. Ela conversa em português, entende expressões,
resolve equações, deriva, integra, opera matrizes, resolve sistemas
lineares, faz estatística e brinca com teoria dos números — e tem um
truque que só ela tem: ela sabe dizer se um número é **feliz**.

Ela é a irmã caçula da [ARA 315](https://github.com/allyxzs/ara315)
(Go) e da [ARA 317](https://github.com/allyxzs/ara317) (C). Mesma
personalidade, outro temperamento: onde a 315 é uma agente de rede e a
317 é uma ferramenta de bancada, a 319 é pura alegria funcional —
imutável, concorrente por natureza e linda de ler.

---

## 😊 Por que 319?

O número **319** é um **número feliz**. Some os quadrados dos dígitos,
repita o processo, e você sempre chega em 1:

```
319 → 3² + 1² + 9² = 9 + 1 + 81 = 91
 91 → 9² + 1² = 81 + 1 = 82
 82 → 8² + 2² = 64 + 4 = 68
 68 → 6² + 8² = 36 + 64 = 100
100 → 1² + 0² + 0² = 1 ✨
```

Nem todo número tem essa sorte: o 4, por exemplo, entra em loop
(4 → 16 → 37 → 58 → 89 → 145 → 42 → 20 → 4…) e nunca chega em 1.
O 319 chega. Sempre.

E tem mais:

| Propriedade | Valor |
|---|---|
| É feliz? | ✅ Sim — chega em 1 em 5 passos |
| Fatoração | 319 = **11 × 29** (dois primos) |
| Soma dos dígitos | 3 + 1 + 7 = **11** (primo!) |
| 11 + 29 | 40 — e 40 é o número de… nada. Só é redondo mesmo. |

Um número feliz, feito de dois primos, numa linguagem que nasceu para
ser alegre — o Elixir se descreve como *"fun"* desde o primeiro dia.
Não podia haver nome melhor.

---

## ✨ O que ela sabe fazer

| Poder | Exemplos | Por dentro |
|---|---|---|
| 🧮 **Expressões** | `2*(3+4)^2` → `98` · `sin(pi/2)` → `1` | Parser recursivo próprio, precedência e potência associativa à direita |
| 🧩 **Equações** | `resolver 2x+3=7` → `x = 2` | Newton-Raphson, com troca automática de chute inicial |
| 📈 **Derivadas** | `derivada x^2 em 3` → `6` | Diferença central, precisão O(h²) |
| 📊 **Integrais** | `integral x^2 de 0 ate 3` → `9` | Regra de Simpson com 1000 intervalos |
| 🔢 **Matrizes** | determinante, inversa, transposta, soma, produto | Eliminação de Gauss e Gauss-Jordan com pivoteamento |
| 🧮 **Sistemas lineares** | `sistema [[2,1],[1,3]] = [5,10]` | Eliminação de Gauss + substituição reversa |
| 📉 **Estatística** | média, mediana, moda, variância, desvio padrão | Tudo com `Enum` — sem loops, sem índices |
| 🔍 **Teoria dos números** | primos, primalidade, Fibonacci, fatorial, mdc, mmc | Crivo de Eratóstenes e algoritmo de Euclides |
| 😊 **Números felizes** | `feliz 319` → é feliz! · `feliz 4` → não é | Soma dos quadrados dos dígitos, com detecção de loop |

Tudo em **Elixir puro, zero dependências**. `mix test` e `mix escript.build`, e pronto.

---

## 💬 Conversando com ela

![Print da conversa com a ARA 319](assets/print-chat.png)

```
$ ./ara319

 █████╗ ██████╗  █████╗     ██████╗  ██╗ █████╗
██╔══██╗██╔══██╗██╔══██╗    ╚════██╗███║██╔══██╗
███████║██████╔╝███████║     █████╔╝╚██║╚██████║
██╔══██║██╔══██╗██╔══██║    ╚═══██╗ ██║ ╚═══██║
██║  ██║██║  ██║██║  ██║    ██████╔╝ ██║ █████╔╝
╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝    ╚═════╝  ╚═╝ ╚═════╝
  Agente matemática em Elixir — expressões, equações,
  derivadas, integrais, matrizes e estatística.

ara319 › 2*(3+4)^2
🧮 2*(3+4)^2 = 98

ara319 › resolver x^2-4=0
✅ x^2-4=0  →  x = 2

ara319 › matriz det [[1,2],[3,4]]
🔢 det =
[  1.0000    2.0000]
[  3.0000    4.0000]
→ -2

ara319 › feliz 319
😊 319 é um número feliz! Somando os quadrados dos dígitos, sempre chega em 1.

ara319 › sair
👋 Até mais! A ARA 319 fica por aqui — quando precisar de matemática, é só chamar. E lembre-se: 319 é um número feliz. 😊
```

Sem prefixo, ela entende a expressão direto. Comandos em português, respostas em português.

Ela também aceita **uma expressão por vez** (modo rápido) e **lotes**
em arquivo — uma conta por linha, linhas com `#` são ignoradas:

```bash
./ara319 "integral x^2 de 0 ate 3"
./ara319 --arquivo contas.txt
```

## 🔢 Matrizes, sistemas e primos

![Print de matrizes e sistemas com a ARA 319](assets/print-matriz.png)

```
ara319 › matriz inv [[1,2],[3,4]]
🔢 inversa =
[ -2.0000    1.0000]
[  1.5000   -0.5000]

ara319 › sistema [[2,1],[1,3]] = [5,10]
✅ Solução do sistema:
   x1 = 1
   x2 = 3

ara319 › primos 20
🔍 primos até 20: [2 3 5 7 11 13 17 19]

ara319 › fib 10
🌀 Fibonacci(10) = 55
```

---

## 🚀 Como rodar

Pré-requisitos: **Elixir 1.14** ou mais recente (com Erlang/OTP 25+).

```bash
git clone https://github.com/allyxzs/ara319.git
cd ara319

mix test           # roda os 27 testes
mix escript.build  # gera o executável ./ara319
./ara319           # abre o chat em português
```

Também dá para brincar direto no IEx, sem compilar nada:

```elixir
iex -S mix
iex> Ara319.Agent.handle("2*(3+4)^2")
{"🧮 2*(3+4)^2 = 98", :ok}
iex> Ara319.Stats.happy?(319)
true
iex> Ara319.Matrix.det([[1.0, 2.0], [3.0, 4.0]])
{:ok, -2.0}
```

---

## 🧱 Por dentro da máquina — Elixir de verdade

O projeto foi escrito para mostrar o que Elixir faz de melhor, não
para parecer C com outra sintaxe:

```
ara319/
├── mix.exs                 # projeto Mix, escript, zero deps
├── assets/
│   ├── logo.png            # a carinha feliz do 319
│   ├── demo.gif            # ela conversando no terminal
│   ├── print-chat.png      # print da conversa
│   └── print-matriz.png    # print de matrizes e sistemas
├── lib/
│   ├── ara319.ex           # a história do 319
│   └── ara319/
│       ├── expr.ex         # parser recursivo por pattern matching
│       ├── numeric.ex      # derivada, Simpson, Newton, equações
│       ├── matrix.ex       # matrizes, Gauss, Gauss-Jordan
│       ├── stats.ex        # estatística, primos, números felizes
│       ├── agent.ex        # a conversa em português
│       └── cli.ex          # REPL, modo rápido e modo lote
└── test/
    ├── expr_test.exs
    ├── numeric_test.exs
    ├── matrix_test.exs
    ├── stats_test.exs
    └── agent_test.exs
```

### O parser — `expr.ex`

Cada regra da gramática é uma função, e cada função casa padrões
(*pattern matching*) em vez de perguntar "o que vem agora?" com `if`:

```elixir
defp parse_base([{:op, "-"} | rest], x, has_x) do
  with {:ok, v, rest2} <- parse_base(rest, x, has_x), do: {:ok, -v, rest2}
end

defp parse_base([{:ident, "pi"} | rest], _x, _has_x), do: {:ok, :math.pi(), rest}
defp parse_base([{:ident, "x"} | rest], x, true), do: {:ok, x, rest}
```

É por isso que `2^3^2` dá 512 (e não 64), e que `2+3*4` dá 14
(e não 20). E os erros saem em português, com a causa:
`"divisão por zero"`, `"esperava ')'"`, `"função desconhecida: foo"`.

### O cálculo numérico — `numeric.ex`

Funções são valores em Elixir, então uma expressão vira função, a
função vira derivada, a derivada vira raiz — tudo com `|>`:

```elixir
clean = equation |> String.replace(" ", "") |> insert_implicit_mult()
```

A equação `2x+3=7` aceita a notação do caderno porque um
pré-processador insere a multiplicação implícita (`2x` vira `2*x`)
antes de resolver por Newton-Raphson.

### As matrizes — `matrix.ex`

Matrizes são listas de listas — **imutáveis**. Nada é modificado no
lugar: cada passo da eliminação devolve uma matriz nova, e o
pivoteamento parcial (a linha com o maior valor absoluto sobe para o
pivô) mantém a precisão mesmo em matrizes mal condicionadas.

### A agente — `agent.ex`

Uma função, `Ara319.Agent.handle/1`, recebe uma linha e devolve
`{resposta, :ok | :exit}` — o que torna a ARA 319 fácil de embutir
em qualquer programa Elixir. E como tudo aqui é tupla de retorno,
erro nunca é exceção: é `{:error, "matriz singular — não possui inversa"}`.

---

## ✅ Testes

27 testes em ExUnit, sem dependência externa:

```bash
$ mix test
...........................
Finished in 0.2 seconds (0.2s async, 0.00s sync)
27 tests, 0 failures
```

Os testes cobrem: precedência e associatividade do parser, erros em
português, derivada e integral contra valores exatos, as duas raízes
de `x^2-4=0`, multiplicação e inversa de matrizes, sistema linear,
estatística do conjunto clássico `[2, 4, 4, 4, 5, 5, 7, 9]`, `mdc`,
`mmc`, fatorial, primalidade (incluindo o fato de que 319 **não** é
primo — é 11 × 29), primos por crivo de Eratóstenes, Fibonacci, os
números felizes — e a própria conversa da agente, comando a comando.

---

## 🆚 ARA 315 × ARA 317 × ARA 319

| | ARA 315 | ARA 317 | ARA 319 |
|---|---|---|---|
| Linguagem | Go | C | **Elixir** |
| Dependências | zero | zero | zero |
| Interface | chat + API HTTP | chat + CLI + lote | chat + CLI + lote + IEx |
| Espírito | agente de rede | ferramenta de bancada | **alegria funcional** |
| Truque exclusivo | API JSON | binário de 52 KB | **números felizes** |
| Número | 315 = 3² × 5 × 7 | 317 = primo | **319 = 11 × 29, feliz** |

As três entendem os mesmos comandos em português. Use a 315 quando
quiser uma API, a 317 quando quiser velocidade, e a 319 quando quiser
código bonito — e descobrir se o seu número favorito é feliz.

---

## 🗺️ Para onde ela vai

- [ ] Gráfico ASCII de funções (`grafico x^2 de -5 ate 5`)
- [ ] Frações exatas (`1/3` como `1/3`, não `0.333333333333`)
- [ ] Números complexos (`(1+2i)*(3-4i)`)
- [ ] Regressão linear (`regressao x y`)
- [ ] `feliz` em lote: listar todos os números felizes até N
- [ ] Servidor Phoenix LiveView com o chat no navegador

---

## 📜 Licença

MIT — use, estude, modifique e compartilhe à vontade.

---

<p align="center"><i>Feito com Elixir, café e o número 319 — que soma os quadrados dos seus dígitos até encontrar a felicidade. 😊</i></p>
