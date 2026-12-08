# AI transcription of image content: Summary_34840_2026.pdf

> Generated offline by a local vision model (qwen3-vl:8b-instruct) from pages/slides whose content is images (equations, plots, diagrams). It may contain transcription errors: check the original file before relying on an equation.

## Summary_34840_2026.pdf, page 1

34840 Summary

## Summary_34840_2026.pdf, page 7

Acoustic impedance

$Z_a = \frac{\hat{p}}{\hat{q}}$

$Z_a = \frac{\rho c^2}{j\omega V}$ Volume

$Z_a = \frac{j\omega\rho l}{S}$ Open tube

## Summary_34840_2026.pdf, page 12

Sound Reduction index, R

$\tau = \frac{P_2}{P_1}$ (Transmitted / Incident power)

$R = 10\log\frac{P_1}{P_2} = 10\log\frac{1}{\tau}$ (dB)

$R = L_1 - L_2 + 10\log\frac{S}{A_2}$ (dB)

S is area of partition wall

A₂ is absorption area of receiving room, determined from volume and reverberation time:

$A_2 = \frac{55.3 V_2}{c T_2}$

The diagram shows a schematic of sound transmission through a partition wall. It depicts two rooms labeled 1 and 2, with a partition wall (L₁ and L₂) separating them. A source in room 1 emits sound power P₁, which is partially transmitted as P₂ into room 2. The areas S and A₂ represent the surface area of the partition wall and the absorption area of room 2, respectively. Arrows indicate the direction of sound propagation from the source to the partition and then into the receiving room.

## Summary_34840_2026.pdf, page 13

The mass law

Mass law at normal incidence: Field incidence (approx. for diffuse field):
$ R_0 = 20 \log\left(\frac{m\omega}{2\rho c}\right) $
$ R_{field} \approx R_0 - 5 $ dB

Multi-element partition
• Sound transmission trough more than one element

$ \tau_{res} = \frac{1}{S} \sum_{i=1}^{n} \tau_i S_i $

$ R_{res} = -10\log(\tau_{res}) = -10\log\left( \frac{1}{S} \sum_{i=1}^{n} S_i 10^{-0.1R_i} \right) $

The diagram shows a blue rectangular wall with a white door inset, indicating a multi-element partition where sound transmission occurs through more than one element (e.g., the door and surrounding wall). The axes are not explicitly labeled as it is a schematic representation rather than a plot or chart.

## Summary_34840_2026.pdf, page 14

Linear mechanical systems

• Spring:
$F_S = s(\xi_2 - \xi_1)$
The diagram shows a spring element with two ends labeled 1 and 2. The displacement at end 1 is $\xi_1$, and at end 2 is $\xi_2$. The force $F_S$ exerted by the spring is proportional to the difference in displacements, with proportionality constant $s$.

• Damper:
$F_r = r(v_2 - v_1)$
$v = \frac{d\xi}{dt}$
The diagram shows a damper element with two ends labeled 1 and 2. The velocity at end 1 is $v_1$, and at end 2 is $v_2$. The force $F_r$ exerted by the damper is proportional to the difference in velocities, with proportionality constant $r$. Velocity is defined as the time derivative of displacement.

• Mass:
$F = ma$
$a = \frac{d^2\xi}{dt^2}$
The diagram shows a mass element labeled 'm' subjected to an external force $F$, which is given as $Fcos\omega t$. The acceleration $a$ of the mass is defined as the second time derivative of displacement $\xi$. The system includes a spring with stiffness $s$ and a damper with damping coefficient $r$, both connected to the floor. The forces acting on the mass are the external force $F$, the spring force $F_s$, and the damping force $F_r$.

