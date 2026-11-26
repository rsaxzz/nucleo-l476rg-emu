# Plan: nucleo-l476rg-emu – Emulator für STM32 NUCLEO-L476RG (+ PE-Praktikumsaufsatz)

## Architektur

```
 STM32CubeIDE ──GDB──▶ nucleo-emu gdb-proxy (:3333) ──▶ QEMU gdbstub (:3334)
                       (übersetzt monitor reset/halt …)       │
                                                              ▼
                       QEMU 10.2.1 + patches/  ── Maschine nucleo-l476rg
                       (echte Cortex-M4-Ausführung, -icount, NVIC/SysTick)
                         ├─ FLASH (ACR), PWR (VOS), ADC1, TIM2 (Encoder) ← neu
                         └─ pe-board-Brücke ── chardev/Socket ──┐
                                                                ▼
                       nucleo-emu (Python): Fenster (pywebview + HTML/CSS/JS)
                         ├─ Board-Beschreibung boards/*.toml (LEDs, Schalter, Poti, Encoder)
                         ├─ UART-Konsole + PTY-Symlink ~/.local/state/nucleo-emu/uart
                         └─ Status (läuft/Breakpoint/HardFault/Error_Handler), Tempo 0,1×–10×
```

- **Sprachen:** C für die QEMU-Patches (anders geht es nicht), Python für Launcher,
  GDB-Proxy, Brücke und Tests, HTML/CSS/JS für die Oberfläche im eigenen App-Fenster (pywebview/GTK).
- Die QEMU-Seite kennt nur Pins und ADC-Kanäle, nicht den Aufsatz. Was wo angeschlossen
  ist, steht in `boards/pe-praktikum.toml`. Ein späterer FESTO-Aufsatz (C 9) ist eine weitere Datei.

## Meilensteine

| # | Ziel | Abnahme |
|---|------|---------|
| M0 | Repo-Gerüst, QEMU-Quellen, Build-Skript | `qemu/build.sh` baut `qemu-system-arm` mit Maschine `nucleo-l476rg` |
| M1 | Dein Projekt läuft unverändert, Debuggen in CubeIDE | `PE_Praktikum.elf` ohne `Error_Handler`, `aufg02` schreibt Tabelle nach `0x20000000` (per GDB geprüft), `.launch` + GDB-Proxy (Reset, Halt in `main`) |
| M2 | Peripherie vollständig | GPIO in/out, ADC1 (Kalibrierung, Kanal 15), TIM2 Encoder + Quadratur im IDR, USART2 rein/raus, SysTick/HAL_Delay, Busy-Loop-Timing ≈ 80 MHz |
| M3 | Fenster | Board-Grafik mit Glow/Helligkeit, Schalter (1–8), Poti, Encoder, LD2, Reset, Register-Panel, Status, Tempo, UART-Terminal, Hell/Dunkel |
| M4 | Tests | Testfirmware je Peripherie in `firmware/tests/`, headless Testlauf `tests/run.py`, Abnahmetest mit deinem Projekt |
| M5 | Auslieferung | `install.sh`/`uninstall.sh`, Startmenü-Eintrag, `nucleo-emu`, `README.md` + Anleitung CubeIDE |
