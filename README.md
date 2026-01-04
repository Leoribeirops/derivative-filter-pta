# VHDL Derivative Filter – Pan-Tompkins Algorithm

## Overview

This repository contains a **VHDL implementation of a derivative filter**, which corresponds to one of the signal processing stages of the **Pan-Tompkins algorithm**, widely used for **QRS complex detection** in electrocardiogram (ECG) signals.

The derivative stage is responsible for emphasizing the **slope information** of the ECG waveform, highlighting rapid transitions associated with the QRS complex and attenuating low-frequency components.

---

## Mathematical Model

The discrete-time derivative filter implemented in this project is defined by the following equation:

\[
y[n] = \frac{1}{8} \left( 2x[n] + x[n-1] - x[n-3] - 2x[n-4] \right)
\]

Where:
- \( x[n] \) is the input ECG sample filtered from Bandpass
- \( y[n] \) is the filtered output sample

This formulation is derived from the original Pan-Tompkins methodology and is optimized for **hardware implementation**, using only additions, subtractions, and a power-of-two scaling factor.

---

## Hardware Design Characteristics

- **Language**: VHDL
- **Architecture**: Fully synchronous
- **Arithmetic**: Fixed-point
- **Scaling**: Implemented via right shift (division by 8)
- **Target**: FPGA / ASIC compatible
- **Optimization focus**:
  - Low computational complexity
  - Efficient use of hardware resources
  - Suitability for low-power biomedical systems

---

## Project Structure

```text
.
├── DER_biowear.vhd   # VHDL implementation of the derivative filter
└── README.md         # Project documentation
