# Multi-Precision Integer Arithmetic and PRNG (x86 Assembly)

This project implements a multi-precision integer calculation system and a pseudo-random number generator entirely in x86 Assembly language (NASM). It demonstrates low-level programming techniques, manual memory management, and integration with the C standard library (glibc).

## Features

- **Multi-Precision Arithmetic:** Supports addition of arbitrarily large unsigned integers represented in little-endian format.
- **Dynamic Memory Management:** Utilizes C standard library functions (malloc, free) directly from Assembly to manage complex data structures.
- **I/O Integration:** Implements custom hex-string parsing and printing by interfacing with `printf`, `puts`, and `fgets`.
- **Pseudo-Random Number Generator (PRNG):** Features a 16-bit Fibonacci Linear Feedback Shift Register (LFSR) used to generate random multi-precision integers.
- **Cross-Language Interoperability:** Follows the CDECL calling convention to seamlessly interface Assembly code with C standard library functions.

## Technical Components

### Multi-Precision Structure
The system uses a custom struct to handle large numbers:
- `unsigned short size`: The number of bytes in the array.
- `unsigned char num[]`: A byte array representing the integer in little-endian.

### Execution Modes
The program supports three modes of operation via command-line arguments:
1. **Default Mode:** Performs addition on pre-defined hardcoded structures.
2. **Interactive Mode (`-i`):** Reads two hexadecimal numbers from stdin, adds them, and prints the result.
3. **Random Mode (`-r`):** Uses the LFSR generator to create two random large integers and displays their sum.

## Skills Demonstrated
- **x86 Assembly Programming:** Manual register management (EAX, EBX, ECX, EDX) and stack frame manipulation.
- **C Standard Library Integration:** Direct calling of C functions from Assembly using the Stack.
- **Bitwise Operations:** Implementation of parity checks, shifts, and masks for the LFSR algorithm.
- **Data Representation:** Deep understanding of Memory Endianness and hexadecimal data processing.

## Build and Run

### Prerequisites
- NASM (Netwide Assembler)
- GCC (configured for 32-bit compilation)
- GNU Make

### Compilation
To build the project, use the provided Makefile:
```bash
make
