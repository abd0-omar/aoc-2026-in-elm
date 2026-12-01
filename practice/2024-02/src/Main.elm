module Main exposing (..)

import Html exposing (div, text)
import Html.Attributes exposing (style)
import List exposing (map)


input : String
input =
    """7 6 4 2 1
1 2 7 8 9
9 7 6 2 1
1 3 2 4 5
8 6 4 4 1
1 3 6 7 9"""


main : Html.Html msg
main =
    div
        [ style "background-color" "#100f0f"
        , style "color" "white"
        , style "position" "fixed"
        , style "inset" "0"
        ]
        [ text
            (input
                |> String.lines
                |> List.map
                    (\line ->
                        String.split " " line
                            |> List.map
                                (\ch -> String.toInt ch |> Maybe.withDefault 0)
                    )
                -- |> checkGrid
                -- |> List.filter (\report -> report == Safe)
                |> List.map (\list -> isSafeWithDampener list)
                |> List.filter (\r -> r == True)
                |> List.length
                |> Debug.toString
            )
        ]


isSafeWithDampener : List Int -> Bool
isSafeWithDampener levels =
    let
        removeOne =
            levels
                |> withoutEach
                |> checkGrid
                |> List.any (\report -> report == Safe)

        originalLine =
            if checkRow levels == Safe then
                True

            else
                False
    in
    removeOne || originalLine


withoutEach : List Int -> List (List Int)
withoutEach list =
    let
        loop before remaining acc =
            case remaining of
                [] ->
                    List.reverse acc

                head :: rest ->
                    let
                        removed =
                            List.reverse before ++ rest
                    in
                    loop (head :: before) rest (removed :: acc)
    in
    loop [] list []


checkGrid : List (List Int) -> List Report
checkGrid grid =
    List.foldl
        (\list reports ->
            let
                report =
                    checkRow list
            in
            report :: reports
        )
        []
        grid


type Report
    = Safe
    | Unsafe


type Monotoically
    = Increasing (List Int)
    | Decreasing (List Int)


checkRow : List Int -> Report
checkRow line =
    case isMonotonicallyIncreasing line of
        Just monotonic ->
            checkDiff monotonic

        Nothing ->
            case isMonotonicallyDecreasing line of
                Just monotonic ->
                    checkDiff monotonic

                Nothing ->
                    Unsafe


isMonotonicallyIncreasing : List Int -> Maybe Monotoically
isMonotonicallyIncreasing list =
    if isMonotonic (<=) list then
        Just (Increasing list)

    else
        Nothing


isMonotonicallyDecreasing : List Int -> Maybe Monotoically
isMonotonicallyDecreasing list =
    if isMonotonic (>=) list then
        Just (Decreasing list)

    else
        Nothing


isMonotonic : (Int -> Int -> Bool) -> List Int -> Bool
isMonotonic compareFn line =
    let
        isMonotonicHelper : Int -> List Int -> Bool
        isMonotonicHelper curr row =
            case row of
                [] ->
                    True

                head :: rest ->
                    if compareFn head curr then
                        isMonotonicHelper head rest

                    else
                        False
    in
    case line of
        [] ->
            True

        head :: rest ->
            isMonotonicHelper head rest


checkDiff : Monotoically -> Report
checkDiff line =
    case line of
        Increasing list ->
            case list of
                [] ->
                    Safe

                head :: rest ->
                    if checkDiffHelper head rest then
                        Safe

                    else
                        Unsafe

        Decreasing list ->
            case list of
                [] ->
                    Safe

                head :: rest ->
                    if checkDiffHelper head rest then
                        Safe

                    else
                        Unsafe


checkDiffHelper : Int -> List Int -> Bool
checkDiffHelper curr list =
    case list of
        [] ->
            True

        head :: rest ->
            if diffAdjacentLevels head curr then
                checkDiffHelper head rest

            else
                False


diffAdjacentLevels : Int -> Int -> Bool
diffAdjacentLevels x y =
    let
        diff =
            abs (x - y)
    in
    if diff < 1 || diff > 3 then
        False

    else
        True
