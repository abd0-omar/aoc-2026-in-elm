module Day02 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)


day : Day
day =
    Aoc.day 2
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 16)
        , part2 = Just (Aoc.partInt part2 (Just 32))
        }



-- sample : String
-- sample =
--     """obbvb"""


sample : String
sample =
    """rybryb"""



-- roygbv
-- r -> v -> b -> g -> y -> o
-- it should be sorted like this for part 2
-- [(0, r), (1, v)...]
-- then sort by key


sortProgram : List Char -> List Char
sortProgram program =
    List.sortWith sortProgramFn program


sortProgramFn : Char -> Char -> Order
sortProgramFn a b =
    let
        sortedDict =
            [ 'r', 'v', 'b', 'g', 'y', 'o' ]
                |> List.indexedMap
                    (\idx ch -> ( ch, idx ))
                |> Dict.fromList

        firstKey =
            Maybe.withDefault 0 (Dict.get a sortedDict)

        secondKey =
            Maybe.withDefault 0 (Dict.get b sortedDict)
    in
    compare firstKey secondKey



-- flippedComparison : comparable -> comparable -> Order
-- flippedComparison a b =
--     case compare a b of
--       LT -> GT
--       EQ -> EQ
--       GT -> LT


waypoint : String -> Int
waypoint program =
    let
        loop : Char -> String -> Dict Char Int -> Int -> Int
        loop previousDestination remainingProgram rainbowVals acc =
            case String.uncons remainingProgram of
                Nothing ->
                    acc

                Just ( head, rest ) ->
                    loop head rest rainbowVals (acc + distance previousDestination head rainbowVals)
    in
    case String.uncons program of
        Nothing ->
            0

        Just ( head, rest ) ->
            loop head rest buildRainbowDict 0


buildRainbowDict : Dict Char Int
buildRainbowDict =
    List.foldl
        (\( idx, ch ) dict -> Dict.insert ch (idx + 1) dict)
        Dict.empty
        (List.indexedMap Tuple.pair [ 'r', 'o', 'y', 'g', 'b', 'v' ])


distance : Char -> Char -> Dict Char Int -> Int
distance x y dict =
    let
        xNum =
            Maybe.withDefault 0 (Dict.get x dict)

        yNum =
            Maybe.withDefault 0 (Dict.get y dict)

        diff =
            yNum - xNum
    in
    if diff <= 0 then
        diff + 6

    else
        diff



-- roygbvr obbvb  0     16
-- rainbow input acc -> Int
--
-- will loop on input then loop on rainbow
--
-- loop on input
--
--
-- roygbvr o::bbvb 0
--
-- loop on rainbow with another function
--
-- rainbow
--
--
--
-- instead we could go for a hashmap
-- and if the number is negative or 0 add 6 to it
--
--
{--
    r -> 1
    o -> 2
    y -> 3
    g -> 4
    b -> 5
    v -> 6
    --}


part1 : String -> Int
part1 input =
    String.cons 'r' input |> waypoint


part2 : String -> Int
part2 input =
    String.cons 'r' input
        |> String.toList
        |> sortProgram
        |> String.fromList
        |> waypoint
