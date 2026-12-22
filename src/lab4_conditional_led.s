; Lab 4: select one of two LEDs from a digital input on PC0
AREA Lab4, CODE, READONLY
EXPORT __main

__main PROC
    ; Enable the GPIOC clock (RCC_AHB1ENR bit 2)
    LDR R0, =0x40023830
    LDR R1, [R0]
    ORR R1, R1, #0x04
    STR R1, [R0]

    LDR R0, =0x40020800     ; GPIOC
    LDR R1, [R0]
    BIC R1, R1, #0x0000003F
    ORR R1, R1, #0x00000014 ; PC1, PC2 out (01); PC0 in (00)
    STR R1, [R0]

main_loop
    LDR R1, [R0, #0x10]     ; GPIOC_IDR
    ANDS R1, R1, #0x01

    BEQ led1_on             ; PC0 low

led2_on                     ; PC0 high
    MOV R1, #0x04           ; PC2 on, PC1 off
    STR R1, [R0, #0x14]     ; GPIOC_ODR
    B main_loop

led1_on
    MOV R1, #0x02           ; PC1 on, PC2 off
    STR R1, [R0, #0x14]
    B main_loop
    ENDP
