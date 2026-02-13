.data	
ss: .space 100
.macro readInt(%int)
	li $v0,5
	syscall
	move %int,$v0
.end_macro
.macro printInt(%int)
	move $a0,%int
	li $v0,1
	syscall
.end_macro
.macro readChar(%char)
	li $v0,12
	syscall
	move %char,$v0
.end_macro
.macro return0
	li $v0,10
	syscall
.end_macro
.eqv n,$s0
.eqv i,$s1
.eqv k,$s2
.eqv s,$s3
.eqv t,$t0
.eqv t1,$t1
.eqv ans,$s4
.text
la s,ss
readInt(n)
li i,0
for:
	slt t,i,n
	beq t,$0,for_end
	
	add t1,s,i
	readChar(t)
	sb t,0(t1)
	
	add i,i,1
	j for
for_end:

#i=0,k=n-1,ans=1;
#while(i<k){
#	if(s[i]!=s[k]){
#		ans=0;break;
#	}
#	i++,k--;
#}
li i,0
sub k,n,1
li ans,1
while:
	slt t,i,k
	beq t,$0,while_end
	
	add t,s,i
	add t1,s,k
	lb t,0(t)
	lb t1,0(t1)
	if:
	beq t,t1,if_end
		li ans,0
		j while_end
	if_end:
	add i,i,1
	sub k,k,1
	j while
while_end:

printInt(ans)
return0