module AocTest exposing (sampleTests, suite)

import Aoc exposing (Answer(..), Day, Part)
import Expect
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Aoc helpers"
        [ describe "trimTrailingNewline"
            [ test "strips a single trailing LF while preserving leading spaces" <|
                \_ ->
                    Aoc.trimTrailingNewline "  hello\n  world\n"
                        |> Expect.equal "  hello\n  world"
            , test "normalizes CRLF to LF" <|
                \_ ->
                    Aoc.trimTrailingNewline "a\u{000D}\nb\u{000D}\n"
                        |> Expect.equal "a\nb"
            , test "leaves input without trailing newline unchanged" <|
                \_ ->
                    Aoc.trimTrailingNewline "abc"
                        |> Expect.equal "abc"
            ]
        , describe "lines"
            [ test "returns empty list for empty string" <|
                \_ ->
                    Aoc.lines ""
                        |> Expect.equal []
            , test "preserves leading indentation and interior blank lines" <|
                \_ ->
                    Aoc.lines "  a\n\n  b\n"
                        |> Expect.equal [ "  a", "", "  b" ]
            ]
        , describe "paragraphs"
            [ test "splits on blank lines" <|
                \_ ->
                    Aoc.paragraphs "a\nb\n\nc\nd\n"
                        |> Expect.equal [ "a\nb", "c\nd" ]
            , test "returns empty list for empty string" <|
                \_ ->
                    Aoc.paragraphs ""
                        |> Expect.equal []
            ]
        , describe "intLines"
            [ test "parses integer lines and ignores non-integer lines" <|
                \_ ->
                    Aoc.intLines "10\n -5 \n\n42\n"
                        |> Expect.equal [ 10, -5, 42 ]
            ]
        , describe "part builders"
            [ test "partInt wraps solver and expected answer" <|
                \_ ->
                    let
                        part =
                            Aoc.partInt String.length (Just 3)
                    in
                    ( part.solve "abc", part.expectedSample )
                        |> Expect.equal ( IntAnswer 3, Just (IntAnswer 3) )
            , test "partString wraps string solver" <|
                \_ ->
                    let
                        part =
                            Aoc.partString String.toUpper (Just "HI")
                    in
                    ( part.solve "hi", part.expectedSample )
                        |> Expect.equal ( StringAnswer "HI", Just (StringAnswer "HI") )
            , test "partIntResult converts Ok and Err" <|
                \_ ->
                    let
                        parseInt s =
                            String.toInt s |> Result.fromMaybe "not an int"

                        part =
                            Aoc.partIntResult parseInt (Just 7)
                    in
                    ( part.solve "7", part.solve "nope" )
                        |> Expect.equal ( IntAnswer 7, ErrorAnswer "not an int" )
            , test "withSample overrides the default sample" <|
                \_ ->
                    let
                        part =
                            Aoc.partInt String.length (Just 4)
                                |> Aoc.withSample "abcd"
                    in
                    part.sampleOverride
                        |> Expect.equal (Just "abcd")
            ]

        -- Uncomment to add solved days to your elm-test regression suite:
        -- , sampleTests Day01.day
        ]


{-| Turn a `Day`'s sample expectations into `elm-test` test cases.
-}
sampleTests : Day -> Test
sampleTests d =
    let
        checkPart : String -> Part -> List Test
        checkPart label part =
            case part.expectedSample of
                Nothing ->
                    []

                Just expected ->
                    [ test label <|
                        \_ ->
                            let
                                input =
                                    Maybe.withDefault d.sample part.sampleOverride
                            in
                            part.solve input
                                |> Expect.equal expected
                    ]
    in
    describe ("Day " ++ String.fromInt d.number)
        (checkPart "Part 1 sample" d.part1
            ++ (case d.part2 of
                    Just p2 ->
                        checkPart "Part 2 sample" p2

                    Nothing ->
                        []
               )
        )
