# Ojas Sharma - Project Personal Statement

## Contributions

I worked heavily in the early-stages of the project, writing much of the RTL for the single-cycle processor, laying out the structure of the processor and designing both its data and control flows. I also made sure we divided tasks and collaborated using proper practices in GitHub, as well as coming up with a joint wire naming scheme.

I created a template testbench for ease of testing, also writing exhaustive tests for many of the original components, such as the ALU.

I wrote a specification for all the control signals on the single-cycle processor, clearly defining their bit widths and different states, which allowed other people to design their components around the functions of the control unit, and for there not to be confusion over what signals are named, or what they do.

I wrote the pipeline registers, collaborating with Ruben to create a cohesive system using his hazard unit. We tested these mostly as a systems tests of pipeline registers on their own are fairly trivial and any mistakes will be revealed in systems tests.

## What I Learned

I had designed a custom-ISA RISC processor before, though never used pipelining. This project really demystified pipelining for me, teaching me that it isn't a necessarily complex system. I got a real feel for the different pipelining hazards and their mitigations.

## Mistakes & Evaluation

I am very happy that I rigorously documented the control signal specification, as it helped us work better as a team, and also reminded me of control path decisions I had made earlier on in the project.