# VHDL Derivative Filter – Pan-Tompkins Algorithm Digital Filter with MATLAB–VHDL Co-Simulation

## Overview

This repository contains a **VHDL implementation of a derivative filter**, which corresponds to one of the signal processing stages of the **Pan-Tompkins algorithm**, widely used for **QRS complex detection** in electrocardiogram (ECG) signals.

The derivative stage is responsible for emphasizing the **slope information** of the ECG waveform, highlighting rapid transitions associated with the QRS complex and attenuating low-frequency components.

---

## Related Filters

- [Low-Pass Filter (LPF)](https://github.com/Leoribeirops/Low-pass-vhdl-filter-pta)
- [High-Pass Filter (HPF)](https://github.com/Leoribeirops/high-pass-vhdl-filter-pta)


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

### MATLAB vs VHDL Output Comparison

![Signal comparison between MATLAB and VHDL](figure/fig1.png)

## Hardware Design Characteristics

- **Language**: VHDL
- **Architecture**: Fully synchronous
- **Arithmetic**: Fixed-point 9b fraction
- **Scaling**: Implemented via right shift (division by 8)
- **Target**: FPGA / ASIC compatible
- **Optimization focus**:
  - Low computational complexity
  - Efficient use of hardware resources
  - Suitability for low-power biomedical systems

---

## Project Structure

```text
├── startup.m
├── README.md
├── .gitignore
├── vhdl
│ └── derivative_filter.vhd
├── src
│ ├── main_PT_BR.m
│ └── main_EN_US.m
├── figure
├── data
│ └── HPF_out.mat
└── cosim_link
```



### Directory Description

- **`vhdl/`**
  - `derivative_filter.vhd`  
    VHDL description of the derivative-based digital filter. This module implements the discrete-time derivative operation suitable for hardware realization.

- **`src/`**
  - `main_EN_US.m`  
    MATLAB script (English version) for filter modeling, stimulus generation, and co-simulation control.
  - `main_PT_BR.m`  
    MATLAB script (Portuguese version) with equivalent functionality.

- **`data/`**
  - `HPF_out.mat`  
    Stored output data from a high-pass filtering stage or pre-processing step, used as input or reference during simulations.

- **`cosim_link/`**
  - Files related to the MATLAB–HDL co-simulation interface (e.g., ModelSim/Questa or equivalent linkage).

- **`figure/`**
  - Generated plots and figures from MATLAB simulations and result comparisons.

- **`startup.m`**
  - MATLAB startup script to configure paths, toolboxes, and co-simulation settings.

---

## Filter Description

The derivative filter is a discrete-time digital filter commonly used to emphasize rapid signal transitions. In signal processing pipelines, this type of filter is often employed for:

- Slope detection  
- Edge or peak enhancement  
- Pre-processing stages in feature extraction algorithms  

The VHDL implementation is structured to be compatible with synchronous digital systems and can be integrated into larger DSP architectures.

---

## MATLAB–VHDL Co-Simulation

This project supports co-simulation between MATLAB and a VHDL simulator, allowing:

- Validation of the VHDL filter against a MATLAB reference model  
- Sample-by-sample comparison between software and hardware descriptions  
- Early detection of numerical and timing mismatches  

The MATLAB scripts handle stimulus generation, simulation control, and result visualization.

---

## How to Use

### Step 1 – MATLAB Initialization

Open MATLAB in the **root directory of the project** and run:

```matlab
startup.m
```

### Step 2 – Run the Main MATLAB Script

Execute the main script in English:

```matlab
main_EN_US.m
```

This script performs the following operations automatically:

- Loads ECG data filtered from early stage HPF from the MIT-BIH database
- Generates stimulus signals:
- Impulse response
- Step response
- Checks and normalizes the input signal
- Computes the high-pass filter reference output in MATLAB
- Plots input and output signals for verification

### Step 3 – Co-Simulation Setup (First Run Only)

If this is the first execution on a given machine:

Navigate to the co-simulation folder:

```matlab
cd ('cosim_link');
```

Launch the Cosimulation Wizard:

```matlab
cosimWizard
```

Configure the wizard with:

- VHDL simulator executable path

- Top-level VHDL entity (derivative_filter)

- Fixed-point output format (signed, fractional bits as required)

### Step 4 – Run Co-Simulation Testbench

From MATLAB:

```matlab
open('cosim_link/derivative_filter.slx')
```
Run the Simulink model to:

- Apply the same impulse and step stimuli to the VHDL design
- Capture the VHDL output
- Export results back to MATLAB workspace

### Step 5 – Result Comparison

After simulation, the script automatically:

- Plots MATLAB reference output
- Plots VHDL output
- Displays a side-by-side comparison for visual validation
- Matching waveforms confirm the functional equivalence between the MATLAB model and the VHDL implementation.


1. **Configure MATLAB**
   - Ensure the required toolboxes are installed.
   - Run `startup.m` to set paths and initialize the environment.

2. **Run MATLAB Simulation**
   - Execute `main_EN_US.m` (or `main_PT_BR.m`) to:
     - Generate input signals
     - Run the reference MATLAB model
     - Trigger the co-simulation with the VHDL filter

3. **Analyze Results**
   - Output data and figures will be saved in the `data/` and `figure/` directories.
   - Compare MATLAB and VHDL outputs to verify functional equivalence.

---

## Requirements

- MATLAB (with DSP and HDL co-simulation support)
- VHDL simulator (e.g., ModelSim / Questa)
- Basic knowledge of digital signal processing and hardware description languages

---

## Notes

- This repository focuses on **functional correctness and validation**, not on final synthesis or FPGA-specific optimization.
- Word length, fixed-point effects, and timing constraints can be adapted depending on the target hardware platform.

---

## License

This project is intended for academic and research purposes.  
Please check or add a license file if redistribution or commercial use is planned.
