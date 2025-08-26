@ ==============================================
@ =   Project : Basic ARM Assembly Shell       =
@ =   Group   : 65                             =
@ =   Members : E/23/351, E/23/416             =
@ ==============================================

.bss @ Uninitialized data section
@ This section is for variables that don't have an initial value
@ The OS will allocate space for them and initialize them to zero

buffer: .skip 100       @ A 100-byte buffer to store user input
val:    .word 0         @ A 4-byte word to store integer values parsed
                        @ from commands like 'bin' and 'pow'


.data @ Initialized data section
@ This section contains constants and strings that have defined values

cmd_prompt:   .asciz "shell> "        @ The string for the shell prompt

input_format: .asciz " %[^\n]"       @ Format string for scanf to read a full line of text
                                     @ including spaces, until a newline is encountered.

exit_cmd:     .asciz "exit"           @ The string for the "exit" command
help_cmd:     .asciz "help"           @ The string for the "help" command
clear_cmd:    .asciz "clear"          @ The string for the "clear" command
hello_cmd:    .asciz "hello"          @ The string for the "hello" command

hello_msg:    .asciz "Hello World!\n"     @ The message printed by the "hello" command

@ The message printed by the "help" command
help_msg:     .asciz "Available Commands:\n- help      : Show available commands\n- exit      : Exit the shell\n- clear     : Clear the screen\n- hello     : Prints \"Hello World!\"\n- bin N     : Convert a positive decimal number to binary\n              Usage: bin <number>\n              (Only positive integers are supported)\n- pow N     : Calculates 2 to the power of N\n              Usage: pow <number>\n              (N must be between 0 and 31 inclusive)\n\nNote: All commands must be entered in lowercase.\n\n"
invalid_msg:  .asciz "Invalid Command\n"       @ Error message for unrecognized commands
clear_seq:    .asciz "\x1b[2J\x1b[3J\x1b[H"    @ ANSI escape sequence to clear the terminal screen

binary_scan_fmt: .asciz "bin %d"     @ Format string for sscanf to parse "bin <integer>".
pow_scan_fmt:    .asciz "pow %d"     @ Format string for sscanf to parse "pow <integer>".

output_format:     .asciz "%d\n"      @ Format string to print a decimal integer
pow_output_format: .asciz "%u\n"      @ Format string to print an unsigned integer (for pow result)

pow_warning_msg:   .asciz "Error: pow N is only valid for 0 <= N <= 31\n"    
bin_warning_msg:   .asciz "Error: bin N must be a positive integer\n"


.text      @ Code section

.global main

@ =============================================================================
@ strcmp: Custom String Comparison Function
@ Compares two null-terminated strings for equality
@
@ Parameters:
@   r0: Pointer to the first string
@   r1: Pointer to the second string
@
@ Returns:
@   r0: 0 if the strings are identical, 1 otherwise
@
@ Registers Used:
@   r4, r5: To hold the bytes being compared from each string
@ =============================================================================

strcmp:
    push {r4, r5, lr}   @ Save registers r4, r5, and the link register (lr) on the stack

cmp_loop:
    ldrb r4, [r0], #1   @ Load a byte from the first string (r0) into r4 and post-increment the pointer
    ldrb r5, [r1], #1   @ Load a byte from the second string (r1) into r5 and post-increment the pointer
    cmp r4, r5          @ Compare the two bytes
    bne cmp_done        @ If they are not equal, branch to the end

    @ If the bytes were equal, check if we have reached the end of the string
    cmp r5, #0          @ The null terminator ('\0') has a value of 0
    bne cmp_loop        @ If not the end, loop back to compare the next characters

    @ If we exit the loop because we found a null terminator, the strings are identical
    mov r0, #0          @ Set return value to 0 (strings are equal)
    pop {r4, r5, lr}    @ Restore saved registers from the stack
    bx lr               @ Return to the caller

cmp_done:
    @ If we branched here, the strings are not equal
    mov r0, #1          @ Set return value to 1 (strings are not equal)
    pop {r4, r5, lr}    @ Restore saved registers from the stack
    bx lr               @ Return to the caller


@ =============================================================================
@ main: The main entry point of the shell program
@ Manages the main shell loop, command parsing, and dispatching
@ =============================================================================

main:
    push {lr}           @ Save the link register to the stack. This allows a clean exit

main_loop:
    @ 1. --- Print the shell prompt 
    ldr r0, =cmd_prompt @ Load the address of the prompt string into r0
    bl printf           @ Call printf to display the prompt

    @ 2. --- Read user input ---
    ldr r0, =input_format   @ Load the format string "%[^\n]" into r0.
    ldr r1, =buffer         @ Load the address of the input buffer into r1.
    bl scanf                @ Call scanf to read the user's command.

    @ --- 3. Parse and identify the command ---
    @ The shell now attempts to match the input with known commands.
    @ It tries commands with arguments first (bin, pow) using sscanf.
    @ If they fail, it falls back to simple string comparison (strcmp) for other commands.

    @ Try to match "bin <number>"
    ldr r0, =buffer             @ r0 = address of user input
    ldr r1, =binary_scan_fmt    @ r1 = format "bin %d"
    ldr r2, =val                @ r2 = address to store the parsed number
    bl sscanf                   @ sscanf attempts to parse the input. Returns number of items matched.
    cmp r0, #1                  @ Did sscanf successfully match 1 item (%d)?
    beq do_binary               @ If yes, branch to the binary conversion logic.

    @ Try to match "pow <number>"
    ldr r0, =buffer
    ldr r1, =pow_scan_fmt   @ r1 = format "pow %d"
    ldr r2, =val
    bl sscanf
    cmp r0, #1              @ Did sscanf successfully match 1 item?
    beq do_pow              @ If yes, branch to the power calculation logic.

    @ Try to match "hello"
    ldr r0, =buffer
    ldr r1, =hello_cmd
    bl strcmp               @ Call our custom string comparison function.
    cmp r0, #0              @ Does the result equal 0 (strings match)?
    beq do_hello            @ If yes, branch to the hello handler.

    @ Try to match "help"
    ldr r0, =buffer
    ldr r1, =help_cmd
    bl strcmp
    cmp r0, #0
    beq do_help

    @ Try to match "clear"
    ldr r0, =buffer
    ldr r1, =clear_cmd
    bl strcmp
    cmp r0, #0
    beq do_clear

    @ Try to match "exit"
    ldr r0, =buffer
    ldr r1, =exit_cmd
    bl strcmp
    cmp r0, #0
    beq do_exit

    @ --- 4. Handle Invalid Command ---
    @ If none of the above commands matched, the input is invalid.
    ldr r0, =invalid_msg
    bl printf               @ Print the "Invalid Command" message.
    b main_loop             @ Branch back to the start of the loop to get new input.

@ =============================================================================
@ Command Handlers
@ Each of these sections executes the logic for a specific command.
@ =============================================================================

do_hello:
    ldr r0, =hello_msg      @ Load the "Hello World!" message address into r0.
    bl printf               @ Print the message.
    b main_loop             @ Go back to the main loop.

do_help:
    ldr r0, =help_msg       @ Load the help message address into r0.
    bl printf               @ Print the message.
    b main_loop             @ Go back to the main loop.

do_clear:
    ldr r0, =clear_seq      @ Load the ANSI clear screen sequence address into r0.
    bl printf               @ Print the sequence, clearing the terminal.
    b main_loop             @ Go back to the main loop.

do_binary:
    @ --- Decimal to Binary Conversion ---
    ldr r1, =val
    ldr r1, [r1]            @ r1 = the number N parsed from "bin N".

    @ Input validation
    cmp r1, #0              @ Check if the number is positive.
    blt invalid_bin         @ If less than 0, branch to error handler.

    @ Initialization
    mov r2, #0              @ r2 will hold the final binary representation (as a decimal number).
    mov r3, #1              @ r3 is the decimal place value (1, 10, 100, ...).

binary_loop:
    cmp r1, #0              @ Loop until the original number becomes 0.
    beq print_result        @ If it is 0, we are done, so print the result.

    @ Core conversion logic
    and r4, r1, #1          @ r4 = r1 % 2 (get the remainder, which is the last binary digit).
    mul r5, r4, r3          @ r5 = remainder * place_value.
    add r2, r2, r5          @ Add this to our result. E.g., if bin is 101 and new rem is 1, result becomes 1101.
    mov r4, #10
    mul r6, r3, r4          @ place_value = place_value * 10.
    mov r3, r6              @ Update r3 with the new place_value.
    lsr r1, r1, #1          @ r1 = r1 / 2 (right shift is efficient integer division by 2).
    b binary_loop           @ Repeat the loop.

print_result:
    ldr r0, =output_format  @ Load the format string "%d\n".
    mov r1, r2              @ Move the final binary number (in r2) to r1 for printing.
    bl printf
    b main_loop             @ Go back to the main loop.

invalid_bin:
    ldr r0, =bin_warning_msg @ Load the address of the binary error message.
    bl printf
    b main_loop             @ Go back to the main loop.


do_pow:
    @ --- Power of 2 Calculation (2^N) ---
    ldr r1, =val
    ldr r1, [r1]            @ r1 = the number N parsed from "pow N".

    @ Input validation
    cmp r1, #0              @ Check if N is less than 0.
    blt invalid_pow         @ If so, show an error.
    cmp r1, #31             @ Check if N is greater than 31.
    bgt invalid_pow         @ If so, show an error (to prevent overflow in a 32-bit register).

    @ Core calculation logic
    mov r2, #1              @ Start with the base value of 1 (for 2^0).
    lsl r1, r2, r1          @ r1 = r2 << r1, which is 1 << N. This is a very fast way to compute 2^N.
                            @ The result is now in r1.

    @ Print the result
    ldr r0, =pow_output_format  @ Load the format string "%u\n" for an unsigned integer.
    @ r1 already contains the result, so it's ready for printf.
    bl printf
    b main_loop                 @ Go back to the main loop.

invalid_pow:
    ldr r0, =pow_warning_msg    @ Load the address of the power error message.
    bl printf
    b main_loop                 @ Go back to the main loop.


do_exit:
    @ --- Exit the program cleanly ---
    @ To exit, we restore the link register that was saved at the start of main
    @ and load it into the program counter (pc). This returns control to
    @ whatever called the main function (usually the C runtime).
    pop {pc}

