; Lab 5: three active-low IR obstacle sensors drive three indicator LEDs
AREA Lab5, CODE, READONLY
EXPORT __main

__main PROC
    ; Enable the GPIOA and GPIOC clocks
    LDR R0, =0x40023830
    LDR R1, [R0]
    ORR R1, R1, #0x05       ; RCC_AHB1ENR bits 0 and 2
    STR R1, [R0]

    ; PA5-PA7 as LED outputs
    LDR R0, =0x40020000     ; GPIOA
    LDR R1, [R0]
    BIC R1, R1, #0x0000FC00
    ORR R1, R1, #0x00005400 ; MODER = 01
    STR R1, [R0]

    ; PC0 = left, PC1 = right, PC2 = rear sensor inputs
    LDR R2, =0x40020800     ; GPIOC
    LDR R1, [R2]
    BIC R1, R1, #0x0000003F ; MODER = 00 (input)
    STR R1, [R2]

check_sensors
    LDR R1, [R2, #0x10]     ; Read GPIOC_IDR
    MOV R3, #0x00           ; LED pattern, built up then written once

    ANDS R4, R1, #0x01
    BNE check_right         ; sensors pull low on an obstacle
    ORR R3, R3, #0x20       ; PA5

check_right
    ANDS R4, R1, #0x02
    BNE check_rear
    ORR R3, R3, #0x40       ; PA6

check_rear
    ANDS R4, R1, #0x04
    BNE update_leds
    ORR R3, R3, #0x80       ; PA7

update_leds
    STR R3, [R0, #0x14]     ; one write so all three LEDs change together
    B check_sensors
    ENDP
