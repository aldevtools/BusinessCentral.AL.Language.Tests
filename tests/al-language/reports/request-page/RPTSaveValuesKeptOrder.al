// What a SaveValues report keeps of its data items from one run to the next: the user's filters, the sort key (also one no key of
// the table starts with) and the direction, with and without the request page. It does not keep SetAscending(Field, false), marks
// or MarkedOnly. A report variable takes them at its first use: a later store and a DeleteAll of the Object Options rows change
// nothing. An item whose DataItemTableView sorts keeps that key and takes only the direction and the filters.
// Views: D0 descending, D24 the same with a filter, SP SetAscending, KP primary key, KPD the same descending, KG a secondary key,
// KGD the same descending, KQ a field without a key, KQD descending, KQ24 with a filter, MM marked only, MK marks.
// Fixtures used: the objects of this file, Probe Observer (codeunit 69160).
table 88176 "RPT SVS Order Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

report 88177 "RPT SVS Order Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RPT SVS Order Row")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('view ' + GetView(false) + ' asc ' + Format(Ascending(), 0, 9) + ' mo ' + Format(MarkedOnly(), 0, 9));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('row ' + Format("No.") + ' marked')
                else
                    Log.Add('row ' + Format("No."));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RPT SVS Order Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}

report 88178 "RPT SVS Order Sorted"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RPT SVS Order Row")
        {
            DataItemTableView = sorting(Grp) where("No." = filter(<> 5));
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('view ' + GetView(false) + ' asc ' + Format(Ascending(), 0, 9) + ' mo ' + Format(MarkedOnly(), 0, 9));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('row ' + Format("No.") + ' marked')
                else
                    Log.Add('row ' + Format("No."));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RPT SVS Sorted Item Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}


codeunit 88176 "RPT SVS Order Log"
{
    SingleInstance = true;
    var
        Events: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;
}

codeunit 88181 "RPT SVS Sorted Item Log"
{
    SingleInstance = true;
    var
        Events: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;
}

codeunit 88177 "RPT SVS Kept Order Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Order Log";
        Mode: Option A0,A24,D0,D24,SP,KG,KGD,KQ,KQD,KQ24,MM,MK,Read;
        Step: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore;

    // Stores NewView in the steps of How, then runs a report variable with or without its request page. "Use" is a call of a
    // procedure of that variable, "plain" a stored view with the same filter in the standard order.
    local procedure Cell(NewView: Option A0,A24,D0,D24,SP,KG,KGD,KQ,KQD,KQ24,MM,MK,Read; How: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore; WithPage: Boolean; Expected: Text)
    var
        Rep: Report "RPT SVS Order Plain";
        Plain: Option A0,A24,D0,D24,SP,KG,KGD,KQ,KQD,KQ24,MM,MK,Read;
    begin
        Prepare();
        if (NewView = NewView::D24) or (NewView = NewView::KQ24) then
            Plain := Plain::A24;
        case How of
            How::Fresh:
                Store(NewView);
            How::UseThenStore:
                begin
                    Rep.GetQty();
                    Store(NewView);
                end;
            How::UseThenPlain:
                begin
                    Store(NewView);
                    Rep.GetQty();
                    Store(Plain);
                end;
            How::UseThenDelete:
                begin
                    Store(NewView);
                    Rep.GetQty();
                    DeleteRows();
                end;
            How::PlainUseThenStore:
                begin
                    Store(Plain);
                    Rep.GetQty();
                    Store(NewView);
                end;
        end;
        Commit();
        Mode := Mode::Read;
        Rep.UseRequestPage(WithPage);
        Rep.RunModal();
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    local procedure Prepare()
    var
        Row: Record "RPT SVS Order Row";
    begin
        if Row.IsEmpty() then begin
            Add(1, 2, 3);
            Add(2, 1, 1);
            Add(3, 2, 5);
            Add(4, 1, 2);
            Add(5, 2, 4);
        end;
        DeleteRows();
        Log.Take();
    end;

    local procedure Add(No: Integer; Grp: Integer; Qty: Integer)
    var
        Row: Record "RPT SVS Order Row";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Qty := Qty;
        Row.Insert();
    end;

    local procedure MarkRow(var Row: Record "RPT SVS Order Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Order Plain");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Store(NewView: Option A0,A24,D0,D24,SP,KG,KGD,KQ,KQD,KQ24,MM,MK,Read)
    var
        Row: Record "RPT SVS Order Row";
        Other: Report "RPT SVS Order Plain";
    begin
        Mode := NewView;
        case Mode of
            Mode::A0:
                begin
                    Other.SetTableView(Row);
                end;
            Mode::A24:
                begin
                    Row.SetRange("No.", 2, 4);
                    Other.SetTableView(Row);
                end;
            Mode::D0:
                begin
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::D24:
                begin
                    Row.SetRange("No.", 2, 4);
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::SP:
                begin
                    Row.SetAscending("No.", false);
                    Other.SetTableView(Row);
                end;
            Mode::KG:
                begin
                    Row.SetCurrentKey(Grp);
                    Other.SetTableView(Row);
                end;
            Mode::KGD:
                begin
                    Row.SetCurrentKey(Grp);
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::KQ:
                begin
                    Row.SetCurrentKey(Qty);
                    Other.SetTableView(Row);
                end;
            Mode::KQD:
                begin
                    Row.SetCurrentKey(Qty);
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::KQ24:
                begin
                    Row.SetCurrentKey(Qty);
                    Row.SetRange("No.", 2, 4);
                    Other.SetTableView(Row);
                end;
            Mode::MM:
                begin
                    MarkRow(Row, 2);
                    MarkRow(Row, 4);
                    Row.MarkedOnly(true);
                    Other.SetTableView(Row);
                end;
            Mode::MK:
                begin
                    MarkRow(Row, 2);
                    MarkRow(Row, 4);
                    Other.SetTableView(Row);
                end;
        end;
        Commit();
        Other.UseRequestPage(true);
        Other.RunModal();
        Commit();
        Mode := Mode::Read;
        Log.Take();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVS Order Plain")
    begin
        if Mode = Mode::Read then
            Log.Add('page ' + RP.Row.GetFilter("No."));
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_Fresh_NoPage()
    begin
        Cell(Mode::D0, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_Fresh_Page()
    begin
        Cell(Mode::D0, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::D0, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_PlainUseThenStore_Page()
    begin
        Cell(Mode::D0, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenDelete_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenDelete_Page()
    begin
        Cell(Mode::D0, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenPlain_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenPlain_Page()
    begin
        Cell(Mode::D0, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenStore_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenStore_Page()
    begin
        Cell(Mode::D0, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_Fresh_NoPage()
    begin
        Cell(Mode::D24, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_Fresh_Page()
    begin
        Cell(Mode::D24, Step::Fresh, true, 'page 2..4;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::D24, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_PlainUseThenStore_Page()
    begin
        Cell(Mode::D24, Step::PlainUseThenStore, true, 'page 2..4;view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenDelete_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenDelete_Page()
    begin
        Cell(Mode::D24, Step::UseThenDelete, true, 'page 2..4;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenPlain_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenPlain_Page()
    begin
        Cell(Mode::D24, Step::UseThenPlain, true, 'page 2..4;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenStore_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenStore_Page()
    begin
        Cell(Mode::D24, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_Fresh_NoPage()
    begin
        Cell(Mode::KGD, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_Fresh_Page()
    begin
        Cell(Mode::KGD, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KGD, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_PlainUseThenStore_Page()
    begin
        Cell(Mode::KGD, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenDelete_NoPage()
    begin
        Cell(Mode::KGD, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenDelete_Page()
    begin
        Cell(Mode::KGD, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenPlain_NoPage()
    begin
        Cell(Mode::KGD, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenPlain_Page()
    begin
        Cell(Mode::KGD, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 5;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenStore_NoPage()
    begin
        Cell(Mode::KGD, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KGD_UseThenStore_Page()
    begin
        Cell(Mode::KGD, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_Fresh_NoPage()
    begin
        Cell(Mode::KG, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_Fresh_Page()
    begin
        Cell(Mode::KG, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KG, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_PlainUseThenStore_Page()
    begin
        Cell(Mode::KG, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenDelete_NoPage()
    begin
        Cell(Mode::KG, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenDelete_Page()
    begin
        Cell(Mode::KG, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenPlain_NoPage()
    begin
        Cell(Mode::KG, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenPlain_Page()
    begin
        Cell(Mode::KG, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenStore_NoPage()
    begin
        Cell(Mode::KG, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KG_UseThenStore_Page()
    begin
        Cell(Mode::KG, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_Fresh_NoPage()
    begin
        Cell(Mode::KQ24, Step::Fresh, false, 'view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_Fresh_Page()
    begin
        Cell(Mode::KQ24, Step::Fresh, true, 'page 2..4;view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KQ24, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_PlainUseThenStore_Page()
    begin
        Cell(Mode::KQ24, Step::PlainUseThenStore, true, 'page 2..4;view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenDelete_NoPage()
    begin
        Cell(Mode::KQ24, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenDelete_Page()
    begin
        Cell(Mode::KQ24, Step::UseThenDelete, true, 'page 2..4;view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenPlain_NoPage()
    begin
        Cell(Mode::KQ24, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenPlain_Page()
    begin
        Cell(Mode::KQ24, Step::UseThenPlain, true, 'page 2..4;view VERSION(1) SORTING(Field3) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenStore_NoPage()
    begin
        Cell(Mode::KQ24, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ24_UseThenStore_Page()
    begin
        Cell(Mode::KQ24, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_Fresh_NoPage()
    begin
        Cell(Mode::KQD, Step::Fresh, false, 'view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_Fresh_Page()
    begin
        Cell(Mode::KQD, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KQD, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_PlainUseThenStore_Page()
    begin
        Cell(Mode::KQD, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenDelete_NoPage()
    begin
        Cell(Mode::KQD, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenDelete_Page()
    begin
        Cell(Mode::KQD, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenPlain_NoPage()
    begin
        Cell(Mode::KQD, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenPlain_Page()
    begin
        Cell(Mode::KQD, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field3) ORDER(1) asc false mo false;row 3;row 5;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenStore_NoPage()
    begin
        Cell(Mode::KQD, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQD_UseThenStore_Page()
    begin
        Cell(Mode::KQD, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_Fresh_NoPage()
    begin
        Cell(Mode::KQ, Step::Fresh, false, 'view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_Fresh_Page()
    begin
        Cell(Mode::KQ, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KQ, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_PlainUseThenStore_Page()
    begin
        Cell(Mode::KQ, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenDelete_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenDelete_Page()
    begin
        Cell(Mode::KQ, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenPlain_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenPlain_Page()
    begin
        Cell(Mode::KQ, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field3) asc true mo false;row 2;row 4;row 1;row 5;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenStore_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenStore_Page()
    begin
        Cell(Mode::KQ, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_Fresh_NoPage()
    begin
        Cell(Mode::MK, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_Fresh_Page()
    begin
        Cell(Mode::MK, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::MK, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_PlainUseThenStore_Page()
    begin
        Cell(Mode::MK, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenDelete_NoPage()
    begin
        Cell(Mode::MK, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenDelete_Page()
    begin
        Cell(Mode::MK, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenPlain_NoPage()
    begin
        Cell(Mode::MK, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenPlain_Page()
    begin
        Cell(Mode::MK, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenStore_NoPage()
    begin
        Cell(Mode::MK, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MK_UseThenStore_Page()
    begin
        Cell(Mode::MK, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_Fresh_NoPage()
    begin
        Cell(Mode::MM, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_Fresh_Page()
    begin
        Cell(Mode::MM, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::MM, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_PlainUseThenStore_Page()
    begin
        Cell(Mode::MM, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenDelete_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenDelete_Page()
    begin
        Cell(Mode::MM, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenPlain_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenPlain_Page()
    begin
        Cell(Mode::MM, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenStore_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenStore_Page()
    begin
        Cell(Mode::MM, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    procedure Nothing_NoPage()
    begin
        Cell(Mode::A0, Step::Nothing, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Nothing_Page()
    begin
        Cell(Mode::A0, Step::Nothing, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_Fresh_NoPage()
    begin
        Cell(Mode::SP, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_Fresh_Page()
    begin
        Cell(Mode::SP, Step::Fresh, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::SP, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_PlainUseThenStore_Page()
    begin
        Cell(Mode::SP, Step::PlainUseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenDelete_NoPage()
    begin
        Cell(Mode::SP, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenDelete_Page()
    begin
        Cell(Mode::SP, Step::UseThenDelete, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenPlain_NoPage()
    begin
        Cell(Mode::SP, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenPlain_Page()
    begin
        Cell(Mode::SP, Step::UseThenPlain, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenStore_NoPage()
    begin
        Cell(Mode::SP, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure SP_UseThenStore_Page()
    begin
        Cell(Mode::SP, Step::UseThenStore, true, 'page ;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;
}

codeunit 88178 "RPT SVS Sorted Item Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Sorted Item Log";
        Mode: Option A0,A24,D0,D24,KP,KPD,KQ,MM,Read;
        Step: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore;

    // Stores NewView in the steps of How, then runs a report variable with or without its request page. "Use" is a call of a
    // procedure of that variable, "plain" a stored view with the same filter in the standard order.
    local procedure Cell(NewView: Option A0,A24,D0,D24,KP,KPD,KQ,MM,Read; How: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore; WithPage: Boolean; Expected: Text)
    var
        Rep: Report "RPT SVS Order Sorted";
        Plain: Option A0,A24,D0,D24,KP,KPD,KQ,MM,Read;
    begin
        Prepare();
        if (NewView = NewView::D24) or (NewView = NewView::A24) then
            Plain := Plain::A24;
        case How of
            How::Fresh:
                Store(NewView);
            How::UseThenStore:
                begin
                    Rep.GetQty();
                    Store(NewView);
                end;
            How::UseThenPlain:
                begin
                    Store(NewView);
                    Rep.GetQty();
                    Store(Plain);
                end;
            How::UseThenDelete:
                begin
                    Store(NewView);
                    Rep.GetQty();
                    DeleteRows();
                end;
            How::PlainUseThenStore:
                begin
                    Store(Plain);
                    Rep.GetQty();
                    Store(NewView);
                end;
        end;
        Commit();
        Mode := Mode::Read;
        Rep.UseRequestPage(WithPage);
        Rep.RunModal();
        Obs.Observe('log', Log.Take());
        Obs.Expect('log', Expected);
        Obs.Verify();
    end;

    local procedure Prepare()
    var
        Row: Record "RPT SVS Order Row";
    begin
        if Row.IsEmpty() then begin
            Add(1, 2, 3);
            Add(2, 1, 1);
            Add(3, 2, 5);
            Add(4, 1, 2);
            Add(5, 2, 4);
        end;
        DeleteRows();
        Log.Take();
    end;

    local procedure Add(No: Integer; Grp: Integer; Qty: Integer)
    var
        Row: Record "RPT SVS Order Row";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Qty := Qty;
        Row.Insert();
    end;

    local procedure MarkRow(var Row: Record "RPT SVS Order Row"; No: Integer)
    begin
        Row.Get(No);
        Row.Mark(true);
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Order Sorted");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Store(NewView: Option A0,A24,D0,D24,KP,KPD,KQ,MM,Read)
    var
        Row: Record "RPT SVS Order Row";
        Other: Report "RPT SVS Order Sorted";
    begin
        Mode := NewView;
        case Mode of
            Mode::A0:
                begin
                    Other.SetTableView(Row);
                end;
            Mode::A24:
                begin
                    Row.SetRange("No.", 2, 4);
                    Other.SetTableView(Row);
                end;
            Mode::D0:
                begin
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::D24:
                begin
                    Row.SetRange("No.", 2, 4);
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::KP:
                begin
                    Row.SetCurrentKey("No.");
                    Other.SetTableView(Row);
                end;
            Mode::KPD:
                begin
                    Row.SetCurrentKey("No.");
                    Row.Ascending(false);
                    Other.SetTableView(Row);
                end;
            Mode::KQ:
                begin
                    Row.SetCurrentKey(Qty);
                    Other.SetTableView(Row);
                end;
            Mode::MM:
                begin
                    MarkRow(Row, 2);
                    MarkRow(Row, 4);
                    Row.MarkedOnly(true);
                    Other.SetTableView(Row);
                end;
        end;
        Commit();
        Other.UseRequestPage(true);
        Other.RunModal();
        Commit();
        Mode := Mode::Read;
        Log.Take();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVS Order Sorted")
    begin
        if Mode = Mode::Read then
            Log.Add('page ' + RP.Row.GetFilter("No."));
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_Fresh_NoPage()
    begin
        Cell(Mode::A24, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_Fresh_Page()
    begin
        Cell(Mode::A24, Step::Fresh, true, 'page 2..4;view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::A24, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_PlainUseThenStore_Page()
    begin
        Cell(Mode::A24, Step::PlainUseThenStore, true, 'page 2..4;view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenDelete_NoPage()
    begin
        Cell(Mode::A24, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenDelete_Page()
    begin
        Cell(Mode::A24, Step::UseThenDelete, true, 'page 2..4;view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenPlain_NoPage()
    begin
        Cell(Mode::A24, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenPlain_Page()
    begin
        Cell(Mode::A24, Step::UseThenPlain, true, 'page 2..4;view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenStore_NoPage()
    begin
        Cell(Mode::A24, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure A24_UseThenStore_Page()
    begin
        Cell(Mode::A24, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_Fresh_NoPage()
    begin
        Cell(Mode::D0, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_Fresh_Page()
    begin
        Cell(Mode::D0, Step::Fresh, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::D0, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_PlainUseThenStore_Page()
    begin
        Cell(Mode::D0, Step::PlainUseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenDelete_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenDelete_Page()
    begin
        Cell(Mode::D0, Step::UseThenDelete, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenPlain_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenPlain_Page()
    begin
        Cell(Mode::D0, Step::UseThenPlain, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenStore_NoPage()
    begin
        Cell(Mode::D0, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D0_UseThenStore_Page()
    begin
        Cell(Mode::D0, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_Fresh_NoPage()
    begin
        Cell(Mode::D24, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_Fresh_Page()
    begin
        Cell(Mode::D24, Step::Fresh, true, 'page 2..4;view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::D24, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_PlainUseThenStore_Page()
    begin
        Cell(Mode::D24, Step::PlainUseThenStore, true, 'page 2..4;view VERSION(1) SORTING(Field2) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 4;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenDelete_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenDelete_Page()
    begin
        Cell(Mode::D24, Step::UseThenDelete, true, 'page 2..4;view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenPlain_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenPlain_Page()
    begin
        Cell(Mode::D24, Step::UseThenPlain, true, 'page 2..4;view VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 3;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenStore_NoPage()
    begin
        Cell(Mode::D24, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure D24_UseThenStore_Page()
    begin
        Cell(Mode::D24, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_Fresh_NoPage()
    begin
        Cell(Mode::KPD, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_Fresh_Page()
    begin
        Cell(Mode::KPD, Step::Fresh, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KPD, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_PlainUseThenStore_Page()
    begin
        Cell(Mode::KPD, Step::PlainUseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenDelete_NoPage()
    begin
        Cell(Mode::KPD, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenDelete_Page()
    begin
        Cell(Mode::KPD, Step::UseThenDelete, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenPlain_NoPage()
    begin
        Cell(Mode::KPD, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenPlain_Page()
    begin
        Cell(Mode::KPD, Step::UseThenPlain, true, 'page <>5;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenStore_NoPage()
    begin
        Cell(Mode::KPD, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KPD_UseThenStore_Page()
    begin
        Cell(Mode::KPD, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_Fresh_NoPage()
    begin
        Cell(Mode::KP, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_Fresh_Page()
    begin
        Cell(Mode::KP, Step::Fresh, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KP, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_PlainUseThenStore_Page()
    begin
        Cell(Mode::KP, Step::PlainUseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenDelete_NoPage()
    begin
        Cell(Mode::KP, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenDelete_Page()
    begin
        Cell(Mode::KP, Step::UseThenDelete, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenPlain_NoPage()
    begin
        Cell(Mode::KP, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenPlain_Page()
    begin
        Cell(Mode::KP, Step::UseThenPlain, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenStore_NoPage()
    begin
        Cell(Mode::KP, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KP_UseThenStore_Page()
    begin
        Cell(Mode::KP, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_Fresh_NoPage()
    begin
        Cell(Mode::KQ, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_Fresh_Page()
    begin
        Cell(Mode::KQ, Step::Fresh, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::KQ, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_PlainUseThenStore_Page()
    begin
        Cell(Mode::KQ, Step::PlainUseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenDelete_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenDelete_Page()
    begin
        Cell(Mode::KQ, Step::UseThenDelete, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenPlain_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenPlain_Page()
    begin
        Cell(Mode::KQ, Step::UseThenPlain, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenStore_NoPage()
    begin
        Cell(Mode::KQ, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure KQ_UseThenStore_Page()
    begin
        Cell(Mode::KQ, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_Fresh_NoPage()
    begin
        Cell(Mode::MM, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_Fresh_Page()
    begin
        Cell(Mode::MM, Step::Fresh, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::MM, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_PlainUseThenStore_Page()
    begin
        Cell(Mode::MM, Step::PlainUseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenDelete_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenDelete_Page()
    begin
        Cell(Mode::MM, Step::UseThenDelete, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenPlain_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenPlain_Page()
    begin
        Cell(Mode::MM, Step::UseThenPlain, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenStore_NoPage()
    begin
        Cell(Mode::MM, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure MM_UseThenStore_Page()
    begin
        Cell(Mode::MM, Step::UseThenStore, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    procedure Nothing_NoPage()
    begin
        Cell(Mode::A0, Step::Nothing, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure Nothing_Page()
    begin
        Cell(Mode::A0, Step::Nothing, true, 'page <>5;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;
}
