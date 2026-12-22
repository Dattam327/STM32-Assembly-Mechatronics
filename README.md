# STM32 Assembly Labs

Bare-metal ARM Cortex-M4 assembly for the STM32F401RE (Nucleo-64), written for Texas A&M Mechatronics coursework. Each lab configures clocks and GPIO by writing registers directly, with no HAL or LL layer, to drive LEDs from timing loops and sensor inputs.

## How it works

All three programs follow the same pattern: set the port clock bit in `RCC_AHB1ENR` (`0x40023830`), set pin modes in `GPIOx_MODER`, then loop on `GPIOx_IDR` reads and `GPIOx_ODR` writes.

| File | Inputs | Outputs | Logic |
|---|---|---|---|
| `src/lab3_led_toggle.s` | none | PA5, PA6, PA7 (330 Ω series resistors) | Toggle all three LEDs with a nested-loop software delay (`BL delay` / `BX LR`) |
| `src/lab4_conditional_led.s` | PC0 (switch or photoresistor divider) | PC1, PC2 | PC0 low lights PC1, PC0 high lights PC2 |
| `src/lab5_obstacle_detection.s` | PC0 left, PC1 right, PC2 rear IR sensors (active low) | PA5, PA6, PA7 | Mask each IDR bit, OR the matching LED bit into one pattern, write `ODR` once per pass |

Lab 5 builds the whole LED pattern in a register before a single `ODR` store, so all three indicators update together and one sensor never hides another.

## Results

- Lab 3: visible on/off blink on three LEDs, period set by the `0x100000` delay count.
- Lab 4: output LED follows the PC0 input level.
- Lab 5: each of the three sensors lights its own LED, in any combination, from one polling loop.

## Build and run

Tools: Keil uVision (MDK-ARM), Nucleo-F401RE over its on-board ST-Link.

1. New uVision project, device `STM32F401RETx`. Let it add the CMSIS startup file (`startup_stm32f401xe.s`), which calls `__main`.
2. Add one lab file from `src/` to the project. Each file defines its own `__main`, so build one at a time.
3. Options for Target > Debug: select ST-Link Debugger.
4. Build (F7), then Download (F8) and reset the board.

Pin wiring for each lab is in the table above.

## Known limits

- Every lab writes the whole `GPIOx_ODR` register. That is safe here because each lab owns its port, but on a shared port it would clear other outputs. Writing `GPIOx_BSRR` (set and reset bits) changes only the targeted pins.
- The Lab 3 delay is a busy loop, so its period depends on clock speed and instruction timing. A SysTick or TIMx timer would make it exact and free the CPU.
- Inputs are polled, not interrupt driven. EXTI interrupts would be the next step for sensors that must not be missed.
