# Maximum Clique Detection in a Graph
# Students:
# Name: Sara Al Souqi		ID:1221618      sec2
# Name: Elissar Kharoub		ID:1220433      sec3

.data

    .globl n
    .globl adj
    .globl best_mask
    .globl max_size
    .globl input_filename
    
   
    
# Global declaration
n: 			.word 0
best_mask: 		.word 0
max_size:		.word 0
adj:			.space 100 		# 5x5 = 25words => 100 bytes
input_filename:		.space 64

# for print 
get_filename:		.asciiz "\nEnter input file name: "
msg_max_size:    	.asciiz "\nMaximum clique size: "
msg_vertices:    	.asciiz "\nVertices in maximum clique: "
success:		.asciiz "\nMaximum clique detection Completed"

one_byte_buffer:	.space 4
newline_str:     	.asciiz "\n"
space_str:      	.asciiz " "

.text
.globl main

.include "IO_Files.asm"
.include "clique.asm"

main:
	# ask user to enter file name 
	li $v0, 4				 # syscall: print string
	la $a0, get_filename
	syscall 
	
	# read file name and store it into buffer
	li $v0, 8 				 # syscall: read string
	la $a0, input_filename
	li $a1, 64
	syscall 
	
	# Remove trailing newline
	la $a0, input_filename
	jal strip_newline
	
	# call file reader
	la $a0, input_filename
	jal read_matrix_file
	
	jal print_data

	# run maximum clique detection
	jal run_max_clique
 	
 	jal print_clique

	# write output to file
	jal write_output_file
	
	# print success after be all thing perfect
	li $v0, 4				 # syscall: print string
	la $a0, success
	syscall 
	
	# exit
	li $v0, 10				 # syscall: Exit
	syscall 
	
	
