// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Cross-app bases of the Preview cells with a layout property from another app: each report is extended by one reportextension of the
// main app. Tests: codeunit 60703 "XLPX Preview Tests" (tests/al-language/reports/layouts-saveas/ReportExtensionLayoutPreviewOtherApp.al).
// local object: the report definitions are under test.

// No layout declaration.
report 88521 "XLPX B01" { dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88522 "XLPX B02" { dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88523 "XLPX B03" { dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultLayout = RDLC without a layout file.
report 88524 "XLPX B04" { DefaultLayout = RDLC; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88525 "XLPX B05" { DefaultLayout = RDLC; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88526 "XLPX B06" { DefaultLayout = RDLC; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultLayout = Word without a layout file.
report 88527 "XLPX B07" { DefaultLayout = Word; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88528 "XLPX B08" { DefaultLayout = Word; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88529 "XLPX B09" { DefaultLayout = Word; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// Own RDLCLayout.
report 88530 "XLPX B10" { RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88531 "XLPX B11" { RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88532 "XLPX B12" { RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultLayout = RDLC with own RDLCLayout.
report 88533 "XLPX B13" { DefaultLayout = RDLC; RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88534 "XLPX B14" { DefaultLayout = RDLC; RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88535 "XLPX B15" { DefaultLayout = RDLC; RDLCLayout = './xlpvx/b.rdlc'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultLayout = Word with own WordLayout.
report 88536 "XLPX B16" { DefaultLayout = Word; WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88537 "XLPX B17" { DefaultLayout = Word; WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88538 "XLPX B18" { DefaultLayout = Word; WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultLayout = Excel with own ExcelLayout.
report 88539 "XLPX B19" { DefaultLayout = Excel; ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88540 "XLPX B20" { DefaultLayout = Excel; ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88541 "XLPX B21" { DefaultLayout = Excel; ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// DefaultRenderingLayout of kind RDLC.
report 88542 "XLPX F02" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = RDLC; LayoutFile = './xlpvx/b.rdlc'; } } }
report 88543 "XLPX F03" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = RDLC; LayoutFile = './xlpvx/b.rdlc'; } } }
report 88544 "XLPX F04" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = RDLC; LayoutFile = './xlpvx/b.rdlc'; } } }
// DefaultRenderingLayout of kind Word.
report 88545 "XLPX F06" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Word; LayoutFile = './xlpvx/b.docx'; } } }
report 88546 "XLPX F07" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Word; LayoutFile = './xlpvx/b.docx'; } } }
report 88547 "XLPX F08" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Word; LayoutFile = './xlpvx/b.docx'; } } }
// DefaultRenderingLayout of kind Excel.
report 88548 "XLPX F10" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Excel; LayoutFile = './xlpvx/b.xlsx'; } } }
report 88549 "XLPX F11" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Excel; LayoutFile = './xlpvx/b.xlsx'; } } }
report 88550 "XLPX F12" { DefaultRenderingLayout = L; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } rendering { layout(L) { Type = Excel; LayoutFile = './xlpvx/b.xlsx'; } } }
// Own WordLayout without DefaultLayout.
report 88551 "XLPX G02" { WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88552 "XLPX G03" { WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88553 "XLPX G04" { WordLayout = './xlpvx/b.docx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
// Own ExcelLayout without DefaultLayout.
report 88554 "XLPX G06" { ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88555 "XLPX G07" { ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
report 88556 "XLPX G08" { ExcelLayout = './xlpvx/b.xlsx'; dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } } }
