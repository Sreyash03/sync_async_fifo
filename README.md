# FIFO Design in Verilog (Synchronous & Asynchronous)

## Overview
This project implements **FIFO (First In, First Out)** buffers in Verilog HDL, including:
- **Synchronous FIFO** (single clock domain)
- **Asynchronous FIFO** (dual clock domain with Gray code synchronization)

FIFO buffers are widely used in digital systems for data buffering and clock domain crossing. 

---

## Features

### Synchronous FIFO
- Single clock for read and write
- Parameterizable `DATA_WIDTH` and `DEPTH`
- Full and empty flag generation
- Simple pointer increment logic
- Data count output

### Asynchronous FIFO
- Independent write and read clocks
- Gray code pointer synchronization
- Double flip-flop synchronizers for metastability protection
- Safe full and empty detection
- Parameterizable width and depth

---
