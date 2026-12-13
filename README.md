# DC Motor Position Control with MATLAB and Arduino

I modeled and controlled the position of a physical DC motor in a four-part Automatic Control Systems II laboratory. Starting from oscilloscope and sensor measurements, I derived a two-state model, implemented feedback controllers in MATLAB, and compared their measured responses with and without a magnetic brake. The final experiment used a full-order observer to estimate velocity from position feedback.

[Read the lab report (PDF, in Greek)](docs/report.pdf)

## Measured result on the test bench

I ran the same pole-placement controller with and without the magnetic brake. The unbraked response approached the **9 V position reference** with little visible steady-state error. With the brake engaged, the measured trace showed overshoot.

| Without magnetic brake | With magnetic brake |
| --- | --- |
| ![Measured DC motor position and reference without the magnetic brake](docs/position-step-without-brake.jpg) | ![Measured DC motor position and reference with the magnetic brake](docs/position-step-with-brake.jpg) |

*Original hardware traces from Figures 1 and 3 of the [lab report](docs/report.pdf). The vertical axis is the position-sensor voltage.*

[View the controller in MATLAB](src/LAB2.m)

## Experiments

| Lab | What I implemented | What the measurements show |
| --- | --- | --- |
| [01 · System identification](src/LAB1.m) | Estimated the motor time constant and gain from a step test, characterized the gearbox, and calibrated the Arduino sensor readings. | The measured motor time constant was approximately **0.47 s**. The resulting model uses the position-sensor and tachogenerator voltages as states. |
| [02 · State feedback](src/LAB2.m) | Designed a pole-placement controller with reference feedforward. Repeated the position step with the same controller settings after engaging the magnetic brake. | The recorded response without the brake approached the **9 V position reference** with little visible steady-state error. With the brake engaged, the trace showed overshoot. |
| [03 · Integral action](src/LAB3.m) | Added an integral of position error and logged the integrator state, motor response, and control command. | The recorded trial approached the reference after an initial motion in the opposite direction. |
| [04 · Observer-based output feedback](src/LAB4.m) | Designed a Luenberger observer and fed its estimated states to the controller. Logged tachogenerator measurements for comparison. | Position estimates tracked the measurements in the closed-loop trial. In the open-loop test, wraparound in the position sensor produced large transient errors in estimated velocity. |

The plots come from hardware runs. In Lab 2, the sinusoidal references shown in the report were overlaid after acquisition on responses recorded with a constant reference. The report also distinguishes the theoretical pole choices from the active settings in the archived scripts. Its calibration section derives values from the recorded readings. The archived scripts retain their configured values of 4.8793 V for the Arduino reference and 5.3367 V for the 7805 regulator.

## Observer validation on the test bench

In Lab 4, I used position feedback in a Luenberger observer and fed the estimated states back to the controller. In the closed-loop trial below, the estimated position follows the measured position during the step. The tachogenerator provided an independent velocity measurement for comparison in the report.

![Measured and observer-estimated motor position in the closed-loop test bench trial](docs/observer-measured-vs-estimated-position.jpg)

*Original hardware trace from Figure 13 (right) of the [lab report](docs/report.pdf#page=14).*

[View the observer and output-feedback experiment in MATLAB](src/LAB4.m)

## Hardware and software

- **Hardware** · DC motor test bench with a gearbox, position potentiometer, tachogenerator, magnetic brake, power amplifier, and Arduino Uno.
- **Software** · MATLAB and Control System Toolbox (`place`), plus the course's ArduinoIO interface for `analogRead` and `analogWrite`.
- **Execution** · `LAB1.m` is a calibration snippet that expects measurements and calibration constants in the MATLAB workspace. The remaining scripts expect an Arduino object named `a` and the bench-specific calibration. The controller runs in MATLAB, with the Arduino reading sensors and outputting PWM. The scripts use elapsed time measured in the loop. The original measurements are presented in the PDF.

## Author

**Dimitrios Psarras** · Automatic Control Systems II laboratory, May 2025
