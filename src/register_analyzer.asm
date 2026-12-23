%include "io64.inc"

default rel

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    indirect_res resq 1
    idx_res_2    resq 1
    elem_1       resq 1
    elem_2       resq 1
    elem_4       resq 1

    and_res      resb 1
    or_res       resb 1
    xor_res      resb 1
    not_res      resb 1

section .text
global CMAIN
CMAIN:
    push rbp
    mov rbp, rsp

    ; registers
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]            ; overwrites low byte of rax
    mov dx,  [word_data]

    ; sub-registers
    mov rax, 0x123456789ABCDEF0
    mov al,  0x55
    mov ax,  0x1122
    mov eax, 0xAABBCCDD             ; upper 32 bits zeroed

    ; reg / imm
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ; addressing
    mov rax, [numbers]

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_res], rax

    lea rbx, [numbers]
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [idx_res_2], rax

    mov rcx, 1
    mov rax, [numbers + rcx*8]
    mov [elem_1], rax

    mov rcx, 2
    mov rax, [numbers + rcx*8]
    mov [elem_2], rax

    mov rcx, 4
    mov rax, [numbers + rcx*8]
    mov [elem_4], rax

    ; flags (breakpoint right on sub/add)
    mov rax, 25
    sub rax, 25                     ; ZF=1

    mov ax, 3
    sub ax, 5                       ; 0xFFFE, CF=1 SF=1

    mov al, 127
    add al, 1                       ; 0x80, OF=1 SF=1

    ; bitwise
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_res], al

    mov al, [bit_a]
    or  al, [bit_b]
    mov [or_res], al

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_res], al

    mov al, [bit_a]
    not al                          ; flags untouched
    mov [not_res], al

    xor rax, rax
    pop rbp
    ret