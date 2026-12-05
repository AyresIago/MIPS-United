.eqv N_TURNOS   6
.eqv MIN_TURNO  15
.eqv PAUSA_MS   1500
.eqv CHANCE_CPU 60

.data
# Mensagens gerais e placar
s_titulo:   .asciiz "=== FUTEBOL MIPS ===\n"
s_modo:     .asciiz "Modo de teste (sorteios fixos)? 1-Sim 2-Nao 0-Sair: "
s_acao:     .asciiz "Acao (0 = sair): "
s_invalida: .asciiz "Opcao invalida. Digite um numero de 0 a 2.\n"
s_tchau:    .asciiz "Ate a proxima!\n"
s_saiu:     .asciiz "\nPartida encerrada pelo usuario.\n"
s_linha:    .asciiz "\n=============================\n"
s_tempo:    .asciiz "  TEMPO: "
s_min:      .asciiz " MIN\n  JOGADOR "
s_x:        .asciiz " x "
s_cpu:      .asciiz " COMPUTADOR\n  Cartoes amarelos: "
s_venceu:   .asciiz "\nAPITO FINAL! VOCE VENCEU A PARTIDA!\n"
s_perdeu:   .asciiz "\nAPITO FINAL! VOCE PERDEU...\n"
s_empate:   .asciiz "\nAPITO FINAL! EMPATE SUADO!\n"
s_expulso:  .asciiz ">>> SEGUNDO AMARELO! EXPULSAO! O adversario marca de penalti.\n"
s_seta:     .asciiz "\n>>> "
s_traco:    .asciiz " - "
s_abre:     .asciiz " ("
s_fecha:    .asciiz "%)\n"
#expulsão
s_sem_jogador: .asciiz "\nJogador expulso! Simulando restante da partida.\n"
s_cpu_gol:     .asciiz "\nO adversario marcou um gol!\n"
s_cpu_erro:    .asciiz "\nO adversario atacou, mas nao marcou.\n"

# lances
s_ev0:  .asciiz "\n> CONTRA-ATAQUE! A defesa adversaria esta desarrumada.\n"
s_ev1:  .asciiz "\n> FALTA NA ENTRADA DA AREA!\n"
s_ev2:  .asciiz "\n> PERIGO! O adversario esta invadindo sua area!\n"
s_ev3:  .asciiz "\n> ESCANTEIO PARA O SEU TIME!\n"

# jogadas
s_j00:  .asciiz "Tocar rapido"
s_j01:  .asciiz "Chutar de longe"
s_j10:  .asciiz "Bater direto pro gol"
s_j11:  .asciiz "Cruzar na area"
s_j20:  .asciiz "Falta tatica (cartao amarelo)"
s_j21:  .asciiz "Tentar desarmar limpo"
s_j30:  .asciiz "Cobrar na area"
s_j31:  .asciiz "Jogada ensaiada curta"

# Textos de sucesso e falha
s_ok00: .asciiz "GOL LINDISSIMO DE PASSE!\n"
s_ok01: .asciiz "UM GOLACO DE FORA DA AREA!\n"
s_ok10: .asciiz "NA GAVETA! GOL DE FALTA!\n"
s_ok11: .asciiz "CABECADA PRO FUNDO DA REDE! GOL!\n"
s_ok20: .asciiz "Voce parou o ataque, mas tomou CARTAO AMARELO!\n"
s_ok21: .asciiz "DESARME PERFEITO! Voce recuperou a bola.\n"
s_ok30: .asciiz "GOL DE CABECA APOS COBRANCA ALTA!\n"
s_ok31: .asciiz "JOGADA INTELIGENTE! Chute cruzado e GOL!\n"

s_f0:   .asciiz "O goleiro defendeu ou a zaga cortou!\n"
s_f1:   .asciiz "A bola bateu na barreira ou foi para fora.\n"
s_f2:   .asciiz "VOCE TOMOU UM DRIBLE DESCONCERTANTE... GOL DO ADVERSARIO!\n"
s_f3:   .asciiz "A zaga afastou o perigo.\n"

# Dados alinhados em palavra
.align 2
# estado: [0] gols jogador, [4] gols CPU, [8] cartoes, [12] tempo
estado:      .word 0, 0, 0, 0

# matriz 4x2 de chances (%)
chances:     .word 60, 30,   40, 50,   100, 60,   40, 55

# vetores fixos do modo de teste
seq_evento:  .word 0, 2, 1, 2, 3, 0
seq_sorteio: .word 59, 70, 45, 30, 50, 60
modo_teste:  .word 0

# vetores de enderecos das strings
txt_evento:  .word s_ev0, s_ev1, s_ev2, s_ev3
txt_jogada:  .word s_j00, s_j01, s_j10, s_j11, s_j20, s_j21, s_j30, s_j31
txt_sucesso: .word s_ok00, s_ok01, s_ok10, s_ok11, s_ok20, s_ok21, s_ok30, s_ok31
txt_falha:   .word s_f0, s_f1, s_f2, s_f3

buf:         .space 16

.text
.globl main


#main e leitura de entrada
main:
    # 1. Mostra titulo e le modo de jogo (0, 1 ou 2)
    la    $a0, s_titulo
    li    $v0, 4
    syscall

    la    $a0, s_modo
    li    $a1, 0               # minimo = 0
    li    $a2, 2               # maximo = 2
    jal   lerOpcao
    beqz  $v0, main_tchau      # 0 = encerra antes de comecar

    # 2. Ativa modo de teste (1) ou inicializa sorteio aleatorio (2)
    li    $t0, 1
    bne   $v0, $t0, main_aleat
    la    $t1, modo_teste
    sw    $t0, 0($t1)          # modo_teste = 1
    j     main_jogo

main_aleat:
    li    $v0, 30              # pega hora do sistema
    syscall
    move  $a1, $a0             # usa hora como semente
    li    $a0, 0
    li    $v0, 40              # configura gerador aleatorio
    syscall

    # 3. Roda os 6 turnos da partida
main_jogo:
    li    $s0, 0               # $s0 = turno atual (0 a 5)

main_loop:
    li    $t0, N_TURNOS
    bge   $s0, $t0, main_fim   # jogou 6 turnos -> fim de jogo

    jal   imprimirPlacar       # mostra placar antes do lance

    move  $a0, $s0             # passa turno atual
    jal   jogarTurno
    beqz  $v0, main_saiu       # jogador digitou 0 -> encerra partida

    # Soma 15 minutos no tempo e vai para o proximo turno
    la    $t0, estado
    lw    $t1, 12($t0)
    addi  $t1, $t1, MIN_TURNO
    sw    $t1, 12($t0)

    addi  $s0, $s0, 1          # turno++
    jal   verificarExpulsao
    bnez  $v0, main_expulsao
    j     main_loop

main_expulsao:
    move  $a0, $s0
    jal   simularRestantePartida
    j     main_fim

    # 4. Encerramentos possiveis
main_saiu:
    jal   imprimirPlacar
    la    $a0, s_saiu
    li    $v0, 4
    syscall
    j     main_exit

main_fim:
    jal   imprimirPlacar
    jal   imprimirResultado
    j     main_exit

main_tchau:
    la    $a0, s_tchau
    li    $v0, 4
    syscall

main_exit:
    li    $v0, 10              # encerra o programa
    syscall

# Le e valida um digito entre $a1 (min) e $a2 (max) -> retorna em $v0
lerOpcao:
    addiu $sp, $sp, -16
    sw    $ra, 0($sp)
    sw    $s0, 4($sp)
    sw    $s1, 8($sp)
    sw    $s2, 12($sp)

    move  $s0, $a0
    move  $s1, $a1
    move  $s2, $a2

lerOpcao_loop:
    move  $a0, $s0
    li    $v0, 4
    syscall

    la    $a0, buf
    li    $a1, 16
    li    $v0, 8
    syscall

    la    $t2, buf
    lb    $t0, 0($t2)
    lb    $t1, 1($t2)

    addi  $t3, $s1, 48
    addi  $t4, $s2, 48

    blt   $t0, $t3, lerOpcao_inv
    bgt   $t0, $t4, lerOpcao_inv

    li    $t5, 10
    beq   $t1, $t5, lerOpcao_ok
    beqz  $t1, lerOpcao_ok

lerOpcao_inv:
    la    $a0, s_invalida
    li    $v0, 4
    syscall
    j     lerOpcao_loop

lerOpcao_ok:
    subi  $v0, $t0, 48

    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    lw    $s1, 8($sp)
    lw    $s2, 12($sp)
    addiu $sp, $sp, 16
    jr    $ra

# Sorteia numero de 0 a $a2-1 (ou pega de seq[$a0] no modo teste) -> $v0
sortear:
    la    $t0, modo_teste
    lw    $t1, 0($t0)
    beqz  $t1, sortear_aleat

    sll   $t2, $a0, 2          # turno * 4
    add   $t2, $a1, $t2
    lw    $v0, 0($t2)          # retorna seq[turno]
    jr    $ra

sortear_aleat:
    move  $a1, $a2
    li    $a0, 0
    li    $v0, 42
    syscall
    move  $v0, $a0
    jr    $ra

# Busca chance (%) na matriz: chances[$a0][$a1 - 1] -> $v0
chanceDe:
    sll   $t0, $a0, 1          # evento * 2
    addi  $t1, $a1, -1         # jogada - 1
    add   $t0, $t0, $t1        # evento*2 + (jogada - 1)
    sll   $t0, $t0, 2          # * 4 bytes

    la    $t2, chances
    add   $t2, $t2, $t0
    lw    $v0, 0($t2)
    jr    $ra

# Espera 1.5s para dar suspense (ignorado no modo de teste)
pausa:
    la    $t0, modo_teste
    lw    $t1, 0($t0)
    bnez  $t1, pausa_fim

    li    $a0, PAUSA_MS
    li    $v0, 32
    syscall

pausa_fim:
    jr    $ra


#jogarTurno onde chama as funções

#aqui eh onde as funções são chamadas para o jogo funcionar

jogarTurno:
#s0 eh o turno
#s1 eh o evento
#s2 eh o sorteio da chance de sucesso
#s3 jogada

  addiu $sp, $sp, -20 #alocacao de pilha para armazenamento dos resultados anteriores
  sw $ra, 0($sp)
  sw $s0, 4($sp)
  sw $s1, 8($sp)
  sw $s2, 12($sp)
  sw $s3, 16($sp)

  move $s0, $a0

  #chamar a funcao sortear para evento
  la $a1, seq_evento
  li $a2, 4 
  jal sortear
  move $s1, $v0 #move o resultado de sortear que está em $v0 para $s1

#chamar a funcao sortear para chance de sucesso ou não
  move $a0, $s0
  la $a1, seq_sorteio
  li $a2, 100
  jal sortear
  move $s2, $v0 #armazena resultado

#imprime o evento atual para p jogador
  move $a0, $s1 #passa o evento sorteado para $a1 para imprimir as informacoes
  jal imprimirEvento

 #chamada de lerOpcao 
  la $a0, s_acao
  li $a1, 0
  li $a2, 2
  jal lerOpcao

  beqz $v0, sair_jogarTurno

  move $s3, $v0 #jogada do jogador

  jal pausa

  move $a0, $s1
  move $a1, $s3
  jal chanceDe

  #testa se sucesso, ou seja, se $s2 < $v0
  slt $t1, $s2, $v0
  
  move $a0, $s1 #evento
  move $a1, $s3 #jogada escolhida
  move $a2, $t1 #0 se falha ou 1, se sucesso

  jal aplicarResultado
  li $v0, 1 #avisa ao main o turno concluido
  
  sair_jogarTurno:
  lw $ra, 0($sp)
  lw $s0, 4($sp)
  lw $s1, 8($sp)
  lw $s2, 12($sp)
  lw $s3, 16($sp)
  addiu $sp, $sp, 20
  jr $ra

#aplicarResultado: Narra resultado ($a0 = evento, $a1 = jogada, $a2 = sucesso) e atualiza estado
aplicarResultado:
    move  $t0, $a0

    li    $v0, 4
    la    $a0, s_seta
    syscall

    beqz  $a2, falhou

    sll   $t2, $t0, 1
    li    $t3, 1
    sub   $t4, $a1, $t3
    add   $t5, $t2, $t4
    sll   $t6, $t5, 2

    la    $t8, txt_sucesso
    add   $t8, $t8, $t6
    lw    $t7, 0($t8)
    li    $v0, 4
    move  $a0, $t7
    syscall

    bne   $t0, 2, gol_jogador
    beq   $a1, 1, falta_tatica
    jr    $ra

falta_tatica:
    la    $t9, estado
    lw    $t1, 8($t9)
    addi  $t1, $t1, 1
    sw    $t1, 8($t9)

    blt   $t1, 2, amarelo

    li    $v0, 4
    la    $a0, s_expulso
    syscall

    la    $t9, estado
    lw    $t1, 4($t9)
    addi  $t1, $t1, 1
    sw    $t1, 4($t9)
    jr    $ra

amarelo:
    jr    $ra

gol_jogador:
    la    $t9, estado
    lw    $t1, 0($t9)
    addi  $t1, $t1, 1
    sw    $t1, 0($t9)
    jr    $ra

falhou:
    li    $t6, 2
    sll   $t2, $t0, 2

    la    $t3, txt_falha
    add   $t4, $t3, $t2
    lw    $t5, 0($t4)
    li    $v0, 4
    move  $a0, $t5
    syscall

    beq   $t0, $t6, ataque_cpu
    jr    $ra

ataque_cpu:
    la    $t7, estado
    lw    $t8, 4($t7)
    addi  $t8, $t8, 1
    sw    $t8, 4($t7)
    jr    $ra

# Imprime tempo, placar e cartoes lendo o vetor estado
imprimirPlacar:
    la    $t0, estado

    la    $a0, s_linha
    li    $v0, 4
    syscall

    la    $a0, s_tempo
    li    $v0, 4
    syscall

    lw    $a0, 12($t0)         # estado[3] = tempo
    li    $v0, 1
    syscall

    la    $a0, s_min
    li    $v0, 4
    syscall

    lw    $a0, 0($t0)          # estado[0] = gols jogador
    li    $v0, 1
    syscall

    la    $a0, s_x
    li    $v0, 4
    syscall

    lw    $a0, 4($t0)          # estado[1] = gols CPU
    li    $v0, 1
    syscall

    la    $a0, s_cpu
    li    $v0, 4
    syscall

    lw    $a0, 8($t0)          # estado[2] = cartoes
    li    $v0, 1
    syscall

    la    $a0, s_linha
    li    $v0, 4
    syscall

    jr    $ra

# Imprime titulo do lance ($a0) e as 2 opcoes com suas chances
imprimirEvento:
    addiu $sp, $sp, -12
    sw    $ra, 0($sp)
    sw    $s0, 4($sp)          # evento
    sw    $s1, 8($sp)          # jogada (1 e 2)

    move  $s0, $a0

    sll   $t0, $s0, 2
    la    $t1, txt_evento
    add   $t1, $t1, $t0
    lw    $a0, 0($t1)
    li    $v0, 4
    syscall

    li    $s1, 1

imprimirEvento_loop:
    li    $t0, 2
    bgt   $s1, $t0, imprimirEvento_fim

    move  $a0, $s1
    li    $v0, 1
    syscall

    la    $a0, s_traco
    li    $v0, 4
    syscall

    sll   $t1, $s0, 1
    addi  $t2, $s1, -1
    add   $t1, $t1, $t2
    sll   $t1, $t1, 2
    la    $t3, txt_jogada
    add   $t3, $t3, $t1
    lw    $a0, 0($t3)
    li    $v0, 4
    syscall

    la    $a0, s_abre
    li    $v0, 4
    syscall

    move  $a0, $s0
    move  $a1, $s1
    jal   chanceDe

    move  $a0, $v0
    li    $v0, 1
    syscall

    la    $a0, s_fecha
    li    $v0, 4
    syscall

    addi  $s1, $s1, 1
    j     imprimirEvento_loop

imprimirEvento_fim:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    lw    $s1, 8($sp)
    addiu $sp, $sp, 12
    jr    $ra

# Compara gols do jogador (estado[0]) e CPU (estado[1]) no apito final
imprimirResultado:
    la    $t0, estado
    lw    $t1, 0($t0)          # gols jogador
    lw    $t2, 4($t0)          # gols CPU

    blt   $t1, $t2, resultado_perdeu
    bgt   $t1, $t2, resultado_venceu

resultado_empate:
    li    $v0, 4
    la    $a0, s_empate
    syscall
    jr    $ra

resultado_venceu:
    li    $v0, 4
    la    $a0, s_venceu
    syscall
    jr    $ra

resultado_perdeu:
    li    $v0, 4
    la    $a0, s_perdeu
    syscall
    jr    $ra


# Verifica se o jogador foi expulso
verificarExpulsao:
    la   $t0, estado
    lw   $t1, 8($t0)

    li   $v0, 0
    blt  $t1, 2, verificar_fim
    li   $v0, 1

verificar_fim:
    jr   $ra


# Simula os turnos restantes apos a expulsao
# $a0 = proximo turno
simularRestantePartida:
    addiu $sp, $sp, -8
    sw    $ra, 0($sp)
    sw    $s0, 4($sp)
    move  $s0, $a0
    la    $a0, s_sem_jogador
    li    $v0, 4
    syscall

simular_loop:
    bge   $s0, N_TURNOS, simular_fim
    jal   imprimirPlacar
    # Sorteia um numero entre 0 e 99
    move  $a0, $s0
    la    $a1, seq_sorteio
    li    $a2, 100
    jal   sortear
    # Verifica se o adversario marcou
    bge   $v0, CHANCE_CPU, simular_erro
    jal   ataque_cpu
    la    $a0, s_cpu_gol
    j     simular_avancar

simular_erro:
    la    $a0, s_cpu_erro

simular_avancar:
    li    $v0, 4
    syscall
    # Avanca 15 minutos
    la    $t0, estado
    lw    $t1, 12($t0)
    addi  $t1, $t1, MIN_TURNO
    sw    $t1, 12($t0)
    addi  $s0, $s0, 1
    # Delay de 3 segundos entre os turnos
    li    $a0, 3000
    li    $v0, 32
    syscall
    j     simular_loop

simular_fim:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra