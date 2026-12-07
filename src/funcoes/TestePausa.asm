.eqv PAUSA_MS 1500

.data
modo_teste: .word 1

s_t1_ini:   .asciiz "Teste 1 (modo_teste = 1): deve passar direto sem esperar...\n"
s_t1_fim:   .asciiz "OK! Passou instantaneamente.\n\n"
s_t2_ini:   .asciiz "Teste 2 (modo_teste = 0): aguarde 1.5 segundo...\n"
s_t2_fim:   .asciiz "OK! Pausa concluida.\n"

.text
.globl main

main:
    # Teste 1: modo_teste = 1 (nao pausa)
    la    $a0, s_t1_ini
    li    $v0, 4
    syscall

    jal   pausa

    la    $a0, s_t1_fim
    li    $v0, 4
    syscall

    # Altera modo_teste para 0
    la    $t0, modo_teste
    sw    $zero, 0($t0)

    # Teste 2: modo_teste = 0 (pausa 1500 ms)
    la    $a0, s_t2_ini
    li    $v0, 4
    syscall

    jal   pausa

    la    $a0, s_t2_fim
    li    $v0, 4
    syscall

    li    $v0, 10
    syscall


# pausa: espera PAUSA_MS, exceto no modo de teste

pausa:
    la    $t0, modo_teste
    lw    $t1, 0($t0)
    bnez  $t1, pausa_fim       # se modo_teste != 0, retorna direto

    li    $a0, PAUSA_MS
    li    $v0, 32
    syscall

pausa_fim:
    jr    $ra