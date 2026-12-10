module Day10 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)
import Set exposing (Set)


day : Day
day =
    Aoc.day 10
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 48384)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################"""


parseInput : List (List String) -> List Grid
parseInput regionsMap =
    regionsMap
        |> List.map parseRegion


type alias Grid =
    Dict Pos Char


type alias Pos =
    ( Int, Int )


parseRegion : List String -> Grid
parseRegion region =
    region
        |> List.map
            String.toList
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


bfsRegion : List Pos -> Grid -> Int
bfsRegion startingPoints grid =
    let
        bfsRegionHelper : State -> Int
        bfsRegionHelper state =
            let
                _ =
                    state.queue |> Debug.log "current queue"
            in
            case deque state.queue of
                ( Nothing, queue ) ->
                    state.finalSteps
                        |> Dict.values
                        |> List.sum

                ( Just ( ( i, j ), Id id ), newQueue ) ->
                    let
                        _ =
                            newQueue |> Debug.log "new queue"

                        _ =
                            state.finalSteps |> Debug.log "final steps"

                        _ =
                            state.metGoal |> Debug.log "metGoal"
                    in
                    case Dict.get ( i, j ) grid of
                        Nothing ->
                            bfsRegionHelper { state | queue = newQueue }

                        Just ch ->
                            if
                                Set.member id state.metGoal
                                    || Set.member ( ( i, j ), id ) state.visited
                                    || ch
                                    == '#'
                            then
                                bfsRegionHelper { state | queue = newQueue }

                            else if ch == 'S' then
                                bfsRegionHelper
                                    { state
                                        | queue = newQueue
                                        , metGoal =
                                            Set.insert
                                                id
                                                state.metGoal
                                        , finalSteps =
                                            let
                                                currentIJSteps =
                                                    Dict.get
                                                        ( ( i, j ), id )
                                                        state.steps
                                                        |> Maybe.withDefault 0

                                                newDict =
                                                    Dict.update
                                                        id
                                                        (\maybeV ->
                                                            Just
                                                                (maybeV
                                                                    |> Maybe.withDefault
                                                                        currentIJSteps
                                                                )
                                                        )
                                                        state.finalSteps
                                            in
                                            newDict
                                    }

                            else if ch == '@' || ch == '.' then
                                -- traverse neighbors
                                let
                                    neighbors : List Pos
                                    neighbors =
                                        [ ( i + 1, j ), ( i, j + 1 ), ( i - 1, j ), ( i, j - 1 ) ]

                                    currentIJSteps : Int
                                    currentIJSteps =
                                        Dict.get ( ( i, j ), id ) state.steps
                                            |> Maybe.withDefault 0

                                    nextState : State
                                    nextState =
                                        List.foldl
                                            (\neighbor accState ->
                                                { accState
                                                    | queue = enque ( neighbor, Id id ) accState.queue
                                                    , steps =
                                                        Dict.update
                                                            ( neighbor, id )
                                                            (\maybeV ->
                                                                Just
                                                                    (maybeV
                                                                        |> Maybe.withDefault
                                                                            (currentIJSteps + 1)
                                                                    )
                                                            )
                                                            accState.steps
                                                }
                                            )
                                            { state
                                                | queue = newQueue
                                                , visited = Set.insert ( ( i, j ), id ) state.visited
                                            }
                                            neighbors
                                in
                                bfsRegionHelper nextState

                            else
                                let
                                    _ =
                                        ch |> Debug.log "I though it won't happen"
                                in
                                Debug.todo "won't happen"
    in
    bfsRegionHelper
        { queue =
            startingPoints
                |> List.indexedMap (\idx pos -> ( pos, Id idx ))
                |> List.foldl
                    (\startingP queue ->
                        enque startingP queue
                    )
                    ( [], [] )
        , visited = Set.empty
        , metGoal = Set.empty
        , steps = Dict.empty
        , finalSteps = Dict.empty
        }


type alias State =
    { queue : Queue
    , visited : Set VisitKey
    , metGoal : Set IdKey
    , steps : Dict VisitKey Int
    , finalSteps : Dict IdKey Int
    }


type alias Queue =
    ( List ( Pos, Id ), List ( Pos, Id ) )


enque : ( Pos, Id ) -> Queue -> Queue
enque item ( front, back ) =
    ( front, item :: back )


deque : Queue -> ( Maybe ( Pos, Id ), Queue )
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


type alias IdKey =
    Int


type alias VisitKey =
    ( Pos, Int )


type Id
    = Id Int


part1 : String -> Int
part1 input =
    let
        a =
            input
                |> String.split "\n\n"
                |> List.map (\line -> String.lines line)

        b =
            a |> List.head |> Maybe.withDefault []

        c =
            a |> parseInput |> Debug.log "final"

        firstRegion : Grid
        firstRegion =
            c
                |> List.head
                |> Maybe.withDefault Dict.empty
                |> Debug.log "first region"

        startingPoints : List Pos
        startingPoints =
            Dict.filter
                (\key ch ->
                    ch == '@'
                )
                firstRegion
                |> Dict.keys
                |> Debug.log "starting positions"

        allStartingPoints : List (List Pos)
        allStartingPoints =
            List.foldl
                (\grid list ->
                    (Dict.filter
                        (\key ch ->
                            ch == '@'
                        )
                        grid
                        |> Dict.keys
                    )
                        :: list
                )
                []
                c
                |> List.reverse
                |> Debug.log "all starting positions"

        zipStartGrid =
            List.map2 Tuple.pair c allStartingPoints
                |> Debug.log "zipped"

        callAllBfs2 =
            List.foldl
                (\( grid, startingPoint ) acc ->
                    acc * bfsRegion startingPoint grid
                )
                1
                zipStartGrid
                |> Debug.log "call all bfs"

        callBfs =
            bfsRegion startingPoints firstRegion |> Debug.log "call bfs"
    in
    0


part2 : String -> Int
part2 input =
    0
