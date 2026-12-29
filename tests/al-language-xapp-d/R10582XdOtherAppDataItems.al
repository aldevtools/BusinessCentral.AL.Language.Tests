// Cross-app fixture for al-runner issue 10582: the app with the highest app id of the extending apps. It extends the O reports of
// tests/al-language-xapp-a/R10582XaOtherAppDataItems.al and owns the data items that XApp C (and the main test app) modify.

reportextension 66834 "RXI P1 O1" extends "RXI O1" { dataset { add(Head) { column(P1c; 1) { } } addlast(Head) { dataitem(P1i; Integer) { DataItemTableView = where(Number = const(1)); column(P1n; Number) { } } } } labels { P1l = 'P1'; } trigger OnPreReport() begin T.Add('P1'); end; var T: Codeunit "RXI Log"; }
reportextension 66835 "RXI P1 O2" extends "RXI O2" { dataset { add(Head) { column(P1c; 1) { } } } trigger OnPreReport() begin T.Add('P1'); end; var T: Codeunit "RXI Log"; }
reportextension 66836 "RXI P1 O4" extends "RXI O4" { dataset { add(Head) { column(P1c; 1) { } } } trigger OnPreReport() begin T.Add('P1'); end; var T: Codeunit "RXI Log"; }
reportextension 66837 "RXI P1 O6" extends "RXI O6" { dataset { add(Head) { column(P1c; 1) { } } } trigger OnPreReport() begin T.Add('P1'); end; var T: Codeunit "RXI Log"; }
reportextension 66838 "RXI P1 O8" extends "RXI O8" { dataset { add(Head) { column(P1c; 1) { } } } trigger OnPreReport() begin T.Add('P1'); end; var T: Codeunit "RXI Log"; }

reportextension 66839 "RXI P1 I1" extends "RXI I1" { dataset { addlast(Head) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66840 "RXI P1 I2" extends "RXI I2" { dataset { addfirst(Head) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66841 "RXI P1 I3" extends "RXI I3" { dataset { addbefore(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66842 "RXI P1 I4" extends "RXI I4" { dataset { addafter(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66843 "RXI P1 I5" extends "RXI I5" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66844 "RXI P1 I6" extends "RXI I6" { dataset { addfirst(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
// Sub is nested in the owner's own item.
reportextension 66845 "RXI P1 I7" extends "RXI I7" { dataset { addlast(Head) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } dataitem(Sub; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(S; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Sub.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } } var T: Codeunit "RXI Log"; }
reportextension 66846 "RXI P1 I8" extends "RXI I8" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } dataitem(Sub; Integer) { DataItemTableView = where(Number = const(1)); column(S; Number) { } trigger OnAfterGetRecord() begin T.Add('s'); end; } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66847 "RXI P1 I9" extends "RXI I9" { dataset { addafter(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = const(1)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66848 "RXI P1 I10" extends "RXI I10" { dataset { addlast(Head) { dataitem(Itm; Integer) { DataItemTableView = where(Number = const(1)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66849 "RXI P1 I11" extends "RXI I11"
{
    dataset
    {
        addafter(Line)
        {
            dataitem(Itm; "RXI Doc")
            {
                UseTemporary = true;
                column(N; No) { }
                trigger OnPreDataItem()
                begin
                    T.Add('o<' + Format(Itm.Count()));
                    Itm.DeleteAll();
                    Itm.No := 7;
                    Itm.Insert();
                    Itm.No := 8;
                    Itm.Insert();
                end;

                trigger OnAfterGetRecord()
                begin
                    T.Add('o' + Format(Itm.No));
                end;
            }
        }
    }
    var
        T: Codeunit "RXI Log";
}
reportextension 66850 "RXI P1 I12" extends "RXI I12" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 3)); column(N; Number) { } dataitem(Sub; Integer) { DataItemTableView = where(Number = const(1)); column(S; Number) { } trigger OnAfterGetRecord() begin T.Add('s'); end; } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66851 "RXI P1 I13" extends "RXI I13" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 3)); column(N; Number) { } dataitem(Sub; Integer) { DataItemTableView = where(Number = const(1)); column(S; Number) { } trigger OnAfterGetRecord() begin T.Add('s'); end; } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66852 "RXI P1 I14" extends "RXI I14" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 3)); column(N; Number) { } trigger OnPreDataItem() begin T.Add('o<'); end; trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; trigger OnPostDataItem() begin T.Add('o>'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66853 "RXI P1 I15" extends "RXI I15" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 3)); trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } var T: Codeunit "RXI Log"; }
// Two extensions of one app each add an item. The one that adds ItmA has the higher object id.
reportextension 66854 "RXI P1 I18b" extends "RXI I18" { dataset { addafter(Line) { dataitem(ItmB; Integer) { DataItemTableView = where(Number = const(1)); column(NB; Number) { } trigger OnAfterGetRecord() begin T.Add('oB'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66855 "RXI P1 I18a" extends "RXI I18" { dataset { addlast(Line) { dataitem(ItmA; Integer) { DataItemTableView = where(Number = const(1)); column(NA; Number) { } trigger OnAfterGetRecord() begin T.Add('oA'); end; } } } var T: Codeunit "RXI Log"; }
reportextension 66856 "RXI P1 I20" extends "RXI I20" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = const(1)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o'); end; } } } var T: Codeunit "RXI Log"; }
// Items whose DataItemLinkReference names an ancestor above the parent, one for each place.
reportextension 66857 "RXI P1 I22" extends "RXI I22"
{
    dataset
    {
        addafter(Line) { dataitem(Af; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(AfN; No) { } } }
        addbefore(Line) { dataitem(Be; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(BeN; No) { } } }
        addfirst(Loop) { dataitem(Fi; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(FiN; No) { } } }
        addlast(Loop) { dataitem(La; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(LaN; No) { } } }
        addlast(Line) { dataitem(Un; "RXI Doc") { DataItemLinkReference = Head; DataItemLink = HeadNo = field(No); column(UnN; No) { } } }
    }
}
