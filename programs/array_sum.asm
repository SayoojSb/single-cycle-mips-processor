# Sum four signed words at byte addresses 0,4,8,12; store sum at 16.
# This subset has no delay slots. Initial memory: 4, 7, -2, 9.
addi $1,$0,0       # pointer
addi $2,$0,4       # count
addi $3,$0,0       # sum
loop: lw $4,0($1)
add $3,$3,$4
addi $1,$1,4
addi $2,$2,-1
beq $2,$0,done
beq $0,$0,loop
done: sw $3,16($0)
halt: j halt
