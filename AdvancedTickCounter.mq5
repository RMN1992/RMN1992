//+------------------------------------------------------------------+
//|                                          AdvancedTickCounter.mq5 |
//|                                  Copyright 2025, Expert Advisor  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Expert Advisor"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Advanced Tick Counter with separate subwindows for Positive, Negative, and Difference"

//--- Indicator properties
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   3

//--- Plot 1: Positive Ticks (Subwindow 1)
#property indicator_label1  "Positive Ticks"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrLimeGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  3

//--- Plot 2: Negative Ticks (Subwindow 1) 
#property indicator_label2  "Negative Ticks"
#property indicator_type2   DRAW_HISTOGRAM
#property indicator_color2  clrCrimson
#property indicator_style2  STYLE_SOLID
#property indicator_width2  3

//--- Plot 3: Tick Difference (Subwindow 1)
#property indicator_label3  "Tick Difference"
#property indicator_type3   DRAW_HISTOGRAM
#property indicator_color3  clrDodgerBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  3

//--- Input parameters
input int InpLookbackBars = 50;           // Lookback Bars for Counting
input bool InpRealtimeUpdate = true;      // Real-time Update
input bool InpShowPositive = true;        // Show Positive Ticks
input bool InpShowNegative = true;        // Show Negative Ticks  
input bool InpShowDifference = true;      // Show Tick Difference
input int InpMinTickThreshold = 0;        // Minimum Tick Threshold
input color InpPositiveColor = clrLimeGreen;  // Positive Ticks Color
input color InpNegativeColor = clrCrimson;    // Negative Ticks Color
input color InpDifferenceColor = clrDodgerBlue; // Difference Color

//--- Indicator buffers
double PositiveTicksBuffer[];
double NegativeTicksBuffer[];
double DifferenceBuffer[];
double PositiveTicksHelper[];
double NegativeTicksHelper[];
double DifferenceHelper[];

//--- Global variables
struct TickData
{
    datetime time;
    double bid;
    double ask;
    double last;
};

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    //--- Validate input parameters
    if(InpLookbackBars <= 0)
    {
        Print("Error: Lookback Bars must be greater than 0");
        return(INIT_PARAMETERS_INCORRECT);
    }
    
    //--- Set indicator buffers
    SetIndexBuffer(0, PositiveTicksBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, NegativeTicksBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, DifferenceBuffer, INDICATOR_DATA);
    SetIndexBuffer(3, PositiveTicksHelper, INDICATOR_CALCULATIONS);
    SetIndexBuffer(4, NegativeTicksHelper, INDICATOR_CALCULATIONS);
    SetIndexBuffer(5, DifferenceHelper, INDICATOR_CALCULATIONS);
    
    //--- Set plot properties
    PlotIndexSetString(0, PLOT_LABEL, "Positive Ticks");
    PlotIndexSetString(1, PLOT_LABEL, "Negative Ticks");
    PlotIndexSetString(2, PLOT_LABEL, "Difference");
    
    //--- Set drawing styles
    PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    
    //--- Set colors from input parameters
    PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpPositiveColor);
    PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpNegativeColor);
    PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpDifferenceColor);
    
    //--- Set line widths
    PlotIndexSetInteger(0, PLOT_LINE_WIDTH, 3);
    PlotIndexSetInteger(1, PLOT_LINE_WIDTH, 3);
    PlotIndexSetInteger(2, PLOT_LINE_WIDTH, 3);
    
    //--- Set arrays as time series
    ArraySetAsSeries(PositiveTicksBuffer, true);
    ArraySetAsSeries(NegativeTicksBuffer, true);
    ArraySetAsSeries(DifferenceBuffer, true);
    ArraySetAsSeries(PositiveTicksHelper, true);
    ArraySetAsSeries(NegativeTicksHelper, true);
    ArraySetAsSeries(DifferenceHelper, true);
    
    //--- Set indicator properties
    IndicatorSetString(INDICATOR_SHORTNAME, "Advanced Tick Counter");
    IndicatorSetInteger(INDICATOR_DIGITS, 0);
    
    //--- Set up real-time updates if enabled
    if(InpRealtimeUpdate)
    {
        EventSetTimer(1); // Update every second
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
    //--- Check for sufficient data
    if(rates_total < InpLookbackBars + 1)
        return(0);
    
    //--- Set arrays as time series
    ArraySetAsSeries(close, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(tick_volume, true);
    
    //--- Determine calculation range
    int start = prev_calculated;
    if(start == 0)
    {
        start = InpLookbackBars;
        //--- Initialize all buffers
        ArrayInitialize(PositiveTicksBuffer, 0.0);
        ArrayInitialize(NegativeTicksBuffer, 0.0);
        ArrayInitialize(DifferenceBuffer, 0.0);
    }
    else
    {
        start = prev_calculated - 1; // Recalculate last bar
    }
    
    //--- Main calculation loop
    for(int i = start; i < rates_total; i++)
    {
        int pos = rates_total - 1 - i;
        
        //--- Initialize counters
        int positiveTicks = 0;
        int negativeTicks = 0;
        int totalTicks = 0;
        
        //--- Count ticks within the lookback period
        for(int j = 0; j < InpLookbackBars && (i - j) >= 1; j++)
        {
            int current_pos = rates_total - 1 - (i - j);
            int prev_pos = current_pos + 1;
            
            if(prev_pos >= rates_total) continue;
            
            double currentPrice = close[current_pos];
            double previousPrice = close[prev_pos];
            
            //--- Determine tick direction
            if(currentPrice > previousPrice)
            {
                positiveTicks++;
                totalTicks++;
            }
            else if(currentPrice < previousPrice)
            {
                negativeTicks++;
                totalTicks++;
            }
            //--- Equal prices are not counted as directional ticks
        }
        
        //--- Apply minimum threshold filter
        if(totalTicks < InpMinTickThreshold)
        {
            positiveTicks = 0;
            negativeTicks = 0;
        }
        
        //--- Set buffer values based on input settings
        if(InpShowPositive)
            PositiveTicksBuffer[pos] = positiveTicks;
        else
            PositiveTicksBuffer[pos] = 0;
        
        if(InpShowNegative)
            NegativeTicksBuffer[pos] = -negativeTicks; // Display as negative for visual separation
        else
            NegativeTicksBuffer[pos] = 0;
        
        if(InpShowDifference)
        {
            int difference = positiveTicks - negativeTicks;
            DifferenceBuffer[pos] = difference;
        }
        else
            DifferenceBuffer[pos] = 0;
    }
    
    return(rates_total);
}

//+------------------------------------------------------------------+
//| Timer function for real-time updates                            |
//+------------------------------------------------------------------+
void OnTimer()
{
    if(InpRealtimeUpdate)
    {
        //--- Trigger recalculation
        int total_bars = Bars(_Symbol, _Period);
        if(total_bars > 0)
        {
            datetime current_time[];
            if(CopyTime(_Symbol, _Period, 0, 1, current_time) > 0)
            {
                ChartRedraw();
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Deinitialization function                                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    //--- Clean up timer
    EventKillTimer();
    
    //--- Clean up reason logging
    string deinit_reason = "";
    switch(reason)
    {
        case REASON_PROGRAM:     deinit_reason = "Expert Advisor terminated"; break;
        case REASON_REMOVE:      deinit_reason = "Indicator removed from chart"; break;
        case REASON_RECOMPILE:   deinit_reason = "Indicator recompiled"; break;
        case REASON_CHARTCHANGE: deinit_reason = "Chart period or symbol changed"; break;
        case REASON_CHARTCLOSE:  deinit_reason = "Chart closed"; break;
        case REASON_PARAMETERS:  deinit_reason = "Input parameters changed"; break;
        case REASON_ACCOUNT:     deinit_reason = "Account changed"; break;
        default:                 deinit_reason = "Unknown reason"; break;
    }
    
    Print("Advanced Tick Counter deinitialized: ", deinit_reason);
}

//+------------------------------------------------------------------+
//| Function to get current tick information                        |
//+------------------------------------------------------------------+
bool GetCurrentTick(MqlTick &tick)
{
    if(!SymbolInfoTick(_Symbol, tick))
    {
        Print("Failed to get current tick for ", _Symbol);
        return false;
    }
    return true;
}

//+------------------------------------------------------------------+
//| Custom function to validate tick data                           |
//+------------------------------------------------------------------+
bool IsValidTick(const MqlTick &tick)
{
    return (tick.bid > 0 && tick.ask > 0 && tick.ask >= tick.bid);
}