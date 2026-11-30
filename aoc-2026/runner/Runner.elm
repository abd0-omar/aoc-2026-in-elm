port module Runner exposing (Program, run)

import Aoc exposing (Answer(..), Day, Part)
import Json.Encode as Encode
import Platform


type alias Program =
    Platform.Program () Model Msg


type alias Model =
    Day


type alias Command =
    { action : String
    , input : String
    }


type Msg
    = ReceivedCommand Command


port onCommand : (Command -> msg) -> Sub msg


port onResponse : Encode.Value -> Cmd msg


run : Day -> Program
run dayConfig =
    Platform.worker
        { init = \_ -> ( dayConfig, Cmd.none )
        , update = update
        , subscriptions = \_ -> onCommand ReceivedCommand
        }


update : Msg -> Model -> ( Model, Cmd Msg )
update (ReceivedCommand cmd) dayConfig =
    case cmd.action of
        "meta" ->
            ( dayConfig, onResponse (encodeMeta dayConfig) )

        "part1" ->
            ( dayConfig, onResponse (encodeAnswer (dayConfig.part1.solve cmd.input)) )

        "part2" ->
            case dayConfig.part2 of
                Just p2 ->
                    ( dayConfig, onResponse (encodeAnswer (p2.solve cmd.input)) )

                Nothing ->
                    ( dayConfig, onResponse (encodeError "Part 2 is not enabled") )

        other ->
            ( dayConfig, onResponse (encodeError ("Unknown runner action: " ++ other)) )


encodeMeta : Day -> Encode.Value
encodeMeta dayConfig =
    Encode.object
        [ ( "day", Encode.int dayConfig.number )
        , ( "part1", encodePartMeta dayConfig.sample (Just dayConfig.part1) )
        , ( "part2", encodePartMeta dayConfig.sample dayConfig.part2 )
        ]


encodePartMeta : String -> Maybe Part -> Encode.Value
encodePartMeta defaultSample maybePart =
    case maybePart of
        Nothing ->
            Encode.object
                [ ( "enabled", Encode.bool False )
                , ( "sample", Encode.null )
                , ( "expectedSample", Encode.null )
                ]

        Just part ->
            Encode.object
                [ ( "enabled", Encode.bool True )
                , ( "sample", Encode.string (Maybe.withDefault defaultSample part.sampleOverride) )
                , ( "expectedSample"
                  , case part.expectedSample of
                        Nothing ->
                            Encode.null

                        Just ans ->
                            Encode.string (Aoc.answerToString ans)
                  )
                ]


encodeAnswer : Answer -> Encode.Value
encodeAnswer answer =
    case answer of
        IntAnswer n ->
            Encode.object
                [ ( "ok", Encode.bool True )
                , ( "value", Encode.string (String.fromInt n) )
                ]

        StringAnswer s ->
            Encode.object
                [ ( "ok", Encode.bool True )
                , ( "value", Encode.string s )
                ]

        ErrorAnswer err ->
            encodeError err


encodeError : String -> Encode.Value
encodeError msg =
    Encode.object
        [ ( "ok", Encode.bool False )
        , ( "error", Encode.string msg )
        ]
