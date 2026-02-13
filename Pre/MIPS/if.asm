.data
s1:.asciiz"a is less than b"
s2:.asciiz"a is bigger than b"
.text
li $t0 500 #a
li $t1 200 #b
slt $t2,$t0,$t1 #if(t0<t1)t2=1
beq $t2,$0,if
j else
if:
la $a0,s2 
li $v0,4
syscall
j return
else:
la $a0,s1 
li $v0,4
syscall
return:
li $v0,10
syscall