.eqv n,$s0
.eqv m,$s1

.macro readInt(%int)
	li $v0,5
	syscall
	move %int,$v0
.end_macro

.macro print(%str)
.data
_str:.asciiz %str
.text
la $a0,_str
li $v0,4
syscall
.end_macro

.macro print(%int,%sep)
.data
_str:.asciiz %sep
.text
move $a0,%int
li $v0,1
syscall
la $a0,_str
li $v0,4
syscall
.end_macro

#for(%reg=%startReg;%reg<%endReg;%reg++)
.macro for(%reg,%startReg,%endReg,%startLable,%endLable)
li %reg,%startReg
%startLable:
bge %reg,%endReg,%endLable
.end_macro

.macro for_end(%reg,%startLable,%endLable)
addi %reg,%reg,1
j %startLable
%endLable:
.end_macro

.text
li m,10
li n,10
for($t0,1,m,b1,e1)
	addi $t3,$t0,1
	for($t1,1,$t3,b2,e2)
		mult $t0,$t1
		mflo $t2
		print($t0,"*")
		print($t1,"=")
		print($t2," ")
	for_end($t1,b2,e2)
	print("\n")
for_end($t0,b1,e1)
