module Main exposing (main)

import Browser
import Html exposing (Html, button, div, h1, h2, h3, label, option, p, select, span, text)
import Html.Attributes exposing (class, selected, style, value)
import Html.Events exposing (onClick, onInput)
import Svg exposing (Svg, circle, g, line, rect, svg)
import Svg.Attributes as SA
import Svg.Events as SE



-- MAIN


main : Program () Model Msg
main =
    Browser.sandbox
        { init = init
        , update = update
        , view = view
        }



-- MODEL


type alias StockDay =
    { date : String
    , open : Float
    , high : Float
    , low : Float
    , close : Float
    , volume : Float
    }


type alias Model =
    { stockData : List StockDay
    , hoveredIndex : Maybe Int
    , selectedIndicator : Indicator
    , selectedTimeRange : TimeRange
    , ticker : String
    }


type Indicator
    = ShowAll
    | MovingAverage
    | BollingerBands
    | RSI
    | MACD


type TimeRange
    = OneMonth
    | ThreeMonths
    | SixMonths
    | OneYear


init : Model
init =
    { stockData = sampleStockData
    , hoveredIndex = Nothing
    , selectedIndicator = ShowAll
    , selectedTimeRange = OneYear
    , ticker = "AAPL"
    }



-- SAMPLE DATA (Simulated AAPL-like daily prices over ~12 months)


sampleStockData : List StockDay
sampleStockData =
    [ StockDay "2025-04-01" 168.5 171.2 167.3 170.8 78200000
    , StockDay "2025-04-08" 170.8 173.5 169.1 172.3 82100000
    , StockDay "2025-04-15" 172.3 174.0 170.5 171.2 69500000
    , StockDay "2025-04-22" 171.2 172.8 168.4 169.5 73400000
    , StockDay "2025-04-29" 169.5 171.0 166.2 167.8 81200000
    , StockDay "2025-05-06" 167.8 170.3 165.1 169.7 77800000
    , StockDay "2025-05-13" 169.7 174.2 168.9 173.5 91200000
    , StockDay "2025-05-20" 173.5 176.8 172.1 175.9 88700000
    , StockDay "2025-05-27" 175.9 178.3 174.5 177.2 79600000
    , StockDay "2025-06-03" 177.2 180.1 176.0 179.5 85400000
    , StockDay "2025-06-10" 179.5 182.4 178.3 181.7 92100000
    , StockDay "2025-06-17" 181.7 183.9 179.8 180.4 76300000
    , StockDay "2025-06-24" 180.4 181.2 176.5 177.8 83700000
    , StockDay "2025-07-01" 177.8 180.5 175.2 179.3 87900000
    , StockDay "2025-07-08" 179.3 183.7 178.1 182.9 94500000
    , StockDay "2025-07-15" 182.9 186.2 181.4 185.1 101200000
    , StockDay "2025-07-22" 185.1 188.5 183.7 187.3 98600000
    , StockDay "2025-07-29" 187.3 189.1 184.2 185.8 82300000
    , StockDay "2025-08-05" 185.8 187.4 182.6 183.9 79100000
    , StockDay "2025-08-12" 183.9 186.3 181.5 185.7 84700000
    , StockDay "2025-08-19" 185.7 190.2 184.8 189.4 97300000
    , StockDay "2025-08-26" 189.4 192.8 188.1 191.5 103400000
    , StockDay "2025-09-02" 191.5 194.3 190.0 193.2 108700000
    , StockDay "2025-09-09" 193.2 195.1 189.7 190.8 89200000
    , StockDay "2025-09-16" 190.8 192.4 187.3 188.5 85600000
    , StockDay "2025-09-23" 188.5 191.7 186.9 190.3 81400000
    , StockDay "2025-09-30" 190.3 193.8 189.1 192.7 90100000
    , StockDay "2025-10-07" 192.7 196.5 191.3 195.4 99800000
    , StockDay "2025-10-14" 195.4 198.2 193.8 197.1 104200000
    , StockDay "2025-10-21" 197.1 199.7 194.5 196.3 87600000
    , StockDay "2025-10-28" 196.3 198.1 192.4 193.8 82900000
    , StockDay "2025-11-04" 193.8 196.9 191.7 195.6 88400000
    , StockDay "2025-11-11" 195.6 200.3 194.2 199.1 112300000
    , StockDay "2025-11-18" 199.1 203.5 197.8 202.4 118700000
    , StockDay "2025-11-25" 202.4 204.1 199.6 200.8 93200000
    , StockDay "2025-12-02" 200.8 203.7 198.4 202.1 87600000
    , StockDay "2025-12-09" 202.1 206.4 200.9 205.3 109400000
    , StockDay "2025-12-16" 205.3 208.7 203.1 207.5 115800000
    , StockDay "2025-12-23" 207.5 209.2 204.8 206.1 78300000
    , StockDay "2025-12-30" 206.1 208.3 203.5 205.7 71200000
    , StockDay "2026-01-06" 205.7 209.8 204.1 208.4 98700000
    , StockDay "2026-01-13" 208.4 212.5 206.9 211.2 107500000
    , StockDay "2026-01-20" 211.2 214.3 209.7 213.1 112800000
    , StockDay "2026-01-27" 213.1 215.8 210.4 212.5 96400000
    , StockDay "2026-02-03" 212.5 214.2 208.3 209.7 88900000
    , StockDay "2026-02-10" 209.7 212.8 207.1 211.4 91200000
    , StockDay "2026-02-17" 211.4 216.3 210.2 215.1 108600000
    , StockDay "2026-02-24" 215.1 218.7 213.5 217.3 119400000
    , StockDay "2026-03-03" 217.3 221.4 215.8 220.1 125700000
    , StockDay "2026-03-10" 220.1 223.6 218.2 222.5 131200000
    , StockDay "2026-03-17" 222.5 224.8 219.7 221.3 104800000
    ]



-- UPDATE


type Msg
    = HoverCandle Int
    | UnhoverCandle
    | SelectIndicator String
    | SelectTimeRange String


update : Msg -> Model -> Model
update msg model =
    case msg of
        HoverCandle idx ->
            { model | hoveredIndex = Just idx }

        UnhoverCandle ->
            { model | hoveredIndex = Nothing }

        SelectIndicator val ->
            { model
                | selectedIndicator =
                    case val of
                        "all" ->
                            ShowAll

                        "ma" ->
                            MovingAverage

                        "bb" ->
                            BollingerBands

                        "rsi" ->
                            RSI

                        "macd" ->
                            MACD

                        _ ->
                            ShowAll
            }

        SelectTimeRange val ->
            { model
                | selectedTimeRange =
                    case val of
                        "1m" ->
                            OneMonth

                        "3m" ->
                            ThreeMonths

                        "6m" ->
                            SixMonths

                        _ ->
                            OneYear
            }



-- VIEW


chartWidth : Float
chartWidth =
    1000


chartHeight : Float
chartHeight =
    420


volumeHeight : Float
volumeHeight =
    100


rsiHeight : Float
rsiHeight =
    120


padding : { top : Float, right : Float, bottom : Float, left : Float }
padding =
    { top = 20, right = 20, bottom = 30, left = 70 }


view : Model -> Html Msg
view model =
    let
        filteredData =
            filterByTimeRange model.selectedTimeRange model.stockData
    in
    div [ class "app" ]
        [ viewHeader model
        , viewControls model
        , viewStatsBar filteredData
        , viewPriceChart model filteredData
        , if model.selectedIndicator == RSI || model.selectedIndicator == ShowAll then
            viewRsiChart filteredData

          else
            text ""
        , if model.selectedIndicator == MACD || model.selectedIndicator == ShowAll then
            viewMacdChart filteredData

          else
            text ""
        , viewVolumeChart model filteredData
        , viewTooltip model filteredData
        ]


viewHeader : Model -> Html Msg
viewHeader model =
    let
        latestDay =
            List.head (List.reverse model.stockData)

        prevDay =
            List.head (List.reverse (List.take (List.length model.stockData - 1) model.stockData))

        ( priceText, changeText, changeClass ) =
            case ( latestDay, prevDay ) of
                ( Just latest, Just prev ) ->
                    let
                        change =
                            latest.close - prev.close

                        changePct =
                            (change / prev.close) * 100

                        sign =
                            if change >= 0 then
                                "+"

                            else
                                ""
                    in
                    ( formatPrice latest.close
                    , sign ++ formatPrice change ++ " (" ++ sign ++ formatFloat 2 changePct ++ "%)"
                    , if change >= 0 then
                        "change-positive"

                      else
                        "change-negative"
                    )

                _ ->
                    ( "--", "--", "" )
    in
    div [ class "header" ]
        [ div [ class "header-left" ]
            [ h1 [ class "ticker" ] [ text model.ticker ]
            , p [ class "company-name" ] [ text "Apple Inc." ]
            ]
        , div [ class "header-right" ]
            [ div [ class "price" ] [ text ("$" ++ priceText) ]
            , div [ class changeClass ] [ text changeText ]
            ]
        ]


viewControls : Model -> Html Msg
viewControls model =
    div [ class "controls" ]
        [ div [ class "control-group" ]
            [ label [ class "control-label" ] [ text "Time Range" ]
            , div [ class "time-buttons" ]
                [ timeButton "1M" OneMonth model.selectedTimeRange "1m"
                , timeButton "3M" ThreeMonths model.selectedTimeRange "3m"
                , timeButton "6M" SixMonths model.selectedTimeRange "6m"
                , timeButton "1Y" OneYear model.selectedTimeRange "1y"
                ]
            ]
        , div [ class "control-group" ]
            [ label [ class "control-label" ] [ text "Indicators" ]
            , select [ class "indicator-select", onInput SelectIndicator ]
                [ option [ value "all", selected (model.selectedIndicator == ShowAll) ] [ text "Show All" ]
                , option [ value "ma", selected (model.selectedIndicator == MovingAverage) ] [ text "Moving Averages" ]
                , option [ value "bb", selected (model.selectedIndicator == BollingerBands) ] [ text "Bollinger Bands" ]
                , option [ value "rsi", selected (model.selectedIndicator == RSI) ] [ text "RSI" ]
                , option [ value "macd", selected (model.selectedIndicator == MACD) ] [ text "MACD" ]
                ]
            ]
        ]


timeButton : String -> TimeRange -> TimeRange -> String -> Html Msg
timeButton label_ range currentRange val =
    button
        [ class
            (if range == currentRange then
                "time-btn active"

             else
                "time-btn"
            )
        , onClick (SelectTimeRange val)
        ]
        [ text label_ ]


viewStatsBar : List StockDay -> Html Msg
viewStatsBar data =
    let
        closes =
            List.map .close data

        high52 =
            Maybe.withDefault 0 (List.maximum (List.map .high data))

        low52 =
            Maybe.withDefault 0 (List.minimum (List.map .low data))

        avgVol =
            mean (List.map .volume data)

        stdDev =
            standardDeviation closes

        avg =
            mean closes
    in
    div [ class "stats-bar" ]
        [ statCard "Period High" ("$" ++ formatPrice high52)
        , statCard "Period Low" ("$" ++ formatPrice low52)
        , statCard "Mean Price" ("$" ++ formatPrice avg)
        , statCard "Std Deviation" ("$" ++ formatPrice stdDev)
        , statCard "Avg Volume" (formatVolume avgVol)
        , statCard "Data Points" (String.fromInt (List.length data))
        ]


statCard : String -> String -> Html Msg
statCard title val =
    div [ class "stat-card" ]
        [ div [ class "stat-label" ] [ text title ]
        , div [ class "stat-value" ] [ text val ]
        ]


viewPriceChart : Model -> List StockDay -> Html Msg
viewPriceChart model data =
    let
        n =
            List.length data

        allHighs =
            List.map .high data

        allLows =
            List.map .low data

        maxPrice =
            Maybe.withDefault 250 (List.maximum allHighs)

        minPrice =
            Maybe.withDefault 150 (List.minimum allLows)

        priceRange =
            maxPrice - minPrice

        pricePadding =
            priceRange * 0.08

        yMin =
            minPrice - pricePadding

        yMax =
            maxPrice + pricePadding

        xScale i =
            padding.left + (toFloat i + 0.5) * ((chartWidth - padding.left - padding.right) / toFloat n)

        yScale price =
            padding.top + (chartHeight - padding.top - padding.bottom) * (1.0 - (price - yMin) / (yMax - yMin))

        candleWidth =
            max 3 (((chartWidth - padding.left - padding.right) / toFloat n) * 0.6)

        closes =
            List.map .close data

        ma10 =
            movingAverage 10 closes

        ma20 =
            movingAverage 20 closes

        ( bbUpper, bbMiddle, bbLower ) =
            bollingerBands 20 2.0 closes

        showMA =
            model.selectedIndicator == MovingAverage || model.selectedIndicator == ShowAll

        showBB =
            model.selectedIndicator == BollingerBands || model.selectedIndicator == ShowAll
    in
    div [ class "chart-section" ]
        [ h2 [ class "chart-title" ] [ text "Price Chart — Candlestick" ]
        , svg
            [ SA.viewBox ("0 0 " ++ String.fromFloat chartWidth ++ " " ++ String.fromFloat chartHeight)
            , SA.class "chart-svg"
            ]
            (List.concat
                [ viewGridLines yMin yMax chartHeight
                , viewYAxis yMin yMax chartHeight
                , viewXAxisLabels data n
                , if showBB then
                    viewBollingerBandsFill bbUpper bbLower n xScale yScale

                  else
                    []
                , viewCandlesticks data n xScale yScale candleWidth model.hoveredIndex
                , if showMA then
                    [ viewLine ma10 n xScale yScale "#2196F3" "2"
                    , viewLine ma20 n xScale yScale "#FF9800" "2"
                    ]

                  else
                    []
                , if showBB then
                    [ viewLine bbUpper n xScale yScale "#9C27B0" "1.2"
                    , viewLine bbMiddle n xScale yScale "#9C27B0" "1"
                    , viewLine bbLower n xScale yScale "#9C27B0" "1.2"
                    ]

                  else
                    []
                , viewLegend showMA showBB
                ]
            )
        ]


viewCandlesticks : List StockDay -> Int -> (Int -> Float) -> (Float -> Float) -> Float -> Maybe Int -> List (Svg Msg)
viewCandlesticks data n xScale yScale candleWidth hoveredIdx =
    List.indexedMap
        (\i day ->
            let
                x =
                    xScale i

                isUp =
                    day.close >= day.open

                bodyTop =
                    yScale
                        (if isUp then
                            day.close

                         else
                            day.open
                        )

                bodyBottom =
                    yScale
                        (if isUp then
                            day.open

                         else
                            day.close
                        )

                bodyH =
                    max 1 (bodyBottom - bodyTop)

                wickTop =
                    yScale day.high

                wickBottom =
                    yScale day.low

                color =
                    if isUp then
                        "#22c55e"

                    else
                        "#ef4444"

                isHovered =
                    hoveredIdx == Just i

                opacity =
                    if isHovered then
                        "1"

                    else
                        "0.85"
            in
            g
                [ SE.onMouseOver (HoverCandle i)
                , SE.onMouseOut UnhoverCandle
                ]
                [ line
                    [ SA.x1 (String.fromFloat x)
                    , SA.y1 (String.fromFloat wickTop)
                    , SA.x2 (String.fromFloat x)
                    , SA.y2 (String.fromFloat wickBottom)
                    , SA.stroke color
                    , SA.strokeWidth
                        (if isHovered then
                            "2.5"

                         else
                            "1.5"
                        )
                    ]
                    []
                , rect
                    [ SA.x (String.fromFloat (x - candleWidth / 2))
                    , SA.y (String.fromFloat bodyTop)
                    , SA.width (String.fromFloat candleWidth)
                    , SA.height (String.fromFloat bodyH)
                    , SA.fill color
                    , SA.opacity opacity
                    , SA.rx "1"
                    ]
                    []
                , if isHovered then
                    circle
                        [ SA.cx (String.fromFloat x)
                        , SA.cy (String.fromFloat (yScale day.close))
                        , SA.r "4"
                        , SA.fill "#fff"
                        , SA.stroke color
                        , SA.strokeWidth "2"
                        ]
                        []

                  else
                    g [] []
                ]
        )
        data


viewLine : List (Maybe Float) -> Int -> (Int -> Float) -> (Float -> Float) -> String -> String -> Svg Msg
viewLine values n xScale yScale color width =
    let
        points =
            List.indexedMap
                (\i maybeVal ->
                    case maybeVal of
                        Just v ->
                            Just (String.fromFloat (xScale i) ++ "," ++ String.fromFloat (yScale v))

                        Nothing ->
                            Nothing
                )
                values

        validPoints =
            List.filterMap identity points

        pathStr =
            String.join " " validPoints
    in
    Svg.polyline
        [ SA.points pathStr
        , SA.fill "none"
        , SA.stroke color
        , SA.strokeWidth width
        , SA.strokeLinecap "round"
        , SA.strokeLinejoin "round"
        ]
        []


viewBollingerBandsFill : List (Maybe Float) -> List (Maybe Float) -> Int -> (Int -> Float) -> (Float -> Float) -> List (Svg Msg)
viewBollingerBandsFill upper lower n xScale yScale =
    let
        upperPoints =
            List.indexedMap
                (\i mv ->
                    case mv of
                        Just v ->
                            Just ( xScale i, yScale v )

                        Nothing ->
                            Nothing
                )
                upper

        lowerPoints =
            List.indexedMap
                (\i mv ->
                    case mv of
                        Just v ->
                            Just ( xScale i, yScale v )

                        Nothing ->
                            Nothing
                )
                lower

        validUpper =
            List.filterMap identity upperPoints

        validLower =
            List.filterMap identity lowerPoints

        forwardPath =
            List.map (\( x, y ) -> String.fromFloat x ++ "," ++ String.fromFloat y) validUpper

        reversePath =
            List.map (\( x, y ) -> String.fromFloat x ++ "," ++ String.fromFloat y) (List.reverse validLower)

        allPoints =
            forwardPath ++ reversePath
    in
    if List.length allPoints > 2 then
        [ Svg.polygon
            [ SA.points (String.join " " allPoints)
            , SA.fill "#9C27B0"
            , SA.opacity "0.08"
            ]
            []
        ]

    else
        []


viewGridLines : Float -> Float -> Float -> List (Svg Msg)
viewGridLines yMin yMax height =
    let
        range =
            yMax - yMin

        step =
            niceStep range 6

        firstLine =
            toFloat (ceiling (yMin / step)) * step

        lines =
            generateRange firstLine yMax step

        yScale price =
            padding.top + (height - padding.top - padding.bottom) * (1.0 - (price - yMin) / (yMax - yMin))
    in
    List.map
        (\price ->
            line
                [ SA.x1 (String.fromFloat padding.left)
                , SA.y1 (String.fromFloat (yScale price))
                , SA.x2 (String.fromFloat (chartWidth - padding.right))
                , SA.y2 (String.fromFloat (yScale price))
                , SA.stroke "#e2e8f0"
                , SA.strokeWidth "1"
                , SA.strokeDasharray "4,4"
                ]
                []
        )
        lines


viewYAxis : Float -> Float -> Float -> List (Svg Msg)
viewYAxis yMin yMax height =
    let
        range =
            yMax - yMin

        step =
            niceStep range 6

        firstLine =
            toFloat (ceiling (yMin / step)) * step

        lines =
            generateRange firstLine yMax step

        yScale price =
            padding.top + (height - padding.top - padding.bottom) * (1.0 - (price - yMin) / (yMax - yMin))
    in
    List.map
        (\price ->
            Svg.text_
                [ SA.x (String.fromFloat (padding.left - 10))
                , SA.y (String.fromFloat (yScale price + 4))
                , SA.textAnchor "end"
                , SA.class "axis-label"
                ]
                [ Svg.text (formatPrice price) ]
        )
        lines


viewXAxisLabels : List StockDay -> Int -> List (Svg Msg)
viewXAxisLabels data n =
    let
        step =
            max 1 (n // 8)

        indices =
            List.filter (\i -> modBy step i == 0) (List.range 0 (n - 1))

        xScale i =
            padding.left + (toFloat i + 0.5) * ((chartWidth - padding.left - padding.right) / toFloat n)
    in
    List.filterMap
        (\i ->
            List.head (List.drop i data)
                |> Maybe.map
                    (\day ->
                        Svg.text_
                            [ SA.x (String.fromFloat (xScale i))
                            , SA.y (String.fromFloat (chartHeight - 5))
                            , SA.textAnchor "middle"
                            , SA.class "axis-label"
                            ]
                            [ Svg.text (shortDate day.date) ]
                    )
        )
        indices


viewLegend : Bool -> Bool -> List (Svg Msg)
viewLegend showMA showBB =
    let
        items =
            (if showMA then
                [ ( "#22c55e", "Bullish" )
                , ( "#ef4444", "Bearish" )
                , ( "#2196F3", "MA(10)" )
                , ( "#FF9800", "MA(20)" )
                ]

             else
                [ ( "#22c55e", "Bullish" )
                , ( "#ef4444", "Bearish" )
                ]
            )
                ++ (if showBB then
                        [ ( "#9C27B0", "BB(20,2)" ) ]

                    else
                        []
                   )

        startX =
            chartWidth - padding.right - toFloat (List.length items) * 85
    in
    List.indexedMap
        (\i ( color, label_ ) ->
            g []
                [ rect
                    [ SA.x (String.fromFloat (startX + toFloat i * 85))
                    , SA.y "6"
                    , SA.width "12"
                    , SA.height "12"
                    , SA.fill color
                    , SA.rx "2"
                    ]
                    []
                , Svg.text_
                    [ SA.x (String.fromFloat (startX + toFloat i * 85 + 17))
                    , SA.y "16"
                    , SA.class "legend-label"
                    ]
                    [ Svg.text label_ ]
                ]
        )
        items


viewRsiChart : List StockDay -> Html Msg
viewRsiChart data =
    let
        closes =
            List.map .close data

        rsiValues =
            computeRSI 14 closes

        n =
            List.length rsiValues

        xScale i =
            padding.left + (toFloat i + 0.5) * ((chartWidth - padding.left - padding.right) / toFloat n)

        yScale val =
            padding.top + (rsiHeight - padding.top - padding.bottom) * (1.0 - val / 100.0)

        overbought =
            yScale 70

        oversold =
            yScale 30

        midLine =
            yScale 50
    in
    div [ class "chart-section" ]
        [ h2 [ class "chart-title" ] [ text "RSI (14)" ]
        , svg
            [ SA.viewBox ("0 0 " ++ String.fromFloat chartWidth ++ " " ++ String.fromFloat rsiHeight)
            , SA.class "chart-svg rsi-chart"
            ]
            (List.concat
                [ [ rect
                        [ SA.x (String.fromFloat padding.left)
                        , SA.y (String.fromFloat overbought)
                        , SA.width (String.fromFloat (chartWidth - padding.left - padding.right))
                        , SA.height (String.fromFloat (oversold - overbought))
                        , SA.fill "#f0fdf4"
                        , SA.opacity "0.5"
                        ]
                        []
                  , line
                        [ SA.x1 (String.fromFloat padding.left)
                        , SA.y1 (String.fromFloat overbought)
                        , SA.x2 (String.fromFloat (chartWidth - padding.right))
                        , SA.y2 (String.fromFloat overbought)
                        , SA.stroke "#ef4444"
                        , SA.strokeWidth "1"
                        , SA.strokeDasharray "6,3"
                        ]
                        []
                  , line
                        [ SA.x1 (String.fromFloat padding.left)
                        , SA.y1 (String.fromFloat oversold)
                        , SA.x2 (String.fromFloat (chartWidth - padding.right))
                        , SA.y2 (String.fromFloat oversold)
                        , SA.stroke "#22c55e"
                        , SA.strokeWidth "1"
                        , SA.strokeDasharray "6,3"
                        ]
                        []
                  , line
                        [ SA.x1 (String.fromFloat padding.left)
                        , SA.y1 (String.fromFloat midLine)
                        , SA.x2 (String.fromFloat (chartWidth - padding.right))
                        , SA.y2 (String.fromFloat midLine)
                        , SA.stroke "#94a3b8"
                        , SA.strokeWidth "0.5"
                        , SA.strokeDasharray "4,4"
                        ]
                        []
                  ]
                , [ Svg.text_ [ SA.x (String.fromFloat (padding.left - 10)), SA.y (String.fromFloat (overbought + 4)), SA.textAnchor "end", SA.class "axis-label" ] [ Svg.text "70" ]
                  , Svg.text_ [ SA.x (String.fromFloat (padding.left - 10)), SA.y (String.fromFloat (oversold + 4)), SA.textAnchor "end", SA.class "axis-label" ] [ Svg.text "30" ]
                  , Svg.text_ [ SA.x (String.fromFloat (padding.left - 10)), SA.y (String.fromFloat (midLine + 4)), SA.textAnchor "end", SA.class "axis-label" ] [ Svg.text "50" ]
                  ]
                , [ viewRsiLine rsiValues n xScale yScale ]
                ]
            )
        ]


viewRsiLine : List Float -> Int -> (Int -> Float) -> (Float -> Float) -> Svg Msg
viewRsiLine values n xScale yScale =
    let
        points =
            List.indexedMap
                (\i v ->
                    String.fromFloat (xScale i) ++ "," ++ String.fromFloat (yScale v)
                )
                values

        pathStr =
            String.join " " points
    in
    Svg.polyline
        [ SA.points pathStr
        , SA.fill "none"
        , SA.stroke "#6366f1"
        , SA.strokeWidth "2"
        , SA.strokeLinecap "round"
        , SA.strokeLinejoin "round"
        ]
        []


viewMacdChart : List StockDay -> Html Msg
viewMacdChart data =
    let
        closes =
            List.map .close data

        ( macdLine_, signalLine_, histogram ) =
            computeMACD 12 26 9 closes

        n =
            List.length histogram

        allVals =
            List.filterMap identity macdLine_ ++ List.filterMap identity signalLine_ ++ histogram

        maxVal =
            Maybe.withDefault 5 (List.maximum (List.map abs allVals))

        yMin =
            -maxVal * 1.2

        yMax =
            maxVal * 1.2

        xScale i =
            padding.left + (toFloat i + 0.5) * ((chartWidth - padding.left - padding.right) / toFloat n)

        yScale val =
            padding.top + (rsiHeight - padding.top - padding.bottom) * (1.0 - (val - yMin) / (yMax - yMin))

        zeroY =
            yScale 0

        barWidth =
            max 2 (((chartWidth - padding.left - padding.right) / toFloat n) * 0.5)
    in
    div [ class "chart-section" ]
        [ h2 [ class "chart-title" ] [ text "MACD (12, 26, 9)" ]
        , svg
            [ SA.viewBox ("0 0 " ++ String.fromFloat chartWidth ++ " " ++ String.fromFloat rsiHeight)
            , SA.class "chart-svg rsi-chart"
            ]
            (List.concat
                [ [ line
                        [ SA.x1 (String.fromFloat padding.left)
                        , SA.y1 (String.fromFloat zeroY)
                        , SA.x2 (String.fromFloat (chartWidth - padding.right))
                        , SA.y2 (String.fromFloat zeroY)
                        , SA.stroke "#94a3b8"
                        , SA.strokeWidth "1"
                        , SA.strokeDasharray "4,4"
                        ]
                        []
                  ]
                , List.indexedMap
                    (\i v ->
                        let
                            barY =
                                if v >= 0 then
                                    yScale v

                                else
                                    zeroY

                            barH =
                                abs (yScale v - zeroY)

                            color =
                                if v >= 0 then
                                    "#22c55e"

                                else
                                    "#ef4444"
                        in
                        rect
                            [ SA.x (String.fromFloat (xScale i - barWidth / 2))
                            , SA.y (String.fromFloat barY)
                            , SA.width (String.fromFloat barWidth)
                            , SA.height (String.fromFloat (max 0.5 barH))
                            , SA.fill color
                            , SA.opacity "0.6"
                            , SA.rx "1"
                            ]
                            []
                    )
                    histogram
                , [ viewLine macdLine_ n xScale yScale "#2196F3" "1.5"
                  , viewLine signalLine_ n xScale yScale "#FF9800" "1.5"
                  ]
                ]
            )
        ]


viewVolumeChart : Model -> List StockDay -> Html Msg
viewVolumeChart model data =
    let
        n =
            List.length data

        volumes =
            List.map .volume data

        maxVol =
            Maybe.withDefault 1 (List.maximum volumes)

        xScale i =
            padding.left + (toFloat i + 0.5) * ((chartWidth - padding.left - padding.right) / toFloat n)

        yScale vol =
            padding.top + (volumeHeight - padding.top - padding.bottom) * (1.0 - vol / (maxVol * 1.1))

        barWidth =
            max 3 (((chartWidth - padding.left - padding.right) / toFloat n) * 0.6)

        bottomY =
            volumeHeight - padding.bottom
    in
    div [ class "chart-section" ]
        [ h2 [ class "chart-title" ] [ text "Volume" ]
        , svg
            [ SA.viewBox ("0 0 " ++ String.fromFloat chartWidth ++ " " ++ String.fromFloat volumeHeight)
            , SA.class "chart-svg volume-chart"
            ]
            (List.indexedMap
                (\i day ->
                    let
                        isUp =
                            day.close >= day.open

                        color =
                            if isUp then
                                "#22c55e"

                            else
                                "#ef4444"

                        barTop =
                            yScale day.volume

                        barH =
                            bottomY - barTop
                    in
                    rect
                        [ SA.x (String.fromFloat (xScale i - barWidth / 2))
                        , SA.y (String.fromFloat barTop)
                        , SA.width (String.fromFloat barWidth)
                        , SA.height (String.fromFloat (max 0.5 barH))
                        , SA.fill color
                        , SA.opacity "0.65"
                        , SA.rx "1"
                        , SE.onMouseOver (HoverCandle i)
                        , SE.onMouseOut UnhoverCandle
                        ]
                        []
                )
                data
            )
        ]


viewTooltip : Model -> List StockDay -> Html Msg
viewTooltip model data =
    case model.hoveredIndex of
        Nothing ->
            text ""

        Just idx ->
            case List.head (List.drop idx data) of
                Nothing ->
                    text ""

                Just day ->
                    let
                        change =
                            day.close - day.open

                        changePct =
                            (change / day.open) * 100

                        sign =
                            if change >= 0 then
                                "+"

                            else
                                ""
                    in
                    div [ class "tooltip" ]
                        [ div [ class "tooltip-date" ] [ text day.date ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "Open" ]
                            , span [ class "tooltip-value" ] [ text ("$" ++ formatPrice day.open) ]
                            ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "High" ]
                            , span [ class "tooltip-value" ] [ text ("$" ++ formatPrice day.high) ]
                            ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "Low" ]
                            , span [ class "tooltip-value" ] [ text ("$" ++ formatPrice day.low) ]
                            ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "Close" ]
                            , span [ class "tooltip-value" ] [ text ("$" ++ formatPrice day.close) ]
                            ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "Change" ]
                            , span
                                [ class
                                    (if change >= 0 then
                                        "tooltip-value change-positive"

                                     else
                                        "tooltip-value change-negative"
                                    )
                                ]
                                [ text (sign ++ formatPrice change ++ " (" ++ sign ++ formatFloat 2 changePct ++ "%)") ]
                            ]
                        , div [ class "tooltip-row" ]
                            [ span [ class "tooltip-label" ] [ text "Volume" ]
                            , span [ class "tooltip-value" ] [ text (formatVolume day.volume) ]
                            ]
                        ]



-- STATISTICAL FUNCTIONS


mean : List Float -> Float
mean values =
    let
        n =
            List.length values
    in
    if n == 0 then
        0

    else
        List.sum values / toFloat n


standardDeviation : List Float -> Float
standardDeviation values =
    let
        n =
            List.length values

        avg =
            mean values

        variance =
            List.sum (List.map (\v -> (v - avg) ^ 2) values) / toFloat n
    in
    sqrt variance


movingAverage : Int -> List Float -> List (Maybe Float)
movingAverage window values =
    let
        n =
            List.length values
    in
    List.indexedMap
        (\i _ ->
            if i < window - 1 then
                Nothing

            else
                let
                    windowValues =
                        List.take window (List.drop (i - window + 1) values)
                in
                Just (mean windowValues)
        )
        values


bollingerBands : Int -> Float -> List Float -> ( List (Maybe Float), List (Maybe Float), List (Maybe Float) )
bollingerBands window multiplier values =
    let
        ma =
            movingAverage window values

        n =
            List.length values

        bands =
            List.indexedMap
                (\i maVal ->
                    case maVal of
                        Nothing ->
                            ( Nothing, Nothing, Nothing )

                        Just avg ->
                            let
                                windowValues =
                                    List.take window (List.drop (i - window + 1) values)

                                std =
                                    standardDeviation windowValues
                            in
                            ( Just (avg + multiplier * std)
                            , Just avg
                            , Just (avg - multiplier * std)
                            )
                )
                ma
    in
    ( List.map (\( a, _, _ ) -> a) bands
    , List.map (\( _, b, _ ) -> b) bands
    , List.map (\( _, _, c ) -> c) bands
    )


computeRSI : Int -> List Float -> List Float
computeRSI period closes =
    let
        changes =
            List.map2 (\a b -> b - a) closes (List.drop 1 closes)

        gains =
            List.map (\c -> max 0 c) changes

        losses =
            List.map (\c -> max 0 -c) changes

        rsiStep avgGain avgLoss remaining acc =
            case remaining of
                [] ->
                    List.reverse acc

                ( g, l ) :: rest ->
                    let
                        newAvgGain =
                            (avgGain * toFloat (period - 1) + g) / toFloat period

                        newAvgLoss =
                            (avgLoss * toFloat (period - 1) + l) / toFloat period

                        rs =
                            if newAvgLoss == 0 then
                                100

                            else
                                newAvgGain / newAvgLoss

                        rsi =
                            100 - (100 / (1 + rs))
                    in
                    rsiStep newAvgGain newAvgLoss rest (rsi :: acc)

        initialGains =
            List.take period gains

        initialLosses =
            List.take period losses

        firstAvgGain =
            mean initialGains

        firstAvgLoss =
            mean initialLosses

        firstRS =
            if firstAvgLoss == 0 then
                100

            else
                firstAvgGain / firstAvgLoss

        firstRSI =
            100 - (100 / (1 + firstRS))

        remainingPairs =
            List.map2 Tuple.pair (List.drop period gains) (List.drop period losses)
    in
    if List.length closes <= period then
        []

    else
        rsiStep firstAvgGain firstAvgLoss remainingPairs [ firstRSI ]


ema : Int -> List Float -> List (Maybe Float)
ema period values =
    let
        k =
            2.0 / (toFloat period + 1.0)

        initial =
            mean (List.take period values)

        step val ( prev, acc ) =
            case prev of
                Nothing ->
                    ( Just initial, Just initial :: acc )

                Just p ->
                    let
                        newEma =
                            val * k + p * (1.0 - k)
                    in
                    ( Just newEma, Just newEma :: acc )

        rest =
            List.drop period values

        nothings =
            List.repeat (period - 1) Nothing

        ( _, emaValues ) =
            List.foldl step ( Nothing, [] ) rest
    in
    nothings ++ [ Just initial ] ++ List.reverse emaValues


computeMACD : Int -> Int -> Int -> List Float -> ( List (Maybe Float), List (Maybe Float), List Float )
computeMACD fast slow signal closes =
    let
        emaFast =
            ema fast closes

        emaSlow =
            ema slow closes

        macdLine_ =
            List.map2
                (\f s ->
                    case ( f, s ) of
                        ( Just fv, Just sv ) ->
                            Just (fv - sv)

                        _ ->
                            Nothing
                )
                emaFast
                emaSlow

        macdValues =
            List.filterMap identity macdLine_

        signalEma =
            ema signal macdValues

        signalLine_ =
            let
                offset =
                    List.length macdLine_ - List.length macdValues
            in
            List.repeat offset Nothing ++ signalEma

        histogram =
            List.map2
                (\m s ->
                    case ( m, s ) of
                        ( Just mv, Just sv ) ->
                            mv - sv

                        _ ->
                            0
                )
                macdLine_
                signalLine_
    in
    ( macdLine_, signalLine_, histogram )



-- UTILITY FUNCTIONS


filterByTimeRange : TimeRange -> List StockDay -> List StockDay
filterByTimeRange range data =
    let
        n =
            List.length data

        count =
            case range of
                OneMonth ->
                    min n 4

                ThreeMonths ->
                    min n 13

                SixMonths ->
                    min n 26

                OneYear ->
                    n
    in
    List.drop (n - count) data


formatPrice : Float -> String
formatPrice =
    formatFloat 2


formatFloat : Int -> Float -> String
formatFloat decimals value =
    let
        multiplier =
            10.0 ^ toFloat decimals

        rounded =
            toFloat (round (value * multiplier)) / multiplier

        str =
            String.fromFloat rounded

        parts =
            String.split "." str

        intPart =
            Maybe.withDefault "0" (List.head parts)

        decPart =
            Maybe.withDefault "" (List.head (List.drop 1 parts))

        paddedDec =
            String.left decimals (decPart ++ String.repeat decimals "0")
    in
    intPart ++ "." ++ paddedDec


formatVolume : Float -> String
formatVolume vol =
    if vol >= 1000000000 then
        formatFloat 1 (vol / 1000000000) ++ "B"

    else if vol >= 1000000 then
        formatFloat 1 (vol / 1000000) ++ "M"

    else if vol >= 1000 then
        formatFloat 1 (vol / 1000) ++ "K"

    else
        String.fromFloat vol


shortDate : String -> String
shortDate dateStr =
    let
        parts =
            String.split "-" dateStr
    in
    case parts of
        [ _, m, d ] ->
            let
                monthName =
                    case m of
                        "01" ->
                            "Jan"

                        "02" ->
                            "Feb"

                        "03" ->
                            "Mar"

                        "04" ->
                            "Apr"

                        "05" ->
                            "May"

                        "06" ->
                            "Jun"

                        "07" ->
                            "Jul"

                        "08" ->
                            "Aug"

                        "09" ->
                            "Sep"

                        "10" ->
                            "Oct"

                        "11" ->
                            "Nov"

                        "12" ->
                            "Dec"

                        _ ->
                            m
            in
            monthName ++ " " ++ d

        _ ->
            dateStr


niceStep : Float -> Int -> Float
niceStep range targetTicks =
    let
        rough =
            range / toFloat targetTicks

        magnitude =
            10.0 ^ toFloat (floor (logBase 10 rough))

        residual =
            rough / magnitude
    in
    if residual <= 1.5 then
        1 * magnitude

    else if residual <= 3 then
        2 * magnitude

    else if residual <= 7 then
        5 * magnitude

    else
        10 * magnitude


generateRange : Float -> Float -> Float -> List Float
generateRange start end step =
    if start > end + 0.001 then
        []

    else
        start :: generateRange (start + step) end step


abs : Float -> Float
abs x =
    if x < 0 then
        -x

    else
        x
