# Testes reproduzíveis

Todos os testes foram executados no **MARS 4.5** com o arquivo
`src/FutebolMIPS.asm` da branch `main`. Para repetir, monte e execute o
programa, escolha o modo `1` e digite as jogadas na ordem indicada.

No modo de teste, cada turno usa valores fixos:

| Turno | Minuto | `seq_evento` | Lance | `seq_sorteio` |
| --- | --- | --- | --- | --- |
| 1 | 0 | 0 | Contra-ataque | 59 |
| 2 | 15 | 2 | Ataque do adversário | 70 |
| 3 | 30 | 1 | Falta na entrada da área | 45 |
| 4 | 45 | 5 | Contra-ataque do adversário | 30 |
| 5 | 60 | 4 | Rebote na entrada da área | 25 |
| 6 | 75 | 3 | Escanteio | 60 |

Uma jogada dá certo quando `sorteio < chance`. A chance é o valor da matriz
`chances` somado à moral do turno (`+20`, `0` ou `-10`), limitado entre 0 e 100.

## Teste 1: partida completa com bônus de moral

**Entradas:** `1` (modo), depois `1, 1, 1, 2, 2, 1`.

| Turno | Jogada | Sorteio x chance | Esperado | Observado |
| --- | --- | --- | --- | --- |
| 1 | Tocar rápido | 59 < 60 | Gol do jogador | 1 x 0 |
| 2 | Falta tática | 70 < 100 | Cartão amarelo | 1 x 0, 1 cartão |
| 3 | Cruzar na área | 45 < 55 | Gol do jogador | 2 x 0 |
| 4 | Dar carrinho na bola | 30 < 50 | Bola recuperada | 2 x 0 |
| 5 | Voleio | 25 < 35 | Gol e moral elevada | 3 x 0, "Moral elevada!" |
| 6 | Jogada ensaiada curta | 60 < 75 | Gol com o bônus de moral | 4 x 0 |

**Resultado observado:** placar final **4 x 0**, 1 cartão amarelo e a mensagem
"APITO FINAL! VOCE VENCEU A PARTIDA!".

**Justificativa:** o teste passa por todos os tipos de lance e mostra o bônus
de moral. No turno 6, a chance base de 55% não bastaria para o sorteio 60; com
a moral `+20` gravada em `estado[4]` no turno 5, a chance vai para 75% e sai o
gol.

## Teste 2: entradas inválidas e encerramento antecipado

**Entradas:** `abc`, `5`, linha vazia, `12`, depois `1` (modo), `1` (jogada)
e `0` (sair).

| Entrada | Esperado | Observado |
| --- | --- | --- |
| `abc` | Recusar | "Opcao invalida" e o menu volta |
| `5` | Recusar, fora da faixa 0 a 2 | "Opcao invalida" e o menu volta |
| Linha vazia | Recusar | "Opcao invalida" e o menu volta |
| `12` | Recusar, mais de um dígito | "Opcao invalida" e o menu volta |
| `1` | Iniciar o modo de teste | Primeiro lance exibido |
| `1` | Gol no turno 1 | 1 x 0 |
| `0` | Encerrar a partida | Placar 1 x 0 aos 15 min e "Partida encerrada pelo usuario." |

**Justificativa:** `lerOpcao` só aceita um caractere entre `'0' + min` e
`'0' + max` seguido de `\n` ou do fim da string. As entradas recusadas não
alteram o vetor `estado`, e a opção `0` sai do laço principal sem rodar os
turnos restantes.

## Teste 3: segundo amarelo, expulsão e simulação

**Entradas:** `1` (modo), depois `1, 1, 1, 1`.

| Turno | Jogada | Esperado | Observado |
| --- | --- | --- | --- |
| 1 | Tocar rápido | Gol do jogador | 1 x 0 |
| 2 | Falta tática | Primeiro amarelo | 1 x 0, 1 cartão |
| 3 | Cruzar na área | Gol do jogador | 2 x 0 |
| 4 | Puxar camisa | Segundo amarelo, expulsão e pênalti | 2 x 1, 2 cartões |
| 5 | Simulado | Sorteio 25 < 60: gol do adversário | 2 x 2 |
| 6 | Simulado | Sorteio 60, que não é < 60: adversário erra | 2 x 2 |

**Resultado observado:** "SEGUNDO AMARELO! EXPULSAO!", "Jogador expulso!
Simulando restante da partida.", placar final **2 x 2** e "APITO FINAL! EMPATE
SUADO!".

**Justificativa:** o teste mostra o limite de dois cartões. Depois do turno 4,
`verificarExpulsao` encontra `estado[2] = 2` e o programa passa para
`simularRestantePartida`, que não pede mais jogadas e usa `CHANCE_CPU = 60` nos
turnos que faltam.

## Teste 4: sorteio igual à chance

**Entradas:** `1` (modo), depois `1, 2, 1`, e `0` para sair no turno 4.

| Turno | Jogada | Sorteio x chance | Esperado | Observado |
| --- | --- | --- | --- | --- |
| 1 | Tocar rápido | 59 < 60 | Gol do jogador | 1 x 0 |
| 2 | Tentar desarmar limpo | 70 não é < 60 | Gol do adversário e moral baixa | 1 x 1, "Moral baixa!" |
| 3 | Cruzar na área | 45 não é < 45 | Falha | 1 x 1 |

**Justificativa:** no turno 3 a chance base é 55%, mas a moral `-10` reduz a
chance real para 45%. Como o sorteio também é 45 e a comparação é estrita
(`slt`), a jogada falha. A tela do lance mostra a chance base da matriz (55%);
o efeito da moral aparece no status "Moral baixa!" do placar.

## Testes de alteração de instrução

Cada integrante alterou uma única instrução do programa original e repetiu
uma entrada do modo de teste no MARS para observar a diferença.

### Kaylan Dias Ribeiro: `chanceDe`

**Alteração:** `lw $t3, 16($t2)` por `lw $t3, 12($t2)`. O procedimento passa a
ler o tempo (`estado[3]`) no lugar da moral (`estado[4]`).

**Entradas:** `1` (modo), depois `1, 2`.

| Versão | Turno 2: desarme, sorteio 70 | Placar |
| --- | --- | --- |
| Original | Chance 60 + moral 0 = 60; 70 não é < 60, então falha | 1 x 1 |
| Alterada | Chance 60 + tempo 15 = 75; 70 < 75, então dá certo | 1 x 0 |

### Iago Samuel Ayres de Lima: `lerOpcao`

**Alteração:** remoção de `beq $t1, $t5, lerOpcao_ok`.

**Entradas:** `1` (modo).

| Versão | Observado |
| --- | --- |
| Original | O syscall 8 grava `'1'` e `'\n'` em `buf`, a entrada é aceita e a partida começa |
| Alterada | `buf[1] = 10` não é 0, então toda entrada digitada com Enter cai em `lerOpcao_inv` e "Opcao invalida" se repete |

### Breno Fernandes Figueiredo: `jogarTurno`

**Alteração:** `slt $s4, $s2, $v0` por `sle $s4, $s2, $v0`.

**Entradas:** `1` (modo), depois `1, 2, 1` (mesmas do Teste 4).

| Versão | Turno 3: cruzar na área, sorteio 45, chance 45 | Placar |
| --- | --- | --- |
| Original | 45 não é < 45, então falha | 1 x 1 |
| Alterada | 45 <= 45, então é gol | 2 x 1 |

### César Resende Saphá: `aplicarResultado` (`falta_tatica`)

**Alteração:** `blt $t1, 2, amarelo` por `blt $t1, 3, amarelo`.

**Entradas:** `1` (modo), depois `1, 1, 1, 1` (mesmas do Teste 3).

| Versão | Turno 4: segundo cartão | Placar final |
| --- | --- | --- |
| Original | Mensagem de expulsão e pênalti para o adversário | 2 x 2, empate |
| Alterada | Sem mensagem e sem pênalti; `verificarExpulsao` ainda vê 2 cartões e simula o restante | 2 x 1, vitória |
