.data


inputFile:      .asciiz "raw_input.txt"
outputFile:     .asciiz "formatted_result.txt"

# label
title:          .asciiz "-----Student personal information-----\n"
labelName:      .asciiz "Name: "
labelID:        .asciiz "\nID: "
labelAddress:   .asciiz "\nAddress: "
labelAge:       .asciiz "\nAge: "
labelReligion:  .asciiz "\nReligion: "

# buffer
buffer:         .space 256 #buffer doc cac dong
name:           .space 64
id:             .space 16
address:        .space 128
age:            .space 8
religion:       .space 32

.text
	li $v0, 13 #openfile
    	la $a0, inputFile #a = dia chi ten file
    	li $a1, 0 #doc
    	li $a2, 0
    	syscall
    	move $s0, $v0 #ket qua doc tu raw input duoc luu o day
    	
	li $v0, 14 #doc tu file
    	move $a0, $s0
    	la $a1, buffer #luu tru du lieu
    	li $a2, 256 #so byte can doc
    	syscall
    	
    	#dong file
    	li $v0, 16
    	move $a0, $s0
    	syscall
    	
    	#TACH CHUOI DUA VAO DAU ,
    	
    	la $t0, buffer #t0 la con tro duyet buffer
    	la $t1, name #t1=con tro vung dang luu field
    	li $t2, 0 #t2 = field index ( 0:name, 1:id, ...)
    	
    	#vong lao duyet tung ky tu
loop:
    	lb $t3, 0($t0) #doc ky tu hien tai
    	beqz $t3, end_loop # '\0' thi end

    	li $t4, 44 #','
    	beq $t3, $t4, switch_field

    	sb $t3, 0($t1)# luu ky tu vao vung hien tai
    	addiu $t0, $t0, 1# ky tu tiep theo
    	addiu $t1, $t1, 1
    	j loop
	
	#chuyen field khi gap ,
switch_field:
	addiu $t2, $t2, 1#tang field index
    	addiu $t0, $t0, 1# skip ,
    	li $t4, 0
    	sb $t4, 0($t1)# ket thuc chuoi hien tai 

    	li $t4, 1
    	beq $t2, $t4, set_id
    	li $t4, 2
   	beq $t2, $t4, set_address
    	li $t4, 3
    	beq $t2, $t4, set_age
    	li $t4, 4
    	beq $t2, $t4, set_religion
    	j loop
	
set_id:
    	la $t1, id
    	j loop

set_address:
    	la $t1, address
    	j loop

set_age:
    	la $t1, age
    	j loop

set_religion:
    	la $t1, religion
    	j loop

end_loop:
	li $t4, 0
	sb $t4, 0($t1) #null_tẻminate field cuoi
	
	
	#in ra tẻminal
	li $v0, 4
    	la $a0, title
    	syscall

    	li $v0, 4
    	la $a0, labelName
    	syscall
    	li $v0, 4
    	la $a0, name
    	syscall

    	li $v0, 4
    	la $a0, labelID
    	syscall
    	li $v0, 4
    	la $a0, id
    	syscall

    	li $v0, 4
    	la $a0, labelAddress
    	syscall
    	li $v0, 4
    	la $a0, address
    	syscall

    	li $v0, 4
    	la $a0, labelAge
    	syscall
    	li $v0, 4
    	la $a0, age
    	syscall

    	li $v0, 4
    	la $a0, labelReligion
    	syscall
    	li $v0, 4
    	la $a0, religion
    	syscall
    	
    	#GHI KET QUA VAO FILE
    	#mo ouput file
    	li $v0, 13
    	la $a0, outputFile
    	li $a1, 1 #viet vo
    	li $a2, 0
    	syscall
    	move $s1, $v0 #luu file descriptor
    	
    	#GHI TUNG DONG RA
	# titel
    	li $v0, 15
    	move $a0, $s1
    	la $a1, title
    	li $a2, 38
    	syscall

    	# LABEL + NOI DUNG
    	li $v0, 15
    	move $a0, $s1
    	la $a1, labelName
    	li $a2, 6
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, name
    	li $a2, 32
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, labelID
    	li $a2, 5
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, id
    	li $a2, 16
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, labelAddress
    	li $a2, 10
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, address
    	li $a2, 64
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, labelAge
    	li $a2, 6
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, age
   	li $a2, 4
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, labelReligion
    	li $a2, 10
    	syscall

    	li $v0, 15
    	move $a0, $s1
    	la $a1, religion
    	li $a2, 16
    	syscall
    	
    	#dong output file
    	li $v0, 16
    	move $a0, $s1
    	syscall
    	
    	#ext
    	li $v0, 10
    	syscall
    		 
    

    	
    	