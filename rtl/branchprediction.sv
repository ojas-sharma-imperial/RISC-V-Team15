//branch prediction explanation: I'm going to try implement a 2 bit finite state machine
//branch predictor (like the one shown in the final lecture). Currently we always increment
//initially on a branch and then flush and branch if branching is true once the instruction
//reaches execute. Instead, I'll make the PC's initial prediction depend on whether the instruction
//is a branch, and the finite state machine's state. (Essentially, the fetch stage will have a
//dedicated tiny decoder and ALU). The prediction will carry along the pipeline until the execute
//stage, where it will be compared to the actual result. At that point the finite state machine will 
//switch state and the CPU will flush if the result and prediction don't match.