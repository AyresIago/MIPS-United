#  imprimirResultado: compara gols do jogador (estado + 0) com gols da CPU (estado + 4) e imprime vitoria, derrota ou empate.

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
