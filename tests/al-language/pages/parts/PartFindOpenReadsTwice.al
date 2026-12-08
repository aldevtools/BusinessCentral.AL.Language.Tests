// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/page-onfindrecord-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69442 (walker and log), pages 69443 to 69447 and 69449, test codeunit 69448
// local object: the part's trigger shape (OnFindRecord, OnNextRecord and OnAfterGetRecord over a temporary table) and the
//   routes that open its host are what the tests measure.
// Probe: how often a ListPart that serves its rows from OnFindRecord and OnNextRecord reads them when its ListPlus host opens,
//   by route. The walker serves one row per day over days 1 to 60 (day 1 = 2030-01-01), the first read on day 30.
//   Log: F(<which>)=<Y|N>:<day> for OnFindRecord, N(<steps>)=<moved>:<day> for OnNextRecord, R<day> for OnAfterGetRecord, HC
//   for the host's OnAfterGetCurrRecord, P<day> for the plain part's OnAfterGetRecord. Each test observes what the part shows
//   and the log of the open.
//   Cells: the host opened by OpenEdit, by OpenView, trapped at Page.Run(Id, Rec), and run by Page.RunModal(Id, Rec) under a
//   ModalPageHandler; the host with OnAfterGetCurrRecord opened by OpenEdit; a plain ListPart over the same temporary table,
//   with rows inserted by OnOpenPage and no OnFindRecord, on a host opened by OpenEdit and by OpenView; the part on a Card host
//   opened by OpenEdit and by OpenView.
// BC versions: 27-29

codeunit 69442 "PAG OT Walker"
{
    // SingleInstance: the part and the test share the log. The position stays in the part's own variable.
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure DayNo(Day: Date): Integer
    begin
        exit(Day - DMY2Date(1, 1, 2030) + 1);
    end;

    local procedure DayOf(No: Integer): Date
    begin
        exit(DMY2Date(1, 1, 2030) + No - 1);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := DayOf(30);
        No := DayNo(Pos);
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (No >= 1) and (No <= 60);
                    '>':
                        if No < 60 then begin
                            No += 1;
                            Found := true;
                        end;
                    '<':
                        if No > 1 then begin
                            No -= 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := 60;
                            Found := true;
                        end;
                end;
        if Found then begin
            Pos := DayOf(No);
            Fill(Row, Pos);
        end;
        Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        No: Integer;
        Target: Integer;
    begin
        Pos := Row.Day;
        No := DayNo(Pos);
        Target := No + Steps;
        if Target < 1 then
            Target := 1;
        if Target > 60 then
            Target := 60;
        if Target <> No then begin
            Pos := DayOf(Target);
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Target - No) + ':' + Format(DayNo(Pos)));
        exit(Target - No);
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if not Row.Get(Day) then begin
            Row.Init();
            Row.Day := Day;
            Row."Day No." := DayNo(Day);
            Row.Insert();
        end;
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}

// The part that serves its rows from OnFindRecord and OnNextRecord.
page 69443 "PAG OT Find Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OT Walker";
        Pos: Date;
}

// The ListPlus host of the part.
page 69444 "PAG OT Find Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OT Find Part") { ApplicationArea = All; }
        }
    }
}

// The same host with OnAfterGetCurrRecord.
page 69445 "PAG OT Find Curr Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OT Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Walker: Codeunit "PAG OT Walker";
    begin
        Walker.Add('HC');
    end;
}

// A plain part over the same temporary table: OnOpenPage inserts days 1 to 60, no OnFindRecord or OnNextRecord.
page 69446 "PAG OT Plain Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 60 do begin
            Rec.Init();
            Rec.Day := DMY2Date(1, 1, 2030) + No - 1;
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."Day No."));
    end;

    var
        Walker: Codeunit "PAG OT Walker";
}

// The ListPlus host of the plain part.
page 69447 "PAG OT Plain Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OT Plain Part") { ApplicationArea = All; }
        }
    }
}

// The part on a Card host.
page 69449 "PAG OT Find Card Host"
{
    PageType = Card;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OT Find Part") { ApplicationArea = All; }
        }
    }
}

codeunit 69448 "PAG OT Open Read Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OT Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.Take();
    end;

    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    [Test]
    procedure OpenEdit_FindPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_FindPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure TrapPageRun_FindPart_Open()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Host";
    begin
        Initialize();
        HostRow.Get('A');
        Host.Trap();
        Page.Run(Page::"PAG OT Find Host", HostRow);
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure TrapPageRun_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TrapPageRun_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('FindHostHandler')]
    procedure RunModal_FindPart_Open()
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.Get('A');
        Page.RunModal(Page::"PAG OT Find Host", HostRow);
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure RunModal_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_CurrHost_FindPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Curr Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_CurrHost_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_CurrHost_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_PlainPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Plain Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlainPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_PlainPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Plain Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_PlainPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_CardHost_FindPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Card Host";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_CardHost_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenEdit_CardHost_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_FindPart_Open()
    var
        Walker: Codeunit "PAG OT Walker";
        Host: TestPage "PAG OT Find Card Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardHost_FindPart_Open_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure OpenView_CardHost_FindPart_Open_More2()
    begin
        Observer.More();
    end;

    [ModalPageHandler]
    procedure FindHostHandler(var Host: TestPage "PAG OT Find Host")
    var
        Walker: Codeunit "PAG OT Walker";
    begin
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.OK().Invoke();
    end;
}
