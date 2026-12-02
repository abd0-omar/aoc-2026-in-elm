module Main exposing (main)

import Html exposing (div, text)
import Html.Attributes exposing (style)


input : String
input =
    """xmul(2,4)&mul[3,7]!^don't()_mul(5,5)+mul(32,64](mul(11,8)undo()?mul(8,5))"""


main : Html.Html msg
main =
    div
        [ style "background-color" "#100f0f"
        , style "color" "white"
        , style "position" "fixed"
        , style "inset" "0"
        ]
        [ text
            -- (input
            --     |> String.toList
            --     |> Debug.toString
            -- )
            (foo (String.toList input) True []
                |> List.sum
                |> Debug.toString
            )
        ]


foo : List Char -> Bool -> List Int -> List Int
foo line do acc =
    case line of
        [] ->
            acc

        head :: rest ->
            let
                -- _ =
                --     head |> Debug.log "current head"
                isParseMul =
                    parseMul [ 'm', 'u', 'l', '(' ] (head :: rest)

                -- if `wow` then check the num at the place they stopped at with List.Drop 4
                -- then check if the rest after the drop are `ParseNum` and store the num
                -- then check if there is ','
                -- then check if the rest after the drop are `ParseNum` and store the num
                -- then check closing bracket ')'
                isParseDo =
                    parseMul [ 'd', 'o', '(', ')' ] (head :: rest)

                isParseDont =
                    parseMul [ 'd', 'o', 'n', '\'', 't', '(', ')' ] (head :: rest)
            in
            if isParseDo then
                foo (List.drop 3 rest) True acc

            else if isParseDont then
                foo (List.drop 6 rest) False acc

            else if isParseMul && do then
                let
                    listAfterMul =
                        List.drop 3 rest

                    {--|> Debug.log "list after mul("--}
                in
                case parseNum listAfterMul [] 0 of
                    Just ( x, countx ) ->
                        let
                            -- _ =
                            --     x |> Debug.log "result after `parseNum`"
                            listAfterX =
                                List.drop countx listAfterMul

                            {--|> Debug.log "list after x"--}
                        in
                        case listAfterX of
                            [] ->
                                acc

                            comma :: listAfterComma ->
                                if comma /= ',' then
                                    foo listAfterX do acc

                                else
                                    case parseNum listAfterComma [] 0 of
                                        Just ( y, county ) ->
                                            let
                                                -- _ =
                                                --     y |> Debug.log "y"
                                                listAfterY =
                                                    List.drop county listAfterComma

                                                {--|> Debug.log "list after y"--}
                                            in
                                            case listAfterY of
                                                [] ->
                                                    acc

                                                closingBracket :: endList ->
                                                    if closingBracket == ')' then
                                                        foo listAfterY do (x * y :: acc)

                                                    else
                                                        foo endList do acc

                                        Nothing ->
                                            foo listAfterComma do acc

                    Nothing ->
                        foo listAfterMul do acc

            else
                -- let
                -- _ =
                --     Debug.log "went to else"
                -- in
                foo rest do acc



-- it's better to do 'm' :: 'u' :: 'l' :: '(' :: rest ->


parseMul : List Char -> List Char -> Bool
parseMul orig cand =
    -- let
    --     _ =
    --         cand |> Debug.log "rest"
    -- in
    case ( orig, cand ) of
        ( x :: xs, y :: ys ) ->
            if x /= y then
                -- let
                --     _ =
                --         ( x, y ) |> Debug.log "not equal"
                -- in
                False

            else
                parseMul xs ys

        ( [], h :: _ ) ->
            -- let
            --     _ =
            --         h |> Debug.log "it was parse mul( and stopped at"
            -- in
            True

        _ ->
            False


parseNum : List Char -> List Char -> Int -> Maybe ( Int, Int )
parseNum num acc count =
    -- let
    --     _ =
    --         num |> Debug.log "in `ParseNum`"
    -- in
    case num of
        [] ->
            Just
                ( acc
                    |> List.foldr (\ch accs -> accs * 10 + charToInt ch) 0
                , count
                )

        x :: xs ->
            if count == 3 then
                parseNum [] acc count

            else if Char.isDigit x then
                parseNum xs (x :: acc) (count + 1)

            else if count >= 1 then
                Just
                    ( acc
                        |> List.foldr (\ch accs -> accs * 10 + charToInt ch) 0
                    , count
                    )

            else
                Nothing


charToInt : Char -> Int
charToInt ch =
    Char.toCode ch - Char.toCode '0'
