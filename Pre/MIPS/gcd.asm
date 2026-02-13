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

.macro return
	li $v0,10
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

#gcd(a,b){
#	if(b==0)return a;
#	else return gcd(b,a%b);
#}

#s0是a,s1是b
.text
getInt($s0)
getInt($s1)

move $a0,$s0
move $a1,$s1
jal gcd
move $s0,$v0
printInt($s0)
return

gcd:
	push($ra)
	push($t0)
	push($t1)
	
	move $t0,$a0
	move $t1,$a1
	
	bne $t1,$0,else
	if:
		move $v0,$t0
		j if_end
	else:
		move $t2,$t1 #t2保存一下b(t1)的值
		div $t0,$t1
		mfhi $a1
		move $a0,$t2
		jal gcd
	if_end:
		pop($t1)
		pop($t0)
		pop($ra)
		jr $ra
