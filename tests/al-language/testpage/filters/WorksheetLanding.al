// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 79771-79775, 85263 and 85264 (WLD Info, WLD Line, WLD Info FactBox, WLD WS Temp, WLD WS Temp Min,
//   WLD WS Temp Find, WLD WS Db, WLD Log, WLD Tests)
// Probe: from al-runner issue 8230 (a search Worksheet whose test filters a Boolean or Enum field with a text that starts with '='). Corpus
//   WorksheetOpenEditTemp.al and WorksheetEnumEqFilter.al measured that BC sets no filter and raises nothing. They always called First() or GoToKey()
//   next, on pages without a record-read trigger. This file measures where the page stands right after the dropped call and which record-read
//   triggers run: after the call, after reading a control, after Next() and after First().
// Pages: four Worksheets over the table WLD Line (rows 1 Quote No R1, 2 Order No R2, 3 Invoice Yes R3, 4 Order Yes R4), each with a FactBox part
//   on ANOTHER database table (WLD Info), linked from the non-key host field Name (SubPageLink Code = field(Name)):
//   - WLD WS Temp: temporary source, host triggers OnFindRecord, OnNextRecord, OnAfterGetRecord, OnAfterGetCurrRecord, OnModifyRecord (all log);
//   - WLD WS Temp Min: temporary source, host triggers OnAfterGetRecord and OnAfterGetCurrRecord only;
//   - WLD WS Temp Find: temporary source, host triggers OnFindRecord and OnNextRecord only;
//   - WLD WS Db: database source, the triggers of WLD WS Temp.
//   The FactBox logs OnAfterGetRecord and OnAfterGetCurrRecord. Every trigger appends to the log codeunit WLD Log; the test reads and clears it.
// Cells per page and open mode (Edit, View): a drop on Boolean IsHist ('=0') from row 3 and from row 1; a drop on the Enum DocType ('=Order') from
//   row 3; controls: no filter call, SetFilter with an empty text, and a real filter ('<>Order'); a changed Name (SetValue) followed by a drop, by
//   an empty text and by a real filter. After each call without a changed Name: GetFilter, the current Id, the log, then Next() and First() with their
//   logs. The changed-Name (SetValue) cells read no GetFilter and call neither Next() nor First(): they read the Name and the log, then the Name
//   after GoToKey(3) and the log.
// local object: the page shapes (Worksheet, source table temporary or not, FactBox on another table, record-read triggers) are what the tests check.
// What BC did: see the assertions (measured on a local BC sandbox; every assertion passed on each version below).
// BC versions: 27.5, 28.5, 29.0

table 79771 "WLD Info"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[30]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 79772 "WLD Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "Service Document Type") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "Service Document Type"; NewHist: Boolean)
    var
        Info: Record "WLD Info";
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.DocType := NewType;
        Rec.IsHist := NewHist;
        Rec.Name := 'R' + Format(NewId);
        Rec.Insert();
        Info.Init();
        Info.Code := Rec.Name;
        Info.Descr := 'I' + Format(NewId);
        Info.Insert();
    end;

    procedure FourRows()
    var
        Info: Record "WLD Info";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Info.DeleteAll();
        AddRow(1, "Service Document Type"::Quote, false);
        AddRow(2, "Service Document Type"::"Order", false);
        AddRow(3, "Service Document Type"::Invoice, true);
        AddRow(4, "Service Document Type"::"Order", true);
    end;
}

page 79771 "WLD Info FactBox"
{
    PageType = CardPart;
    SourceTable = "WLD Info";
    Caption = 'WLD Info FactBox';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 79772 "WLD WS Temp"
{
    PageType = Worksheet;
    SourceTable = "WLD Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLD WS Temp';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLD Info FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLD Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

page 79773 "WLD WS Temp Min"
{
    PageType = Worksheet;
    SourceTable = "WLD Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLD WS Temp Min';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLD Info FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 79774 "WLD WS Temp Find"
{
    PageType = Worksheet;
    SourceTable = "WLD Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLD WS Temp Find';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLD Info FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLD Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;
}

page 79775 "WLD WS Db"
{
    PageType = Worksheet;
    SourceTable = "WLD Line";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLD WS Db';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLD Info FactBox")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLD Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "WLD Log";
    begin
        Log.Add('H.Mod:' + Format(Rec.Id));
        exit(true);
    end;
}

codeunit 85263 "WLD Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        if Result = '' then
            exit('-');
        exit(Result);
    end;
}

codeunit 85264 "WLD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLD Log";

    local procedure Initialize()
    var
        Line: Record "WLD Line";
        Info: Record "WLD Info";
    begin
        Line.DeleteAll();
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure OpenT(var P: TestPage "WLD WS Temp"; Mode: Text)
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
    end;

    // The state after a filter call: filter text, current Id, the log since the call; then Next() and First() with their logs.
    local procedure StateT(var P: TestPage "WLD WS Temp"; var O: Codeunit "Probe Observer"; Pfx: Text)
    begin
        O.Observe(Pfx + 'filter', P.Filter.GetFilter(IsHist) + '|' + P.Filter.GetFilter(DocType));
        O.Observe(Pfx + 'id', P.IdCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
    end;

    // Cells that move to row 3 or row 1 first, then act.
    local procedure CellT(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp";
        Pfx: Text;
    begin
        Pfx := Mode + '.' + Cell + '.';
        OpenT(P, Mode);
        case Cell of
            'row3_drop_bool':
                begin
                    O.Observe(Pfx + 'goto', Format(P.GoToKey(3)));
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateT(P, O, Pfx);
                end;
            'row1_drop_bool':
                begin
                    O.Observe(Pfx + 'first0', Format(P.First()) + ':' + P.IdCtl.Value());
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateT(P, O, Pfx);
                end;
            'row3_drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '=Order');
                    StateT(P, O, Pfx);
                end;
            'row3_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    StateT(P, O, Pfx);
                end;
            'row3_empty_text':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '');
                    StateT(P, O, Pfx);
                end;
            'row3_real_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '<>Order');
                    StateT(P, O, Pfx);
                end;
            'row3_real_bool_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, 'Yes');
                    StateT(P, O, Pfx);
                end;
        end;
        P.Close();
    end;

    // A changed Name on row 3 (SetValue), then the filter call; the changed value is read after the call and after GoToKey(3).
    local procedure EditT(Mode: Text; Call: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp";
        Pfx: Text;
    begin
        Pfx := Mode + '.edit_' + Call + '.';
        OpenT(P, Mode);
        P.GoToKey(3);
        Log.Take();
        P.NameCtl.SetValue('X3');
        O.Observe(Pfx + 'setlog', Log.Take());
        case Call of
            'drop':
                P.Filter.SetFilter(IsHist, '=0');
            'empty':
                P.Filter.SetFilter(IsHist, '');
            'real':
                P.Filter.SetFilter(DocType, '<>Order');
            'nocall':
                ;
        end;
        O.Observe(Pfx + 'name_after_call', P.NameCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'goto3', Format(P.GoToKey(3)) + ':' + P.NameCtl.Value());
        O.Observe(Pfx + 'gotolog', Log.Take());
        P.Close();
    end;

    local procedure OpenM(var P: TestPage "WLD WS Temp Min"; Mode: Text)
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
    end;

    // The state after a filter call: filter text, current Id, the log since the call; then Next() and First() with their logs.
    local procedure StateM(var P: TestPage "WLD WS Temp Min"; var O: Codeunit "Probe Observer"; Pfx: Text)
    begin
        O.Observe(Pfx + 'filter', P.Filter.GetFilter(IsHist) + '|' + P.Filter.GetFilter(DocType));
        O.Observe(Pfx + 'id', P.IdCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
    end;

    // Cells that move to row 3 or row 1 first, then act.
    local procedure CellM(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp Min";
        Pfx: Text;
    begin
        Pfx := Mode + '.' + Cell + '.';
        OpenM(P, Mode);
        case Cell of
            'row3_drop_bool':
                begin
                    O.Observe(Pfx + 'goto', Format(P.GoToKey(3)));
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateM(P, O, Pfx);
                end;
            'row1_drop_bool':
                begin
                    O.Observe(Pfx + 'first0', Format(P.First()) + ':' + P.IdCtl.Value());
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateM(P, O, Pfx);
                end;
            'row3_drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '=Order');
                    StateM(P, O, Pfx);
                end;
            'row3_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    StateM(P, O, Pfx);
                end;
            'row3_empty_text':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '');
                    StateM(P, O, Pfx);
                end;
            'row3_real_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '<>Order');
                    StateM(P, O, Pfx);
                end;
            'row3_real_bool_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, 'Yes');
                    StateM(P, O, Pfx);
                end;
        end;
        P.Close();
    end;

    // A changed Name on row 3 (SetValue), then the filter call; the changed value is read after the call and after GoToKey(3).
    local procedure EditM(Mode: Text; Call: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp Min";
        Pfx: Text;
    begin
        Pfx := Mode + '.edit_' + Call + '.';
        OpenM(P, Mode);
        P.GoToKey(3);
        Log.Take();
        P.NameCtl.SetValue('X3');
        O.Observe(Pfx + 'setlog', Log.Take());
        case Call of
            'drop':
                P.Filter.SetFilter(IsHist, '=0');
            'empty':
                P.Filter.SetFilter(IsHist, '');
            'real':
                P.Filter.SetFilter(DocType, '<>Order');
            'nocall':
                ;
        end;
        O.Observe(Pfx + 'name_after_call', P.NameCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'goto3', Format(P.GoToKey(3)) + ':' + P.NameCtl.Value());
        O.Observe(Pfx + 'gotolog', Log.Take());
        P.Close();
    end;

    local procedure OpenF(var P: TestPage "WLD WS Temp Find"; Mode: Text)
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
    end;

    // The state after a filter call: filter text, current Id, the log since the call; then Next() and First() with their logs.
    local procedure StateF(var P: TestPage "WLD WS Temp Find"; var O: Codeunit "Probe Observer"; Pfx: Text)
    begin
        O.Observe(Pfx + 'filter', P.Filter.GetFilter(IsHist) + '|' + P.Filter.GetFilter(DocType));
        O.Observe(Pfx + 'id', P.IdCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
    end;

    // Cells that move to row 3 or row 1 first, then act.
    local procedure CellF(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp Find";
        Pfx: Text;
    begin
        Pfx := Mode + '.' + Cell + '.';
        OpenF(P, Mode);
        case Cell of
            'row3_drop_bool':
                begin
                    O.Observe(Pfx + 'goto', Format(P.GoToKey(3)));
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateF(P, O, Pfx);
                end;
            'row1_drop_bool':
                begin
                    O.Observe(Pfx + 'first0', Format(P.First()) + ':' + P.IdCtl.Value());
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateF(P, O, Pfx);
                end;
            'row3_drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '=Order');
                    StateF(P, O, Pfx);
                end;
            'row3_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    StateF(P, O, Pfx);
                end;
            'row3_empty_text':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '');
                    StateF(P, O, Pfx);
                end;
            'row3_real_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '<>Order');
                    StateF(P, O, Pfx);
                end;
            'row3_real_bool_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, 'Yes');
                    StateF(P, O, Pfx);
                end;
        end;
        P.Close();
    end;

    // A changed Name on row 3 (SetValue), then the filter call; the changed value is read after the call and after GoToKey(3).
    local procedure EditF(Mode: Text; Call: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Temp Find";
        Pfx: Text;
    begin
        Pfx := Mode + '.edit_' + Call + '.';
        OpenF(P, Mode);
        P.GoToKey(3);
        Log.Take();
        P.NameCtl.SetValue('X3');
        O.Observe(Pfx + 'setlog', Log.Take());
        case Call of
            'drop':
                P.Filter.SetFilter(IsHist, '=0');
            'empty':
                P.Filter.SetFilter(IsHist, '');
            'real':
                P.Filter.SetFilter(DocType, '<>Order');
            'nocall':
                ;
        end;
        O.Observe(Pfx + 'name_after_call', P.NameCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'goto3', Format(P.GoToKey(3)) + ':' + P.NameCtl.Value());
        O.Observe(Pfx + 'gotolog', Log.Take());
        P.Close();
    end;

    local procedure OpenD(var P: TestPage "WLD WS Db"; Mode: Text)
    begin
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
    end;

    // The state after a filter call: filter text, current Id, the log since the call; then Next() and First() with their logs.
    local procedure StateD(var P: TestPage "WLD WS Db"; var O: Codeunit "Probe Observer"; Pfx: Text)
    begin
        O.Observe(Pfx + 'filter', P.Filter.GetFilter(IsHist) + '|' + P.Filter.GetFilter(DocType));
        O.Observe(Pfx + 'id', P.IdCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
    end;

    // Cells that move to row 3 or row 1 first, then act.
    local procedure CellD(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Db";
        Pfx: Text;
    begin
        Pfx := Mode + '.' + Cell + '.';
        OpenD(P, Mode);
        case Cell of
            'row3_drop_bool':
                begin
                    O.Observe(Pfx + 'goto', Format(P.GoToKey(3)));
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateD(P, O, Pfx);
                end;
            'row1_drop_bool':
                begin
                    O.Observe(Pfx + 'first0', Format(P.First()) + ':' + P.IdCtl.Value());
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '=0');
                    StateD(P, O, Pfx);
                end;
            'row3_drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '=Order');
                    StateD(P, O, Pfx);
                end;
            'row3_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    StateD(P, O, Pfx);
                end;
            'row3_empty_text':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, '');
                    StateD(P, O, Pfx);
                end;
            'row3_real_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(DocType, '<>Order');
                    StateD(P, O, Pfx);
                end;
            'row3_real_bool_filter':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    P.Filter.SetFilter(IsHist, 'Yes');
                    StateD(P, O, Pfx);
                end;
        end;
        P.Close();
    end;

    // A changed Name on row 3 (SetValue), then the filter call; the changed value is read after the call and after GoToKey(3).
    local procedure EditD(Mode: Text; Call: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLD WS Db";
        Line: Record "WLD Line";
        Pfx: Text;
    begin
        Pfx := Mode + '.edit_' + Call + '.';
        OpenD(P, Mode);
        P.GoToKey(3);
        Log.Take();
        P.NameCtl.SetValue('X3');
        O.Observe(Pfx + 'setlog', Log.Take());
        case Call of
            'drop':
                P.Filter.SetFilter(IsHist, '=0');
            'empty':
                P.Filter.SetFilter(IsHist, '');
            'real':
                P.Filter.SetFilter(DocType, '<>Order');
            'nocall':
                ;
        end;
        O.Observe(Pfx + 'name_after_call', P.NameCtl.Value());
        O.Observe(Pfx + 'log', Log.Take());
        if Line.Get(3) then
            O.Observe(Pfx + 'db.name3_after_call', Line.Name)
        else
            O.Observe(Pfx + 'db.name3', 'missing');

        O.Observe(Pfx + 'goto3', Format(P.GoToKey(3)) + ':' + P.NameCtl.Value());
        O.Observe(Pfx + 'gotolog', Log.Take());
        P.Close();
    end;

    [Test]
    procedure Cell_T_Edit_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_drop_bool', Observer);
        Observer.Expect('Edit.row3_drop_bool.goto', 'Yes');
        Observer.Expect('Edit.row3_drop_bool.filter', '|');
        Observer.Expect('Edit.row3_drop_bool.id', '1');
        Observer.Expect('Edit.row3_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row1_drop_bool', Observer);
        Observer.Expect('Edit.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.filter', '|');
        Observer.Expect('Edit.row1_drop_bool.id', '1');
        Observer.Expect('Edit.row1_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row1_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_drop_enum', Observer);
        Observer.Expect('Edit.row3_drop_enum.filter', '|');
        Observer.Expect('Edit.row3_drop_enum.id', '1');
        Observer.Expect('Edit.row3_drop_enum.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_nocall', Observer);
        Observer.Expect('Edit.row3_nocall.filter', '|');
        Observer.Expect('Edit.row3_nocall.id', '3');
        Observer.Expect('Edit.row3_nocall.log', '-');
        Observer.Expect('Edit.row3_nocall.next', 'Yes:4');
        Observer.Expect('Edit.row3_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_nocall.first', 'Yes:1');
        Observer.Expect('Edit.row3_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_empty_text', Observer);
        Observer.Expect('Edit.row3_empty_text.filter', '|');
        Observer.Expect('Edit.row3_empty_text.id', '1');
        Observer.Expect('Edit.row3_empty_text.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_empty_text.next', 'Yes:2');
        Observer.Expect('Edit.row3_empty_text.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_empty_text.first', 'Yes:1');
        Observer.Expect('Edit.row3_empty_text.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_real_filter', Observer);
        Observer.Expect('Edit.row3_real_filter.filter', '|<>1');
        Observer.Expect('Edit.row3_real_filter.id', '1');
        Observer.Expect('Edit.row3_real_filter.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_real_filter.next', 'Yes:3');
        Observer.Expect('Edit.row3_real_filter.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.row3_real_filter.first', 'Yes:1');
        Observer.Expect('Edit.row3_real_filter.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('Edit', 'row3_real_bool_filter', Observer);
        Observer.Expect('Edit.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('Edit.row3_real_bool_filter.id', '3');
        Observer.Expect('Edit.row3_real_bool_filter.log', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('Edit.row3_real_bool_filter.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('Edit.row3_real_bool_filter.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_Edit_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('Edit', 'drop', Observer);
        Observer.Expect('Edit.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_drop.name_after_call', 'R1');
        Observer.Expect('Edit.edit_drop.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_drop.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_Edit_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('Edit', 'empty', Observer);
        Observer.Expect('Edit.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_empty.name_after_call', 'R1');
        Observer.Expect('Edit.edit_empty.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_empty.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_Edit_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('Edit', 'real', Observer);
        Observer.Expect('Edit.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_real.name_after_call', 'R1');
        Observer.Expect('Edit.edit_real.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_real.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_real.gotolog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_Edit_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('Edit', 'nocall', Observer);
        Observer.Expect('Edit.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_nocall.name_after_call', 'X3');
        Observer.Expect('Edit.edit_nocall.log', '-');
        Observer.Expect('Edit.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_nocall.gotolog', 'H.Mod:3;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_drop_bool', Observer);
        Observer.Expect('View.row3_drop_bool.goto', 'Yes');
        Observer.Expect('View.row3_drop_bool.filter', '|');
        Observer.Expect('View.row3_drop_bool.id', '1');
        Observer.Expect('View.row3_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row3_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row3_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row1_drop_bool', Observer);
        Observer.Expect('View.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.filter', '|');
        Observer.Expect('View.row1_drop_bool.id', '1');
        Observer.Expect('View.row1_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row1_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_drop_enum', Observer);
        Observer.Expect('View.row3_drop_enum.filter', '|');
        Observer.Expect('View.row3_drop_enum.id', '1');
        Observer.Expect('View.row3_drop_enum.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('View.row3_drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('View.row3_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_nocall', Observer);
        Observer.Expect('View.row3_nocall.filter', '|');
        Observer.Expect('View.row3_nocall.id', '3');
        Observer.Expect('View.row3_nocall.log', '-');
        Observer.Expect('View.row3_nocall.next', 'Yes:4');
        Observer.Expect('View.row3_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_nocall.first', 'Yes:1');
        Observer.Expect('View.row3_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_empty_text', Observer);
        Observer.Expect('View.row3_empty_text.filter', '|');
        Observer.Expect('View.row3_empty_text.id', '1');
        Observer.Expect('View.row3_empty_text.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_empty_text.next', 'Yes:2');
        Observer.Expect('View.row3_empty_text.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_empty_text.first', 'Yes:1');
        Observer.Expect('View.row3_empty_text.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_real_filter', Observer);
        Observer.Expect('View.row3_real_filter.filter', '|<>1');
        Observer.Expect('View.row3_real_filter.id', '1');
        Observer.Expect('View.row3_real_filter.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_real_filter.next', 'Yes:3');
        Observer.Expect('View.row3_real_filter.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.row3_real_filter.first', 'Yes:1');
        Observer.Expect('View.row3_real_filter.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellT('View', 'row3_real_bool_filter', Observer);
        Observer.Expect('View.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('View.row3_real_bool_filter.id', '3');
        Observer.Expect('View.row3_real_bool_filter.log', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('View.row3_real_bool_filter.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('View.row3_real_bool_filter.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_View_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('View', 'drop', Observer);
        Observer.Expect('View.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_drop.name_after_call', 'R1');
        Observer.Expect('View.edit_drop.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('View.edit_drop.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_View_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('View', 'empty', Observer);
        Observer.Expect('View.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_empty.name_after_call', 'R1');
        Observer.Expect('View.edit_empty.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('View.edit_empty.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_View_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('View', 'real', Observer);
        Observer.Expect('View.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_real.name_after_call', 'R1');
        Observer.Expect('View.edit_real.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_real.goto3', 'Yes:X3');
        Observer.Expect('View.edit_real.gotolog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_T_View_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditT('View', 'nocall', Observer);
        Observer.Expect('View.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_nocall.name_after_call', 'X3');
        Observer.Expect('View.edit_nocall.log', '-');
        Observer.Expect('View.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('View.edit_nocall.gotolog', 'H.Mod:3;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_drop_bool', Observer);
        Observer.Expect('Edit.row3_drop_bool.goto', 'Yes');
        Observer.Expect('Edit.row3_drop_bool.filter', '|');
        Observer.Expect('Edit.row3_drop_bool.id', '1');
        Observer.Expect('Edit.row3_drop_bool.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_bool.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_bool.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row1_drop_bool', Observer);
        Observer.Expect('Edit.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.filter', '|');
        Observer.Expect('Edit.row1_drop_bool.id', '1');
        Observer.Expect('Edit.row1_drop_bool.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row1_drop_bool.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_drop_enum', Observer);
        Observer.Expect('Edit.row3_drop_enum.filter', '|');
        Observer.Expect('Edit.row3_drop_enum.id', '1');
        Observer.Expect('Edit.row3_drop_enum.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_enum.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_enum.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_nocall', Observer);
        Observer.Expect('Edit.row3_nocall.filter', '|');
        Observer.Expect('Edit.row3_nocall.id', '3');
        Observer.Expect('Edit.row3_nocall.log', '-');
        Observer.Expect('Edit.row3_nocall.next', 'Yes:4');
        Observer.Expect('Edit.row3_nocall.nextlog', 'H.AGR:4;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_nocall.first', 'Yes:1');
        Observer.Expect('Edit.row3_nocall.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_empty_text', Observer);
        Observer.Expect('Edit.row3_empty_text.filter', '|');
        Observer.Expect('Edit.row3_empty_text.id', '1');
        Observer.Expect('Edit.row3_empty_text.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_empty_text.next', 'Yes:2');
        Observer.Expect('Edit.row3_empty_text.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_empty_text.first', 'Yes:1');
        Observer.Expect('Edit.row3_empty_text.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_real_filter', Observer);
        Observer.Expect('Edit.row3_real_filter.filter', '|<>1');
        Observer.Expect('Edit.row3_real_filter.id', '1');
        Observer.Expect('Edit.row3_real_filter.log', 'H.AGR:1;H.AGR:3;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_real_filter.next', 'Yes:3');
        Observer.Expect('Edit.row3_real_filter.nextlog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.row3_real_filter.first', 'Yes:1');
        Observer.Expect('Edit.row3_real_filter.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_Edit_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('Edit', 'row3_real_bool_filter', Observer);
        Observer.Expect('Edit.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('Edit.row3_real_bool_filter.id', '3');
        Observer.Expect('Edit.row3_real_bool_filter.log', 'H.AGR:3;H.AGR:4;H.AGR:3;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('Edit.row3_real_bool_filter.nextlog', 'H.AGR:4;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('Edit.row3_real_bool_filter.firstlog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_Edit_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('Edit', 'drop', Observer);
        Observer.Expect('Edit.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_drop.name_after_call', 'R1');
        Observer.Expect('Edit.edit_drop.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_drop.gotolog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_Edit_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('Edit', 'empty', Observer);
        Observer.Expect('Edit.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_empty.name_after_call', 'R1');
        Observer.Expect('Edit.edit_empty.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_empty.gotolog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_Edit_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('Edit', 'real', Observer);
        Observer.Expect('Edit.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_real.name_after_call', 'R1');
        Observer.Expect('Edit.edit_real.log', 'H.AGR:1;H.AGR:3;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_real.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_real.gotolog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_Edit_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('Edit', 'nocall', Observer);
        Observer.Expect('Edit.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_nocall.name_after_call', 'X3');
        Observer.Expect('Edit.edit_nocall.log', '-');
        Observer.Expect('Edit.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_nocall.gotolog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_drop_bool', Observer);
        Observer.Expect('View.row3_drop_bool.goto', 'Yes');
        Observer.Expect('View.row3_drop_bool.filter', '|');
        Observer.Expect('View.row3_drop_bool.id', '1');
        Observer.Expect('View.row3_drop_bool.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row3_drop_bool.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row3_drop_bool.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row1_drop_bool', Observer);
        Observer.Expect('View.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.filter', '|');
        Observer.Expect('View.row1_drop_bool.id', '1');
        Observer.Expect('View.row1_drop_bool.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row1_drop_bool.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_drop_enum', Observer);
        Observer.Expect('View.row3_drop_enum.filter', '|');
        Observer.Expect('View.row3_drop_enum.id', '1');
        Observer.Expect('View.row3_drop_enum.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('View.row3_drop_enum.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('View.row3_drop_enum.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_nocall', Observer);
        Observer.Expect('View.row3_nocall.filter', '|');
        Observer.Expect('View.row3_nocall.id', '3');
        Observer.Expect('View.row3_nocall.log', '-');
        Observer.Expect('View.row3_nocall.next', 'Yes:4');
        Observer.Expect('View.row3_nocall.nextlog', 'H.AGR:4;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_nocall.first', 'Yes:1');
        Observer.Expect('View.row3_nocall.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_empty_text', Observer);
        Observer.Expect('View.row3_empty_text.filter', '|');
        Observer.Expect('View.row3_empty_text.id', '1');
        Observer.Expect('View.row3_empty_text.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_empty_text.next', 'Yes:2');
        Observer.Expect('View.row3_empty_text.nextlog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_empty_text.first', 'Yes:1');
        Observer.Expect('View.row3_empty_text.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_real_filter', Observer);
        Observer.Expect('View.row3_real_filter.filter', '|<>1');
        Observer.Expect('View.row3_real_filter.id', '1');
        Observer.Expect('View.row3_real_filter.log', 'H.AGR:1;H.AGR:3;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_real_filter.next', 'Yes:3');
        Observer.Expect('View.row3_real_filter.nextlog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.row3_real_filter.first', 'Yes:1');
        Observer.Expect('View.row3_real_filter.firstlog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M_View_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellM('View', 'row3_real_bool_filter', Observer);
        Observer.Expect('View.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('View.row3_real_bool_filter.id', '3');
        Observer.Expect('View.row3_real_bool_filter.log', 'H.AGR:3;H.AGR:4;H.AGR:3;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('View.row3_real_bool_filter.nextlog', 'H.AGR:4;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('View.row3_real_bool_filter.firstlog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_View_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('View', 'drop', Observer);
        Observer.Expect('View.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_drop.name_after_call', 'R1');
        Observer.Expect('View.edit_drop.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('View.edit_drop.gotolog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_View_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('View', 'empty', Observer);
        Observer.Expect('View.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_empty.name_after_call', 'R1');
        Observer.Expect('View.edit_empty.log', 'H.AGR:1;H.AGR:2;H.AGR:3;H.AGR:4;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('View.edit_empty.gotolog', 'H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_View_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('View', 'real', Observer);
        Observer.Expect('View.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_real.name_after_call', 'R1');
        Observer.Expect('View.edit_real.log', 'H.AGR:1;H.AGR:3;H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_real.goto3', 'Yes:X3');
        Observer.Expect('View.edit_real.gotolog', 'H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_M_View_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditM('View', 'nocall', Observer);
        Observer.Expect('View.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_nocall.name_after_call', 'X3');
        Observer.Expect('View.edit_nocall.log', '-');
        Observer.Expect('View.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('View.edit_nocall.gotolog', 'H.AGR:1;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_drop_bool', Observer);
        Observer.Expect('Edit.row3_drop_bool.goto', 'Yes');
        Observer.Expect('Edit.row3_drop_bool.filter', '|');
        Observer.Expect('Edit.row3_drop_bool.id', '1');
        Observer.Expect('Edit.row3_drop_bool.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_bool.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_bool.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row1_drop_bool', Observer);
        Observer.Expect('Edit.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.filter', '|');
        Observer.Expect('Edit.row1_drop_bool.id', '1');
        Observer.Expect('Edit.row1_drop_bool.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row1_drop_bool.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_drop_enum', Observer);
        Observer.Expect('Edit.row3_drop_enum.filter', '|');
        Observer.Expect('Edit.row3_drop_enum.id', '1');
        Observer.Expect('Edit.row3_drop_enum.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_enum.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_enum.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_nocall', Observer);
        Observer.Expect('Edit.row3_nocall.filter', '|');
        Observer.Expect('Edit.row3_nocall.id', '3');
        Observer.Expect('Edit.row3_nocall.log', '-');
        Observer.Expect('Edit.row3_nocall.next', 'Yes:4');
        Observer.Expect('Edit.row3_nocall.nextlog', 'F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_nocall.first', 'Yes:1');
        Observer.Expect('Edit.row3_nocall.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_empty_text', Observer);
        Observer.Expect('Edit.row3_empty_text.filter', '|');
        Observer.Expect('Edit.row3_empty_text.id', '1');
        Observer.Expect('Edit.row3_empty_text.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_empty_text.next', 'Yes:2');
        Observer.Expect('Edit.row3_empty_text.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_empty_text.first', 'Yes:1');
        Observer.Expect('Edit.row3_empty_text.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_real_filter', Observer);
        Observer.Expect('Edit.row3_real_filter.filter', '|<>1');
        Observer.Expect('Edit.row3_real_filter.id', '1');
        Observer.Expect('Edit.row3_real_filter.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_real_filter.next', 'Yes:3');
        Observer.Expect('Edit.row3_real_filter.nextlog', 'F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.row3_real_filter.first', 'Yes:1');
        Observer.Expect('Edit.row3_real_filter.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('Edit', 'row3_real_bool_filter', Observer);
        Observer.Expect('Edit.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('Edit.row3_real_bool_filter.id', '3');
        Observer.Expect('Edit.row3_real_bool_filter.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('Edit.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('Edit.row3_real_bool_filter.nextlog', 'F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('Edit.row3_real_bool_filter.firstlog', 'F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_Edit_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('Edit', 'drop', Observer);
        Observer.Expect('Edit.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_drop.name_after_call', 'R1');
        Observer.Expect('Edit.edit_drop.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_drop.gotolog', 'F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_Edit_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('Edit', 'empty', Observer);
        Observer.Expect('Edit.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_empty.name_after_call', 'R1');
        Observer.Expect('Edit.edit_empty.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_empty.gotolog', 'F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_Edit_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('Edit', 'real', Observer);
        Observer.Expect('Edit.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_real.name_after_call', 'R1');
        Observer.Expect('Edit.edit_real.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_real.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_real.gotolog', 'F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_Edit_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('Edit', 'nocall', Observer);
        Observer.Expect('Edit.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_nocall.name_after_call', 'X3');
        Observer.Expect('Edit.edit_nocall.log', '-');
        Observer.Expect('Edit.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_nocall.gotolog', 'F.AGR:R1;F.AGCR:R1;F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_drop_bool', Observer);
        Observer.Expect('View.row3_drop_bool.goto', 'Yes');
        Observer.Expect('View.row3_drop_bool.filter', '|');
        Observer.Expect('View.row3_drop_bool.id', '1');
        Observer.Expect('View.row3_drop_bool.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row3_drop_bool.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row3_drop_bool.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row1_drop_bool', Observer);
        Observer.Expect('View.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.filter', '|');
        Observer.Expect('View.row1_drop_bool.id', '1');
        Observer.Expect('View.row1_drop_bool.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row1_drop_bool.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_drop_enum', Observer);
        Observer.Expect('View.row3_drop_enum.filter', '|');
        Observer.Expect('View.row3_drop_enum.id', '1');
        Observer.Expect('View.row3_drop_enum.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('View.row3_drop_enum.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('View.row3_drop_enum.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_nocall', Observer);
        Observer.Expect('View.row3_nocall.filter', '|');
        Observer.Expect('View.row3_nocall.id', '3');
        Observer.Expect('View.row3_nocall.log', '-');
        Observer.Expect('View.row3_nocall.next', 'Yes:4');
        Observer.Expect('View.row3_nocall.nextlog', 'F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_nocall.first', 'Yes:1');
        Observer.Expect('View.row3_nocall.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_empty_text', Observer);
        Observer.Expect('View.row3_empty_text.filter', '|');
        Observer.Expect('View.row3_empty_text.id', '1');
        Observer.Expect('View.row3_empty_text.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_empty_text.next', 'Yes:2');
        Observer.Expect('View.row3_empty_text.nextlog', 'F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_empty_text.first', 'Yes:1');
        Observer.Expect('View.row3_empty_text.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_real_filter', Observer);
        Observer.Expect('View.row3_real_filter.filter', '|<>1');
        Observer.Expect('View.row3_real_filter.id', '1');
        Observer.Expect('View.row3_real_filter.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_real_filter.next', 'Yes:3');
        Observer.Expect('View.row3_real_filter.nextlog', 'F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.row3_real_filter.first', 'Yes:1');
        Observer.Expect('View.row3_real_filter.firstlog', 'F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellF('View', 'row3_real_bool_filter', Observer);
        Observer.Expect('View.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('View.row3_real_bool_filter.id', '3');
        Observer.Expect('View.row3_real_bool_filter.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;');
        Observer.Expect('View.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('View.row3_real_bool_filter.nextlog', 'F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('View.row3_real_bool_filter.firstlog', 'F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_View_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('View', 'drop', Observer);
        Observer.Expect('View.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_drop.name_after_call', 'R1');
        Observer.Expect('View.edit_drop.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('View.edit_drop.gotolog', 'F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_View_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('View', 'empty', Observer);
        Observer.Expect('View.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_empty.name_after_call', 'R1');
        Observer.Expect('View.edit_empty.log', 'H.Find:-;H.Next:1>1;H.Next:1>1;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('View.edit_empty.gotolog', 'F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_View_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('View', 'real', Observer);
        Observer.Expect('View.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_real.name_after_call', 'R1');
        Observer.Expect('View.edit_real.log', 'H.Find:-;H.Next:1>1;H.Next:1>0;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_real.goto3', 'Yes:X3');
        Observer.Expect('View.edit_real.gotolog', 'F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_F_View_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditF('View', 'nocall', Observer);
        Observer.Expect('View.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_nocall.name_after_call', 'X3');
        Observer.Expect('View.edit_nocall.log', '-');
        Observer.Expect('View.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('View.edit_nocall.gotolog', 'F.AGR:R1;F.AGCR:R1;F.AGR:R2;F.AGCR:R2;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_drop_bool', Observer);
        Observer.Expect('Edit.row3_drop_bool.goto', 'Yes');
        Observer.Expect('Edit.row3_drop_bool.filter', '|');
        Observer.Expect('Edit.row3_drop_bool.id', '1');
        Observer.Expect('Edit.row3_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row1_drop_bool', Observer);
        Observer.Expect('Edit.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.filter', '|');
        Observer.Expect('Edit.row1_drop_bool.id', '1');
        Observer.Expect('Edit.row1_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.row1_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.row1_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_drop_enum', Observer);
        Observer.Expect('Edit.row3_drop_enum.filter', '|');
        Observer.Expect('Edit.row3_drop_enum.id', '1');
        Observer.Expect('Edit.row3_drop_enum.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.row3_drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.row3_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_nocall', Observer);
        Observer.Expect('Edit.row3_nocall.filter', '|');
        Observer.Expect('Edit.row3_nocall.id', '3');
        Observer.Expect('Edit.row3_nocall.log', '-');
        Observer.Expect('Edit.row3_nocall.next', 'Yes:4');
        Observer.Expect('Edit.row3_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_nocall.first', 'Yes:1');
        Observer.Expect('Edit.row3_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_empty_text', Observer);
        Observer.Expect('Edit.row3_empty_text.filter', '|');
        Observer.Expect('Edit.row3_empty_text.id', '1');
        Observer.Expect('Edit.row3_empty_text.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_empty_text.next', 'Yes:2');
        Observer.Expect('Edit.row3_empty_text.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.row3_empty_text.first', 'Yes:1');
        Observer.Expect('Edit.row3_empty_text.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_real_filter', Observer);
        Observer.Expect('Edit.row3_real_filter.filter', '|<>1');
        Observer.Expect('Edit.row3_real_filter.id', '1');
        Observer.Expect('Edit.row3_real_filter.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.row3_real_filter.next', 'Yes:3');
        Observer.Expect('Edit.row3_real_filter.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.row3_real_filter.first', 'Yes:1');
        Observer.Expect('Edit.row3_real_filter.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_Edit_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('Edit', 'row3_real_bool_filter', Observer);
        Observer.Expect('Edit.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('Edit.row3_real_bool_filter.id', '3');
        Observer.Expect('Edit.row3_real_bool_filter.log', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('Edit.row3_real_bool_filter.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('Edit.row3_real_bool_filter.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_Edit_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('Edit', 'drop', Observer);
        Observer.Expect('Edit.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_drop.name_after_call', 'R1');
        Observer.Expect('Edit.edit_drop.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_drop.db.name3_after_call', 'X3');
        Observer.Expect('Edit.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_drop.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_Edit_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('Edit', 'empty', Observer);
        Observer.Expect('Edit.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_empty.name_after_call', 'R1');
        Observer.Expect('Edit.edit_empty.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_empty.db.name3_after_call', 'X3');
        Observer.Expect('Edit.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_empty.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_Edit_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('Edit', 'real', Observer);
        Observer.Expect('Edit.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_real.name_after_call', 'R1');
        Observer.Expect('Edit.edit_real.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.edit_real.db.name3_after_call', 'X3');
        Observer.Expect('Edit.edit_real.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_real.gotolog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_Edit_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('Edit', 'nocall', Observer);
        Observer.Expect('Edit.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('Edit.edit_nocall.name_after_call', 'X3');
        Observer.Expect('Edit.edit_nocall.log', '-');
        Observer.Expect('Edit.edit_nocall.db.name3_after_call', 'R3');
        Observer.Expect('Edit.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('Edit.edit_nocall.gotolog', 'H.Mod:3;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_drop_bool', Observer);
        Observer.Expect('View.row3_drop_bool.goto', 'Yes');
        Observer.Expect('View.row3_drop_bool.filter', '|');
        Observer.Expect('View.row3_drop_bool.id', '1');
        Observer.Expect('View.row3_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row3_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row3_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row1_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row1_drop_bool', Observer);
        Observer.Expect('View.row1_drop_bool.first0', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.filter', '|');
        Observer.Expect('View.row1_drop_bool.id', '1');
        Observer.Expect('View.row1_drop_bool.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.row1_drop_bool.next', 'Yes:2');
        Observer.Expect('View.row1_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row1_drop_bool.first', 'Yes:1');
        Observer.Expect('View.row1_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_drop_enum', Observer);
        Observer.Expect('View.row3_drop_enum.filter', '|');
        Observer.Expect('View.row3_drop_enum.id', '1');
        Observer.Expect('View.row3_drop_enum.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_drop_enum.next', 'Yes:2');
        Observer.Expect('View.row3_drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_drop_enum.first', 'Yes:1');
        Observer.Expect('View.row3_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_nocall', Observer);
        Observer.Expect('View.row3_nocall.filter', '|');
        Observer.Expect('View.row3_nocall.id', '3');
        Observer.Expect('View.row3_nocall.log', '-');
        Observer.Expect('View.row3_nocall.next', 'Yes:4');
        Observer.Expect('View.row3_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_nocall.first', 'Yes:1');
        Observer.Expect('View.row3_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_empty_text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_empty_text', Observer);
        Observer.Expect('View.row3_empty_text.filter', '|');
        Observer.Expect('View.row3_empty_text.id', '1');
        Observer.Expect('View.row3_empty_text.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_empty_text.next', 'Yes:2');
        Observer.Expect('View.row3_empty_text.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.row3_empty_text.first', 'Yes:1');
        Observer.Expect('View.row3_empty_text.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_real_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_real_filter', Observer);
        Observer.Expect('View.row3_real_filter.filter', '|<>1');
        Observer.Expect('View.row3_real_filter.id', '1');
        Observer.Expect('View.row3_real_filter.log', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.row3_real_filter.next', 'Yes:3');
        Observer.Expect('View.row3_real_filter.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.row3_real_filter.first', 'Yes:1');
        Observer.Expect('View.row3_real_filter.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_D_View_row3_real_bool_filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        CellD('View', 'row3_real_bool_filter', Observer);
        Observer.Expect('View.row3_real_bool_filter.filter', 'Yes|');
        Observer.Expect('View.row3_real_bool_filter.id', '3');
        Observer.Expect('View.row3_real_bool_filter.log', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.row3_real_bool_filter.next', 'Yes:4');
        Observer.Expect('View.row3_real_bool_filter.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.row3_real_bool_filter.first', 'Yes:3');
        Observer.Expect('View.row3_real_bool_filter.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_View_drop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('View', 'drop', Observer);
        Observer.Expect('View.edit_drop.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_drop.name_after_call', 'R1');
        Observer.Expect('View.edit_drop.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_drop.db.name3_after_call', 'X3');
        Observer.Expect('View.edit_drop.goto3', 'Yes:X3');
        Observer.Expect('View.edit_drop.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_View_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('View', 'empty', Observer);
        Observer.Expect('View.edit_empty.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_empty.name_after_call', 'R1');
        Observer.Expect('View.edit_empty.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_empty.db.name3_after_call', 'X3');
        Observer.Expect('View.edit_empty.goto3', 'Yes:X3');
        Observer.Expect('View.edit_empty.gotolog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_View_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('View', 'real', Observer);
        Observer.Expect('View.edit_real.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_real.name_after_call', 'R1');
        Observer.Expect('View.edit_real.log', 'H.Mod:3;H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.edit_real.db.name3_after_call', 'X3');
        Observer.Expect('View.edit_real.goto3', 'Yes:X3');
        Observer.Expect('View.edit_real.gotolog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;

    [Test]
    procedure Changed_D_View_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EditD('View', 'nocall', Observer);
        Observer.Expect('View.edit_nocall.setlog', 'F.AGCR:X3;');
        Observer.Expect('View.edit_nocall.name_after_call', 'X3');
        Observer.Expect('View.edit_nocall.log', '-');
        Observer.Expect('View.edit_nocall.db.name3_after_call', 'R3');
        Observer.Expect('View.edit_nocall.goto3', 'Yes:X3');
        Observer.Expect('View.edit_nocall.gotolog', 'H.Mod:3;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:X3;');
        Observer.Verify();
    end;
}
