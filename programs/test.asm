# No branch delay slots. Addresses are byte addresses.
addi $1,$0,5
addi $2,$0,-3
add  $3,$1,$2
sub  $4,$1,$2
and  $5,$1,$2
or   $6,$1,$2
slt  $7,$2,$1
sw   $3,0($0)
lw   $8,0($0)
beq  $8,$3,1       # taken; skip next
addi $10,$0,99
addi $9,$0,42
beq  $1,$2,1       # not taken
addi $11,$0,7
sw   $11,4($0)
j    17            # jump to byte address 68
addi $10,$0,88     # skipped
addi $0,$0,1       # zero register remains zero
j    18            # stop here by looping
nop
nop
nop
nop
nop
