# Maximum Clique Detection in MIPS Assembly

## Overview

This project implements a Maximum Clique Detection algorithm using MIPS Assembly Language.

The program reads a graph from an input text file, constructs an adjacency matrix, generates all possible vertex subsets using bitmasks, verifies clique validity, and determines the largest clique in the graph.

The implementation was developed and tested using the MARS MIPS Simulator.

## Features

- Graph input from external text files
- Automatic adjacency matrix construction
- Bitmask-based subset generation
- Clique verification algorithm
- Maximum clique search using brute force
- Output generation to text files
- Error handling for invalid graph formats

## Project Structure

- main.asm
  - Program entry point
  - User interaction
  - Calls all processing modules

- IO_Files.asm
  - File reading and parsing
  - Matrix validation
  - Output file generation

- clique.asm
  - Clique validation
  - Bit counting
  - Maximum clique detection algorithm

- input.txt
  - Example graph input

- clique_output.txt
  - Generated output file

## Algorithm

1. Read graph data from file.
2. Build adjacency matrix.
3. Generate all possible subsets of vertices.
4. Check whether each subset forms a clique.
5. Count clique size.
6. Keep track of the largest clique found.
7. Write results to output file.

## Example Output

Maximum clique size: 2

Vertices in maximum clique:
1 2

## Technologies Used

- MIPS Assembly
- MARS Simulator
- Graph Theory
- Bitmask Enumeration
- File I/O
- Adjacency Matrix Representation

## Authors

Sara Al Souqi
Elissar Kharoub
