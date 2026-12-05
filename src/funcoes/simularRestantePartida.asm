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

    # Delay entre os turnos
    li    $a0, 3000
    li    $v0, 32
    syscall

    j     simular_loop

simular_fim:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    addiu $sp, $sp, 8
    jr    $ra