echo calling %1 %2 %0
:: fc /L /N ..\..\wpkg.xml ..\..\compare\%1\%2\wpkg.xml
fc /L /N %~dp0..\..\wpkg.xml %~dp0..\..\compare\%1\%2\wpkg.xml
