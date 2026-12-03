module Day03 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)


day : Day
day =
    Aoc.day 3
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 2)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """.##..
.##.#
.....
#.##.
..##."""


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
    0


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
