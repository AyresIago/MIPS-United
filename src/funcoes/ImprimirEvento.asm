# imprimirEvento(a0 = evento 0 a 3)
# Imprime o titulo do lance e as 2 jogadas com a chance de cada uma.

imprimirEvento:
    addiu $sp, $sp, -12
    sw    $ra, 0($sp)
    sw    $s0, 4($sp)         # evento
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

    move  $a0, $v0            # imprime a chance
    li    $v0, 1
    syscall

    la    $a0, s_fecha   
    li    $v0, 4
    syscall

    addi  $s1, $s1, 1           # proxima jogada
    j     imprimirEvento_loop

imprimirEvento_fim:
    lw    $ra, 0($sp)
    lw    $s0, 4($sp)
    lw    $s1, 8($sp)
    addiu $sp, $sp, 12
    jr    $ra
