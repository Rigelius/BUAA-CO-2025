.macro return
	li $v0,10
	syscall
.end_macro

.macro getInt(%int)
	li $v0,5
	syscall
	move %int,$v0
.end_macro

.macro printInt(%int)
	move $a0,%int
	li $v0,1
	syscall
.end_macro

.macro push(%src)
	addi $sp,$sp,-4
	sw %src,0($sp)
.end_macro

.macro pop(%des)
	lw %des,0($sp)
	addi $sp,$sp,4
.end_macro

.macro getInd1(%ans,%i) 
	move %ans,%i
	sll %ans,%ans,2
.end_macro

.macro getInd2(%ans,%i,%j) #8*i+j，即二维矩阵偏移量
	sll %ans,%i,3
	add %ans,%ans,%j
	sll %ans,%ans,2
.end_macro

.data
G:.space 256
book:.space 32

.text
#s0是G,s1是book,s2是m,s3是n,s4是ans
#t0是i,t1是x,t2是y,t3是临时变量
getInt($s3)
getInt($s2)
la $s0,G
la $s1,book

li $t0,0
for:
	slt $t3,$t0,$s2
	beq $t3,$0,for_end
	getInt($t1)
	getInt($t2)
	subi $t1,$t1,1
	subi $t2,$t2,1
	li $t4,1 #一会sw t4,0(address)
	
	getInd2($t3,$t1,$t2)
	add $t3,$t3,$s0
	sw $t4,0($t3)
	
	getInd2($t3,$t2,$t1)
	add $t3,$t3,$s0
	sw $t4,0($t3)
	
	addi $t0,$t0,1
	j for
for_end:
li $a0,0
li $s4,0
jal dfs

printInt($s4)
return

dfs:
push($ra)
push($a0)
#t6是x,t5是flag,t3是临时变量
#book[x] = 1;
move $t6,$a0
getInd1($t3,$t6)
add $t3,$t3,$s1
li $t4,1
sw $t4,0($t3)
#flag = 1
li $t5,1
#for (i = 0; i < n; i++) 
li $t0,0
for1:
	slt $t3,$t0,$s3
	beq $t3,$0,for1_end
	#flag &= book[i];
	getInd1($t3,$t0)
	add $t3,$t3,$s1
	lw $t3,0($t3)
	and $t5,$t5,$t3
	
	addi $t0,$t0,1
	j for1
for1_end:
getInd2($t3,$t6,$0)
add $t3,$t3,$s0
lw $t3,0($t3)
and $t3,$t3,$t5
beq $t3,$0,if_end
li $s4,1
pop($a0)
pop($ra)
jr $ra
if_end:
#for (i = 0; i < n; i++)
li $t0,0
for2:
	slt $t3,$t0,$s3
	beq $t3,$0,for2_end
	getInd1($t4,$t0)
	add $t4,$t4,$s1
	lw $t4,0($t4)
	seq $t4,$t4,$0
	getInd2($t3,$t6,$t0)
	add $t3,$t3,$s0
	lw $t3,0($t3)
	and $t4,$t4,$t3
	beq $t4,$0,if2_end
		#dfs(i);
		push($t0)
		#这两处push和pop我一开始没想到，这里需要将x和i保存到栈中
		push($t6)
		move $a0,$t0
		jal dfs
		pop($t6)
		pop($t0)
	if2_end:
	addi $t0,$t0,1
	j for2
for2_end:
getInd1($t3,$t6)
add $t3,$t3,$s1
sw $0,0($t3)

pop($a0)
pop($ra)
jr $ra
