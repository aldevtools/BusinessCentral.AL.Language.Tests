// What a SaveValues report keeps of a sort order the user sets on the request page: the same as of one from SetTableView
// (RPTSaveValuesKeptOrder.al). HD descending, HK a secondary key, HD24 descending with a filter.
// Its own reports and logs: one SingleInstance log per test codeunit. Fixtures used: the table of RPTSaveValuesKeptOrder.al,
// Probe Observer (codeunit 69160).

report 88179 "RPT SVS Page Plain"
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
        Log: Codeunit "RPT SVS Page Order Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}

report 88180 "RPT SVS Page Sorted"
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
        Log: Codeunit "RPT SVS Page Item Log";
        Qty: Integer;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}


codeunit 88182 "RPT SVS Page Order Log"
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

codeunit 88183 "RPT SVS Page Item Log"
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

codeunit 88179 "RPT SVS Page Order Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Page Order Log";
        Mode: Option A0,A24,HD,HK,HD24,Read;
        Step: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore;

    // Stores NewView in the steps of How, then runs a report variable with or without its request page. "Use" is a call of a
    // procedure of that variable, "plain" a stored view with the same filter in the standard order.
    local procedure Cell(NewView: Option A0,A24,HD,HK,HD24,Read; How: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore; WithPage: Boolean; Expected: Text)
    var
        Rep: Report "RPT SVS Page Plain";
        Plain: Option A0,A24,HD,HK,HD24,Read;
    begin
        Prepare();
        if NewView = NewView::HD24 then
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

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Page Plain");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Store(NewView: Option A0,A24,HD,HK,HD24,Read)
    var
        Row: Record "RPT SVS Order Row";
        Other: Report "RPT SVS Page Plain";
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
        end;
        Commit();
        Other.UseRequestPage(true);
        Other.RunModal();
        Commit();
        Mode := Mode::Read;
        Log.Take();
    end;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "RPT SVS Page Plain")
    begin
        case Mode of
            Mode::HD:
                RP.Row.Ascending(false);
            Mode::HK:
                RP.Row.SetCurrentKey(Grp);
            Mode::HD24:
                begin
                    RP.Row.SetFilter("No.", '2..4');
                    RP.Row.Ascending(false);
                end;
            Mode::Read:
                Log.Add('page ' + RP.Row.GetFilter("No.") + ' asc ' + Format(RP.Row.Ascending(), 0, 9) + ' key ' + RP.Row.CurrentKey());
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_Fresh_NoPage()
    begin
        Cell(Mode::HD24, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_Fresh_Page()
    begin
        Cell(Mode::HD24, Step::Fresh, true, 'page 2..4 asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::HD24, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_PlainUseThenStore_Page()
    begin
        Cell(Mode::HD24, Step::PlainUseThenStore, true, 'page 2..4 asc true key No.;view VERSION(1) SORTING(Field1) WHERE(Field1=1(2..4)) asc true mo false;row 2;row 3;row 4;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenDelete_NoPage()
    begin
        Cell(Mode::HD24, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenDelete_Page()
    begin
        Cell(Mode::HD24, Step::UseThenDelete, true, 'page 2..4 asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenPlain_NoPage()
    begin
        Cell(Mode::HD24, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenPlain_Page()
    begin
        Cell(Mode::HD24, Step::UseThenPlain, true, 'page 2..4 asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) WHERE(Field1=1(2..4)) asc false mo false;row 4;row 3;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenStore_NoPage()
    begin
        Cell(Mode::HD24, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD24_UseThenStore_Page()
    begin
        Cell(Mode::HD24, Step::UseThenStore, true, 'page  asc true key No.;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_Fresh_NoPage()
    begin
        Cell(Mode::HD, Step::Fresh, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_Fresh_Page()
    begin
        Cell(Mode::HD, Step::Fresh, true, 'page  asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::HD, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_PlainUseThenStore_Page()
    begin
        Cell(Mode::HD, Step::PlainUseThenStore, true, 'page  asc true key No.;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenDelete_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenDelete_Page()
    begin
        Cell(Mode::HD, Step::UseThenDelete, true, 'page  asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenPlain_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenPlain_Page()
    begin
        Cell(Mode::HD, Step::UseThenPlain, true, 'page  asc false key No.;view VERSION(1) SORTING(Field1) ORDER(1) asc false mo false;row 5;row 4;row 3;row 2;row 1;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenStore_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenStore_Page()
    begin
        Cell(Mode::HD, Step::UseThenStore, true, 'page  asc true key No.;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_Fresh_NoPage()
    begin
        Cell(Mode::HK, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_Fresh_Page()
    begin
        Cell(Mode::HK, Step::Fresh, true, 'page  asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::HK, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_PlainUseThenStore_Page()
    begin
        Cell(Mode::HK, Step::PlainUseThenStore, true, 'page  asc true key No.;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenDelete_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenDelete_Page()
    begin
        Cell(Mode::HK, Step::UseThenDelete, true, 'page  asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenPlain_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenPlain_Page()
    begin
        Cell(Mode::HK, Step::UseThenPlain, true, 'page  asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenStore_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenStore_Page()
    begin
        Cell(Mode::HK, Step::UseThenStore, true, 'page  asc true key No.;view VERSION(1) SORTING(Field1) asc true mo false;row 1;row 2;row 3;row 4;row 5;');
    end;
}

codeunit 88180 "RPT SVS Page Order Item Tests"
{
    // local object: each test commits its store, so that the next run reads it.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Page Item Log";
        Mode: Option A0,HD,HK,Read;
        Step: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore;

    // Stores NewView in the steps of How, then runs a report variable with or without its request page. "Use" is a call of a
    // procedure of that variable, "plain" a stored view with the same filter in the standard order.
    local procedure Cell(NewView: Option A0,HD,HK,Read; How: Option Nothing,Fresh,UseThenStore,UseThenPlain,UseThenDelete,PlainUseThenStore; WithPage: Boolean; Expected: Text)
    var
        Rep: Report "RPT SVS Page Sorted";
        Plain: Option A0,HD,HK,Read;
    begin
        Prepare();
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

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RPT SVS Page Sorted");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Store(NewView: Option A0,HD,HK,Read)
    var
        Row: Record "RPT SVS Order Row";
        Other: Report "RPT SVS Page Sorted";
    begin
        Mode := NewView;
        case Mode of
            Mode::A0:
                begin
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
    procedure Handler(var RP: TestRequestPage "RPT SVS Page Sorted")
    begin
        case Mode of
            Mode::HD:
                RP.Row.Ascending(false);
            Mode::HK:
                RP.Row.SetCurrentKey(Grp);
            Mode::Read:
                Log.Add('page ' + RP.Row.GetFilter("No.") + ' asc ' + Format(RP.Row.Ascending(), 0, 9) + ' key ' + RP.Row.CurrentKey());
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_Fresh_NoPage()
    begin
        Cell(Mode::HD, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_Fresh_Page()
    begin
        Cell(Mode::HD, Step::Fresh, true, 'page <>5 asc false key Grp;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::HD, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_PlainUseThenStore_Page()
    begin
        Cell(Mode::HD, Step::PlainUseThenStore, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenDelete_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenDelete_Page()
    begin
        Cell(Mode::HD, Step::UseThenDelete, true, 'page <>5 asc false key Grp;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenPlain_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenPlain_Page()
    begin
        Cell(Mode::HD, Step::UseThenPlain, true, 'page <>5 asc false key Grp;view VERSION(1) SORTING(Field2) ORDER(1) asc false mo false;row 3;row 1;row 4;row 2;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenStore_NoPage()
    begin
        Cell(Mode::HD, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HD_UseThenStore_Page()
    begin
        Cell(Mode::HD, Step::UseThenStore, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_Fresh_NoPage()
    begin
        Cell(Mode::HK, Step::Fresh, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_Fresh_Page()
    begin
        Cell(Mode::HK, Step::Fresh, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_PlainUseThenStore_NoPage()
    begin
        Cell(Mode::HK, Step::PlainUseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_PlainUseThenStore_Page()
    begin
        Cell(Mode::HK, Step::PlainUseThenStore, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenDelete_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenDelete, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenDelete_Page()
    begin
        Cell(Mode::HK, Step::UseThenDelete, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenPlain_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenPlain, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenPlain_Page()
    begin
        Cell(Mode::HK, Step::UseThenPlain, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenStore_NoPage()
    begin
        Cell(Mode::HK, Step::UseThenStore, false, 'view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure HK_UseThenStore_Page()
    begin
        Cell(Mode::HK, Step::UseThenStore, true, 'page <>5 asc true key Grp;view VERSION(1) SORTING(Field2) asc true mo false;row 2;row 4;row 1;row 3;');
    end;
}
