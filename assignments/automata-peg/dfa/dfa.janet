# Task 1: Deterministic Finite Automata

# Count the number of states
(defn state-count [dfa]
  (length (get dfa :states)))


# Check whether a value exists in a collection
(defn contains-value? [items value]
  (not (nil? (index-of value items))))


# Find the next state
(defn next-state [dfa state byte]
  (def rows (get dfa :transitions))
  (def row (get rows state {}))
  (get row byte))


# Check whether the DFA accepts the input
(defn accepts? [dfa input]

  (var state (get dfa :start))
  (var valid true)

  (each byte input

    # Reject symbols outside the alphabet
    (unless (contains-value? (get dfa :alphabet) byte)
      (set valid false)
      (break))

    # Move to the next state
    (set state (next-state dfa state byte))

    # Reject missing transitions
    (when (nil? state)
      (set valid false)
      (break)))

  # Check whether the final state is accepting
  (and valid
       (contains-value? (get dfa :finals) state)))


# Check whether every transition exists
(defn complete? [dfa]

  (var complete true)

  (each state (get dfa :states)

    (each byte (get dfa :alphabet)

      (when (nil? (next-state dfa state byte))
        (set complete false))))

  complete)


# DFA 1: Even number of a's

(def even-as
  {:states [:even :odd]

   :alphabet "ab"

   :start :even

   :finals [:even]

   :transitions
   {:even {97 :odd  98 :even}
    :odd  {97 :even 98 :odd}}})


# DFA 2: Binary numbers divisible by 3

(def div-by-3
  {:states [:r0 :r1 :r2]

   :alphabet "01"

   :start :r0

   :finals [:r0]

   :transitions
   {:r0 {48 :r0 49 :r1}
    :r1 {48 :r2 49 :r0}
    :r2 {48 :r1 49 :r2}}})


# DFA 3: Strings ending with ab

(def ends-with-ab
  {:states [:none :a :ab]

   :alphabet "ab"

   :start :none

   :finals [:ab]

   :transitions
   {:none {97 :a 98 :none}
    :a    {97 :a 98 :ab}
    :ab   {97 :a 98 :none}}})


# DFA 4: Accept exactly ab

(def exactly-ab
  {:states [:start :a :ab]

   :alphabet "ab"

   :start :start

   :finals [:ab]

   :transitions
   {:start {97 :a}
    :a     {98 :ab}
    :ab    {}}})