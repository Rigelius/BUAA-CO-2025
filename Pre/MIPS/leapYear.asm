#return ((n%100!=0)&&(n%4==0))||(n%400==0)
#t1,t2,t3
.text
#读入n
li $v0,5
syscall
move $t0,$v0 #t0是n,t4是ans,t5是temp

li $t6,100
div $t0,$t6
mfhi $t5
sne $t1,$0,$t5
#slt $t1,$0,$t5

li $t6,4
div $t0,$t6
mfhi $t5
sne $t2,$0,$t5
xori $t2,$t2,1
#slt $t2,$0,$t5

li $t6,400
div $t0,$t6
mfhi $t5
sne $t3,$0,$t5
xori $t3,$t3,1
#slt $t3,$0,$t5

move $t4,$t1
and $t4,$t4,$t2
or $t4,$t4,$t3

move $a0,$t4
li $v0,1
syscall

li $v0,10
syscall



