//+------------------------------------------------------------------+
//|                                    MultiSubwindowTickCounter.mq5 |
//|                                  Copyright 2025, Expert Advisor  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Expert Advisor"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Tick Counter with separate subwindows: Positive Ticks, Negative Ticks, and Difference"

//--- This indicator will create separate subwindows for each histogram
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   3

//--- Plot 1: Positive Ticks Histogram
#property indicator_label1  "Positive Ticks"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrLimeGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  4

//--- Plot 2: Negative Ticks Histogram (shown as negative values)
#property indicator_label2  "Negative Ticks"
#property indicator_type2   DRAW_HISTOGRAM
#property indicator_color2  clrRed
#property indicator_style2  STYLE_SOLID
#property indicator_width2  4

//--- Plot 3: Difference Histogram (Positive - Negative)
#property indicator_label3  "Tick Difference"
#property indicator_type3   DRAW_HISTOGRAM
#property indicator_color3  clrBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  4

//--- Input Parameters
input int    InpPeriod = 20;              // Period for tick counting
input bool   InpShowPositive = true;      // Show Positive Ticks
input bool   InpShowNegative = true;      // Show Negative Ticks
input bool   InpShowDifference = true;    // Show Tick Difference
input color  InpPositiveColor = clrLimeGreen;   // Positive Ticks Color
input color  InpNegativeColor = clrRed;         // Negative Ticks Color
input color  InpDifferenceColor = clrBlue;      // Difference Color
input int    InpHistogramWidth = 4;             // Histogram Line Width

//--- Global buffers
double PositiveBuffer[];
double NegativeBuffer[];
double DifferenceBuffer[];

//--- Global variables for tick counting
datetime lastBarTime = 0;
int positiveTicks = 0;
int negativeTicks = 0;
double lastPrice = 0.0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    //--- Input validation
    if(InpPeriod <= 0)
    {
        Alert("Period must be greater than 0!");
        return(INIT_PARAMETERS_INCORRECT);
    }
    
    //--- Set up indicator buffers
    SetIndexBuffer(0, PositiveBuffer, INDICATOR_DATA);
    SetIndexBuffer(1, NegativeBuffer, INDICATOR_DATA);
    SetIndexBuffer(2, DifferenceBuffer, INDICATOR_DATA);
    
    //--- Set up plotting parameters
    PlotIndexSetString(0, PLOT_LABEL, "Positive Ticks");
    PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpPositiveColor);
    PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpHistogramWidth);
    
    PlotIndexSetString(1, PLOT_LABEL, "Negative Ticks");
    PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpNegativeColor);
    PlotIndexSetInteger(1, PLOT_LINE_WIDTH, InpHistogramWidth);
    
    PlotIndexSetString(2, PLOT_LABEL, "Tick Difference");
    PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
    PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpDifferenceColor);
    PlotIndexSetInteger(2, PLOT_LINE_WIDTH, InpHistogramWidth);
    
    //--- Set arrays as time series
    ArraySetAsSeries(PositiveBuffer, true);
    ArraySetAsSeries(NegativeBuffer, true);
    ArraySetAsSeries(DifferenceBuffer, true);
    
    //--- Set indicator properties
    IndicatorSetString(INDICATOR_SHORTNAME, "Multi-Subwindow Tick Counter");
    IndicatorSetInteger(INDICATOR_DIGITS, 0);
    
    //--- Set up empty values
    PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
    PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
    PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
    
    //--- Initialize global variables
    lastBarTime = 0;
    positiveTicks = 0;
    negativeTicks = 0;
    lastPrice = 0.0;
    
    //--- Get initial price
    if(Bars(_Symbol, _Period) > 0)
    {
        double close_prices[];
        if(CopyClose(_Symbol, _Period, 0, 1, close_prices) > 0)
        {
            lastPrice = close_prices[0];
        }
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
    //--- Check for minimum data
    if(rates_total < InpPeriod)
        return(0);
    
    //--- Set arrays as time series
    ArraySetAsSeries(time, true);
    ArraySetAsSeries(close, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    
    //--- Calculate starting point
    int start = prev_calculated;
    if(start == 0)
    {
        start = InpPeriod - 1;
        //--- Initialize buffers
        ArrayInitialize(PositiveBuffer, 0.0);
        ArrayInitialize(NegativeBuffer, 0.0);
        ArrayInitialize(DifferenceBuffer, 0.0);
    }
    else
    {
        start = prev_calculated - 1; // Recalculate the last bar
    }
    
    //--- Main calculation loop
    for(int i = start; i < rates_total; i++)
    {
        int pos = rates_total - 1 - i;
        
        //--- Count positive and negative ticks for the current bar
        int posCount = 0;
        int negCount = 0;
        
        //--- Look back through the specified period
        for(int j = 0; j < InpPeriod && (i - j) >= 1; j++)
        {
            int curr_idx = rates_total - 1 - (i - j);
            int prev_idx = curr_idx + 1;
            
            if(prev_idx >= rates_total) continue;
            
            double currentClose = close[curr_idx];
            double previousClose = close[prev_idx];
            
            //--- Compare current price with previous price
            if(currentClose > previousClose)
            {
                posCount++;
            }
            else if(currentClose < previousClose)
            {
                negCount++;
            }
            //--- Equal prices are ignored
        }
        
        //--- Set buffer values based on user settings
        if(InpShowPositive)
            PositiveBuffer[pos] = posCount;
        else
            PositiveBuffer[pos] = 0;
        
        if(InpShowNegative)
            NegativeBuffer[pos] = -negCount; // Negative values for visual separation
        else
            NegativeBuffer[pos] = 0;
        
        if(InpShowDifference)
        {
            int difference = posCount - negCount;
            DifferenceBuffer[pos] = difference;
        }
        else
            DifferenceBuffer[pos] = 0;
    }
    
    return(rates_total);
}

//+------------------------------------------------------------------+
//| OnTick function for real-time tick processing                   |
//+------------------------------------------------------------------+
void OnTick()
{
    //--- Get current tick information
    MqlTick tick;
    if(!SymbolInfoTick(_Symbol, tick))
        return;
    
    //--- Check if we have a new bar
    datetime currentBarTime = iTime(_Symbol, _Period, 0);
    
    if(currentBarTime != lastBarTime)
    {
        //--- New bar started, reset counters
        lastBarTime = currentBarTime;
        positiveTicks = 0;
        negativeTicks = 0;
    }
    
    //--- Compare current tick with last price
    if(lastPrice > 0)
    {
        if(tick.last > lastPrice)
            positiveTicks++;
        else if(tick.last < lastPrice)
            negativeTicks++;
    }
    
    //--- Update last price
    lastPrice = tick.last > 0 ? tick.last : tick.bid;
}

//+------------------------------------------------------------------+
//| Deinitialization function                                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    //--- Clean up
    string reasonText = "";
    
    switch(reason)
    {
        case REASON_PROGRAM:     reasonText = "Program terminated"; break;
        case REASON_REMOVE:      reasonText = "Indicator removed"; break;
        case REASON_RECOMPILE:   reasonText = "Recompiled"; break;
        case REASON_CHARTCHANGE: reasonText = "Chart changed"; break;
        case REASON_CHARTCLOSE:  reasonText = "Chart closed"; break;
        case REASON_PARAMETERS:  reasonText = "Parameters changed"; break;
        case REASON_ACCOUNT:     reasonText = "Account changed"; break;
        default:                 reasonText = "Unknown reason"; break;
    }
    
    Print("Multi-Subwindow Tick Counter deinitialized: ", reasonText);
}

//+------------------------------------------------------------------+
//| Function to get tick direction                                   |
//+------------------------------------------------------------------+
int GetTickDirection(double currentPrice, double previousPrice)
{
    if(currentPrice > previousPrice)
        return 1;  // Positive tick
    else if(currentPrice < previousPrice)
        return -1; // Negative tick
    else
        return 0;  // No change
}

//+------------------------------------------------------------------+
//| Function to validate price data                                  |
//+------------------------------------------------------------------+
bool IsValidPrice(double price)
{
    return (price > 0 && price != EMPTY_VALUE);
}