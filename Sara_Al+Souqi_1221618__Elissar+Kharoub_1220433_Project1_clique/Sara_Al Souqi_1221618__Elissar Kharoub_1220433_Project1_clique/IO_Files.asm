.data
	.align 2
file_buffer:  	 .space 256      		# buffer file

	.align 2
int_arr:     	 .word 0:40      		# store 40 int value (160 / 4byte = 40)

#for print
open_err_msg:    .asciiz "\nError: cannot open input file.\n"
out_open_err_msg:.asciiz "\nError: cannot open output file.\n"
matrix_err_msg:  .asciiz "\nError: invalid matrix format.\n"
output_filename: .asciiz "C:\\Users\\IMOE001\\Desktop\\university\\arch\\Project1_clique\\clique_output.txt"
no_clique_msg:   .asciiz "No cliques has been detected.\n"

print_n_msg:           .asciiz "\nNumber of vertices n = "
print_adj_msg:         .asciiz "\nAdjacency Matrix:\n"
print_clique_header:   .asciiz "\nMaximum Clique Information:\n"
print_max_size_msg:    .asciiz "  max_size = "
print_best_mask_msg:   .asciiz "  best_mask (decimal) = "
print_vertices_msg:    .asciiz "  vertices: "


.text
.globl strip_newline
.globl read_matrix_file
.globl write_output_file

# for print
.globl print_data
.globl print_clique


# strip_newline (a0 = string(file path))

strip_newline:
    	move $t0, $a0              		# t0 = ptr at string

str_loop:
   	lb   $t1, 0($t0)           		# load char
   	beqz $t1, str_end          		# if 0 -> end
   	
    	li   $t2, 10               		# '\n'
    	beq  $t1, $t2, str_replace 		# if newline
    	
    	li   $t2, 13            		# '\r'
        beq  $t1, $t2, str_replace
        
    	addi $t0, $t0, 1
    	j    str_loop

str_replace:
    sb   $zero, 0($t0)         			# put '\0' instead of '\n'
str_end:
    jr   $ra


#-----------------------------------------------------------------------------
# read_matrix_file(a0 = filename)
# - read file
# - extract all ints into int_arr[]
# - detect the number of vertices: n (1..5)
# - fill adj[n*n]
#-----------------------------------------------------------------------------
read_matrix_file:
    
    # open file 
    li $v0, 13               			# open
    la $a0, input_filename
    li $a1, 0            			# flags = read
    li $a2, 0 
    syscall
    move $t0, $v0              			# t0 = the return value from (open file)

    bltz $t0, open_err     			# if t0 < 0 -> error

    # read the txt file into buffer 
    li   $v0, 14               			# read
    move $a0, $t0             			# if the file open successfully the os will return value (number of file)
    la   $a1, file_buffer
    li   $a2, 256              			# max bytes
    syscall
    move $t1, $v0              			# t1 = bytes_read
    
    # close file
    li   $v0, 16
    move $a0, $t0
    syscall
    
    blez $t1, matrix_err   			# if empty file -> error & Exit
    

    # tokenize: convert chars -> ints in (int_arr)
    la   $t2, file_buffer      			# t2 = ptr (current char)
    addu $t3, $t2, $t1        		 	# t3 = end_ptr (limit = current char + bytes_read )
    
    la   $s1, int_arr          			# base of int_arr
    li   $t7, 0                			# count of numbers will using it to calculate the offset
   
tok_loop:
    beq  $t2, $t3, tok_end     			# reached end of buffer

    lb   $t4, 0($t2)           			# c = *ptr

    # check if digit if  t4 < '0' && t4 > '4' will not be digit/out of range so skip
    li   $t5, '0'
    blt  $t4, $t5, tok_next			
    li   $t5, '4'
    bgt  $t4, $t5, tok_next

    # convert from char to int
    addi $t4, $t4, -48         			# digit = c - '0'
    
    
    
    # int_arr[count] = value
    sll  $t6, $t7, 2           			# offset = count*4
    add  $t6, $t6, $s1				# address = base + offset
    sw   $t4, 0($t6)
    addi $t7, $t7, 1           			# count++
    
tok_next:
    addi $t2, $t2, 1
    j    tok_loop

tok_end:
    move $s2, $t7              			# s2 = total_numbers = K = number of indeces in all of matrix(count)
    
    # detect n and format 
    li   $s4, 0                			# format_type = 0
    li   $t8, 1                			# try n = 1..5
    
try_n:						# detect the number of vertices
    bgt  $t8, 5, matrix_err   			# no valid n

    # test header format: K = n^2 + 2n (format 1)
    mul  $t1, $t8, $t8         			# n^2
    sll  $t5, $t8, 1          		 	# 2n
    add  $t1, $t1, $t5         			# n^2 + 2n
    beq  $t1, $s2, set_header

    # test no-header: K = n^2 (format 2)
    mul  $t1, $t8, $t8
    beq  $t1, $s2, set_noheader

    addi $t8, $t8, 1
    j    try_n

set_header:
    move $s3, $t8              			# s3 = n
    li   $s4, 1                			# format = header
    j    have_n

set_noheader:
    move $s3, $t8              			# s3 = n
    li   $s4, 2                			# format = adjacency only
    j    have_n

have_n:
    # store n global
    la   $t0, n
    sw   $s3, 0($t0)
    beq  $s4, 1, fill_header			# fill the adj matrix based on format 1
    beq  $s4, 2, fill_noheader			# fill the adj matrix based on format 2
    j    matrix_err
#----------------------------------------------------------------------
# Fill adj if the format = 1 (the file with header)
fill_header:
    li   $t0, 0             			# i = 0 (row index)

row_loop:
    bge  $t0, $s3, fill_done 			# if i >= n -> done
    li   $t1, 0             			# j = 0 (col index)

col_loop:
    bge  $t1, $s3, next_row  			# if j >= n -> next row

    # the equation to calculte the index in int_arr => idx = n + i*(n+1) + 1 + j
    mul  $t2, $t0, $s3       			# t2 = i * n
    add  $t2, $t2, $t0       			# t2 = i*n + i = i*(n+1)
    add  $t2, $t2, $s3       			# t2 = n + i*(n+1)
    addi $t2, $t2, 1         			# t2 = n + i*(n+1) + 1
    add  $t2, $t2, $t1       			# t2 = n + i*(n+1) + 1 + j

    # value = int_arr[idx]
    sll  $t6, $t2, 2         			# offset = idx * 4
    add  $t6, $t6, $s1       			# address = int_arr + offset
    lw   $t4, 0($t6)         			# t4 = int_arr[idx]
    bltz $t4, matrix_err
    li   $t9, 1
    bgt  $t4, $t9,  matrix_err
    # adj_index = i*n + j
    mul  $t3, $t0, $s3       			# t3 = i*n
    add  $t3, $t3, $t1       			# t3 = i*n + j

    la   $t5, adj            			# base address of adj
    sll  $t3, $t3, 2         			# offset = adj_index * 4
    add  $t3, $t3, $t5       			# address = adj + offset
    sw   $t4, 0($t3)         			# adj[i][j] = value

    addi $t1, $t1, 1         			# j++
    j    col_loop

next_row:
    addi $t0, $t0, 1         			# i++
    j    row_loop

#----------------------------------------------------------------------
# Fill adj if the format = 1 (the file with header)

fill_noheader:
    # total numbers for matrix = n*n
    mul  $t3, $s3, $s3       			# t3 = n*n
    li   $t0, 0             			# idx = 0

loop:
    bge  $t0, $t3, fill_done 			# if idx >= n*n -> done

    # value = int_arr[idx]
    sll  $t6, $t0, 2         			# offset = idx * 4
    add  $t6, $t6, $s1       			# address = int_arr + offset
    lw   $t4, 0($t6)         			# t4 = int_arr[idx]
    bltz $t4, matrix_err
    li   $t9, 1
    bgt  $t4, $t9,  matrix_err

    # adj[idx] = value
    la   $t5, adj
    sll  $t2, $t0, 2         			# offset = idx * 4
    add  $t2, $t2, $t5       			# address = adj + offset
    sw   $t4, 0($t2)         			# adj[idx] = value

    addi $t0, $t0, 1         			# idx++
    j    loop

fill_done:
    jr   $ra                 			# return to caller (main)

# ---------------------------------------------------------------------
# error handler
open_err:
    li   $v0, 4
    la   $a0, open_err_msg
    syscall
    li   $v0, 10
    syscall
    
matrix_err:
    li   $v0, 4
    la   $a0, matrix_err_msg
    syscall
    li   $v0, 10
    syscall
#################################################################################################
write_output_file: 
    
    li   $v0, 13
    la   $a0, output_filename
    li   $a1, 1                 		# flags = write
    li   $a2, 0
    syscall
    
    move $s2, $v0               		# s2 = fd
    
    bltz $s2, out_open_err      		# if fd < 0 -> error

    # load max_size, best_mask
    la   $t0, max_size
    lw   $t0, 0($t0)            		# t0 = max_size (0..5)
    
    li   $t9, 2					# if n < 2 
    blt  $t0, $t9, write_no_clique
    
    la   $t1, best_mask
    lw   $t1, 0($t1)           	 		# t1 = best_mask (bitmask)
    
    la   $t2, n
    lw   $t2, 0($t2)
    
    # write "Maximum clique size: " message
    li   $v0, 15
    move $a0, $s2
    la   $a1, msg_max_size
    li   $a2, 21                		# length of "Maximum clique size: "
    syscall

    # convert int to char then write "max size onto file"
    la   $t3, one_byte_buffer	
    addi $t4, $t0, 48           		# '0' + max_size
    sb   $t4, 0($t3)
    sb   $zero, 1($t3)          		# null-terminate 

    li   $v0, 15
    move $a0, $s2
    la   $a1, one_byte_buffer	
    li   $a2, 1                 		# write 1 char
    syscall
    
    # write newline
    li   $v0, 15
    move $a0, $s2
    la   $a1, newline_str
    li   $a2, 1
    syscall
    
   # write "Vertices in maximum clique: " message
    li   $v0, 15
    move $a0, $s2
    la   $a1, msg_vertices
    li   $a2, 28                		# length of "Vertices in maximum clique: "
    syscall
    
    # write vertex indices based on best_mask 
    li   $t5, 0                			 # i = 0

vertex_loop:
    bge  $t5, $t2, done_vertices   		# if i >= n -> finish

    move $t6, $t1               		# t6 = best_mask
    srlv $t6, $t6, $t5          		# t6 = best_mask >> i
    andi $t6, $t6, 1            		# last bit
    beq  $t6, $zero, next_i 			# if bit == 0 -> not in clique

    # vertex_id = i + 1  (1-based as in sample: 1 2 3)
    addi $t7, $t5, 1
    la   $t3, one_byte_buffer
    addi $t4, $t7, 48           		# '0' + vertex_id
    sb   $t4, 0($t3)
    sb   $zero, 1($t3)

    # write digit
    li   $v0, 15
    move $a0, $s2
    la   $a1, one_byte_buffer
    li   $a2, 1
    syscall

    # write space
    li   $v0, 15
    move $a0, $s2
    la   $a1, space_str
    li   $a2, 1
    syscall

next_i:
    addi $t5, $t5, 1
    j    vertex_loop

done_vertices:
    # final newline
    li   $v0, 15
    move $a0, $s2
    la   $a1, newline_str
    li   $a2, 1
    syscall

   # close output file 
    li   $v0, 16
    move $a0, $s2
    syscall

    jr   $ra

out_open_err:
    li   $v0, 4
    la   $a0, out_open_err_msg
    syscall
    li   $v0, 10
    syscall

write_no_clique:
    
    li   $v0, 15
    move $a0, $s2                 # fd
    la   $a1, no_clique_msg
    li   $a2, 30                  
    syscall

   
    li   $v0, 16
    move $a0, $s2
    syscall

    jr   $ra

# ==============================================================
# print_data
# ==============================================================
print_data:
    addi $sp, $sp, -20
    sw   $ra, 16($sp)
    sw   $s0, 12($sp)
    sw   $s1, 8($sp)
    sw   $s2, 4($sp)
    sw   $s3, 0($sp)

    # load n
    la   $t0, n
    lw   $t0, 0($t0)

    # print n
    li   $v0, 4
    la   $a0, print_n_msg
    syscall

    li   $v0, 1
    move $a0, $t0
    syscall

    li   $v0, 4
    la   $a0, newline_str
    syscall

    # print adjacency header
    li   $v0, 4
    la   $a0, print_adj_msg
    syscall

    move $s0, $t0
    li   $s1, 0

row_loop_print:
    bge  $s1, $s0, done_print_matrix
    li   $s2, 0

col_loop_print:
    bge  $s2, $s0, next_row_print

    # idx = i*n + j
    mul  $t1, $s1, $s0
    add  $t1, $t1, $s2

    # load adj[idx]
    la   $t2, adj
    sll  $t1, $t1, 2
    add  $t3, $t2, $t1
    lw   $t4, 0($t3)

    # print value
    li   $v0, 1
    move $a0, $t4
    syscall

    # print space
    li   $v0, 4
    la   $a0, space_str
    syscall

    addi $s2, $s2, 1
    j    col_loop_print

next_row_print:
    li   $v0, 4
    la   $a0, newline_str
    syscall

    addi $s1, $s1, 1
    j    row_loop_print

done_print_matrix:
    lw   $s3, 0($sp)
    lw   $s2, 4($sp)
    lw   $s1, 8($sp)
    lw   $s0, 12($sp)
    lw   $ra, 16($sp)
    addi $sp, $sp, 20
    jr   $ra

# ==============================================================
# print_clique
# ==============================================================
print_clique:
    addi $sp, $sp, -24
    sw   $ra, 20($sp)
    sw   $s0, 16($sp)
    sw   $s1, 12($sp)
    sw   $s2, 8($sp)
    sw   $s3, 4($sp)
    sw   $s4, 0($sp)

    # header
    li   $v0, 4
    la   $a0, print_clique_header
    syscall

    # load max_size
    la   $t0, max_size
    lw   $t0, 0($t0)

    # print max_size=
    li   $v0, 4
    la   $a0, print_max_size_msg
    syscall

    li   $v0, 1
    move $a0, $t0
    syscall

    li   $v0, 4
    la   $a0, newline_str
    syscall

    # load best_mask
    la   $t1, best_mask
    lw   $t1, 0($t1)

    # print best_mask
    li   $v0, 4
    la   $a0, print_best_mask_msg
    syscall

    li   $v0, 1
    move $a0, $t1
    syscall

    li   $v0, 4
    la   $a0, newline_str
    syscall

    # print vertices header
    li   $v0, 4
    la   $a0, print_vertices_msg
    syscall

    # load n
    la   $t2, n
    lw   $t2, 0($t2)

    move $s0, $t1   # best_mask
    move $s1, $t2   # n
    li   $t5, 0

vertex_loop_print:
    bge  $t5, $s1, finish_vertices

    move $t6, $s0
    srlv $t6, $t6, $t5
    andi $t6, $t6, 1
    beq  $t6, $zero, skip_vertex

    # print (i+1)
    addi $t7, $t5, 1

    li   $v0, 1
    move $a0, $t7
    syscall

    li   $v0, 4
    la   $a0, space_str
    syscall

skip_vertex:
    addi $t5, $t5, 1
    j    vertex_loop_print

finish_vertices:
    li   $v0, 4
    la   $a0, newline_str
    syscall

    lw   $s4, 0($sp)
    lw   $s3, 4($sp)
    lw   $s2, 8($sp)
    lw   $s1, 12($sp)
    lw   $s0, 16($sp)
    lw   $ra, 20($sp)
    addi $sp, $sp, 24
    jr   $ra
