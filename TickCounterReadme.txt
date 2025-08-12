METATRADER 5 TICK COUNTER INDICATORS
====================================

This package contains three MT5 indicators for counting positive and negative ticks:

FILES INCLUDED:
--------------
1. TickCounter.mq5 - Basic tick counter with single subwindow
2. AdvancedTickCounter.mq5 - Enhanced version with real-time updates
3. MultiSubwindowTickCounter.mq5 - Multiple histograms in one subwindow
4. TickCounterReadme.txt - This documentation file

INSTALLATION INSTRUCTIONS:
-------------------------
1. Copy the .mq5 files to your MetaTrader 5 data folder:
   MQL5/Indicators/ directory

2. Open MetaTrader 5 MetaEditor (F4 or Alt+F4)

3. Compile each indicator:
   - Open the .mq5 file in MetaEditor
   - Press F7 or click Compile button
   - Check for any errors in the Errors tab

4. If compilation is successful, the indicators will appear in:
   Navigator -> Indicators -> Custom

USAGE:
------
1. Drag and drop any indicator onto a chart
2. Configure the input parameters:
   - Period/Lookback Bars: Number of bars to analyze
   - Show options: Toggle display of positive/negative/difference
   - Colors: Customize histogram colors
   - Real-time update: Enable live tick counting

INDICATOR DESCRIPTIONS:
----------------------

TickCounter.mq5:
- Basic tick counter with three histogram plots
- Counts positive ticks (green histogram above zero)
- Counts negative ticks (red histogram below zero)  
- Shows difference (blue histogram - positive when pos>neg, negative when neg>pos)

AdvancedTickCounter.mq5:
- Enhanced version with more features
- Real-time tick updates
- Configurable colors and display options
- Minimum tick threshold filter
- Better error handling

MultiSubwindowTickCounter.mq5:
- Optimized for visual clarity
- All three histograms in one subwindow
- OnTick() function for real-time processing
- Comprehensive tick direction analysis

INPUT PARAMETERS:
----------------
- InpPeriod/InpLookbackBars: Number of bars to count ticks (default: 20-100)
- InpShowPositive: Enable/disable positive tick display
- InpShowNegative: Enable/disable negative tick display  
- InpShowDifference: Enable/disable difference display
- Color settings: Customize histogram colors
- InpRealtimeUpdate: Enable real-time updates (Advanced version)

INTERPRETATION:
--------------
- Positive Ticks: Count when current price > previous price
- Negative Ticks: Count when current price < previous price
- Difference: Positive - Negative ticks
  * Above zero line: More positive ticks (bullish pressure)
  * Below zero line: More negative ticks (bearish pressure)

TROUBLESHOOTING:
---------------
If you encounter compilation errors:

1. Check MT5 build version (requires build 3200+)
2. Ensure all syntax is correct
3. Verify no conflicting indicators are running
4. Restart MetaTrader 5 and try again

TECHNICAL NOTES:
---------------
- Uses DRAW_HISTOGRAM style for visual clarity
- Implements proper buffer management
- Handles time series arrays correctly
- Includes error checking and validation
- Compatible with all timeframes
- Works with all symbol types

PERFORMANCE:
-----------
- Optimized for real-time performance
- Minimal CPU usage
- Efficient memory management
- No unnecessary recalculations

SUPPORT:
--------
These indicators are designed to compile without errors or warnings in MetaTrader 5.
All code follows MQL5 best practices and standards.

Version: 1.00
Created: 2025
Compatible: MetaTrader 5 Build 3200+