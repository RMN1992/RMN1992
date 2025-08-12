//+------------------------------------------------------------------+
//|                                                  TickCounter.mq5 |
//|                                  Copyright 2025, Expert Advisor  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Expert Advisor"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Counts positive and negative ticks with histogram display"

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   3

//--- Plot 1: Positive Ticks
#property indicator_label1  "Positive Ticks"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrLimeGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2: Negative Ticks  
#property indicator_label2  "Negative Ticks"
#property indicator_type2   DRAW_HISTOGRAM
#property indicator_color2  clrRed
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Plot 3: Difference (Positive - Negative)
#property indicator_label3  "Tick Difference"
#property indicator_type3   DRAW_HISTOGRAM
#property indicator_color3  clrDodgerBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  2

//--- Input parameters
input int InpCountingPeriod = 100;    // Counting Period (number of bars)
input bool InpShowPositive = true;    // Show Positive Ticks
input bool InpShowNegative = true;    // Show Negative Ticks
input bool InpShowDifference = true;  // Show Difference

//--- Indicator buffers
double PositiveTicksBuffer[];
double NegativeTicksBuffer[];
double DifferenceBuffer[];

//--- Global variables
double prevPrice = 0.0;
int positiveTicks = 0;
int negativeTicks = 0;
int currentBar = -1;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    //--- Set indicator buffers
    SetIndexBuffer(0, PositiveTicksBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, NegativeTicksBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, DifferenceBuffer, INDICATOR_DATA);
    
    //--- Set buffer properties
    PlotIndexSetString(0, PLOT_LABEL, "Positive Ticks");
    PlotIndexSetString(1, PLOT_LABEL, "Negative Ticks");
    PlotIndexSetString(2, PLOT_LABEL, "Tick Difference");
    
    //--- Set drawing style
    PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    
    //--- Set colors
    PlotIndexSetInteger(0, PLOT_LINE_COLOR, clrLimeGreen);
    PlotIndexSetInteger(1, PLOT_LINE_COLOR, clrRed);
    PlotIndexSetInteger(2, PLOT_LINE_COLOR, clrDodgerBlue);
    
    //--- Set line width
    PlotIndexSetInteger(0, PLOT_LINE_WIDTH, 2);
    PlotIndexSetInteger(1, PLOT_LINE_WIDTH, 2);
    PlotIndexSetInteger(2, PLOT_LINE_WIDTH, 2);
    
    //--- Initialize arrays
    ArraySetAsSeries(PositiveTicksBuffer, true);
    ArraySetAsSeries(NegativeTicksBuffer, true);
    ArraySetAsSeries(DifferenceBuffer, true);
    
    //--- Set indicator name
    IndicatorSetString(INDICATOR_SHORTNAME, "Tick Counter");
    
    //--- Set precision
    IndicatorSetInteger(INDICATOR_DIGITS, 0);
    
    //--- Initialize prevPrice
    if(Bars(_Symbol, _Period) > 0)
    {
        prevPrice = iClose(_Symbol, _Period, 1);
    }
    
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
    //--- Check if we have enough data
    if(rates_total < 2)
        return(0);
        
    //--- Set arrays as series
    ArraySetAsSeries(close, true);
    ArraySetAsSeries(time, true);
    
    //--- Calculate start position
    int start = prev_calculated;
    if(start == 0)
    {
        start = 1;
        //--- Initialize buffers
        ArrayInitialize(PositiveTicksBuffer, 0.0);
        ArrayInitialize(NegativeTicksBuffer, 0.0);
        ArrayInitialize(DifferenceBuffer, 0.0);
    }
    
    //--- Main calculation loop
    for(int i = start; i < rates_total; i++)
    {
        int bar_index = rates_total - 1 - i;
        
        //--- Reset counters for new bar
        positiveTicks = 0;
        negativeTicks = 0;
        
        //--- Count ticks for the specified period
        int count_start = MathMax(0, bar_index - InpCountingPeriod + 1);
        
        for(int j = count_start; j <= bar_index; j++)
        {
            if(j == 0) continue; // Skip first bar as we need previous price
            
            double currentPrice = close[rates_total - 1 - j];
            double previousPrice = close[rates_total - j];
            
            //--- Count positive and negative ticks
            if(currentPrice > previousPrice)
                positiveTicks++;
            else if(currentPrice < previousPrice)
                negativeTicks++;
        }
        
        //--- Set buffer values
        if(InpShowPositive)
            PositiveTicksBuffer[bar_index] = positiveTicks;
        else
            PositiveTicksBuffer[bar_index] = 0;
            
        if(InpShowNegative)
            NegativeTicksBuffer[bar_index] = -negativeTicks; // Negative for display below zero
        else
            NegativeTicksBuffer[bar_index] = 0;
            
        if(InpShowDifference)
        {
            int difference = positiveTicks - negativeTicks;
            DifferenceBuffer[bar_index] = difference;
        }
        else
            DifferenceBuffer[bar_index] = 0;
    }
    
    return(rates_total);
}

//+------------------------------------------------------------------+
//| Timer function (optional - for real-time tick counting)         |
//+------------------------------------------------------------------+
void OnTimer()
{
    //--- Force indicator recalculation
    ChartRedraw();
}

//+------------------------------------------------------------------+
//| Deinitialization function                                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    //--- Clean up
    EventKillTimer();
}