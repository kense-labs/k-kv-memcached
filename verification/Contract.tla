---- MODULE Contract ----
\* sync: 6d7a89d880023219aabfdaa364d619b7903a906c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6d7a89d
\* anchor accepted: verification/model.k:5@6d7a89d
\* anchor post: verification/model.k:5@6d7a89d
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,5,7,8,9,13,14,16,17,18,23,25,26,27,32,34,35,36}
Observed == {4,5,7,8,9,13,14,16,17,18,23,25,26,27,32,34,35,36}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6d7a89d
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
