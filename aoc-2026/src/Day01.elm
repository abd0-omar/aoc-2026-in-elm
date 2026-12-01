module Day01 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)


day : Day
day =
    Aoc.day 1
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 186276)
        , part2 = Just (Aoc.partInt part2 (Just 193050))

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"""


part1 : String -> Int
part1 input =
    input
        |> String.lines
        |> buildFreqDict
        |> Dict.toList
        |> List.map
            (\( key, val ) -> ( val, key ))
        |> List.sortWith flippedComparison
        |> List.take 3
        |> List.map
            (\( val, key ) -> key)
        |> List.product
        |> Debug.log "dict: "


flippedComparison : comparable -> comparable -> Order
flippedComparison a b =
    case compare a b of
        LT ->
            GT

        EQ ->
            EQ

        GT ->
            LT


buildFreqDict : List String -> Dict Int Int
buildFreqDict list =
    let
        buildFreqDictHelper : List String -> Dict Int Int -> Dict Int Int
        buildFreqDictHelper list2 acc =
            case list2 of
                [] ->
                    acc

                head :: rest ->
                    let
                        newDict =
                            Dict.update (stringToInt head) updateFreq acc
                    in
                    buildFreqDictHelper rest newDict
    in
    buildFreqDictHelper list Dict.empty


stringToInt : String -> Int
stringToInt line =
    line
        |> String.toInt
        |> Maybe.withDefault -1


updateFreq : Maybe Int -> Maybe Int
updateFreq freq =
    case freq of
        Nothing ->
            Just 1

        Just f ->
            Just (f + 1)


part2 : String -> Int
part2 input =
    input
        |> String.lines
        |> buildFreqDict
        |> Dict.toList
        |> List.map
            (\( key, val ) -> ( val, key ))
        |> List.sort
        |> List.take 3
        |> List.map
            (\( val, key ) -> key)
        |> List.product
