# AI transcription of image content: 34840_Lecture8_2026.pdf

> Generated offline by a local vision model (qwen3-vl:8b-instruct) from pages/slides whose content is images (equations, plots, diagrams). It may contain transcription errors: check the original file before relying on an equation.

## 34840_Lecture8_2026.pdf, page 1

Loudspeakers

The image displays two types of loudspeakers: a large woofer on the left and a compact speaker enclosure on the right. The woofer is shown with its cone, voice coil, and terminal connections visible, indicating it's designed for low-frequency reproduction. The speaker enclosure features a tweeter at the top and a larger woofer below, suggesting it’s a two-way system capable of reproducing both high and low frequencies. Both components are black and appear to be constructed for professional or high-fidelity audio applications.

## 34840_Lecture8_2026.pdf, page 3

Driver example
8" woofer – Peerless NE225

Frequency and Impedance Response:

On axis
30 degrees
60 degrees

SPL [dB] @ 2.83 Vrms/1m
Impedance [Ohms] @ 1.415 Vrms

Frequency [Hz]

This chart shows the frequency response (in dB) and impedance (in Ohms) of an 8" woofer, Peerless NE225, measured at different angles from the driver axis: on-axis (black), 30 degrees (pink), and 60 degrees (red). The SPL curves indicate that the on-axis response is generally higher than off-axis responses, with a peak around 100 Hz and a roll-off above approximately 2 kHz. The impedance curve (blue) shows a relatively flat response below 1 kHz, rising sharply at higher frequencies, indicating a reactive load typical of loudspeaker drivers.

The x-axis represents frequency in Hertz (Hz), spanning from 10 Hz to 100 kHz on a logarithmic scale. The left y-axis is the sound pressure level (SPL) in decibels (dB) measured at 2.83 Vrms/1m, while the right y-axis is impedance in Ohms measured at 1.415 Vrms. Key trends include: the on-axis SPL peaks around 90 dB near 1 kHz and drops off above 2 kHz; the impedance increases with frequency, reaching over 160 Ohms at high frequencies; and the off-axis responses (30° and 60°) are lower than on-axis, especially in the midrange.

## 34840_Lecture8_2026.pdf, page 6

Loudspeaker drivers

Surround
Diaphragm or cone
Voice coil former
Dust cap
Frame or basket
Spider
Top Plate
Magnet
Pole piece
Voice coil

## 34840_Lecture8_2026.pdf, page 8

Baffled piston

$F \rightarrow U$

Uniform surface velocity

The image illustrates a baffled piston model used in acoustics to describe how a speaker cone radiates sound waves into free space. The diagram shows a piston (representing the speaker diaphragm) moving with uniform surface velocity $U$, which generates acoustic pressure waves depicted as concentric arcs. The force $F$ applied to the piston is shown driving this motion, and the baffled condition implies that the piston is backed by an infinite rigid baffle, preventing sound reflection from behind. This model simplifies the complex radiation pattern of real loudspeakers for theoretical analysis.

## 34840_Lecture8_2026.pdf, page 11

Directivity
Far-field approximation

$ R(f,\theta) $

dB

$\theta$

ka=8

4

2

1

This diagram illustrates the directivity pattern of a sound source in the far-field region, with $R(f,\theta)$ representing the sound pressure level in decibels (dB) as a function of angle $\theta$. The plot shows multiple lobes and nulls, indicating directional radiation characteristics. Key values include ka=8, which is a parameter related to the size and frequency of the source, and contour lines labeled 1, 2, and 4, likely representing different amplitude levels or normalized intensities. The pattern suggests that the directivity varies significantly with angle, with some directions exhibiting higher intensity (e.g., near $\theta = 0^\circ$) while others show nulls or lower radiation.

## 34840_Lecture8_2026.pdf, page 14

The image contains two identical diagrams showing a conical acoustic horn structure with colored components.

Top Diagram:
This diagram illustrates a cross-section of an acoustic horn or loudspeaker enclosure. The blue outline represents the outer rim of the cone, which is likely made of a rigid material such as metal or plastic. The gray area inside the blue outline indicates the main body of the cone, possibly constructed from a flexible diaphragm material like paper or polymer. At the center of the cone is a red circular region, which may represent the driver's voice coil or magnet assembly. On either side of the central cylinder are yellow, fan-like structures with green and red segments; these likely depict the suspension system (e.g., spider) that holds the diaphragm in place and allows it to move.

Bottom Diagram:
This diagram is identical to the top one, showing the same conical structure from a slightly different perspective or angle. The components are labeled similarly: blue for the outer rim, gray for the main cone body, red for the central driver assembly, and yellow with green/red segments for the suspension system.

Both diagrams depict an acoustic horn transducer designed to convert electrical signals into sound waves by vibrating its diaphragm (the gray conical surface). The suspension system ensures controlled movement of the diaphragm. The color coding may indicate different materials or functional zones within the device, such as conductive elements (red), structural supports (green), and flexible components (yellow).

No text or equations are present in the image.

## 34840_Lecture8_2026.pdf, page 15

Response at 2 kHz [D. G. Nielsen ]

## 34840_Lecture8_2026.pdf, page 19

Vented box
Helmholtz resonator boosting low frequencies

$U_L$
$U_D$
$U_P$

Infinite Baffle

The diagram illustrates a vented loudspeaker enclosure with two drivers and a Helmholtz resonator (the port). The arrows indicate the sound pressure levels at different points: $U_L$ is the sound pressure level in the listening space, $U_D$ is the direct sound from the driver, and $U_P$ is the sound pressure from the port. This setup uses the Helmholtz resonance to boost low-frequency output by allowing air to move through the port at specific frequencies, enhancing bass response. The "Infinite Baffle" label indicates that the enclosure's rear side is acoustically infinite (i.e., not reflecting sound), which simplifies the analysis of the driver’s radiation pattern.

## 34840_Lecture8_2026.pdf, page 20

Vented box

$ \text{db (I(Mapl) * frequency)} $ $ \text{db (I(Mal) * frequency)} $ $ \text{db (I(Cab) * frequency)} $

Frequency

Driver Vent Total

This chart shows the frequency response of a vented speaker enclosure. The x-axis represents frequency in Hz, ranging from 10Hz to 1.0kHz. The y-axis represents sound pressure level in decibels (dB). Three curves are plotted: red for the driver's output, green for the vent's contribution, and blue for the total system response. The driver peaks around 30Hz at approximately -20 dB, while the vent contributes significantly below 100Hz. The total response combines both components, showing a relatively flat response from about 100Hz to 300Hz before gradually decreasing above 300Hz.

## 34840_Lecture8_2026.pdf, page 21

Displacement

The graph plots displacement (in meters) versus frequency (in Hz). The x-axis ranges from 1.0Hz to 10kHz, while the y-axis ranges from 0m to 1.2m. The curve shows a rapid decrease in displacement as frequency increases, starting at approximately 1.2m at 1.0Hz and approaching zero by 3.0kHz.

The equation shown is:
$$
\hat{x} = \int \hat{u}dt = \frac{\hat{U}}{j\omega}
$$

## 34840_Lecture8_2026.pdf, page 25

Microphones vs loudspeaker

RI
Re
H1
Mmd
Rms
Cms
E1
Ma1
P1
1Vac
100K
200
1m
1
51u
18.14
1meg
12.2p
Raf
Cab
Ri
1000000g

The image shows a schematic diagram of an electronic circuit that appears to model or compare the electrical characteristics of microphones and loudspeakers, with components labeled for impedance (RI, Re), inductance (Mmd), resistance (Rms), capacitance (Cms), voltage sources (E1), current sources (Ma1), and various resistors and capacitors. The diagram includes symbols for transistors or amplifiers (H1, H2, F1) and a microphone symbol at the top. This schematic is likely used to illustrate the electrical behavior of audio transducers in an acoustics context.

The circuit appears to be designed to model the input impedance and frequency response characteristics of microphones and loudspeakers, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their electrical behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms, 18.14 for Ma1, 1meg for Raf, 12.2p for Cab, and 1000000g for Ri.

The circuit diagram is likely used to illustrate the electrical characteristics of microphones and loudspeakers in an acoustics context, with components such as resistors (RI, Re), capacitors (Cms, Cab), inductors (Mmd), and amplifiers (H1, H2) arranged to simulate their behavior. The presence of a voltage source (E1) and current source (Ma1) suggests that the circuit is designed to analyze how these transducers interact with an audio signal.

The diagram includes several labeled components: RI (input impedance), Re (resistance), Mmd (inductance), Rms (resistance), Cms (capacitance), E1 (voltage source), Ma1 (current source), P1 (power source or load), 1Vac (voltage source of 1 volt AC), Raf (resistor), Cab (capacitor), and Ri (input impedance). The values are also shown, such as 200 for Re, 1m for Mmd, 51u for Cms

## 34840_Lecture8_2026.pdf, page 26

High frequency driver

SPL [dB]
100
95
90
85
80
75
70
65
60
55
50
10 100 1000 10000 100000 Frequency [Hz]

The chart shows the frequency response of a high-frequency driver, with SPL (sound pressure level) in dB on the y-axis and frequency in Hz on the x-axis. The graph includes multiple lines representing different impedance values: black for 64 Ω, red for 32 Ω, green for 16 Ω, blue for 8 Ω, and a lower curve for 4 Ω. The SPL peaks around 90 dB at frequencies below 1 kHz, then drops sharply above 10 kHz. Impedance values are shown on the right y-axis.

The image also shows a physical high-frequency driver component with a black circular housing and central diaphragm.

## 34840_Lecture8_2026.pdf, page 30

Design Or Acoustics?

## 34840_Lecture8_2026.pdf, page 32

Hearing Aids - Balanced armature

Balanced Armatu
Diaphragm
Memb
Coil
Armature
Yoke

$F_{\Phi} = 0 \text{ N}$

$\Phi_A > 0 \text{ Wb}$

$i > 0 \text{ A}$

The diagram shows a cross-sectional view of a balanced armature hearing aid driver. It illustrates the magnetic circuit with two opposing permanent magnets (N and S poles) creating a magnetic field. The coil is positioned between these poles, and when current $i > 0 \text{ A}$ flows through it, it generates a flux $\Phi_A > 0 \text{ Wb}$. This flux interacts with the magnetic field to produce a force on the armature, which in turn moves the diaphragm. The key feature is that the net force $F_{\Phi} = 0 \text{ N}$ when the system is balanced, meaning the coil's magnetic force cancels out any unbalanced forces from the permanent magnets, allowing for precise and efficient movement of the armature.

The diagram on the right shows a schematic representation of the magnetic circuit. It depicts two opposing magnetic poles (N and S) with flux lines $\Phi_{g1}$ and $\Phi_{g2}$ indicating the magnetic field paths through the air gaps. The coil is shown with current $i > 0 \text{ A}$ flowing, generating an axial magnetic flux $\Phi_A > 0 \text{ Wb}$. The force on the armature due to this flux is indicated as $F_{\Phi} = 0 \text{ N}$, which implies that in a balanced configuration, the net electromagnetic force is zero. This design allows for high efficiency and low distortion by balancing forces within the system.

The left diagram shows an exploded view of the hearing aid components including the diaphragm, coil, armature, yoke, and balanced armature assembly. The armature is connected to the diaphragm via a membrane (Membrane), which transmits vibrations from the armature to the air inside the ear canal. The coil is attached to the armature and moves within the magnetic field created by the permanent magnets. This movement generates an electrical signal that can be amplified and sent to the speaker or directly into the ear canal.

The balanced armature design allows for a compact, lightweight hearing aid with high sound quality and low distortion due to its efficient force cancellation mechanism. The diagram illustrates how the coil's magnetic field interacts with the permanent magnets to produce precise movement of the diaphragm without requiring large mechanical components.

