module Day06 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)
import Set exposing (Set)


day : Day
day =
    Aoc.day 6
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 6)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"""


parseLine : String -> Dict Int (Set Int) -> Dict Int (Set Int)
parseLine instruction dict =
    case String.split "-" instruction of
        [] ->
            Dict.empty

        [ from, toList ] ->
            let
                fromInt =
                    from
                        |> String.toInt
                        |> Maybe.withDefault 0

                toListInt =
                    toList
                        |> String.split ","
                        |> List.map
                            (\item ->
                                item |> String.toInt |> Maybe.withDefault 0
                            )

                toSetInt =
                    toListInt
                        |> Set.fromList

                fromDict =
                    Dict.update fromInt
                        (\maybeV ->
                            Just
                                (Set.union toSetInt
                                    (Maybe.withDefault Set.empty maybeV)
                                )
                        )
                        dict

                toDict =
                    List.foldl
                        (\to newDict ->
                            Dict.update to
                                (\maybeV ->
                                    Just
                                        (Set.insert fromInt
                                            (Maybe.withDefault Set.empty maybeV)
                                        )
                                )
                                newDict
                        )
                        fromDict
                        toListInt
            in
            toDict

        _ ->
            Dict.empty


parseInput : List String -> Dict Int (List Int)
parseInput instructionManual =
    let
        dict =
            instructionManual
                |> List.foldl
                    (\item dictX ->
                        parseLine item dictX
                    )
                    Dict.empty
                |> Debug.log "dict"

        inDegree =
            Dict.map
                (\_ value ->
                    Set.size value
                )
                dict
                |> Debug.log "inDegree"

        readyQueue : Queue Int
        readyQueue =
            ( inDegree
                |> Dict.toList
                |> List.filter
                    (\( x, y ) -> y == 2)
                |> List.map Tuple.first
            , []
            )
                |> Debug.log "ready queue"

        callTopoSort =
            topoSort
                { inDegree = inDegree
                , readyQueue = readyQueue
                , lastNode = 0
                }
                dict
                |> Debug.log "final node"
    in
    Debug.todo ""



-- topo sort
-- inDegreeDict, Dict Int (Set Int) -> Int
-- node state for ready queue, toposort state
-- {node},                     {}


topoSort : State -> Dict Int (Set Int) -> Int
topoSort state dict =
    let
        ( popped, nextQueue ) =
            deque state.readyQueue
    in
    case popped of
        Just currentNode ->
            -- traverse neighbors of currentNode
            -- and decrease their inDegree value
            -- and see if their inDegree would be equal to two
            -- inDegreeNeighbors =
            --     Dict.foldl
            --     Dict.empty
            --     state.inDegree
            case Dict.get currentNode dict of
                Just set ->
                    let
                        ( newInDegre, newReadyQueue ) =
                            Set.foldl
                                (\item ( nDict, nDictReady ) ->
                                    let
                                        newInDegreeEach =
                                            Maybe.withDefault 0 (Dict.get item nDict) - 1
                                    in
                                    ( Dict.insert item newInDegreeEach nDict
                                    , if newInDegreeEach == 2 then
                                        enque item nDictReady

                                      else
                                        nDictReady
                                    )
                                )
                                ( state.inDegree, nextQueue )
                                set
                                |> Debug.log "new inDegree and readyQueue after decresasing the in degree"

                        _ =
                            currentNode |> Debug.log "final node"
                    in
                    topoSort
                        { inDegree = newInDegre
                        , readyQueue = newReadyQueue
                        , lastNode = currentNode
                        }
                        dict

                Nothing ->
                    topoSort { state | readyQueue = nextQueue } dict

        Nothing ->
            -- ready queue is empty
            state.lastNode


type alias Queue a =
    ( List a, List a )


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


type alias State =
    { inDegree : Dict Int Int
    , readyQueue : Queue Int
    , lastNode : Int
    }


part1 : String -> Int
part1 input =
    let
        _ =
            input
                |> String.lines
                |> parseInput
    in
    0


part2 : String -> Int
part2 input =
    0
