; Number guessing game for Linux x86-64 (NASM)
; Build: nasm -felf64 game.asm -o game.o && ld game.o -o game


global _start 

section .data
	title       db "=== Number Guess ===", 10
				db "Guess a number from 1 to 9. You have 5 tries.", 10
	title_len   equ $ - title
	prompt      db "Your guess: "
	prompt_len  equ $ - prompt
	invalid     db "Enter one digit from 1 to 9.", 10
	invalid_len equ $ - invalid
	too_low     db "Too low!", 10
	too_low_len equ $ - too_low
	too_high    db "Too high!", 10
	too_high_len equ $ - too_high
	win_msg     db "You got it! You win!", 10
	win_len     equ $ - win_msg
	lose_msg    db "Out of tries! The number was: "
	lose_len    equ $ - lose_msg
	newline     db 10

section .bss
	input       resb 32
	secret      resb 1
	tries       resb 1
	digit       resb 1

section .text
_start:
	; Choose a value from 1 through 9 based on the processor timestamp.
	rdtsc
	xor edx, edx
	mov ecx, 9
	div ecx
	inc edx
	mov [secret], dl
	mov byte [tries], 5

	mov eax, 1
	mov edi, 1
	mov rsi, title
	mov edx, title_len
	syscall

.turn:
	mov eax, 1
	mov edi, 1
	mov rsi, prompt
	mov edx, prompt_len
	syscall

	mov eax, 0
	mov edi, 0
	mov rsi, input
	mov edx, 32
	syscall
	test eax, eax
	jle .exit

	; Accept one digit, optionally followed by a line ending.
	cmp byte [input], '1'
	jb .bad_input
	cmp byte [input], '9'
	ja .bad_input
	cmp byte [input + 1], 10
	je .valid_input
	cmp byte [input + 1], 13
	je .valid_input
	cmp byte [input + 1], 0
	je .valid_input
	jmp .bad_input

.bad_input:
	mov eax, 1
	mov edi, 1
	mov rsi, invalid
	mov edx, invalid_len
	syscall
	jmp .turn

.valid_input:
	mov al, [input]
	sub al, '0'
	mov [digit], al
	cmp al, [secret]
	je .won
	jb .low

	mov eax, 1
	mov edi, 1
	mov rsi, too_high
	mov edx, too_high_len
	syscall
	jmp .used_try

.low:
	mov eax, 1
	mov edi, 1
	mov rsi, too_low
	mov edx, too_low_len
	syscall

.used_try:
	dec byte [tries]
	jnz .turn

	mov eax, 1
	mov edi, 1
	mov rsi, lose_msg
	mov edx, lose_len
	syscall
	mov al, [secret]
	add al, '0'
	mov [digit], al
	mov eax, 1
	mov edi, 1
	mov rsi, digit
	mov edx, 1
	syscall
	mov eax, 1
	mov edi, 1
	mov rsi, newline
	mov edx, 1
	syscall
	jmp .exit

.won:
	mov eax, 1
	mov edi, 1
	mov rsi, win_msg
	mov edx, win_len
	syscall

.exit:
	mov eax, 60
	xor edi, edi
	syscall
