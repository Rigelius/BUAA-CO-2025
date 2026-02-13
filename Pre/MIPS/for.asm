# for(i=1;i<=n;i++)
# do_sth
.data
s1: .asciiz "HelloWorld\n"
.text
li $t1,5 #n
li $t2,1  #i

for:
slt $t3,$t1,$t2 #if(t1<t2)t3=1
xori $t3,$t3,1
beq $t3,$0,return


la $a0,s1
li $v0,4
syscall
addi $t2,$t2,1
j for

return:
li $v0,10
syscall
