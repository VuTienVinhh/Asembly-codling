.data
	input_a: .asciiz "Please insert a: "
	input_b: .asciiz "Please insert b: "
	input_c: .asciiz "Please insert c: "
	one: .asciiz "There is one solution, x = "
	x1: .asciiz "x1 = "
	x2: .asciiz ", x2 = "
	none: .asciiz "There is no real solution\n"
	
	float_4: .float 4.0
	float_0: .float 0.0
	float_2: .float 2.0
	float_10000: .float 10000.0
.text
	# Prompt a
    	li $v0, 4
    	la $a0, input_a
    	syscall

    	li $v0, 6
    	syscall
    	mov.s $f12, $f0  # a -> $f12
    	
    	# Prompt b
    	li $v0, 4
    	la $a0, input_b
    	syscall

    	li $v0, 6
    	syscall
    	mov.s $f13, $f0 # b -> $f13
    	
    	# Prompt c
    	li $v0, 4
    	la $a0, input_c
    	syscall

    	li $v0, 6
    	syscall
    	mov.s $f14, $f0 # c -> $t14
    	
    	#b^2
    	mul.s $f1, $f13, $f13 # f1 = b^2
    	
    	#4ac
    	l.s $f2, float_4
    	mul.s $f3, $f12, $f14 # f3=ac
	mul.s $f4, $f2, $f3 # f4=4ac
    	
    	#D=b^2-4ac
    	sub.s $f5, $f1, $f4 #f5=D
    	
    	#check D<0
    	l.s $f6, float_0
	c.lt.s $f5, $f6 # if D < 0
	bc1t no_solution      
    	
    	#check D=0
    	c.eq.s $f5, $f6
	bc1t one_solution
    	
    	l.s $f14, float_2
    	sqrt.s $f7, $f5 # sqrt(D)
	neg.s $f8, $f13 # -b

	add.s $f9, $f8, $f7 # -b + sqrt(D)
	mul.s $f10, $f12, $f14 # 2a = a * 2
	div.s $f11, $f9, $f10 # x1 = (-b + sqrt(D)) / 2a

	sub.s $f12, $f8, $f7 # -b - sqrt(D)
	div.s $f13, $f12, $f10 # x2 = (-b - sqrt(D)) / 2a
	
	#lam tron
	l.s $f15, float_10000
	#x1
	mul.s $f11, $f11, $f15
	round.w.s $f11, $f11
	cvt.s.w $f11, $f11
	div.s $f11, $f11, $f15
	#x2
	mul.s $f13, $f13, $f15
	round.w.s $f13, $f13
	cvt.s.w $f13, $f13
	div.s $f13, $f13, $f15
	
	#printans
	li $v0, 4
    	la $a0, x1
    	syscall

	mov.s $f12, $f11
	li $v0, 2
	syscall

    	li $v0, 4
    	la $a0, x2
    	syscall

    	mov.s $f12, $f13
	li $v0, 2
	syscall

    	j exit
	

    	
no_solution:
	li $v0, 4
	la $a0, none
	syscall

one_solution:
	neg.s $f8, $f13 #-b 
	mul.s $f9, $f12, $f2  #2a
	div.s $f10, $f8, $f9 #x=-b/2a
	
	#lam tron
	l.s $f15, float_10000
	mul.s $f10, $f10, $f15
	round.w.s $f10, $f10
	cvt.s.w $f10, $f10
	div.s $f10, $f10, $f15
	
	#printans
	li $v0, 4
    	la $a0, one
    	syscall

    	mov.s $f12, $f10
	li $v0, 2
	syscall

    	j exit

exit:
	li $v0, 10
    	syscall	
	
    	
    	
    	
    	
