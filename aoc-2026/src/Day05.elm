module Day05 exposing (day, part1, part2)

import Aoc exposing (Day)
import Set exposing (Set)


day : Day
day =
    Aoc.day 5
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 4268)
        , part2 = Just (Aoc.partInt part2 (Just 35332647))
        }


sample : String
sample =
    """[9] [*9] [/2] [1->9] [oct] [bksp]"""


parseInput : String -> List Button
parseInput buttons =
    buttons
        |> String.filter (\x -> x /= '[' && x /= ']')
        |> String.split " "
        |> Debug.log "splittedButtons"
        |> List.map
            (\item ->
                if String.startsWith "*" item then
                    Multiply
                        (item
                            |> String.dropLeft 1
                            |> String.toInt
                            |> Maybe.withDefault 0
                        )

                else if String.startsWith "/" item then
                    Divide
                        (item
                            |> String.dropLeft 1
                            |> String.toInt
                            |> Maybe.withDefault 0
                        )

                else if item == "oct" then
                    Octal

                else if item == "bksp" then
                    Backspace

                else if String.contains "->" item then
                    case String.split "->" item of
                        [ fromStr, toStr ] ->
                            Replace
                                fromStr
                                toStr

                        _ ->
                            Backspace

                else
                    Append
                        (item |> String.toInt |> Maybe.withDefault 0)
            )
        |> Debug.log "splittedButtonsAfter"


type Button
    = Append Int
    | Multiply Int
    | Divide Int
    | Replace String String
    | Octal
    | Backspace



-- a -> (displayedNumber, step)
-- a -> (0, 0)


type alias Queue a =
    ( List a, List a )


bfs : List Button -> Int -> Int -> Set Int
bfs buttons start maxSteps =
    let
        go : Queue ( Int, Int ) -> Set Int -> Set Int
        go queue visited =
            case deque queue of
                ( Nothing, _ ) ->
                    visited

                ( Just ( current, step ), restQueue ) ->
                    if step >= maxSteps then
                        go restQueue visited

                    else
                        let
                            neighbors : List Int
                            neighbors =
                                List.map (\button -> applyButton button current) buttons

                            ( nextQueue, nextVisited ) =
                                List.foldl
                                    (\next ( q, seen ) ->
                                        if Set.member next seen then
                                            ( q, seen )

                                        else
                                            ( enque ( next, step + 1 ) q
                                            , Set.insert next seen
                                            )
                                    )
                                    ( restQueue, visited )
                                    neighbors
                        in
                        go nextQueue nextVisited
    in
    go (enque ( start, 0 ) ( [], [] )) (Set.singleton start)


bfs2 : List Button -> Int -> Set Int
bfs2 buttons start =
    let
        go : Queue Int -> Set Int -> Set Int
        go queue visited =
            case deque queue of
                ( Nothing, _ ) ->
                    visited

                ( Just current, restQueue ) ->
                    let
                        neighbors : List Int
                        neighbors =
                            List.map (\button -> applyButton button current) buttons

                        ( nextQueue, nextVisited ) =
                            List.foldl
                                (\next ( q, seen ) ->
                                    if next > 9999 || Set.member next seen then
                                        ( q, seen )

                                    else
                                        ( enque next q
                                        , Set.insert next seen
                                        )
                                )
                                ( restQueue, visited )
                                neighbors
                    in
                    go nextQueue nextVisited
    in
    go (enque start ( [], [] )) (Set.singleton start)


enque : a -> Queue a -> Queue a
enque button ( front, back ) =
    ( front, button :: back )


deque : Queue a -> ( Maybe a, Queue a )
deque ( front, back ) =
    case front of
        [] ->
            case List.reverse back of
                [] ->
                    ( Nothing, ( [], [] ) )

                head :: rest ->
                    ( Just head, ( rest, [] ) )

        head :: rest ->
            ( Just head, ( rest, back ) )


applyButton : Button -> Int -> Int
applyButton button screen =
    case button of
        Octal ->
            toOctal screen

        Append value ->
            if screen == 0 then
                value

            else
                screen * 10 + value

        Multiply value ->
            value * screen

        Divide value ->
            screen // value

        Replace x y ->
            screen
                |> String.fromInt
                |> String.replace x y
                |> String.toInt
                |> Maybe.withDefault 0

        Backspace ->
            screen // 10


toOctal : Int -> Int
toOctal value =
    let
        go : Int -> Int -> Int -> Int
        go remaining place acc =
            if remaining == 0 then
                acc

            else
                go (remaining // 8) (place * 10) (acc + modBy 8 remaining * place)
    in
    go value 1 0


part1 : String -> Int
part1 input =
    let
        f =
            input
                |> parseInput

        x =
            bfs f 0 3
                |> Debug.log " the list"
                |> Set.toList
                |> List.sum
    in
    x


part2 : String -> Int
part2 input =
    let
        f =
            input
                |> parseInput

        x =
            bfs2 f 0
                |> Debug.log " the list"
                |> Set.toList
                |> List.sum
    in
    x
