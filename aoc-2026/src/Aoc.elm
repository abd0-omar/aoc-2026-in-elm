module Aoc exposing
    ( Answer(..)
    , Day
    , Part
    , answerToString
    , day
    , intLines
    , lines
    , paragraphs
    , partInt
    , partIntResult
    , partString
    , partStringResult
    , trimTrailingNewline
    , withSample
    )


type Answer
    = IntAnswer Int
    | StringAnswer String
    | ErrorAnswer String


type alias Part =
    { solve : String -> Answer
    , expectedSample : Maybe Answer
    , sampleOverride : Maybe String
    }


type alias Day =
    { number : Int
    , sample : String
    , part1 : Part
    , part2 : Maybe Part
    }


day :
    Int
    ->
        { sample : String
        , part1 : Part
        , part2 : Maybe Part
        }
    -> Day
day number config =
    { number = number
    , sample = config.sample
    , part1 = config.part1
    , part2 = config.part2
    }


partInt : (String -> Int) -> Maybe Int -> Part
partInt solve expected =
    { solve = solve >> IntAnswer
    , expectedSample = Maybe.map IntAnswer expected
    , sampleOverride = Nothing
    }


partString : (String -> String) -> Maybe String -> Part
partString solve expected =
    { solve = solve >> StringAnswer
    , expectedSample = Maybe.map StringAnswer expected
    , sampleOverride = Nothing
    }


partIntResult : (String -> Result String Int) -> Maybe Int -> Part
partIntResult solve expected =
    { solve =
        \input ->
            case solve input of
                Ok n ->
                    IntAnswer n

                Err err ->
                    ErrorAnswer err
    , expectedSample = Maybe.map IntAnswer expected
    , sampleOverride = Nothing
    }


partStringResult : (String -> Result String String) -> Maybe String -> Part
partStringResult solve expected =
    { solve =
        \input ->
            case solve input of
                Ok s ->
                    StringAnswer s

                Err err ->
                    ErrorAnswer err
    , expectedSample = Maybe.map StringAnswer expected
    , sampleOverride = Nothing
    }


{-| Override the shared day sample for a specific part (useful when Part 2 has a different example).
-}
withSample : String -> Part -> Part
withSample customSample part =
    { part | sampleOverride = Just customSample }


answerToString : Answer -> String
answerToString answer =
    case answer of
        IntAnswer n ->
            String.fromInt n

        StringAnswer s ->
            s

        ErrorAnswer err ->
            "Error: " ++ err



-- COMMON INPUT HELPERS


{-| Normalize CRLF to LF and strip a single trailing newline without touching leading spaces.
-}
trimTrailingNewline : String -> String
trimTrailingNewline raw =
    let
        normalized =
            String.replace "\u{000D}\n" "\n" raw
    in
    if String.endsWith "\n" normalized then
        String.dropRight 1 normalized

    else
        normalized


{-| Split puzzle input into lines, preserving leading spaces and interior blank lines.
-}
lines : String -> List String
lines input =
    case trimTrailingNewline input of
        "" ->
            []

        nonEmpty ->
            String.split "\n" nonEmpty


{-| Split puzzle input into blank-line-separated paragraphs (`"\n\n"`).
-}
paragraphs : String -> List String
paragraphs input =
    case trimTrailingNewline input of
        "" ->
            []

        nonEmpty ->
            String.split "\n\n" nonEmpty


{-| Parse each line as an `Int`, dropping any blank or non-integer lines.
-}
intLines : String -> List Int
intLines input =
    input
        |> lines
        |> List.filterMap (String.trim >> String.toInt)
