.eqv n,$s0
.eqv i,$s1
.eqv a,$s2 
.eqv t,$s3
.eqv ind,$s4
.eqv k,$s5
.eqv t1,$t1
.eqv t2,$t2
.eqv a1,$t3
.eqv a2,$t4

.macro readInt(%int)
	li $v0,5
	syscall
	move %int,$v0
.end_macro
.macro printInt(%int,%sep)
	.data
	str:.asciiz %sep
	.text

	move $a0,%int
	li $v0,1
	syscall
	
	la $a0,str
	li $v0,4
	syscall
.end_macro
.data

arr:.space 400
space:.asciiz "\n"
.text
readInt(n)
la a,arr
move i,$0
for:
	slt t,i,n
	beq t,$0,for_end
	
	readInt(t)
	sll ind,i,2
	add ind,ind,a
	sw t,0(ind)
	
	add i,i,1
	j for
for_end:
#for(i=0;i<n;i++)
#	for(k=0;k<n-1;k++){
#		if(a[k]>a[k+1]){
#			t=a[k];
#			a[k]=a[k+1];
#			a[k+1]=t;
#		}
#	}
move i,$0
fori:
	slt t,i,n
	beq t,$0,fori_end
	
	move k,$0
	fork:
		sub t,n,1
		slt t,k,t
		beq t,$0,fork_end
		
		move t1,k
		sll t1,t1,2
		add t1,t1,a
		move a1,t1
		lw t1,0(t1)
		
		move t2,k
		add t2,t2,1
		sll t2,t2,2
		add t2,t2,a
		move a2,t2
		lw t2,0(t2)
		
		sgt t,t1,t2
		beq t,$0,if_end
		if:
			#t=a[k];
			move t,t1
			#a[k]=a[k+1];
			sw t2,0(a1)
			#a[k+1]=t;
			sw t,0(a2)
		if_end:
		
		add k,k,1
		j fork
	fork_end:
	add i,i,1
	j fori
fori_end:

li i,0
for2:
	slt t,i,n
	beq t,$0,for2_end
	
	move t,i
	sll t,t,2
	add t,t,a
	lw t,0(t)
	printInt(t,"\n")
	
	add i,i,1
	j for2
for2_end:
#return
li $v0 10
syscall
	
	
