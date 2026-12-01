module ReviewConfig exposing (config)

{-| Lightweight elm-review configuration tuned for Advent of Code 2026.

Intentionally omits strict prototyping rules like `NoDebug.Log` and
`NoUnused.Parameters` so `Debug.log` and scaffolded `part2` stubs stay quiet.

-}

import NoUnoptimizedRecursion
import NoUnused.Variables
import Review.Rule as Rule exposing (Rule)
import Simplify


config : List Rule
config =
    [ NoUnoptimizedRecursion.rule (NoUnoptimizedRecursion.optOutWithComment "IGNORE TCO")
    , Simplify.rule Simplify.defaults
    , NoUnused.Variables.rule
    ]
        |> List.map (Rule.ignoreErrorsForFiles [ "runner/Main.elm" ])
