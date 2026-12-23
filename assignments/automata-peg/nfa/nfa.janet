# Task 2: NFA to DFA conversion

(import ../dfa/dfa)


# Return all possible destination states
(defn destinations [nfa state symbol]

  (def rows (get nfa :transitions))

  (def row (get rows state {}))

  (get row symbol []))


# Convert unique states into a sorted tuple
(defn subset [seen]

  (freeze (sorted (keys seen))))


# Find all possible next states
(defn move [nfa active byte]

  (def seen @{})

  (each state active

    (each target (destinations nfa state byte)

      (put seen target true)))

  (subset seen))


# Check whether any active state is accepting
(defn accepting? [nfa active]

  (var found false)

  (each state active

    (when (dfa/contains-value?
            (get nfa :finals) state)

      (set found true)))

  found)


# Calculate epsilon closure
(defn closure [nfa states]

  (def seen @{})

  (def pending @[])

  # Add initial states
  (each state states

    (put seen state true)

    (array/push pending state))

  # Explore epsilon transitions
  (while (> (length pending) 0)

    (def current (array/pop pending))

    (each target (destinations nfa current :eps)

      (unless (get seen target)

        (put seen target true)

        (array/push pending target))))

  (subset seen))


# Calculate initial active states
(defn start-set [nfa]

  (closure nfa [(get nfa :start)]))


# Move and calculate epsilon closure
(defn step [nfa active byte]

  (closure nfa (move nfa active byte)))


# Simulate an NFA
(defn nfa-accepts? [nfa input]

  (var active (start-set nfa))

  (var valid true)

  (each byte input

    # Reject invalid input symbols
    (unless (dfa/contains-value?
              (get nfa :alphabet) byte)

      (set valid false)

      (break))

    # Update active states
    (set active (step nfa active byte)))

  (and valid (accepting? nfa active)))


# Convert NFA into DFA
(defn nfa->dfa [nfa]

  (def start (start-set nfa))

  (def alphabet (get nfa :alphabet))

  (def states @[start])

  (def seen @{})

  (put seen start true)

  (def finals @[])

  (def rows @{})

  (var i 0)

  # Process all reachable subsets
  (while (< i (length states))

    (def current (get states i))

    (def row @{})

    # Check accepting subsets
    (when (accepting? nfa current)

      (array/push finals current))

    # Calculate transitions
    (each byte alphabet

      (def target (step nfa current byte))

      (put row byte target)

      # Add newly discovered subsets
      (unless (get seen target)

        (put seen target true)

        (array/push states target)))

    (put rows current row)

    (set i (+ i 1)))

  # Return DFA representation
  {:states states
   :alphabet alphabet
   :start start
   :finals finals
   :transitions rows})


# NFA 1: Third character from end is a

(def third-from-end-a

  {:states [:q0 :q1 :q2 :q3]

   :alphabet "ab"

   :start :q0

   :finals [:q3]

   :transitions
   {:q0 {97 [:q0 :q1] 98 [:q0]}
    :q1 {97 [:q2] 98 [:q2]}
    :q2 {97 [:q3] 98 [:q3]}
    :q3 {}}})


# NFA 2: Strings ending with ab

(def ends-with-ab-nfa

  {:states [:p0 :p1 :p2]

   :alphabet "ab"

   :start :p0

   :finals [:p2]

   :transitions
   {:p0 {97 [:p0 :p1] 98 [:p0]}
    :p1 {98 [:p2]}
    :p2 {}}})


# Bonus 1: a*b*

(def a-star-b-star

  {:states [:as :bs]

   :alphabet "ab"

   :start :as

   :finals [:bs]

   :transitions
   {:as {97 [:as] :eps [:bs]}
    :bs {98 [:bs]}}})


# Bonus 2: a+ or b+

(def a-plus-or-b-plus

  {:states [:start :left :right :as :bs]

   :alphabet "ab"

   :start :start

   :finals [:as :bs]

   :transitions
   {:start {:eps [:left :right]}
    :left  {97 [:as]}
    :right {98 [:bs]}
    :as    {97 [:as]}
    :bs    {98 [:bs]}}})