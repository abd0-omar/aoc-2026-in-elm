module Main exposing (main)

import Dict exposing (Dict)
import Html exposing (div, text)
import Html.Attributes exposing (style)


input : String
input =
    """3   4
4   3
2   5
1   3
3   9
3   3"""


part1 : Html.Html msg
part1 =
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
                        line
                            |> String.split " "
                            |> List.filter (\ch -> ch /= "")
                    )
                |> List.map
                    (List.map
                        (\str ->
                            Maybe.withDefault 0 (String.toInt str)
                        )
                    )
                |> buildTwoLists
                |> sortTupleList
                |> absTupleList
                |> List.sum
                |> Debug.toString
            )
        ]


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
                        line
                            |> String.split " "
                            |> List.filter (\ch -> ch /= "")
                    )
                |> List.map
                    (List.map
                        (\str ->
                            Maybe.withDefault 0 (String.toInt str)
                        )
                    )
                |> buildTwoLists
                |> Tuple.mapSecond buildFreqDict
                |> (\( leftList, dict ) ->
                        ( List.map
                            (\key ->
                                let
                                    mult =
                                        dict
                                            |> Dict.get key
                                            |> Maybe.withDefault 0
                                in
                                key * mult
                            )
                            leftList
                        , dict
                        )
                   )
                |> Tuple.first
                |> List.sum
                |> Debug.toString
            )
        ]


buildFreqDict : List Int -> Dict Int Int
buildFreqDict list =
    buildFreqDictHelper list Dict.empty


buildFreqDictHelper : List Int -> Dict Int Int -> Dict Int Int
buildFreqDictHelper list acc =
    case list of
        [] ->
            acc

        head :: rest ->
            buildFreqDictHelper rest (Dict.update head updater acc)


updater : Maybe Int -> Maybe Int
updater maybeX =
    Just (Maybe.withDefault 0 maybeX + 1)


buildTwoLists : List (List Int) -> ( List Int, List Int )
buildTwoLists list =
    buildTwoListsHelper list ( [], [] )


buildTwoListsHelper : List (List Int) -> ( List Int, List Int ) -> ( List Int, List Int )
buildTwoListsHelper list ( acc1, acc2 ) =
    case list of
        [] ->
            ( acc1, acc2 )

        head :: rest ->
            let
                ( first, second ) =
                    getTwoItemsFromList head
            in
            buildTwoListsHelper rest ( first :: acc1, second :: acc2 )


getTwoItemsFromList : List Int -> ( Int, Int )
getTwoItemsFromList list =
    case list of
        [] ->
            ( 0, 0 )

        head :: rest ->
            ( head, rest |> List.head |> Maybe.withDefault 0 )


sortTupleList : ( List Int, List Int ) -> ( List Int, List Int )
sortTupleList ( list1, list2 ) =
    ( List.sort list1, List.sort list2 )


absTupleList : ( List Int, List Int ) -> List Int
absTupleList tupleList =
    absTupleListHelper tupleList []


absTupleListHelper : ( List Int, List Int ) -> List Int -> List Int
absTupleListHelper tupleList acc =
    case tupleList of
        ( x :: xs, y :: ys ) ->
            absTupleListHelper ( xs, ys ) (abs (x - y) :: acc)

        _ ->
            acc
