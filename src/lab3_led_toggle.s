; Lab 3: LED toggle with a software delay loop
AREA Lab3, CODE, READONLY
EXPORT __main

__main PROC
    ; Enable the GPIOA clock (RCC_AHB1ENR bit 0)
    LDR R0, =0x40023830
    LDR R1, [R0]
    ORR R1, R1, #1
    STR R1, [R0]

    ; PA5-PA7 as outputs (MODER = 01)
    LDR R0, =0x40020000     ; GPIOA
    LDR R1, [R0]
    BIC R1, R1, #0x0000FC00
    ORR R1, R1, #0x00005400
    STR R1, [R0]

loop
    MOV R1, #0xE0           ; PA5-PA7 on
    STR R1, [R0, #0x14]     ; GPIOA_ODR
    BL delay

    MOV R1, #0x00
    STR R1, [R0, #0x14]
    BL delay
    B loop

delay
    LDR R2, =0x100000       ; ~1M iterations at the 16 MHz HSI reset clock
d_loop
    SUBS R2, R2, #1
    BNE d_loop
    BX LR
    ENDP
