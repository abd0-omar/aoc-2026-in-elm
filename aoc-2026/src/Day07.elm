module Day07 exposing (day, part1, part2)

import Aoc exposing (Day)
import Dict exposing (Dict)
import Set exposing (Set)


day : Day
day =
    Aoc.day 7
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 1)
        , part2 = Nothing

        -- , part2 = Just (Aoc.partInt part2 (Just 0))
        }


sample : String
sample =
    """A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B"""



-- ["+0,-0", "from", "H"]
-- first one is the "two numbers" need to be splitted by "," and convert + and -
-- last is the "from" string
--
-- ["+0,-0", "from", "H"]
--


parseInput : List (List String) -> Dict String (Set InstructionKey)
parseInput lines =
    List.foldl
        (\line dict ->
            case line of
                [] ->
                    dict

                head :: rest ->
                    Dict.update head
                        (\maybeV ->
                            if List.member "at" rest then
                                let
                                    twoNumbers =
                                        List.map (\word -> word |> String.split ",") rest
                                            |> List.reverse
                                            |> List.head
                                            |> Maybe.withDefault []

                                    ( x, y ) =
                                        case twoNumbers of
                                            [ first, second ] ->
                                                ( first |> String.toInt |> Maybe.withDefault 0
                                                , second |> String.toInt |> Maybe.withDefault 0
                                                )

                                            _ ->
                                                Debug.todo "won't happen"
                                in
                                Just
                                    (Set.insert
                                        (toInstructionKey
                                            (At
                                                { x = x
                                                , y = y
                                                }
                                            )
                                        )
                                        (Maybe.withDefault Set.empty maybeV)
                                    )

                            else if List.member "from" rest then
                                let
                                    twoNumbers =
                                        rest
                                            |> List.head
                                            |> Maybe.withDefault ""
                                            |> String.split ","

                                    fromLetter =
                                        rest
                                            |> List.reverse
                                            |> List.head
                                            |> Maybe.withDefault ""

                                    ( x, y ) =
                                        case twoNumbers of
                                            [ first, second ] ->
                                                if String.startsWith "+" first then
                                                    ( first
                                                        |> String.filter (\ch -> ch /= '+')
                                                        |> String.toInt
                                                        |> Maybe.withDefault 0
                                                    , second |> String.toInt |> Maybe.withDefault 0
                                                    )

                                                else
                                                    ( first |> String.toInt |> Maybe.withDefault 0
                                                    , second
                                                        |> String.filter (\ch -> ch /= '+')
                                                        |> String.toInt
                                                        |> Maybe.withDefault 0
                                                    )

                                            _ ->
                                                Debug.todo "won't happen"
                                in
                                Just
                                    (Set.insert
                                        (toInstructionKey
                                            (From
                                                { diffX = x
                                                , diffY = y
                                                , from = fromLetter
                                                }
                                            )
                                        )
                                        (Maybe.withDefault Set.empty maybeV)
                                    )

                            else if List.member "between" rest then
                                let
                                    removeBetween =
                                        case rest of
                                            k :: ks ->
                                                ks

                                            [] ->
                                                []

                                    ( start, end ) =
                                        ( removeBetween |> List.head |> Maybe.withDefault ""
                                        , removeBetween |> List.reverse |> List.head |> Maybe.withDefault ""
                                        )
                                in
                                Just
                                    (Set.insert
                                        (toInstructionKey
                                            (Between
                                                { start = start
                                                , end = end
                                                }
                                            )
                                        )
                                        (Maybe.withDefault Set.empty maybeV)
                                    )

                            else
                                Nothing
                        )
                        dict
        )
        Dict.empty
        lines


type alias InstructionKey =
    ( Int, ( Int, Int ), ( String, String ) )


fromInstructionKey : InstructionKey -> Maybe Instruction
fromInstructionKey key =
    case key of
        ( 0, ( x, y ), _ ) ->
            Just (At { x = x, y = y })

        ( 1, ( diffX, diffY ), ( from, _ ) ) ->
            Just (From { diffX = diffX, diffY = diffY, from = from })

        ( 2, _, ( start, end ) ) ->
            Just (Between { start = start, end = end })

        _ ->
            Nothing


toInstructionKey : Instruction -> InstructionKey
toInstructionKey instruction =
    case instruction of
        At { x, y } ->
            ( 0, ( x, y ), ( "", "" ) )

        From { diffX, diffY, from } ->
            ( 1, ( diffX, diffY ), ( from, "" ) )

        Between { start, end } ->
            ( 2, ( 0, 0 ), ( start, end ) )


type Instruction
    = At Coord
    | From
        { diffX : Int
        , diffY : Int
        , from : String
        }
    | Between
        { start : String
        , end : String
        }


type alias Coord =
    { x : Int
    , y : Int
    }


type alias State =
    { currentNode : String
    }


dfs : String -> Dict String (Set InstructionKey) -> ( Int, Int )
dfs currentNode instructions =
    let
        wow =
            currentNode |> Debug.log "current node"

        currentListInstructions =
            Dict.get currentNode instructions
                |> Maybe.withDefault Set.empty
                |> Set.toList
                |> List.filterMap fromInstructionKey
                |> Debug.log "current list instructions"

        dfsEveryInstruction =
            List.foldl
                (\inst list ->
                    let
                        neighborNodes =
                            case inst of
                                At { x, y } ->
                                    ( x, y )

                                From { diffX, diffY, from } ->
                                    let
                                        ( ax, ay ) =
                                            dfs from instructions

                                        newNode =
                                            ( diffX + ax, diffY + ay ) |> Debug.log "new Node From"
                                    in
                                    newNode

                                Between { start, end } ->
                                    let
                                        ( xfirst, yfirst ) =
                                            dfs start instructions

                                        ( xsecond, ysecond ) =
                                            dfs end instructions

                                        newNode =
                                            ( (xfirst + xsecond) // 2, (yfirst + ysecond) // 2 ) |> Debug.log "new Node Between"
                                    in
                                    newNode
                    in
                    neighborNodes :: list
                )
                []
                currentListInstructions
                |> Debug.log "every dfs"
    in
    dfsEveryInstruction |> List.head |> Maybe.withDefault ( 0, 0 )


part1 : String -> Int
part1 input =
    let
        a =
            input
                |> String.lines
                |> List.map
                    (\line ->
                        line
                            |> String.words
                            |> List.filter (\word -> word /= "is")
                    )
                |> parseInput
                -- |> Dict.map
                --     (\key set ->
                --         set
                --             |> Set.toList
                --             |> List.filterMap fromInstructionKey
                --     )
                |> Debug.log "lines"

        b =
            dfs "SHOVEL" a
    in
    0


part2 : String -> Int
part2 input =
    0
