# nucleo-l476rg-emu

Ein Emulator für das **STM32 NUCLEO-L476RG** (STM32L476RG, Cortex-M4F) mit dem
Praktikumsaufsatz aus *Programmierung eingebetteter Systeme*. Er basiert auf QEMU.
Damit kannst du ohne echte Hardware in STM32CubeIDE bauen, debuggen und Schritt für
Schritt durch den Code gehen. Das Board siehst und bedienst du in einem eigenen Fenster.

> **Status: in Entwicklung.** Was schon geht und was noch fehlt, steht in [PLAN.md](PLAN.md).

## Ziele

- Der Code läuft auf einem **echten Cortex-M4-Kern** (QEMU/TCG). Register, Flags und
  Speicher stimmen im CubeIDE-Debugger also genau.
- Generierter **CubeMX-/HAL-Code läuft unverändert**: `SystemClock_Config` (PLL 80 MHz),
  GPIO, USART2, ADC1, TIM2 (Encoder).
- **Aufsatz:** 16 LEDs an GPIOC, 8 Kippschalter an GPIOB (Prellen wahlweise simuliert),
  Poti an PB0 (ADC1 Kanal 15), Drehgeber an PA0/PA1 (TIM2), LD2, UART-Konsole.
- **Timing:** Busy-Loops und SysTick laufen ungefähr wie bei 80 MHz. Das Tempo lässt sich
  von 0,1× bis 10× einstellen.
- Aufsätze werden in **Konfigurationsdateien** beschrieben (`boards/*.toml`). So lassen
  sich weitere Aufsätze nachrüsten.

## Aufbau

| Pfad | Inhalt |
|---|---|
| `qemu/` | QEMU-Version, Patch-Serie (`patches/`) und `build.sh` |
| `boards/` | Beschreibungen der Aufsätze (was an welchem Pin hängt) |
| `nucleo_emu/` | Launcher, GDB-Proxy, Brücke und Fenster (Python + HTML/CSS/JS) |
| `firmware/tests/` | Kleine Testprogramme je Peripherie |
| `tests/` | Automatischer Testlauf (headless) |
| `cubeide/` | Debug-Konfiguration (`.launch`) für STM32CubeIDE |

## Bauen (vorläufig)

Abhängigkeiten (Ubuntu):

```sh
sudo apt install ninja-build pkg-config libpixman-1-dev libfdt-dev gir1.2-webkit2-4.1
```

QEMU mit der Maschine `nucleo-l476rg` bauen:

```sh
qemu/build.sh
```

`install.sh`, der Befehl `nucleo-emu` und die Anleitung für CubeIDE kommen mit den
nächsten Meilensteinen.

## Lizenz

GPL-2.0-or-later, siehe [LICENSE](LICENSE). Die Patches in `qemu/patches/` gehören zu
QEMU und stehen deshalb unter derselben Lizenz. QEMU selbst und die STM32-HAL liegen
nicht in diesem Repository. Sie werden beim Bauen geladen bzw. lokal eingebunden.
