---- MODULE Example ----
\* Tiny example: a bounded counter. Replace with the real state machine.
EXTENDS Naturals
VARIABLE n
Init == n = 0
Next == \/ (n < 3 /\ n' = n + 1)
        \/ (n = 3 /\ UNCHANGED n)
Spec == Init /\ [][Next]_n
Inv == n \in 0..3
====
