// Cross-app fixture for the probe of al-runner issue 10582: data items and triggers that report extensions from other apps add to
// the reports below. O reports: the order of the extensions (the apps D, C, R, L, Q and D2 are XApp Z, C, R, L, Q and D, in the
// order of their app ids; C depends on D2, L on R, Z on C and L). I reports: a data item that one extension adds (the owner) and
// another modifies (the consumer). Each report names the apps that extend it in the test that runs it.
// Tests: tests/al-language/reports/extensions/OtherAppExtensionDataItems.al.

table 66802 "RXI Doc"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; HeadNo; Integer) { }
        field(3; Data; Blob) { }
    }
    keys { key(PK; No, HeadNo) { } }
}

codeunit 66814 "RXI Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// Order cells: one report for each set of extending apps.
report 66802 "RXI O1" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66803 "RXI O2" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66804 "RXI O3" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66805 "RXI O4" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66806 "RXI O5" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66807 "RXI O6" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66808 "RXI O7" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66809 "RXI O8" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 66810 "RXI O9" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }

// Item cells: Head (1..2) holds Line.
report 66811 "RXI I1" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66812 "RXI I2" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66813 "RXI I3" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66814 "RXI I4" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66815 "RXI I5" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66816 "RXI I6" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66817 "RXI I7" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66818 "RXI I8" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66819 "RXI I9" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66820 "RXI I10" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66821 "RXI I11" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66822 "RXI I12" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66823 "RXI I13" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66824 "RXI I14" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66825 "RXI I15" { ProcessingOnly = true; dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); trigger OnAfterGetRecord() begin T.Add('L'); end; } } } var T: Codeunit "RXI Log"; }
report 66826 "RXI I16" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66827 "RXI I17" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66828 "RXI I18" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66829 "RXI I19" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 66830 "RXI I20" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }

// The data item an extension adds names an ancestor above its parent.
report 66831 "RXI I22" { dataset { dataitem(Head; "RXI Doc") { DataItemTableView = where(HeadNo = const(0)); column(H; No) { } dataitem(Loop; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(P; Number) { } dataitem(Line; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(L; No) { } } } } } }

// I16: the app of the report is the owner. I17: the owner and the consumer are both in this app.
reportextension 66802 "RXI X I16" extends "RXI I16" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66803 "RXI X I17 Owner" extends "RXI I17" { dataset { addafter(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66804 "RXI X I17 Consumer" extends "RXI I17" { dataset { add(Itm) { column(C; Itm.Number * 10) { } } modify(Itm) { trigger OnBeforeAfterGetRecord() begin T.Add('c' + Format(Itm.Number)); end; trigger OnAfterAfterGetRecord() begin T.Add('d' + Format(Itm.Number)); end; } } var T: Codeunit "RXI Log"; }
