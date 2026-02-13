#һ��ʼ���鿪��̫���ˣ���ʵ������Ϊϡ����󣬸�������Ҫ������һ������ô��

# int n, m, i, j, a, k=0;
#    t0 t1 s0 s1 t2 t3
# int r[2500],c[2500],v[2500];
#    t7      t8       t9
# scanf("%d",&n);
# scanf("%d",&m);
# for(i=0;i<n;i++)
# 	for(j=0;j<m;j++){
# 		scanf("%d",&a);
# 		if(a!=0){
# 			r[k]=i;
# 			c[k]=j;
# 			v[k]=a;
# 			k++;
# 		}
# 	}

# for(i=k-1;i>=0;i--)
# 	printf("%d %d %d\n",r[i],c[i],v[i]);
# return 0;

.data
r:.space 4000
c:.space 4000
v:.space 4000
space:.asciiz " "
line:.asciiz "\n"
.text
# scanf("%d",&n);
li $v0,5
syscall
move $t0,$v0 #t0������n
# scanf("%d",&m);
li $v0,5
syscall
move $t1,$v0 #t1������m

la $s2,r
la $s3,c
la $s4,v
li $t3,0


# for(i=0;i<n;i++)
li $s0,0 #i=0
fori:
	slt $t4,$s0,$t0
	beq $t4,$0,fori_end
	#for(j=0;j<m;j++)
	li $s1,0
	forj:
		slt $t4,$s1,$t1
		beq $t4,$0,forj_end
		
		#scanf("%d",&a);
		li $v0,5
		syscall
		move $t2,$v0
		#if(a!=0)
		sne $t4,$t2,$0
		beq $t4,$0,end
#			r[k]=i;
# 			c[k]=j;
# 			v[k]=a;
# 			k++;
			sw $s0,0($s2)
			sw $s1,0($s3)
			sw $t2,0($s4)
			
			addi $s2,$s2,4
			addi $s3,$s3,4
			addi $s4,$s4,4
			addi $t3,$t3,1
		
		end:
		addi $s1,$s1,1
		j forj
	forj_end:
	addi $s0,$s0,1
	j fori
fori_end:

#for(i=k-1;i>=0;i--)
move $s0,$t3


for3:
	subi $s2,$s2,4
	subi $s3,$s3,4
	subi $s4,$s4,4
	subi $s0,$s0,1
	
	slt $t4,$s0,$0
	bne $t4,$0,for3_end
	#printf("%d %d %d\n",r[i],c[i],v[i]);
	
	lw $a0,0($s2)
	addi $a0,$a0,1
	li $v0,1
	syscall
	
	la $a0,space
	li $v0,4
	syscall
	
	lw $a0,0($s3)
	addi $a0,$a0,1
	li $v0,1
	syscall
	
	la $a0,space
	li $v0,4
	syscall

	lw $a0,0($s4)
	li $v0,1
	syscall
	
	la $a0,line
	li $v0,4
	syscall
	
	j for3
for3_end:

li $v0,10
syscall
