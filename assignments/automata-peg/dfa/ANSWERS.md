# Task 1: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write Q, Σ, δ, q₀ and F? Why did you choose it?

   Answer:
   I have represented the DFA as a table with the following keys:
   - `:states` represents the set of states Q as a vector of keywords.
   - `:alphabet` represents the alphabet Σ as a vector of bytes.
   - `:start` represents the start state q₀ as a keyword.
   - `:finals` represents the set of accepting states F as a vector of keywords
   - `:transitions` represents the transition function δ as a nested table, where each state maps to a table of symbols and their corresponding next states.

2. Why is the empty word accepted by `even-as` and `div-by-3`? Which state does your automaton end in on it?

   Answer:
   Empty word is accepted by both states, because the starting state is the final state for both automata.
   In `even-as`, the initial state is :even because zero occurrences of a is an even number.
   In `div-by-3`, the initial state is :r0 because the empty word represents zero, which is divisible by 3.

3. `exactly-ab` is incomplete. Add the missing dead state on paper. Which transitions lead to it? Compare two choices for a byte outside Σ: rejecting it, as `accepts?` must, or raising an error. Why is rejecting consistent with the definition of a language over Σ?

   Answer:
   The exactly-ab automaton accepts only the word ab. To make it complete, we can introduce a dead state called :dead and direct all missing transitions to it.

4. Why can `div-by-3` not have fewer than 3 states? Give, for each pair of its states, a word that is accepted from one state and rejected from the other.

   Answer:
   This automaton needs at least 3 states, because when divided by 3, there are three possible remainders: 0, 1, and 2. Each state represents one of these remainders. For example:
   - From state :r0 (remainder 0), the word "0" is accepted, while from state :r1 (remainder 1), the word "0" is rejected.
   - From state :r1 (remainder 1), the word "1" is accepted, while from state :r2 (remainder 2), the word "1" is rejected.
   - From state :r2 (remainder 2), the word "10" is accepted, while from state :r0 (remainder 0), the word "10" is rejected.

Sources and help used (if any):
Used ChatGPT to understand the concepts of DFA and how to implement them in Janet.