.data
prompt_a: .asciiz "Please insert a: "
prompt_b: .asciiz "Please insert b: "
prompt_c: .asciiz "Please insert c: "
prompt_d: .asciiz "Please insert d: "
prompt_e: .asciiz "Please insert e: "
prompt_u: .asciiz "Please insert upper bound u: "
prompt_v: .asciiz "Please insert lower bound v: "
result_msg: .asciiz "Result: "

float_0.5: .float 0.5

.text
    #a
    li $v0, 4
    la $a0, prompt_a
    syscall

    li $v0, 6
    syscall
    mov.s $f10, $f0 # store a in $f10

    #b
    li $v0, 4
    la $a0, prompt_b
    syscall

    li $v0, 6
    syscall
    mov.s $f11, $f0 # store b in $f11

    #c
    li $v0, 4
    la $a0, prompt_c
    syscall

    li $v0, 6
    syscall
    mov.s $f12, $f0 # store c in $f12

    #d
    li $v0, 4
    la $a0, prompt_d
    syscall

    li $v0, 6
    syscall
    mov.s $f13, $f0 # store d in $f13

    #e
    li $v0, 4
    la $a0, prompt_e
    syscall

    li $v0, 6
    syscall
    mov.s $f14, $f0 # store e in $f14

    #u
    li $v0, 4
    la $a0, prompt_u
    syscall

    li $v0, 6
    syscall
    mov.s $f15, $f0 # store u in $f15

    #v
    li $v0, 4
    la $a0, prompt_v
    syscall

    li $v0, 6
    syscall
    mov.s $f16, $f0 # store v in $f16     	
    
    #constants
    li $t0, 1000 # n = 1000                  
    mtc1 $t0, $f17
    cvt.s.w $f17, $f17 # float_1000           

    # h = (u - v) / n
    sub.s $f18, $f15, $f16 # u - v        
    div.s $f18, $f18, $f17 # h = (u - v) / n
    
#lam tron f18
li $t5, 10000
mtc1 $t5, $f30
cvt.s.w $f30, $f30
mul.s $f18, $f18, $f30
l.s $f31, float_0.5
add.s $f18, $f18, $f31
cvt.w.s $f18, $f18
cvt.s.w $f18, $f18
div.s $f18, $f18, $f30
            

    # d^4 + e^3
    mov.s $f1, $f13 # d               
    mul.s $f1, $f1, $f13 # d^2          
    mul.s $f1, $f1, $f13 # d^3         
    mul.s $f1, $f1, $f13 # d^4 in $f1         

    mov.s $f2, $f14 # e              
    mul.s $f2, $f2, $f14 # e^2          
    mul.s $f2, $f2, $f14 # e^3 in $f2

    add.s $f19, $f1, $f2 # f19=d^4 + e^3
    
    #loop
    li $t1, 0
    mov.s $f4, $f0
    
loop_start:
    bgt $t1, 1000, done_loop
    
    mtc1 $t1, $f5
    cvt.s.w $f5, $f5 #float_i
    
    mul.s $f6, $f5, $f18 #ih
    add.s $f7, $f16, $f6 #x_i=v+ih
#lam tron f7
li $t5, 10000
mtc1 $t5, $f30
cvt.s.w $f30, $f30
mul.s $f7, $f7, $f30
l.s $f31, float_0.5
add.s $f7, $f7, $f31
cvt.w.s $f7, $f7
cvt.s.w $f7, $f7
div.s $f7, $f7, $f30
    
     # f(x) = (a*x^6 + b*x^5 + c*x) / d^4 + e^3
    mov.s $f8, $f7 # x
    mul.s $f9, $f8, $f8 # x^2
    mul.s $f9, $f9, $f8 #x^3           
    mul.s $f9, $f9, $f8 # x^4           
    mul.s $f9, $f9, $f8 # x^5          
    mul.s $f20, $f9, $f8 # x^6   
#lam tron f20
li $t5, 10000
mtc1 $t5, $f30
cvt.s.w $f30, $f30
mul.s $f20, $f20, $f30
l.s $f31, float_0.5
add.s $f20, $f20, $f31
cvt.w.s $f20, $f20
cvt.s.w $f20, $f20
div.s $f20, $f20, $f30       

    mul.s $f21, $f10, $f20 # a * x^6        
    mul.s $f22, $f11, $f9 # b * x^5         
    mul.s $f23, $f12, $f8 # c * x         

    add.s $f24, $f21, $f22
    add.s $f24, $f24, $f23 #(a*x^6 + b*x^5 + c*x)

    div.s $f25, $f24, $f19 #f(x_i)
#lam tron f25
li $t5, 10000
mtc1 $t5, $f30
cvt.s.w $f30, $f30
mul.s $f25, $f25, $f30
l.s $f31, float_0.5
add.s $f25, $f25, $f31
cvt.w.s $f25, $f25
cvt.s.w $f25, $f25
div.s $f25, $f25, $f30
    
    #first and last *1 else*2
    li $t2, 0
    li $t3, 1000
    beq $t1, $t2, weight_1
    beq $t1, $t3, weight_1

    # weight = 2
    add.s $f25, $f25, $f25

weight_1:
    add.s $f4, $f4, $f25 #accumulator = 1*f(x_i)

    addi $t1, $t1, 1
    j loop_start
    
    
done_loop:
    # result = (h / 2) * accumulator
    li $t4, 2
    mtc1 $t4, $f26
    cvt.s.w $f26, $f26 #float_2

    div.s $f27, $f18, $f26 # h / 2
    mul.s $f28, $f27, $f4 # result  
#lam tron f28
li $t5, 10000
mtc1 $t5, $f30
cvt.s.w $f30, $f30
mul.s $f28, $f28, $f30
l.s $f31, float_0.5
add.s $f28, $f28, $f31
cvt.w.s $f28, $f28
cvt.s.w $f28, $f28
div.s $f28, $f28, $f30      

    # Print result
    li $v0, 4
    la $a0, result_msg
    syscall

    li $v0, 2
    mov.s $f12, $f28
    syscall

    # Exit
    li $v0, 10
    syscall
    