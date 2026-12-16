.data
welcome: .asciiz "Welcome to Chopsticks!\n\n"
tab: .asciiz "\t"
newline: .asciiz "\n"
twonl : .asciiz"\n\n"
p1_turn : .asciiz"player 1 (bottom)'s Turn:\n"
p2_turn : .asciiz"player 2(top)'s Turn:\n"
menu1: .asciiz "Enter 1 to split.\nEnter 2 to use left hand.\nEnter 3 to use right hand.\n"
menu2: .asciiz "Enter 2 to attack left hand.\nEnter 3 to attack right hand.\n"
illegal : .asciiz "ILLEGAL MOVE!\n"
p1_win : .asciiz "Player 1 (bottom) wins! \n"
P2_win : .asciiz "Player 2 (top) wins! \n"

.text
.globl main

main :
     li $s0,1
     li $s1,1
     li $s2,1
     li $s3,1
     li $s4,1

     li $v0,4
     la $a0,welcome
     syscall

     jal printBoard

gameloop:
     bgt $s0, $zero, checkp2
     bgt $s1, $zero, checkp2
     j p2wins

checkp2:
     bgt $s2, $zero , turnStart
     bgt $s3, $zero , turnStart
     j p1wins

turnStart:
     beq $s4, 1, printP1_turn
     li $v0, 4
     la $a0, p2_turn
     syscall
     j ask_choice

printP1_turn:
    li $v0, 4
    la $a0, p1_turn
    syscall          

ask_choice:
     li $v0, 4
     la $a0, menu1
     syscall
     li $v0,5
     syscall
     move $s5, $v0
     beq $s5, 1, doSplit

do_attack:
     li $v0, 4
     la $a0, menu2
     syscall
     
     li $v0, 5
     syscall
     move $s6, $v0
     beq $s4 , 2, p2_attack

p1_attack:
     beq $s5, 2, p1use_left
     move $t1, $s1
     j p1check_attacker
p1use_left:
     move $t1, $s0
p1check_attacker:
     beq $t1, $zero, illegal_move
     beq $s6, 2, p1_hit_p2left
     beq $s3, $zero  ,illegal_move
     add $s3, $s3 , $t1
     ble $s3, 4 , p1_p2R_OK
     addi $s3, $s3, -5
p1_p2R_OK:
     li $s4, 2
     j endturn

p1_hit_p2left:
     beq $s2, $zero , illegal_move
     add $s2, $s2 ,$t1
     ble $s2, 4 , p1_p2left_OK
     addi $s2, $s2, -5
p1_p2left_OK:
     li $s4, 2
     j endturn

p2_attack:
    beq $s5, 2, p2use_left
    move $t1, $s3
    j p2check_attacker
p2use_left:
    move $t1, $s2
p2check_attacker:
    beq $t1, $zero, illegal_move
    beq $s6, 2, p2_hit_p1left
    beq $s1, $zero, illegal_move
    add $s1, $s1, $t1
    ble $s1, 4, p2_p1right_OK
    addi $s1, $s1, -5
p2_p1right_OK:
    li $s4, 1
    j endturn        
p2_hit_p1left:
    beq $s0, $zero, illegal_move
    add $s0, $s0, $t1
    ble $s0, 4, p2_p1left_ok
    addi $s0, $s0, -5
p2_p1left_ok:
    li $s4, 1
    j endturn

doSplit:
    beq $s4, 2, p2_split
p1_split:
    beq $s0, $zero, p1_split_fromR
    beq $s1, $zero, p1_split_fromL
    j illegal_move
p1_split_fromR:
    beq $s1, 2, p1_split2
    beq $s1, 4, p1_split4
    j illegal_move
p1_split_fromL:
    beq $s0, 2, p1_split2
    beq $s0, 4, p1_split4
    j illegal_move
p1_split2:
    li $s0, 1
    li $s1, 1
    li $s4, 2
    j endturn
p1_split4:
    li $s0, 2
    li $s1, 2
    li $s4, 2
    j endturn
p2_split:
    beq $s2, $zero, p2_split_fromR
    beq $s3, $zero, p2_split_fromL
    j illegal_move

p2_split_fromR:
    beq $s3, 2, p2_split2
    beq $s3, 4, p2_split4
    j illegal_move
p2_split_fromL:
    beq $s2, 2, p2_split2
    beq $s2, 4, p2_split4
    j illegal_move

p2_split2:
    li $s2, 1
    li $s3, 1
    li $s4, 1
    j endturn
p2_split4:
    li $s2, 2
    li $s3, 2
    li $s4, 1
    j endturn

printBoard:
    li $v0, 1
    move $a0, $s3
    syscall
    li $v0, 4
    la $a0, tab
    syscall
    li $v0, 1
    move $a0, $s2
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    li $v0, 4
    la $a0, twonl
    syscall

    li $v0, 1
    move $a0, $s0
    syscall
    li $v0, 4
    la $a0, tab
    syscall
    li $v0, 1
    move $a0, $s1
    syscall

    li $v0, 4
    la $a0, twonl
    syscall

    jr $ra



illegal_move:
    li $v0, 4
    la $a0, illegal
    syscall
endturn:
    jal printBoard
    j gameloop

p1wins:
    li $v0, 4
    la $a0, p1_win
    syscall
    j exit
p2wins:
    li $v0, 4
    la $a0, P2_win
    syscall

exit:
    li $v0, 10
    syscall


