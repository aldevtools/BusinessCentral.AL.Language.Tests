// Cross-app fixture for al-runner issue 10582: one report for each set of extending apps of the chain order cells. The report
// extensions are in the R10582X*ReportExtChainOrder.al files of the other apps; the log is codeunit "RXI Log".

report 98240 "RXI K09" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98241 "RXI K09A" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98242 "RXI K09B" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98243 "RXI K09C" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98244 "RXI K09D" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98245 "RXI K09E" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98246 "RXI K09F" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98247 "RXI K10" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98248 "RXI K12" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98249 "RXI D8" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 98250 "RXI D12" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
