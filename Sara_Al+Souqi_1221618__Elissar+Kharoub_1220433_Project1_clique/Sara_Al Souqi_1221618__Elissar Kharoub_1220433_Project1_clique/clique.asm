.text
.globl run_max_clique

# function count how many bit = 1
count_bit:	
	li $v0, 0	# count = 0
	
	count_loop:
		beq  $a0, $zero, count_end	# if the value "mask" (ex: 01101 -> 13 binary) == zero will end
		andi $t0, $a0, 1		# ex: t0 = 01101 & 00001 = 00001 
		beq  $t0, $zero, skip		# if (last bit == 0) skip increment the counter
		addi $v0, $v0, 1 
		
	skip:
		srl $a0, $a0, 1			# mask >> 1 to check the next bit 
		j   count_loop
	
	count_end:
		jr $ra 				# return to next instruction
		
#---------------------------------------------------------------------------------
# function check if there clique or not
Is_clique:
	la $t7, n				# load the address of # of maximum vertices
	lw $t3, 0($t7)				# load the value that stored in address
	
	li $t0, 0				# i = 0
	
IsClique_outerLoop_i:
	bge  $t0, $t3, End_iter			# if i > n will finish the iterations
	move $t2, $a0				# t2 = mask
	srlv $t2, $t2, $t0			# t2 = mask >> i
	andi $t2, $t2, 1			# t2 = (mask >> i) & 1
	beq  $t2, $zero, Next_i			# if t2 (last bit) == zero will j++
	
	addi $t1, $t0, 1			# j = i + 1
	
IsClique_innerLoop_j:
	bge  $t1, $t3, Next_i			# if j > n go to next i
	move $t2, $a0				# t2 = mask
	srlv $t2, $t2, $t1			# t2 = mask >> j
	andi $t2, $t2, 1
	beq  $t2, $zero, increase_j		# if t2 (last bit) == zero will j++
	
	# calculate the offset value t4 = (i*n +j)*4
	mul  $t4, $t0, $t3			# t4 = i*n
	add  $t4, $t4, $t1			# t4 = i*n + j
	sll  $t4, $t4, 2			# t4 = (i*n +j)*4
	la   $t7, adj				# load the address of matrix
	add  $t4, $t4, $t7			# adj + offset
	lw   $t5, 0($t4)			# t5 = adj[i][j]
	
	beq $t5, $zero, Not_clique		
	addi $t1, $t1, 1
	j IsClique_innerLoop_j
		
Next_i:
	addi $t0, $t0, 1
	j IsClique_outerLoop_i
increase_j:
	addi $t1, $t1, 1
	j IsClique_innerLoop_j
Not_clique:
	li $v0, 0				# return value 0
	jr $ra
End_iter:
	li $v0, 1				# return value 1
	jr $ra
#--------------------------------------------------------------------------------------------------
run_max_clique:
	
	addi $sp, $sp, -16        
	sw   $ra, 12($sp)
	sw   $s0, 8($sp)
	sw   $s1, 4($sp)
	sw   $s2, 0($sp)
	
	li $s4, 0				# edge count


# Check if adjacency matrix contains ANY edges
	
    	la  $t0, n				# load n
    	lw  $t0, 0($t0)        			# t0 = n

    	li  $t1, 0            			# i = 0

check_edges_i:
    	bge $t1, $t0, edges_done
    	li  $t2, 0            			# j = 0
	
check_edges_j:
    bge $t2, $t0, next_edge_i

    # skip diagonal (i == j)
    beq $t1, $t2, skip_edge_check

    # idx = i*n + j
    mul $t3, $t1, $t0
    add $t3, $t3, $t2
    sll $t3, $t3, 2

    la  $t4, adj
    add $t5, $t4, $t3
    lw  $t6, 0($t5)

    # if adj[i][j] == 1 → we have an edge
    bnez $t6, edge_found

skip_edge_check:
    addi $t2, $t2, 1
    j    check_edges_j

next_edge_i:
    addi $t1, $t1, 1
    j    check_edges_i

# if reached end with no edges
edges_done:
    # edge_count == 0 → NO CLIQUE
    j no_edges_case

edge_found:
	
	#----- best_mask = 0 -------	
	la $s0, best_mask			# t0 = &best_mask
	sw $zero, 0($s0)			# best_ mask = 0
	
	#----- max_size = 0 -------	
	la $s1, max_size			# t1 = &max_size
	sw $zero, 0($s1)			# max_size = 0
	
	# will sellect the max limit for all subsets of vertices (ex: n = 5 => there 32 subset should check them so the max limit is 32
	#-------- 1 << n ----------
	la $t2, n				# t2 = &n
	lw $t3, 0($t2)				# t3 = n
	li $t4, 1				# t4 = 1
	sllv $t5, $t4, $t3			# t5 = 1 << n (limit)
	move $s2, $t5
			
	# for loop to check all subsets of vertices from 1 - max limit
	li $t6, 1				# t6 = mask = 1
	
	run_clique_loop:
		bge $t6, $s2, done 		# if ( mask >= limit) break
		
		# check the subset is clique?
		move $a0, $t6			# a0 = mask(argument)
		jal Is_clique			# call function
		beq $v0, $zero, Next		# if v0 = 0 -> not clique -> continue
		
		# calculate the mask size form count_bit function
		move $t9, $t6
		move $a0, $t6			# a0 = mask(argument) 
		jal count_bit			# call function
		move $t7, $v0			# t7 = size
		
		la $t1, max_size
	        lw $t8, 0($t1)			# t8 = max size
		ble $t7, $t8, Next		# if(size <= max size) skip update
		
		# if( size > max size)
		sw $t7, 0($s1)			# max size = size
		sw $t6, 0($s0)			# best mask = mask
		
		
		
Next: 
	addi $t6, $t6, 1			# mask++
	j run_clique_loop
	
	
no_edges_case:
    # max_size = 0
    	la $t7, max_size
    	sw $zero, 0($t7)

    # best_mask = 0
    	la $t8, best_mask
   	sw $zero, 0($t8)

    # return directly (no clique)
    	j done
    	
done:
	lw   $s2, 0($sp)
	lw   $s1, 4($sp)
	lw   $s0, 8($sp)
	lw   $ra, 12($sp)
	addi $sp, $sp, 16
   
	jr $ra					# return
		

	
	
	
