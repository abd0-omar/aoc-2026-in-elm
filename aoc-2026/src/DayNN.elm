module DayNN exposing (day, part1, part2)

import Aoc exposing (Day)


day : Day
day =
    Aoc.day 0
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 0)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """<TEST-INPUT>"""


part1 : String -> Int
part1 input =
    0


part2 : String -> Int
part2 input =
    0
