.eqv N_TURNOS    6
.eqv MIN_TURNO   15
.eqv CHANCE_CPU  60
.eqv BONUS_MORAL 20
.eqv PENAL_MORAL -10
.eqv QTD_EVENTOS 6

.data
# Mensagens gerais e placar
s_titulo:       .asciiz "=== FUTEBOL MIPS ===\n"
s_modo:         .asciiz "Modo de teste (sorteios fixos)? 1-Sim 2-Nao 0-Sair: "
s_acao:         .asciiz "Acao (0 = sair): "
s_invalida:     .asciiz "Opcao invalida. Digite um numero de 0 a 2.\n"
s_tchau:        .asciiz "Ate a proxima!\n"
s_saiu:         .asciiz "\nPartida encerrada pelo usuario.\n"
s_linha:        .asciiz "\n=============================\n"
s_tempo:        .asciiz "  TEMPO: "
s_min:          .asciiz " MIN\n  JOGADOR "
s_x:            .asciiz " x "
s_cpu:          .asciiz " COMPUTADOR\n  Cartoes amarelos: "
s_moral_alta:   .asciiz "\n  Status: Moral elevada!"
s_moral_baixa:  .asciiz "\n  Status: Moral baixa!"
s_venceu:       .asciiz "\nAPITO FINAL! VOCE VENCEU A PARTIDA!\n"
s_perdeu:       .asciiz "\nAPITO FINAL! VOCE PERDEU...\n"
s_empate:       .asciiz "\nAPITO FINAL! EMPATE SUADO!\n"
s_expulso:      .asciiz ">>> SEGUNDO AMARELO! EXPULSAO! O adversario marca de penalti.\n"
s_ganhou_moral: .asciiz ">>> GOLACO! A moral do time esta elevada para o proximo lance!\n"
s_perdeu_moral: .asciiz ">>> O erro abalou a equipe! A moral do time caiu para o proximo lance.\n"
s_seta:         .asciiz "\n>>> "
s_traco:        .asciiz " - "
s_abre:         .asciiz " ("
s_fecha:        .asciiz "%)\n"

# Expulsao
s_sem_jogador:  .asciiz "\nJogador expulso! Simulando restante da partida.\n"
s_cpu_gol:      .asciiz "\nO adversario marcou um gol!\n"
s_cpu_erro:     .asciiz "\nO adversario atacou, mas nao marcou.\n"

# Lances (eventos 0 a 5)
s_ev0:  .asciiz "\n> CONTRA-ATAQUE! A defesa adversaria esta desarrumada.\n"
s_ev1:  .asciiz "\n> FALTA NA ENTRADA DA AREA!\n"
s_ev2:  .asciiz "\n> PERIGO! O adversario esta invadindo sua area!\n"
s_ev3:  .asciiz "\n> ESCANTEIO PARA O SEU TIME!\n"
s_ev4:  .asciiz "\n> REBOTE NA ENTRADA DA AREA! A bola sobrou limpa!\n"
s_ev5:  .asciiz "\n> CONTRA-ATAQUE DO ADVERSARIO! Eles vem em velocidade!\n"

# Jogadas (PADRAO: Opcao 1 = Segura | Opcao 2 = Arriscada / Menor chance)
s_j00:  .asciiz "Tocar rapido"
s_j01:  .asciiz "Chutar de longe"
s_j10:  .asciiz "Cruzar na area"
s_j11:  .asciiz "Bater direto pro gol"
s_j20:  .asciiz "Falta tatica (cartao amarelo)"
s_j21:  .asciiz "Tentar desarmar limpo"
s_j30:  .asciiz "Jogada ensaiada curta"
s_j31:  .asciiz "Cobrar na area"
s_j40:  .asciiz "Dominar e bater colocado"
s_j41:  .asciiz "Chutar de primeira (voleio)"
s_j50:  .asciiz "Puxar camisa (cartao amarelo)"
s_j51:  .asciiz "Dar carrinho na bola"

# Textos de sucesso (alinhados com a ordem das jogadas)
s_ok00: .asciiz "GOL LINDISSIMO DE PASSE!\n"
s_ok01: .asciiz "UM GOLACO DE FORA DA AREA!\n"
s_ok10: .asciiz "CABECADA PRO FUNDO DA REDE! GOL!\n"
s_ok11: .asciiz "NA GAVETA! GOL DE FALTA!\n"
s_ok20: .asciiz "Voce parou o ataque, mas tomou CARTAO AMARELO!\n"
s_ok21: .asciiz "DESARME PERFEITO! Voce recuperou a bola.\n"
s_ok30: .asciiz "JOGADA INTELIGENTE! Chute cruzado e GOL!\n"
s_ok31: .asciiz "GOL DE CABECA APOS COBRANCA ALTA!\n"
s_ok40: .asciiz "CHUTE COLOCADO NO CANTINHO! GOL!\n"
s_ok41: .asciiz "PINTURA! QUE VOLEIO ESPETACULAR! GOL!\n"
s_ok50: .asciiz "Voce matou o contra-ataque com falta e tomou CARTAO AMARELO!\n"
s_ok51: .asciiz "CARRINHO CIRURGICO! Bola recuperada sem falta!\n"

# Textos de falha (1 por evento)
s_f0:   .asciiz "O goleiro defendeu ou a zaga cortou!\n"
s_f1:   .asciiz "A bola bateu na barreira ou foi para fora.\n"
s_f2:   .asciiz "VOCE TOMOU UM DRIBLE DESCONCERTANTE... GOL DO ADVERSARIO!\n"
s_f3:   .asciiz "A zaga afastou o perigo.\n"
s_f4:   .asciiz "Isolou! A bola subiu demais e foi por cima do gol.\n"
s_f5:   .asciiz "VOCE ERROU O BOTE... O ADVERSARIO SAIU NA CARA DO GOL E MARCOU!\n"

# Dados alinhados em palavra
.align 2
# estado: [0] gols jogador, [4] gols CPU, [8] cartoes, [12] tempo, [16] moral (+20, 0 ou -10)
estado:      .word 0, 0, 0, 0, 0

# matriz 6x2 de chances (%) -> Coluna 1: Segura | Coluna 2: Arriscada
chances:     .word 60, 30,   55, 35,   100, 60,   55, 35,   55, 35,   100, 50

# vetores fixos do modo de teste
seq_evento:  .word 0, 2, 1, 5, 4, 3
seq_sorteio: .word 59, 70, 45, 30, 25, 60
modo_teste:  .word 0

# vetores de enderecos das strings (6 eventos, 12 jogadas, 12 sucessos, 6 falhas)
txt_evento:  .word s_ev0, s_ev1, s_ev2, s_ev3, s_ev4, s_ev5
txt_jogada:  .word s_j00, s_j01, s_j10, s_j11, s_j20, s_j21, s_j30, s_j31, s_j40, s_j41, s_j50, s_j51
txt_sucesso: .word s_ok00, s_ok01, s_ok10, s_ok11, s_ok20, s_ok21, s_ok30, s_ok31, s_ok40, s_ok41, s_ok50, s_ok51
txt_falha:   .word s_f0, s_f1, s_f2, s_f3, s_f4, s_f5

buf:         .space 16


#bitmap
digitos:
    .byte 7,5,5,5,7  # 0
    .byte 2,6,2,2,7  # 1
    .byte 7,1,7,4,7  # 2
    .byte 7,1,7,1,7  # 3
    .byte 5,5,7,1,1  # 4
    .byte 7,4,7,1,7  # 5
    .byte 7,4,7,5,7  # 6
    .byte 7,1,1,1,1  # 7
    .byte 7,5,7,5,7  # 8
    .byte 7,5,7,1,7  # 9
    .byte 5,0,2,0,5  # X


.text
.globl main

# main e leitura de entrada
main:
    la    $a0, s_titulo
    li    $v0, 4
    syscall

    la    $a0, s_modo
    li    $a1, 0               # minimo = 0
    li    $a2, 2               # maximo = 2
    jal   lerOpcao
    beqz  $v0, main_tchau      # 0 = encerra antes de comecar

    li    $t0, 1
    bne   $v0, $t0, main_aleat
    la    $t1, modo_teste
    sw    $t0, 0($t1)          # modo_teste = 1
    j     main_jogo

main_aleat:
    li    $a1, 12345           # semente fixa para rodar sem travar na sandbox
    li    $a0, 0
    li    $v0, 40              # configura gerador aleatorio
    syscall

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

# Busca chance (%) na matriz e soma o modificador de moral (entre 0% e 100%) -> $v0
chanceDe:
    sll   $t0, $a0, 1          # evento * 2
    addi  $t1, $a1, -1         # jogada - 1
    add   $t0, $t0, $t1        # evento*2 + (jogada - 1)
    sll   $t0, $t0, 2          # * 4 bytes

    la    $t2, chances
    add   $t2, $t2, $t0
    lw    $v0, 0($t2)          # chance base

    # Soma modificador de moral (estado[4]: +20, 0 ou -10)
    la    $t2, estado
    lw    $t3, 16($t2)
    add   $v0, $v0, $t3

    # Trava no minimo em 0%
    bge   $v0, $zero, chanceDe_max
    li    $v0, 0

chanceDe_max:
    # Trava no maximo em 100%
    li    $t4, 100
    ble   $v0, $t4, chanceDe_fim
    li    $v0, 100

chanceDe_fim:
    jr    $ra

# Pausa removida para evitar travamento na sandbox online
pausa:
    jr    $ra

# Controla cada turno do jogo
jogarTurno:
    addiu $sp, $sp, -24
    sw    $ra, 0($sp)
    sw    $s0, 4($sp)          # turno
    sw    $s1, 8($sp)          # evento
    sw    $s2, 12($sp)         # sorteio (0 a 99)
    sw    $s3, 16($sp)         # jogada
    sw    $s4, 20($sp)         # sucesso (0 ou 1)

    move  $s0, $a0

    # Sortear evento (0 a QTD_EVENTOS - 1)
    la    $a1, seq_evento
    li    $a2, QTD_EVENTOS
    jal   sortear
    move  $s1, $v0

    # Sortear numero de 0 a 99
    move  $a0, $s0
    la    $a1, seq_sorteio
    li    $a2, 100
    jal   sortear
    move  $s2, $v0

    # Imprime o evento atual para o jogador
    move  $a0, $s1
    jal   imprimirEvento

    # Chamada de lerOpcao
    la    $a0, s_acao
    li    $a1, 0
    li    $a2, 2
    jal   lerOpcao

    beqz  $v0, sair_jogarTurno

    move  $s3, $v0             # jogada do jogador

    jal   pausa

    move  $a0, $s1
    move  $a1, $s3
    jal   chanceDe

    # Testa se sucesso ($s2 < $v0) e guarda em $s4
    slt   $s4, $s2, $v0

    move  $a0, $s1             # evento
    move  $a1, $s3             # jogada escolhida
    move  $a2, $s4             # 0 se falha ou 1 se sucesso
    jal   aplicarResultado

    # 1. Zera a moral que estava ativa neste turno
    la    $t0, estado
    sw    $zero, 16($t0)

    # 2. Se falhou ($s4 == 0), moral cai 10% para o proximo lance
    beqz  $s4, caiu_moral

    # 3. Se acertou na defesa (eventos 2 ou 5), nao ganha bonus de moral
    li    $t2, 2
    beq   $s1, $t2, fim_moral
    li    $t2, 5
    beq   $s1, $t2, fim_moral

    # 4. Como toda jogada arriscada e sempre a Opcao 2 ($s3 == 2), basta testar isso
    li    $t2, 2
    beq   $s3, $t2, ganhou_moral
    j     fim_moral

caiu_moral:
    li    $t4, PENAL_MORAL
    sw    $t4, 16($t0)         # estado[4] = -10

    la    $a0, s_perdeu_moral
    li    $v0, 4
    syscall
    j     fim_moral

ganhou_moral:
    li    $t4, BONUS_MORAL
    sw    $t4, 16($t0)         # estado[4] = +20

    la    $a0, s_ganhou_moral
    li    $v0, 4
    syscall

fim_moral:
    li    $v0, 1               # avisa ao main o turno concluido

sair_jogarTurno:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    lw    $s1, 8($sp)
    lw    $s2, 12($sp)
    lw    $s3, 16($sp)
    lw    $s4, 20($sp)
    addiu $sp, $sp, 24
    jr    $ra

# Narra resultado ($a0 = evento, $a1 = jogada, $a2 = sucesso) e atualiza estado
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

    # Verifica se e evento de defesa (evento 2 ou evento 5)
    li    $t2, 2
    beq   $t0, $t2, defesa_sucesso
    li    $t2, 5
    beq   $t0, $t2, defesa_sucesso

    # Se nao e defesa, e gol do jogador!
    j     gol_jogador

defesa_sucesso:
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
    sll   $t2, $t0, 2

    la    $t3, txt_falha
    add   $t4, $t3, $t2
    lw    $t5, 0($t4)
    li    $v0, 4
    move  $a0, $t5
    syscall

    # Se falhou na defesa (evento 2 ou evento 5), gol do adversario
    li    $t6, 2
    beq   $t0, $t6, ataque_cpu
    li    $t6, 5
    beq   $t0, $t6, ataque_cpu
    jr    $ra

ataque_cpu:
    la    $t7, estado
    lw    $t8, 4($t7)
    addi  $t8, $t8, 1
    sw    $t8, 4($t7)
    jr    $ra

# Imprime tempo, placar, cartoes e status de moral lendo o vetor estado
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

    # Verifica estado da moral (estado[4]: > 0 elevada, < 0 baixa, == 0 normal)
    lw    $t1, 16($t0)
    bgtz  $t1, placar_moral_alta
    bltz  $t1, placar_moral_baixa
    j     placar_fim

placar_moral_alta:
    la    $a0, s_moral_alta
    li    $v0, 4
    syscall
    j     placar_fim

placar_moral_baixa:
    la    $a0, s_moral_baixa
    li    $v0, 4
    syscall

placar_fim:
    la    $a0, s_linha
    li    $v0, 4
    syscall

    j imprimirPlacarBitmap

# Imprime titulo do lance ($a0) e as 2 opcoes com suas chances base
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

    # Le diretamente da matriz chances para manter o modificador oculto na exibicao
    sll   $t1, $s0, 1
    addi  $t2, $s1, -1
    add   $t1, $t1, $t2
    sll   $t1, $t1, 2
    la    $t3, chances
    add   $t3, $t3, $t1
    lw    $a0, 0($t3)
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

# Simula os turnos restantes apos a expulsao ($a0 = proximo turno)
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

    move  $a0, $s0
    la    $a1, seq_sorteio
    li    $a2, 100
    jal   sortear

    bge   $v0, CHANCE_CPU, simular_erro
    jal   ataque_cpu
    la    $a0, s_cpu_gol
    j     simular_avancar

simular_erro:
    la    $a0, s_cpu_erro

simular_avancar:
    li    $v0, 4
    syscall

    la    $t0, estado
    lw    $t1, 12($t0)
    addi  $t1, $t1, MIN_TURNO
    sw    $t1, 12($t0)
    addi  $s0, $s0, 1
    j     simular_loop

simular_fim:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra

imprimirPlacarBitmap:
    addiu $sp, $sp, -8
    sw $ra, 0($sp)

    # Gols do jogador
    lw $a0, estado
    li $a1, 72
    jal desenhar

    # Separador X
    li $a0, 10
    li $a1, 88
    jal desenhar

    # Gols do adversario
    lw $a0, estado+4
    li $a1, 104
    jal desenhar

    lw $ra, 0($sp)
    addiu $sp, $sp, 8
    jr $ra


# Desenha um digito no Bitmap
# $a0 = numero
# $a1 = posicao

desenhar:
    la $t0, digitos
    mul $t1, $a0, 5
    add $t0, $t0, $t1

    li $t2, 0x10040000
    add $t2, $t2, $a1
    li $t3, 5

linha:
    lbu $t4, 0($t0)
    li $t5, 4

pixel:
    and $t6, $t4, $t5
    li $t7, 0
    beqz $t6, pintar
    li $t7, 0xFFFFFF

pintar:
    sw $t7, 0($t2)
    addi $t2, $t2, 4
    srl $t5, $t5, 1
    bnez $t5, pixel

    addi $t2, $t2, 52
    addi $t0, $t0, 1
    subi $t3, $t3, 1
    bnez $t3, linha

    jr $ra