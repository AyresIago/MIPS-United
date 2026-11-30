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

  beqz $v0, sair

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
  
  sair:
  lw $ra, 0($sp)
  lw $s0, 4($sp)
  lw $s1, 8($sp)
  lw $s2, 12($sp)
  lw $s3, 16($sp)
  addiu $sp, $sp, 20
  jr $ra