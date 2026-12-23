# Task 3: PEG command parser

(def grammar
  (peg/compile

    ~{
      # Spaces and word boundaries

      :S (some " ")

      :_ (any " ")

      :end (look (+ " " -1))

      :digit (range "09")


      # Positive integer ID

      :id (number (* (range "19")
                     (any :digit)))


      # Done command

      :done (* "done" :S
               (constant :command)
               (constant :done)
               (constant :id)
               :id :end)


      # Time rules

      :hour (+ (* (range "01") :digit)
               (* "2" (range "03")))

      :minute (* (range "05") :digit)

      :time (/ (* (constant :hour)
                  (number :hour)
                  ":"
                  (constant :minute)
                  (number :minute))
               ,struct)

      :at (* :S "at" :S
             (constant :time)
             :time :end)


      # Stop command

      :stop (* "stop" :end
               (constant :command)
               (constant :stop)
               (opt :at))


      # Tags

      :tag (* :S "#"
              (capture
                (some (+ (range "az" "09") "-")))
              :end)

      :tags (* (constant :tags)
               (group (any :tag)))


      # List range

      :period (* :S
                 (constant :range)

                 (+ (* "today" (constant :today))
                    (* "week" (constant :week))
                    (* "all" (constant :all)))

                 :end)


      # List command

      :list (* "list" :end
               (constant :command)
               (constant :list)
               (opt :period)
               :tags)


      # Bare title

      :reserved (* (+ "due" "at" "for") :end)

      :word (* (not "#")
               (not :reserved)
               (some (* (not (set " \"")) 1)))

      :bare (capture
              (* :word (any (* :S :word))))


      # Quoted title

      :piece (+ (* "\\\"" (constant "\""))
                (* "\\\\" (constant "\\"))
                (capture (* (not (set "\"\\")) 1)))

      :quoted (* "\""
                 (% (some :piece))
                 "\""
                 :end)

      :title (* (constant :title)
                (+ :quoted :bare))


      # Start command

      :start (* "start" :S
                (constant :command)
                (constant :start)
                :title
                :tags
                (opt :at))


      # Date rules

      :month (+ (* "0" (range "19"))
                (* "1" (range "02")))

      :day (+ (* "0" (range "19"))
              (* (range "12") :digit)
              (* "3" (range "01")))

      :date (/ (* (constant :year)
                  (number (repeat 4 :digit))
                  "-"
                  (constant :month)
                  (number :month)
                  "-"
                  (constant :day)
                  (number :day))
               ,struct)

      :due (* :S "due" :S
              (constant :date)
              :date :end
              (opt :at))


      # Duration rules

      :amount (number (some :digit))

      :duration
        (+ (/ (* :amount "h" :amount "m")
              ,(fn [h m] (+ (* h 60) m)))

           (/ (* :amount "h")
              ,(fn [h] (* h 60)))

           (* :amount "m"))


      :for (* :S "for" :S
              (constant :duration)
              :duration :end)


      # Add command

      :add (* "add" :S
              (constant :command)
              (constant :add)
              :title
              :tags
              (opt :due)
              (opt :for))


      # Main grammar

      :main (* :_
               (/ (+ :done :stop :list :start :add)
                  ,struct)
               :_
               -1)}))


# Parse the complete command

(defn parse [line]
  (first (peg/match grammar line)))