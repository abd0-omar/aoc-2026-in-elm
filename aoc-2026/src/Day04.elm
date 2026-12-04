module Day04 exposing (day, part1, part2)

import Aoc exposing (Day)


day : Day
day =
    Aoc.day 4
        { sample = sample
        , part1 = Aoc.partInt part1 (Just 16)
        , part2 = Just (Aoc.partInt part2 (Just 16) |> Aoc.withSample samplePart2)
        }


sample : String
sample =
    """rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???"""


samplePart2 : String
samplePart2 =
    """rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r"""



-- to substring a list of char, first loop on the len you want to substring, then on the list


findPatternLength : Int -> Int -> List Char -> Int
findPatternLength candidate maxLen barcode =
    if candidate >= maxLen then
        maxLen

    else if repeatsEvery candidate (List.take candidate barcode) (List.drop candidate barcode) then
        candidate

    else
        findPatternLength (candidate + 1) maxLen barcode


shortestCommonSeqChunks : List Char -> Int
shortestCommonSeqChunks barcode =
    findPatternLength 1 (List.length barcode) barcode


repeatsEvery : Int -> List Char -> List Char -> Bool
repeatsEvery pLen pattern remaining =
    case remaining of
        [] ->
            True

        _ ->
            case mergeChunk pattern (List.take pLen remaining) [] of
                Nothing ->
                    False

                Just updatedPattern ->
                    repeatsEvery pLen updatedPattern (List.drop pLen remaining)


mergeChunk : List Char -> List Char -> List Char -> Maybe (List Char)
mergeChunk pattern chunk acc =
    case ( pattern, chunk ) of
        ( pRest, [] ) ->
            Just (List.reverse acc ++ pRest)

        ( [], _ ) ->
            Just (List.reverse acc)

        ( '?' :: pRest, c :: cRest ) ->
            mergeChunk pRest cRest (c :: acc)

        ( p :: pRest, '?' :: cRest ) ->
            mergeChunk pRest cRest (p :: acc)

        ( p :: pRest, c :: cRest ) ->
            if p /= c then
                Nothing

            else
                mergeChunk pRest cRest (p :: acc)


part1 : String -> Int
part1 input =
    input
        |> String.lines
        |> List.map String.toList
        |> List.foldl (\line acc -> acc + shortestCommonSeqChunks line) 0


part2 : String -> Int
part2 input =
    let
        result =
            input
                |> String.toList
                |> List.filter (\ch -> ch /= '\n')
                |> shortestCommonSeqChunks
                |> Debug.log "ad"
    in
    result
