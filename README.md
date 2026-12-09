# Prácticas en lenguaje Verilog implementadas en FPGA

**Tecnológico Nacional de México — Instituto Tecnológico de Tepic**  
**Asignatura:** Circuitos Integrados en FPGA  
**Programa:** Ingeniería Mecatrónica  
**Docente:** Dr. Navarrete Guzmán Antonio  
**Alumnos:** Davalos Ortega Jimmy Cuauhtémoc (23400755) · Carlos Francisco Montes Oropeza (23400781)  
**Lugar:** Tepic, Nayarit[cite: 7]

Repositorio con las **50 prácticas** de diseño digital desarrolladas en **Verilog HDL**, gestionadas en **Quartus Prime** y comprobadas en la tarjeta **Cyclone IV EP4CE6E22C8N**, junto con los bancos de prueba y módulos auxiliares documentados en el reporte[cite: 10, 11, 159].

---

## Materiales y herramientas

| Recurso | Descripción / uso |
| :--- | :--- |
| **FPGA** | Intel/Altera Cyclone IV E, `EP4CE6E22C8` (`EP4CE6E22C8N`); reloj nominal de 50 MHz (periodo de 20 ns) |
| **Quartus Prime** | Proyectos `.qpf`, restricciones `.qsf`, síntesis, asignación de pines y programación |
| **Verilog HDL** | Descripción de módulos, conexiones, lógica combinacional, registros y máquinas de estados finitos (FSM) |
| **Periféricos de placa** | 4 DIP switches, botón `ENTER`, 4 LEDs, display de 4 dígitos de 7 segmentos y buzzer |
| **Simulación** | Bancos de prueba en Verilog (`ModelSim`) y pruebas físicas en la tarjeta FPGA |
| **Cables** | Para UART (prácticas 46 y 47): conexión `TX`–`RX` y referencia `GND` común entre dos placas |[cite: 10, 11, 12]

---

## Asignación general de pines y convenciones

### Prácticas 1 a 7: Compuertas de 4 bits (conexiones directas)

| Señal | Bit 3 | Bit 2 | Bit 1 | Bit 0 | Prácticas |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **A** | 144 | 2 | 7 | 11 | 1–7 |
| **B** | 91 | 90 | 89 | 88 | 1, 2, 4–7 |
| **Y** | 87 | 86 | 85 | 84 | 1–7 |

* `A` y `B` se interpretan como niveles eléctricos directos; para `NOT` (práctica 3) solo se usa `A`[cite: 11].
* Las prácticas 1–7 no usan reloj, `ENTER` ni display[cite: 11].
* `Y` se asigna directamente sin inversión adicional; los LEDs de placa son **activos en bajo** (un `0` eléctrico enciende el LED)[cite: 11].

### Prácticas 8 a 50: Interfaz modular

| Señal Verilog | Pin(es) de FPGA | Función |
| :--- | :--- | :--- |
| `clk` | `23` | Reloj de 50 MHz |
| `btn_n` | `25` | Botón `ENTER` activo en bajo |
| `sw_n[3:0]` | `91, 90, 89, 88` | Interruptores físicos activos en bajo |
| `seg[7:0]` | `127, 124, 126, 132, 129, 125, 121, 128` | Punto decimal y segmentos `g`…`a` |
| `dig[3:0]` | `137, 136, 135, 133` | Selección de dígito activo en bajo |
| `led_n[3:0]` | `87, 86, 85, 84` | LEDs activos en bajo |
| `beep` | `110` | Buzzer activo en bajo |
| `tx` | `111` | Solo práctica 46 (salida) |
| `rx` | `111` | Solo práctica 47 (entrada) |[cite: 11]

* Restricciones eléctricas: **3.3-V LVTTL**[cite: 11].
* El módulo de entradas sincroniza e invierte `sw_n` y su orden físico, de modo que `dip[3:0]` corresponde a `DIP1`, `DIP2`, `DIP3` y `DIP4` respectivamente[cite: 11].
* En patrones de LED, `1000` indica únicamente `LED1` encendido (de izquierda a derecha), no el nivel eléctrico negado de `led_n`[cite: 11].
* Los cuatro dígitos del display se denotan `d3`, `d2`, `d1` y `d0` de izquierda a derecha; el símbolo `16` representa blanco[cite: 11].

### Temporización de referencia (reloj de 50 MHz, $N = f_{\text{clk}} \cdot T$)

| Aplicación | Ciclos `N` | Intervalo |
| :--- | :---: | :--- |
| Barrido del display | `50000` | 1 ms por dígito; 4 ms por recorrido |
| Centésimas de segundo | `500000` | 10 ms |
| Temporización de un segundo | `50000000` | 1 s |
| UART 9600 baudios | `5208` por bit | ~104.16 µs por bit |[cite: 12]

* Antirrebote típico: `DEBOUNCE_CYCLES = 1000000` (~20 ms) y pulsación larga: `LONG_CYCLES = 50000000` (~1 s)[cite: 12].
* Cada práctica utiliza únicamente las versiones de módulos auxiliares indicadas en su sección y su archivo `.qsf` (identificadas como `A01`–`A50` en el Anexo A del reporte)[cite: 12, 119].

---

## Índice de prácticas (1–50)

### I. Compuertas lógicas (Prácticas 1–7)
* **01.** Compuerta AND de 4 bits (`AND4B`)[cite: 8, 14]
* **02.** Compuerta OR de 4 bits (`OR4B`)[cite: 8, 15]
* **03.** Compuerta NOT de 4 bits (`NOT4B`)[cite: 8, 16]
* **04.** Compuerta NAND de 4 bits (`NAND4B`)[cite: 8, 17]
* **05.** Compuerta NOR de 4 bits (`NOR4B`)[cite: 8, 18]
* **06.** Compuerta XOR de 4 bits (`XOR4B`)[cite: 8, 19]
* **07.** Compuerta XNOR de 4 bits (`XNOR4B`)[cite: 8, 20]

### II. Circuitos combinacionales (Prácticas 8–17)
* **08.** Funciones booleanas y simplificación (`booleanas`)[cite: 8, 21]
* **09.** Medio sumador (`medio_sumador`)[cite: 8, 23]
* **10.** Sumador completo (`sumador_completo`)[cite: 8, 24]
* **11.** Restador por complemento a dos (`restador_c2`)[cite: 8, 26]
* **12.** Multiplicador de 4 bits (`multiplicador_4bits`)[cite: 8, 28]
* **13.** Comparador de 4 bits (`comparador_4bits`)[cite: 8, 30]
* **14.** Multiplexor de cuatro canales de 4 bits (`multiplexor_4bits`)[cite: 8, 32]
* **15.** Demultiplexor de 4 bits (`demultiplexor_4bits`)[cite: 8, 34]
* **16.** Decodificador BCD a siete segmentos (`bcd_7segmentos`)[cite: 8, 36]
* **17.** Decodificador de 2 a 4 (`decodificador_2a4`)[cite: 8, 38]

### III. Flip-flops, divisores y contadores (Prácticas 18–24)
* **18.** Flip-flop D (`ff_d`)[cite: 8, 40]
* **19.** Flip-flop JK (`ff_jk`)[cite: 8, 42]
* **20.** Divisor de frecuencia por contador (`divisor_n`)[cite: 8, 44]
* **21.** Generador de tick y barrido (`tick_scan`)[cite: 8, 46]
* **22.** Contador ascendente de 0 a 9 (`contador_asc_0_9`)[cite: 8, 48]
* **23.** Contador descendente de 9 a 0 (`contador_desc_9_0`)[cite: 8, 50]
* **24.** Contador con paro y reinicio (`contador_reset_paro`)[cite: 8, 52]

### IV. Registros, conversión y ALU (Prácticas 25–30)
* **25.** Registro de desplazamiento a la derecha (`shift_derecha`)[cite: 8, 9, 54]
* **26.** Registro de desplazamiento a la izquierda (`shift_izquierda`)[cite: 9, 56]
* **27.** Registro de desplazamiento bidireccional (`shift_bidireccional`)[cite: 9, 58]
* **28.** Registro de operación seleccionable (`registro_seleccionable`)[cite: 9, 60]
* **29.** Conversión binaria a BCD — Double Dabble (`double_dabble`)[cite: 9, 62]
* **30.** Unidad aritmético-lógica de 4 bits (`alu_4bit`)[cite: 9, 64]

### V. Máquinas de estados finitos (Prácticas 31–50)
* **31.** Detector de secuencia 10: Mealy y Moore (`detector_10`)[cite: 9, 67]
* **32.** Semáforo automático con máquina de Mealy (`semaforo_mealy`)[cite: 9, 72]
* **33.** Semáforo automático con máquina de Moore (`semaforo_moore`)[cite: 9, 76]
* **34.** Detector de secuencia 101 con traslape (`detector_101`)[cite: 9, 80]
* **35.** Detector de secuencia 1101 (`detector_1101`)[cite: 9, 82]
* **36.** Detector de paridad serial (`paridad_serial`)[cite: 9, 84]
* **37.** Cerradura electrónica digital de 4 bits (`cerradura_digital`)[cite: 9, 86]
* **38.** Control de acceso mediante teclado (`acceso_teclado`)[cite: 9, 88]
* **39.** Máquina expendedora (`maquina_expendedora`)[cite: 9, 90]
* **40.** Elevador de tres pisos (`elevador_3_pisos`)[cite: 9, 92]
* **41.** Semáforo con cruce peatonal (`semaforo_peatonal`)[cite: 9, 95]
* **42.** Control de cruce ferroviario (`cruce_ferroviario`)[cite: 9, 98]
* **43.** Estacionamiento automático (`estacionamiento`)[cite: 9, 101]
* **44.** Lavadora automática con alarma final (`lavadora_automatica`)[cite: 9, 104]
* **45.** Banda transportadora clasificadora (`banda_clasificadora`)[cite: 9, 108]
* **46.** Transmisor serial UART (`uart_transmisor`)[cite: 9, 111]
* **47.** Receptor serial UART (`uart_receptor`)[cite: 9, 114]
* **48.** Controlador de comunicación SPI (`comunicacion_spi`)[cite: 9, 116]
* **49.** Cronómetro digital (`cronometro_digital`)[cite: 9, 119]
* **50.** Juego de reacción rápida (`juego_reaccion`)[cite: 9, 121]

---

## Flujo de compilación y comprobación en Quartus Prime

1. Abrir el proyecto correspondiente (`.qpf`) y verificar que la entidad superior (*Top-Level Entity*) y las restricciones de pines (`.qsf`) correspondan a la práctica seleccionada[cite: 10, 119].
2. Asegurar que solo se incluyan los módulos auxiliares correspondientes a esa práctica (evitando definiciones duplicadas con el mismo nombre de módulo)[cite: 12, 119].
3. Compilar el diseño en **Quartus Prime**, programar la tarjeta **Cyclone IV EP4CE6E22C8N** y comprobar el comportamiento en LEDs, DIP switches, botón `ENTER`, display de 7 segmentos o buzzer (y enlace `TX`/`RX`/`GND` entre dos tarjetas en las prácticas 46 y 47)[cite: 10, 11, 111, 114].
