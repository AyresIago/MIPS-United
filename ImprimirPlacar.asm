#imprimirPlacar: mostra tempo, placar e cartoes lendo o vetor estado
#    estado+0 = gols do jogador
#    estado+4 = gols da CPU
#    estado+8 = cartoes amarelos
#    estado+12 = tempo (min)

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
