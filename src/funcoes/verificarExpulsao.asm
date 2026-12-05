# Verifica se o jogador foi expulso
# Retorna 0 = nao expulso, 1 = expulso

verificarExpulsao:
    la   $t0, estado
    lw   $t1, 8($t0)

    li   $v0, 0
    blt  $t1, 2, verificar_fim
    li   $v0, 1

verificar_fim:
    jr   $ra