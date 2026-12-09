#Portafolio de Prácticas en Verilog — FPGA Cyclone IV (EP4CE6E22C8N)

Tecnológico Nacional de México — Instituto Tecnológico de Tepic

Carrera: Ingeniería Mecatrónica

Asignatura: Circuitos Integrados en FPGA

Docente: Dr. Antonio Navarrete Guzmán

Autores:

Carlos Francisco Montes Oropeza (23400781)

Jimmy Cuauhtémoc Davalos Ortega (23400755)

Descripción general

Este repositorio reúne las 50 prácticas de diseño digital desarrolladas en lenguaje Verilog HDL, sintetizadas en Quartus Prime e implementadas y comprobadas físicamente en una tarjeta de desarrollo con FPGA Intel/Altera Cyclone IV E (EP4CE6E22C8N). El portafolio abarca desde compuertas lógicas básicas de 4 bits y circuitos combinacionales hasta lógica secuencial, registros, una ALU de 4 bits en displays de 7 segmentos y 20 máquinas de estados finitos (Mealy y Moore), incluyendo comunicación serial UART y SPI.

Hardware y herramientas utilizadas

FPGA: Intel/Altera Cyclone IV E EP4CE6E22C8N (reloj nominal de $50\text{ MHz}$, periodo de $20\text{ ns}$).

Software: Quartus Prime (proyectos .qpf, restricciones .qsf, Pin Planner y Programmer) y ModelSim para bancos de prueba.

Periféricos integrados en la placa:

4 interruptores DIP (sw_n[3:0], activos en bajo).

1 pulsador ENTER (btn_n, activo en bajo con antirrebote de $20\text{ ms}$ / $1{,}000{,}000$ ciclos).

4 LEDs indicadores (led_n[3:0], activos en bajo).

Display de 4 dígitos de 7 segmentos multiplexado (ánodo común, segmentos y selección de dígito activos en bajo).

Zumbador (beep, activo en bajo).

Accesorios adicionales: Cables Dupont para enlace cruzado TX-RX y referencia común GND entre dos tarjetas FPGA en las prácticas UART (46 y 47).

Asignación de pines y convenciones de hardware

Las restricciones eléctricas utilizan el estándar 3.3-V LVTTL.

1. Prácticas 01 a 07 (Conexión directa sin reloj)

Señal

Bit 3

Bit 2

Bit 1

Bit 0

Uso

A[3:0]

Pin 144

Pin 2

Pin 7

Pin 11

Operando A (todas)

B[3:0]

Pin 91

Pin 90

Pin 89

Pin 88

Operando B (excepto NOT)

Y[3:0]

Pin 87

Pin 86

Pin 85

Pin 84

Salida a LEDs (activos en bajo)

2. Prácticas 08 a 50 (Interfaz modular síncrona)

Señal Verilog

Pin(es) FPGA

Función

clk

23

Reloj principal de $50\text{ MHz}$

btn_n

25

Botón ENTER (activo en bajo)

sw_n[3:0]

91, 90, 89, 88

Interruptores físicos (activos en bajo)

seg[7:0]

127, 124, 126, 132, 129, 125, 121, 128

Punto decimal (dp) y segmentos g a a

dig[3:0]

137, 136, 135, 133

Habilitación de dígitos d3 (izq.) a d0 (der.)

led_n[3:0]

87, 86, 85, 84

LEDs LED1 a LED4 (activos en bajo)

beep

110

Buzzer (activo en bajo)

tx / rx

111

Transmisión UART (Práctica 46) / Recepción UART (Práctica 47)

Nota sobre polaridad: El módulo entradas_fpga sincroniza, invierte y reordena sw_n para entregar dip[3:0] en lógica positiva (DIP1 = dip[3] hasta DIP4 = dip[0]). De igual forma, salidas_fpga y panel_fpga invierten internamente las salidas hacia led_n, seg y dig.

Arquitectura modular y temporización

A partir de la práctica 08, cada proyecto instancia módulos auxiliares reutilizables (interfaz_fpga.v y comunicacion_serial.v):

entradas_fpga / boton_enter: Sincronización de doble flip-flop, filtrado antirrebote ($20\text{ ms}$) y detección de pulsación al presionar (pulsar), pulsación corta (corto) y pulsación larga (largo, $\ge 1\text{ s}$).

generador_tick: Genera pulsos habilitadores de un solo ciclo de reloj ($N = f_{clk} \cdot T$) sin crear relojes derivados:

Barrido del display: $50{,}000$ ciclos ($1\text{ ms}$ por dígito, $4\text{ ms}$ por cuadro).

Centésimas de segundo: $500{,}000$ ciclos ($10\text{ ms}$).

Base de tiempo de $1\text{ s}$: $50{,}000{,}000$ ciclos.

Baudios UART ($9600\text{ bps}$): $5{,}208$ ciclos por bit ($\approx 104.16\ \mu\text{s}$).

pantalla_4dig / decodificador_7seg / panel_fpga / panel_decimal: Multiplexado dinámico de los 4 displays de 7 segmentos y decodificación hexadecimal/decimal.

Cómo abrir y probar una práctica en Quartus Prime

Abre el archivo de proyecto .qpf dentro de la carpeta de la práctica deseada.

Verifica en Project Navigator que el módulo principal sea el Top-Level Entity y que sus módulos auxiliares (como interfaz_fpga.v) estén incluidos en el proyecto.

Ejecuta Start Compilation para sintetizar y generar el archivo de programación (.sof).

Abre Programmer, selecciona el programador USB-Blaster, carga el archivo .sof generado en output_files/ y presiona Start para descargar el diseño en la tarjeta EP4CE6E22C8N.

Índice de Prácticas

Bloque I — Compuertas Lógicas de 4 bits (Prácticas 01–07)

01. Compuerta AND de 4 bits (AND4B)

02. Compuerta OR de 4 bits (OR4B)

03. Compuerta NOT de 4 bits (NOT4B)

04. Compuerta NAND de 4 bits (NAND4B)

05. Compuerta NOR de 4 bits (NOR4B)

06. Compuerta XOR de 4 bits (XOR4B)

07. Compuerta XNOR de 4 bits (XNOR4B)

Bloque II — Circuitos Combinacionales e Integración (Prácticas 08–17)

08. Diseño y simplificación de funciones booleanas ($f = ab + a\overline{b} + \overline{a}c \equiv g = a + c$)

09. Medio sumador (Half Adder)

10. Sumador completo (Full Adder modular)

11. Restador binario por complemento a dos (con signo en display)

12. Multiplicador binario de 4 bits (producto decimal de $0$ a $225$)

13. Comparador binario de magnitud de 4 bits ($A > B$, $A = B$, $A < B$)

14. Multiplexor de 4 canales de 4 bits con memoria de captura

15. Demultiplexor de 4 bits de 1 a 4 canales

16. Decodificador BCD a 7 segmentos

17. Decodificador binario de 2 a 4 líneas

Bloque III — Flip-Flops, Divisores y Contadores (Prácticas 18–24)

18. Flip-Flop tipo D con reset síncrono y captura por ENTER

19. Flip-Flop tipo JK (retener, reset, set y conmutar)

20. Divisor de frecuencia de $N$ bits ($26\text{ bits}$, $f_{div} \approx 0.745\text{ Hz}$)

21. Generador de tick y barrido de display ($1\text{ kHz}$ y contador de segundos)

22. Contador ascendente decimal de 0 a 9

23. Contador descendente decimal de 9 a 0

24. Contador decimal con control de paro y reinicio

Bloque IV — Registros de Corrimiento, Conversión y ALU (Prácticas 25–30)

25. Registro de desplazamiento a la derecha de 4 bits

26. Registro de desplazamiento a la izquierda de 4 bits

27. Registro de desplazamiento bidireccional de 4 bits

28. Registro de desplazamiento con operación seleccionable (retener, recuperar, derecha, izquierda)

29. Convertidor binario a BCD mediante algoritmo Double Dabble (Shift-and-Add-3)

30. Unidad Aritmético-Lógica (ALU) de 4 bits con salida en displays de 7 segmentos y LEDs (sin FSM)

Bloque V — Máquinas de Estados Finitos / FSM (Prácticas 31–50)

31. Detector de secuencia serial 10 (arquitecturas Mealy y Moore en paralelo)

32. Semáforo automático con máquina de estados de Mealy

33. Semáforo automático con máquina de estados de Moore

34. Detector de secuencia binaria 101 con traslape

35. Detector de secuencia binaria 1101

36. Detector de paridad serial (par / impar)

37. Cerradura electrónica digital de 4 bits

38. Control de acceso secuencial mediante teclado (2-5-8-0)

39. Máquina expendedora (producto de $15$ unidades y cálculo de cambio)

40. Control de elevador de tres pisos

41. Semáforo vehicular con cruce peatonal por solicitud

42. Control de cruce ferroviario con doble sensor y barrera

43. Sistema de estacionamiento automático (capacidad de 4 lugares)

44. Control de lavadora automática con alarma sonora final (buzzer PWM)

45. Sistema de clasificación en banda transportadora (destinos A y B)

46. Transmisor serial UART (9600 bps, 8N1)

47. Receptor serial UART (9600 bps, 8N1)

48. Controlador maestro de comunicación SPI (Modo 0, lazo interno)

49. Cronómetro digital en centésimas de segundo (00.00 a 99.99 s)

50. Juego de reacción rápida con generador pseudoaleatorio LFSR de 16 bits
