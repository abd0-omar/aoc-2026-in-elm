module Day11 exposing (day, part1, part2)

import Aoc exposing (Day)


day : Day
day =
    Aoc.day 11
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 3545)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359"""


solveLine : Int -> Maybe ( String, Int ) -> Bool -> Int -> Int
solveLine num condition isNeg acc =
    let
        newAcc =
            if isNeg then
                num - acc

            else
                acc + num
    in
    case condition of
        Nothing ->
            newAcc

        Just ( operator, numCondition ) ->
            if operator == "<" then
                if acc < numCondition then
                    newAcc

                else
                    acc

            else if acc > numCondition then
                newAcc

            else
                acc


parseLine : String -> ( Int, Bool, Maybe ( String, Int ) )
parseLine line =
    case String.words line of
        "acc" :: "=" :: rest ->
            case rest of
                "acc" :: "+" :: num :: remaining ->
                    case remaining of
                        [ "if", "acc", operator, conditionNum ] ->
                            ( Maybe.withDefault 0 (String.toInt num), False, Just ( operator, Maybe.withDefault 0 (String.toInt conditionNum) ) )

                        _ ->
                            ( Maybe.withDefault 0 (String.toInt num), False, Nothing )

                num :: "-" :: "acc" :: remaining ->
                    case remaining of
                        [ "if", "acc", operator, conditionNum ] ->
                            ( Maybe.withDefault 0 (String.toInt num), True, Just ( operator, Maybe.withDefault 0 (String.toInt conditionNum) ) )

                        _ ->
                            ( Maybe.withDefault 0 (String.toInt num), True, Nothing )

                _ ->
                    Debug.todo " won't happen"

        _ ->
            Debug.todo "won't happen"



-- solveLine : Int -> Int -> comparable -> Int


part1 : String -> Int
part1 input =
    let
        ( a, ac, ai ) =
            "acc = 2109 - acc if acc > 1055" |> parseLine

        b =
            solveLine a ai ac 1056 |> Debug.log "b"
    in
    input
        |> String.lines
        |> List.foldl
            (\list acc ->
                let
                    ( c, cc, ci ) =
                        parseLine list
                in
                solveLine c ci cc acc
            )
            2026


part2 : String -> Int
part2 input =
    0
