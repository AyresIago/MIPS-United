# Futebol MIPS

Simulador de partida de futebol por turnos, escrito em Assembly MIPS para o
simulador **MARS**. O jogador assume o papel de técnico e decide as jogadas nos
lances mais importantes de uma partida de 90 minutos. Cada jogada tem uma
chance de sucesso; o programa sorteia o resultado, narra o lance, atualiza
placar, cartões, tempo e moral do time, e desenha o placar no Bitmap Display.

Trabalho **CRIATHON MIPS** da disciplina Arquitetura e Organização de
Computadores (ICT Unifesp, Profa. Denise Stringhini).

## Como executar

1. Baixe o MARS 4.5 (`Mars4_5.jar`) e abra com Java instalado.
2. Abra o arquivo principal **`src/FutebolMIPS.asm`** (File > Open).
3. Configure e conecte o Bitmap Display (seção abaixo).
4. Clique em **Assemble** (F3) e depois em **Go** (F5).
5. Interaja pela aba **Run I/O**, na parte de baixo da janela.

Testado no MARS 4.5.

### Configuração rápida para o Bitmap Display do MARS

Abra em **Tools > Bitmap Display**, ajuste os valores e clique em
**Connect to MIPS** antes de executar:

| Campo | Valor |
| --- | --- |
| Unit Width in Pixels | 16 (ou 8) |
| Unit Height in Pixels | 16 (ou 8) |
| Display Width in Pixels | 256 (se Unit = 16) ou 128 (se Unit = 8) |
| Display Height in Pixels | 256 (se Unit = 16) ou 128 (se Unit = 8) |
| Base address for display | 0x10040000 (heap) |

O Bitmap Display mostra o placar da partida (gols do jogador x gols do
computador), atualizado a cada turno.

## Comandos

Todas as entradas são **um único dígito**, seguido de Enter.

| Momento | Entrada | Efeito |
| --- | --- | --- |
| Início | `1` | Modo de teste: lances e sorteios fixos, para repetir os testes |
| Início | `2` | Partida com sorteios gerados pelo MARS |
| Início | `0` | Sai do programa |
| Em cada lance | `1` | Jogada segura (maior chance) |
| Em cada lance | `2` | Jogada arriscada (menor chance) |
| Em cada lance | `0` | Encerra a partida e mostra o placar |

Entradas inválidas (letras, números fora da faixa, linha vazia ou mais de um
caractere, como `12`) são recusadas com a mensagem
`Opcao invalida. Digite um numero de 0 a 2.` e a pergunta é repetida, sem
alterar o estado do jogo.

### Exemplo de uso (modo de teste)

```
=== FUTEBOL MIPS ===
Modo de teste (sorteios fixos)? 1-Sim 2-Nao 0-Sair: 1

=============================
  TEMPO: 0 MIN
  JOGADOR 0 x 0 COMPUTADOR
  Cartoes amarelos: 0
=============================

> CONTRA-ATAQUE! A defesa adversaria esta desarrumada.
1 - Tocar rapido (60%)
2 - Chutar de longe (30%)
Acao (0 = sair): 1

>>> GOL LINDISSIMO DE PASSE!
```

## Regras

- A partida tem **6 turnos de 15 minutos**.
- Em cada turno, o programa sorteia um lance e um número de 0 a 99. A jogada
  escolhida dá certo quando **sorteio < chance da jogada**.

| Lance | Jogada 1 (segura) | Jogada 2 (arriscada) |
| --- | --- | --- |
| Contra-ataque | Tocar rápido (60%) | Chutar de longe (30%) |
| Falta na entrada da área | Cruzar na área (55%) | Bater direto pro gol (35%) |
| Ataque do adversário | Falta tática, com cartão amarelo (100%) | Tentar desarmar limpo (60%) |
| Escanteio | Jogada ensaiada curta (55%) | Cobrar na área (35%) |
| Rebote na entrada da área | Dominar e bater colocado (55%) | Chutar de primeira, voleio (35%) |
| Contra-ataque do adversário | Puxar camisa, com cartão amarelo (100%) | Dar carrinho na bola (50%) |

- **Lances de ataque:** sucesso é gol do jogador.
- **Lances de defesa** (ataque e contra-ataque do adversário): a jogada 1
  para o ataque com falta e dá cartão amarelo; a jogada 2, se falhar, é gol do
  adversário.
- **Moral:** um gol com a jogada arriscada deixa a moral elevada e soma 20
  pontos à chance do próximo lance; qualquer jogada que falha deixa a moral
  baixa e tira 10 pontos do próximo lance. A chance final fica entre 0% e
  100%, e o placar mostra o status da moral.
- **Segundo amarelo:** expulsão definitiva. O adversário marca de pênalti e os
  turnos restantes são simulados: em cada um, o adversário marca se o sorteio
  for menor que 60.
- Ao fim dos 90 minutos, o programa mostra o placar final e declara vitória,
  derrota ou empate.

## Estrutura do repositório

| Caminho | Conteúdo |
| --- | --- |
| `src/FutebolMIPS.asm` | **Arquivo principal**: programa completo, com todos os procedimentos |
| `src/funcoes/` | Procedimentos em arquivos separados, usados no desenvolvimento e nos testes de cada parte |
| `docs/testes.md` | Testes reproduzíveis |

### Procedimentos

| Procedimento | Responsabilidade |
| --- | --- |
| `main` | Escolha do modo, laço dos 6 turnos e encerramento |
| `lerOpcao` | Lê e valida a entrada (um dígito entre mínimo e máximo) |
| `sortear` | Sorteio aleatório ou valor fixo do modo de teste |
| `chanceDe` | Busca a chance na matriz `chances` e aplica a moral |
| `jogarTurno` | Executa um turno: sorteia, mostra o lance, lê a jogada, aplica o resultado e atualiza a moral |
| `aplicarResultado` | Narra o lance e atualiza gols e cartões no vetor `estado` |
| `verificarExpulsao` | Verifica se o jogador recebeu o segundo amarelo |
| `simularRestantePartida` | Simula os turnos restantes após a expulsão |
| `imprimirPlacar` | Mostra tempo, placar, cartões e moral |
| `imprimirPlacarBitmap` | Desenha o placar no Bitmap Display |
| `desenhar` | Desenha um dígito no Bitmap Display |
| `imprimirEvento` | Mostra o lance e as duas jogadas com suas chances |
| `imprimirResultado` | Mostra vitória, derrota ou empate |

### Estruturas de dados

- `estado`: vetor com gols do jogador, gols do computador, cartões, tempo e moral.
- `chances`: matriz 6 x 2 de probabilidades, indexada por lance e jogada.
- `seq_evento` e `seq_sorteio`: vetores com os valores fixos do modo de teste.
- `txt_evento`, `txt_jogada`, `txt_sucesso` e `txt_falha`: vetores de
  endereços das mensagens.
- `digitos`: padrões 3 x 5 dos dígitos de 0 a 9 e do X, usados no Bitmap Display.

## Testes

Os testes estão em [docs/testes.md](docs/testes.md). Para repeti-los, escolha
o modo `1` no início: os lances e sorteios de cada turno vêm dos vetores
`seq_evento = 0, 2, 1, 5, 4, 3` e `seq_sorteio = 59, 70, 45, 30, 25, 60`.
## Vídeo
link: https://drive.google.com/drive/folders/1-YQWi6An8gXJ7UQq6H0mwI3Ng7pX3P9s?usp=drive_link .

## Participação dos Integrantes
| Nome | RA | Contribuição |
| --- | --- | --- |
| Breno Fernandes Figueiredo | 168510 | Imprimir resultado da partida, imprimir placar na saída do código, placar no bitmap, expulsão definitiva e simulação do restante da partida |
| César Resende Saphá | 171324 | Código inicial em C, melhoria nos códigos Imprimir resultado e imprimir placar, imprimir evento, Testes de funcionalidade, README, Vídeo |
| Iago Samuel Ayres de Lima | 168774 | Estruturação inicial da ideia, Regras do lance: funções de jogarTurno e aplicarResultado, finalização Readme |
| Kaylan Dias Ribeiro | 170346 | Leitura e Validação de dados, main, sorteio e chances |

## Uso de Inteligência Artificial e Outras Fontes
Foi utilizada inteligência artificial (Claude e Gemini) durante o desenvolvimento do projeto para guiar a estruturação inicial a partir do código em C da ideia inicial, correção de bugs e consulta de instruções MIPS, além disso, foram utilizados o materiais de funções, vetores e o cartão de referência MIPS disponibilizado pela professora no Google Classroom.
Para verificar sua correção foi testado manualmente via Mars ou Code Test do Judge.

## Limitações conhecidas

- O texto do jogo fica no console do MARS; o Bitmap Display mostra apenas o placar.
- O placar no Bitmap Display desenha um dígito por time, de 0 a 9.
- O modo `2` usa uma semente fixa (12345), então as partidas desse modo se
  repetem quando as mesmas jogadas são escolhidas.
- O adversário não toma decisões: seus ataques dependem só do sorteio e de
  chances fixas.
- As entradas aceitam apenas um dígito; não há escolha de times nem de nomes.
