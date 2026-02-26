.data
    greeting: .asciiz "Hello, "
    name: .space 32 

.text
    main:
        # Nhập tên
        li $v0, 8          
        la $a0, name       
        li $a1, 32         
        syscall

	# In Hello
        li $v0, 4          
        la $a0, greeting   
        syscall

        # In tên
        li $v0, 4          
        la $a0, name       
        syscall
