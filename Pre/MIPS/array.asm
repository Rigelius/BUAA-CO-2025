#先读入n，再读入n个数，存入数组，再按顺序输出
#int i,n;
#int a[];
#for(i=0;i<n;i++)scanf("%d",&a[i]);
#for(i=0;i<n;i++)printf("%d\n",a[i]);
.data
a:.space 100 #最多25个数
space:.asciiz " "
print:.asciiz "The numbers are:\n"
.text
#读入n
li $v0,5
syscall
move $t0,$v0 #t0是总数n
li $t1,0     #t1是下标i
la $t4,a
for1:
	slt $t2,$t1,$t0 #if(t1<t0)t2=1
	beq $t2,$0,t #t2是布尔值
	#存入数组
	li $v0,5
	syscall
	move $t3,$t1
	sll $t3,$t3,2 #t3是数组偏移量
	
	add $t3,$t3,$t4
	sw $v0,0($t3) #这里不能直接用a
	
	addi $t1,$t1,1
	j for1

t:
la $a0,print
li $v0,4
syscall
li $t1,0
la $t4,a
for2:
	
	slt $t2,$t1,$t0 #if(t1<t0)t2=1
	beq $t2,$0,return #t2是布尔值
	
	
	move $t3,$t1
	sll $t3,$t3,2 #t3是数组偏移量
	
	add $t3,$t3,$t4
	lw $a0,0($t3) #这里不能直接用a
	li $v0 1
	syscall
	
	la $a0,space
	li $v0,4
	syscall
	
	addi $t1,$t1,1
	j for2

return:
li $v0 10
syscall
	




