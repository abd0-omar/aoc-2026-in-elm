module Day03 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)
import Set exposing (Set)


day : Day
day =
    Aoc.day 3
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 2)
        , part2 = Just (Aoc.withSample samplePart2 (Aoc.partInt part2 (Just 1)))
        }


sample : String
sample =
    """.##..
.##.#
.....
#.##.
..##."""


samplePart2 : String
samplePart2 =
    """.#...
....#
.....
#....
...#."""



-- set of trees, cur pos, (list after cur pos) other pos :: remaining, acc -> Int


countAllSquares : Grid Char -> Int
countAllSquares dict =
    let
        trees =
            Dict.filter (\_ maybeTree -> maybeTree == '#') dict
                |> Dict.keys

        treeLookup =
            Set.fromList trees
    in
    malformedSquares 0 trees treeLookup


malformedSquares : Int -> List Pos -> Set Pos -> Int
malformedSquares acc list treeLookup =
    let
        loop : Pos -> List Pos -> Int -> Int
        loop ( x, y ) remaining accumulator =
            case remaining of
                [] ->
                    accumulator

                ( a, b ) :: rest ->
                    let
                        dx =
                            a - x

                        dy =
                            b - y

                        c =
                            ( a - dy, b + dx )

                        d =
                            ( x - dy, y + dx )
                    in
                    if dx > 0 && dy >= 0 && Set.member c treeLookup && Set.member d treeLookup then
                        loop ( x, y ) rest (accumulator + 1)

                    else
                        loop ( x, y ) rest accumulator
    in
    case list of
        [] ->
            acc

        head :: rest ->
            malformedSquares (acc + loop head rest 0) rest treeLookup


part1 : String -> Int
part1 input =
    let
        result =
            input
                |> String.lines
                |> List.map String.toList
                |> List.indexedMap
                    (\i row ->
                        List.indexedMap
                            (\j ch ->
                                ( ( i, j ), ch )
                            )
                            row
                    )
                |> List.concat
                |> Dict.fromList
                |> afforestation
                |> List.sum
                |> Debug.log "grid"
    in
    result


part2 : String -> Int
part2 input =
    let
        result =
            input
                |> String.lines
                |> List.map String.toList
                |> List.indexedMap
                    (\i row ->
                        List.indexedMap
                            (\j ch ->
                                ( ( i, j ), ch )
                            )
                            row
                    )
                |> List.concat
                |> Dict.fromList
                |> countAllSquares
    in
    result


type alias Pos =
    ( Int, Int )


type alias Grid a =
    Dict Pos a


afforestation : Grid Char -> List Int
afforestation treeMap =
    Dict.filter (\pos maybeTree -> maybeTree == '#') treeMap
        -- Dict.fromList [ ( ( 0, 0 ), '#' ) ]
        |> Dict.keys
        |> List.map
            (\( i, j ) ->
                let
                    _ =
                        ( i, j ) |> Debug.log "found tree"
                in
                countSquares ( i, j ) ( i + 1, j + 1 ) treeMap 0
            )
        |> Debug.log "newDict"


countSquares : Pos -> Pos -> Grid Char -> Int -> Int
countSquares ( i, j ) ( di, dj ) grid acc =
    case Dict.get ( di, dj ) grid of
        Nothing ->
            -- out of bounds of grid
            acc

        Just maybeDiagonalTree ->
            if maybeDiagonalTree == '#' then
                let
                    _ =
                        ( di, dj ) |> Debug.log "diagonal"
                in
                case ( Dict.get ( i + (di - i), j ) grid, Dict.get ( i, j + (dj - j) ) grid ) of
                    ( Just maybeTreeBottomLeft, Just maybeTreeTopRight ) ->
                        if maybeTreeTopRight == '#' && maybeTreeBottomLeft == '#' then
                            countSquares ( i, j ) ( di + 1, dj + 1 ) grid (acc + 1)

                        else
                            countSquares ( i, j ) ( di + 1, dj + 1 ) grid acc

                    ( Nothing, Nothing ) ->
                        countSquares ( i, j ) ( di + 1, dj + 1 ) grid acc

                    ( Just _, Nothing ) ->
                        countSquares ( i, j ) ( di + 1, dj + 1 ) grid acc

                    ( Nothing, Just _ ) ->
                        countSquares ( i, j ) ( di + 1, dj + 1 ) grid acc

            else
                countSquares ( i, j ) ( di + 1, dj + 1 ) grid acc
