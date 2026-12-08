# AI transcription of image content: 34840_vibration_2026.pdf

> Generated offline by a local vision model (qwen3-vl:8b-instruct) from pages/slides whose content is images (equations, plots, diagrams). It may contain transcription errors: check the original file before relying on an equation.

## 34840_vibration_2026.pdf, page 3

bridge

radiators

circulating pump

boiler

3

## 34840_vibration_2026.pdf, page 8

Sources of vibration

• Periodic sources
The top row illustrates periodic vibration sources: a rotating shaft with an unbalanced mass (causing harmonic oscillation), meshing gears (transmitting repetitive mechanical impulses), a rolling wheel on a surface (generating continuous vibrational forces due to contact and deformation), and a rotating disc (producing rotational-induced vibrations).

• Transient sources
The bottom row depicts transient vibration sources: an impact hammer striking a surface (creating short-duration, high-amplitude shock waves); a reciprocating piston in a cylinder (generating intermittent pressure pulses); a falling object onto a surface (producing impulsive force and subsequent decaying oscillations); and a dropped object into a hole or cavity (causing transient vibrations as it impacts the bottom and rebounds).

## 34840_vibration_2026.pdf, page 13

Discrete models

$\xi_1(t)$ $\xi_2(t)$

spring mass

damper

Continuous models

$\xi(t,x)$

E , ρS

x

This image shows two mechanical vibration models: a discrete model with two masses connected by springs and dampers, where displacement is represented as time-dependent functions ξ₁(t) and ξ₂(t); and a continuous model of a beam with material properties E (Young's modulus) and ρS (density times cross-sectional area), where displacement is a function of both time t and position x along the beam.

## 34840_vibration_2026.pdf, page 14

Linear mechanical systems

• Spring:
$F_s = s(\xi_2 - \xi_1)$
The diagram shows a spring element with two ends labeled 1 and 2. The displacement at end 1 is $\xi_1$, and at end 2 is $\xi_2$. The force $F_s$ exerted by the spring is proportional to the difference in displacements, with stiffness coefficient $s$. The direction of force is along the x-axis.

• Damper:
$F_r = r(v_2 - v_1)$
$v = \frac{d\xi}{dt}$
The diagram shows a damper element with two ends labeled 1 and 2. The velocity at end 1 is $v_1$, and at end 2 is $v_2$. The force $F_r$ exerted by the damper is proportional to the difference in velocities, with damping coefficient $r$. Velocity is defined as the time derivative of displacement.

• Mass:
$F = ma$
$a = \frac{d^2\xi}{dt^2}$
The diagram shows a mass element labeled 'm'. An external force $F$ acts on it. The acceleration $a$ of the mass is proportional to the applied force and inversely proportional to the mass, according to Newton's second law. Acceleration is defined as the second time derivative of displacement.

## 34840_vibration_2026.pdf, page 18

Simple resonators - Examples

pendulum

mass-spring combination

Helmholtz-resonator

gasbubble in water

$ \xi(t) $

m

s

gas

water

18

## 34840_vibration_2026.pdf, page 19

MDOF resonators - Examples

coupled pendula

mass-spring combination

ship diesel on double elastic mounts

railway bogy (s = springs)

19

## 34840_vibration_2026.pdf, page 20

Loudspeaker as SDOF oscillator

Front suspension
s₁
Cone
m
s₂
Rear suspension
Voice coil
Cradle

Fig. 4.1 Cross-section of a moving-coil direct radiator loudspeaker in a baffle. Reproduced from Borwick, J. (ed.) (1988) Loudspeaker and Headphone Handbook. Butterworth, London.

s = s₁ + s₂

20

## 34840_vibration_2026.pdf, page 26

$\Omega = \omega / \omega_0$

$\zeta = \frac{r}{2m\omega_0}$

(a)

$\left| \frac{\xi_1}{\xi_{st}} \right|$ vs. Frequency ratio $\Omega$

This plot shows the amplitude response of a damped oscillator, normalized by static deflection ($\xi_{st}$), versus frequency ratio ($\Omega = \omega / \omega_0$). The vertical axis is logarithmic and ranges from 0.1 to 100. Four curves correspond to different damping ratios $\zeta$: 0.01 (sharp peak at resonance), 0.1, 0.5, and 1.0. As damping increases ($\zeta$ increases), the peak amplitude decreases and the bandwidth of the resonance broadens.

(b)

$\left| \frac{F_f}{F_1} \right|$ vs. Frequency ratio $\Omega$

This plot shows the force transmissibility (ratio of transmitted force to input force) versus frequency ratio ($\Omega = \omega / \omega_0$). The vertical axis is logarithmic and ranges from 0.1 to 100. Four curves correspond to different damping ratios $\zeta$: 0.01, 0.1, 0.5, and 1.0. As damping increases ($\zeta$ increases), the peak transmissibility decreases and the bandwidth of the resonance broadens.

Lower left plot:

$-\psi$ vs. Frequency ratio $\Omega$

This plot shows the phase angle (in degrees) between displacement and force versus frequency ratio ($\Omega = \omega / \omega_0$). The vertical axis is in degrees, ranging from 0 to 180. Four curves correspond to different damping ratios $\zeta$: 0.01, 0.1, 0.5, and 1.0. As frequency increases, the phase angle approaches 180° for all cases. At resonance ($\Omega = 1$), the phase shift is approximately 90° for low damping and shifts towards 180° as damping increases.

Lower right plot:

$-\phi$ vs. Frequency ratio $\Omega$

This plot shows the phase angle (in degrees) between displacement and force versus frequency ratio ($\Omega = \omega / \omega_0$). The vertical axis is in degrees, ranging from 0 to 180. Three curves correspond to different damping ratios $\zeta$: 0.01, 0.10, and 0.50. As frequency increases, the phase angle approaches 180° for all cases. At resonance ($\Omega = 1$), the phase shift is approximately 90° for low damping and shifts towards 180° as damping increases. The curve for $\zeta=0.50$ shows a more rapid phase change near resonance compared to lower damping values.

## 34840_vibration_2026.pdf, page 27

$|u| = |\frac{e}{i}| = \frac{|E|}{\sqrt{(s - \omega^2 m)^2 + (\omega r)^2}} = \frac{|F|}{\sqrt{m^2(\omega_0^2 - \omega^2)^2 + (\omega r)^2}}$

$\Omega = \frac{\omega}{\omega_o} \ll 1 \iff \text{Stiffness controlled } |\frac{e}{i}| = \frac{|F|}{s}$

$\approx 1 \iff \text{Damping controlled } |\frac{e}{i}| = \frac{|F|}{\omega_0 r}$

$\gg 1 \iff \text{Mass controlled } |\frac{e}{i}| = \frac{|F|}{m \omega^2}$

---

**Left Plot (log |ξ| vs log Ω):**
This plot shows the logarithmic magnitude of displacement response, $|\xi|$, versus the logarithmic frequency ratio $\Omega$. The peak resonance occurs at $\Omega=1$ and is broadened by damping. As $\Omega \ll 1$, the system behaves as stiffness-controlled; as $\Omega \gg 1$, it becomes mass-controlled.

**Right Plot (log |ξ̇| vs log Ω):**
This plot shows the logarithmic magnitude of velocity response, $|\dot{\xi}|$, versus the logarithmic frequency ratio $\Omega$. The peak resonance is at $\Omega=1$ and its shape depends on damping. As $\Omega \ll 1$, it behaves as stiffness-controlled; as $\Omega \gg 1$, mass-controlled.

**Bottom Left Plot (Phase φ vs Ω):**
This plot shows the phase angle, $\phi$, of displacement versus frequency ratio $\Omega$. The phase starts at $-\pi$ for low frequencies, crosses zero near resonance ($\Omega=1$), and approaches $0$ for high frequencies. This indicates a shift from lagging to in-phase response.

**Bottom Right Plot (Phase φ vs Ω):**
This plot shows the phase angle, $\phi$, of velocity versus frequency ratio $\Omega$. The phase starts at $-\pi/2$ for low frequencies, crosses zero near resonance ($\Omega=1$), and approaches $0$ for high frequencies. This indicates a shift from lagging to in-phase response.

---

## 34840_vibration_2026.pdf, page 28

F(t)
m
u(t)
r
s

$\underline{u} e^{i\omega t} = \frac{\underline{F}e^{i\omega t}}{(s - \omega^2 m) + i\omega r} = \frac{\underline{F}e^{i\omega t}}{m(\omega_0^2 - \omega^2) + i\omega r}$

"Frequency response function" = (output)/(input); e.g.

Receptance:
$\underline{H}(\omega) = \frac{\underline{u} e^{i\omega t}}{\underline{F}e^{i\omega t}} = \frac{1}{m(\omega_0^2 - \omega^2) + i\omega r}$

Mobility:
$\underline{Y}(\omega) = \frac{\dot{\underline{u}} e^{i\omega t}}{\underline{F}e^{i\omega t}} = \frac{i\omega}{m(\omega_0^2 - \omega^2) + i\omega r}$

Or
Admittance

$\underline{Y}(\omega) = i\omega H(\omega) = \frac{1}{Z_m(\omega)}$

Impedance

This image shows a schematic of a single-degree-of-freedom (SDOF) vibration system with mass m, damping r, and stiffness s. An external force F(t) is applied to the mass, causing displacement u(t). The diagram illustrates the derivation of frequency response functions for receptance H(ω), mobility Y(ω), and admittance Y(ω), which are defined as ratios of output (displacement or velocity) to input (force) in the frequency domain. The equations show how these quantities depend on system parameters like mass, damping, natural frequency ω₀, and excitation frequency ω. The impedance Zₘ(ω) is also shown as the reciprocal of admittance Y(ω).

## 34840_vibration_2026.pdf, page 31

Moving Acoustics, Chalmers Vibroacoustic Group

Waves in beams 1

Pause
Play
Return

Quasi-longitudinal wave

The image displays a diagram illustrating a quasi-longitudinal wave within a beam structure. The central graphic consists of a series of blue dots arranged in a pattern that suggests wave propagation along the length of the beam, with variations in density indicating amplitude or phase changes. This visualization is likely used to demonstrate how waves behave in structural beams, particularly focusing on modes that are not purely longitudinal but have components of transverse motion.

The interface includes controls for "Pause," "Play," and "Return," suggesting this is an interactive simulation or animation from the course material. The title "Waves in beams 1" indicates this is part one of a series exploring wave phenomena in beam structures, specifically focusing on quasi-longitudinal waves as described by the Chalmers Vibroacoustic Group.

The diagram does not include any explicit axes, numerical units, or quantitative values; it serves primarily as a qualitative representation of wave behavior. The trend shown is the spatial variation of the wave along the beam's length, with the density of dots representing the displacement field at different points in time (if animated).

## 34840_vibration_2026.pdf, page 32

Moving Acoustics, Chalmers Vibroacoustic Group

Waves in beams 2

Pause
Play
Return

Bending wave
Very thin beam
Thin beam
Thick beam
Very thick beam

The diagram shows a series of blue dots arranged in a wavy pattern across the top portion. This represents the displacement field or mode shape of a bending wave propagating along a beam. The red arrow points to a specific location on the wave, likely indicating a point of maximum deflection or a node/antinode for demonstration purposes.

The text below indicates different beam thickness categories: "Very thin beam," "Thin beam," "Thick beam," and "Very thick beam." These correspond to different physical models or boundary conditions used in the simulation. The term "Bending wave" is highlighted, indicating that this visualization pertains specifically to flexural (bending) waves.

The interface includes controls for "Pause," "Play," and "Return," suggesting this is an interactive simulation or animation from a course module on vibroacoustics.

## 34840_vibration_2026.pdf, page 33

Moving Acoustics, Chalmers Vibroacoustic Group

Dispersion

Excitation with a pulse
medium with dispersion

medium without dispersion

Pause
Play
Return

## 34840_vibration_2026.pdf, page 34

Bending wave propagation

Upper limit for bending waves
Air
c = 344 m/s

$ \lambda = 6h $

Concrete
200 mm
100 mm
50 mm

Glass
10 mm
5 mm
2 mm

C_B, m/s
Frequency, Hz

This chart shows the propagation of bending waves in different materials as a function of frequency. The vertical axis represents the bending wave speed (C_B) in meters per second, and the horizontal axis is frequency in Hertz. For concrete, the wave speeds decrease with increasing frequency for thicknesses from 200 mm down to 50 mm. For glass, similar trends are shown for thicknesses of 10 mm, 5 mm, and 2 mm. The red line represents the speed of sound in air (c = 344 m/s), which is constant across all frequencies. The dashed horizontal line indicates the upper limit for bending waves, above which bending wave propagation becomes negligible.

## 34840_vibration_2026.pdf, page 40

Various Vibration Isolating Materials

|                     | Coil Spring       | Rubber Isolator     | Cork               | Felt              |
|---------------------|-------------------|---------------------|--------------------|-------------------|
| Static deflection limit | Design free      | Up to 10% of max. thick | Up to 6% thick (max. 10 cm) | —                 |
| Correction factor for static deflection | 1               | 1.1 ~ 1.6           | 1.8 ~ 5            | 9 ~ 17            |
| Effective frequency range | 5 Hz or less    | 5 Hz or more        | 40 Hz or more      | 100 Hz or more    |
| Allowable load (kg/cm²) | Design free     | 2 ~ 6               | 2.5 ~ 4            | 0.2 ~ 1.5         |

(a)  
(b)  
(c)  
(d)

The table compares four vibration isolating materials: Coil Spring, Rubber Isolator, Cork, and Felt. It details their static deflection limits, correction factors for static deflection, effective frequency ranges, and allowable loads in kg/cm². For example, coil springs have no specified static deflection limit but are effective at 5 Hz or less, while felt has a high correction factor (9~17) and is only effective at 100 Hz or more with low allowable load (0.2~1.5 kg/cm²). The diagrams illustrate various types of vibration isolators including rubber mounts, coil springs, and other mechanical components used in isolation systems.

The right-side illustration shows a variety of vibration isolator components: different shapes of cork blocks, coil springs, rubber isolators with metal housings, and other mounting hardware. These visual aids help to identify the physical forms of each material type mentioned in the table.

## 34840_vibration_2026.pdf, page 42

Examples of vibration isolation foundation for a machinery

Canvas duct
Fan
Flexible cord
Steel spring
Motor
Rubber
Common bed
Beam
motor
gearbo:
spring element

42

## 34840_vibration_2026.pdf, page 43

Large example

gear box
$v_g(t)$
$v_c(t)$
cover
vibration isolator

43

## 34840_vibration_2026.pdf, page 44

Small-size example

$\Delta L_p \sim 65\,\mathrm{dB}$

Pear

Poigud

loud-
speaker

microphone

44

## 34840_vibration_2026.pdf, page 47

Measuring mobility

• From complex transfer function through IDFT
– needs access to both input and response of the system, this is the classical 2-channel FFT method

[Diagram showing a block diagram for measuring mobility using a 2-channel FFT method.]

The diagram shows two channels: one for input and one for output. The input channel includes a preamp + AD, followed by a delay, then a window function, then an FFT. The output channel includes a preamp + AD, then a window function, then an FFT. Both FFT outputs are combined with the other FFT output to calculate TF1 (H1) and TF2 (H2). The input signal is generated by noise passed through a DA + amp and applied to a structure, which is measured by a microphone connected to the output channel.

est. power spectra:
$G_{AA}(f) = \frac{1}{n} \sum |A(f)|^2$
$G_{BB}(f) = \frac{1}{n} \sum |B(f)|^2$

est. cross spectrum:
$G_{AB}(f) = \frac{1}{n} \sum A^{*}(f) B(f)$

coherence: $v^2(f) = \frac{H_1(f)}{H_2(f)} = \frac{|G_{AB}|^2}{G_{AA} \cdot G_{BB}}$

SNR = $\frac{v^2(f)}{1 - v^2(f)}$

Source: Müller (2008)

From course 22001

## 34840_vibration_2026.pdf, page 51

Transmission of power – isolator

(a)
Source ——[F₁,v₁]—— Isolator (iw/s) ——[F_R,v'_R]—— Receiver
          Y_S                          Y_R

(b)
S ——[-F₁]—— Isolator ——[-F₁]—— R
      F₁                 F₁

This image shows two diagrams illustrating the transmission of power through an isolator. Diagram (a) depicts a system with source, isolator, and receiver components, showing force and velocity variables along with impedance values. The isolator is labeled with "iw/s," indicating its dynamic behavior in terms of frequency-dependent impedance. Diagram (b) shows a simplified representation where forces are transmitted through the isolator, with arrows indicating directionality: F₁ from source to isolator, -F₁ from isolator to receiver, and -F₁ at the isolator's input side, suggesting force reversal or reflection due to isolation effects.

## 34840_vibration_2026.pdf, page 54

Thanks!

