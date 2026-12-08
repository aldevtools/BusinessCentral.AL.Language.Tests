// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 93645, pages 93646 and 93649, codeunit 93647 (log, used by this test codeunit only), test codeunit 93648 (writer Y67); the page type matrix at the end of the test codeunit: codeunit 93665, pages 93666 to 93674
// Probe (al-runner NP lane probe R1): TestPage.Close() on an Edit page whose save is refused by an AL error (an error in the table's OnModify
//   after a SetValue, an error in the page's OnModifyRecord, an error in OnQueryClosePage), inside asserterror. Then: the error text and code,
//   whether the page is still open (a field read, a second Close()), what a second Close() does after the cause is removed, and, when the
//   page is LEFT OPEN at the end of the test, whether the save, OnModify, OnQueryClosePage and OnClosePage run again then and what the next
//   test sees in the table. A page without close triggers is run as the control. Each "left open" test is followed by a test that reads the
//   SingleInstance log (tests of one codeunit run in declaration order in one session). The explicit Close() of a clean page and the
//   test end Close() of an open page are pinned by testpageclose/Y47CloseAtTestEnd.al; an error in OnQueryClosePage without asserterror by
//   handlers/TestPageQueryCloseError_Tests.al.
// BC versions: 27, 28, 29

table 93645 "LT Y67 CS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('Table modify refused for %1.', Rec."Code");
    end;
}

page 93646 "LT Y67 CS Card"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        if Rec.Note = 'QCERR' then
            Error('Close refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

page 93649 "LT Y67 CS Plain"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }
}

codeunit 93647 "LT Y67 CS Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;
}

codeunit 93648 "LT Y67 CS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y67 CS Row";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Row.DeleteAll();
        Commit();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Note := '';
        Row.Insert();
        Row."Code" := 'QC';
        Row.Name := 'start';
        Row.Note := 'QCERR';
        Row.Insert();
        Commit();
        Log.Take();
    end;

    local procedure Err(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure Names(): Text
    var
        Row: Record "LT Y67 CS Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRead(var Card: TestPage "LT Y67 CS Card"; var Value: Text)
    begin
        Value := Card.Name.Value();
    end;

    [TryFunction]
    local procedure TrySet(var Card: TestPage "LT Y67 CS Card"; NewName: Text)
    begin
        Card.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryClose(var Card: TestPage "LT Y67 CS Card")
    begin
        Card.Close();
    end;

    [TryFunction]
    local procedure TryReadPlain(var Card: TestPage "LT Y67 CS Plain"; var Value: Text)
    begin
        Value := Card.Name.Value();
    end;

    [TryFunction]
    local procedure TryClosePlain(var Card: TestPage "LT Y67 CS Plain")
    begin
        Card.Close();
    end;

    local procedure Failing(var Observer: Codeunit "Probe Observer"; var Card: TestPage "LT Y67 CS Card"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror Card.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryRead(Card, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryClose(Card) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    [Test]
    procedure R1_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
    begin
        Failing(Observer, Card, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure R1_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
        Log: Codeunit "LT Y67 CS Log";
        Value: Text;
    begin
        Failing(Observer, Card, 'FAILMOD', false);
        ClearLastError();
        if TrySet(Card, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryClose(Card) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Value := '';
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure R1_TableModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Failing(Observer, Card, 'FAILMOD', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure R1_TableModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure R1_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Failing(Observer, Card, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure R1_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure R1_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
    begin
        Failing(Observer, Card, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    procedure Suspect_QueryCloseError_Close_And_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('QC');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        ClearLastError();
        asserterror Card.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        if TryRead(Card, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if TryClose(Card) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Finish();
    end;

    procedure Suspect_QueryCloseError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Card";
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
    begin
        Seed();
        Row.Get('QC');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        ClearLastError();
        asserterror Card.Close();
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    procedure Suspect_QueryCloseError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure R1_NoCloseTriggers_TableModifyError()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Plain";
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Name.SetValue('FAILMOD');
        ClearLastError();
        asserterror Card.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log', Log.Take());
        if TryReadPlain(Card, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if TryClosePlain(Card) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + Err());
        Observer.Observe('log after second', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log', 'table modify R1 name=FAILMOD;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second', '');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure R1_NoCloseTriggers_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT Y67 CS Plain";
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
    begin
        Seed();
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Name.SetValue('FAILMOD');
        ClearLastError();
        asserterror Card.Close();
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure R1_NoCloseTriggers_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'table modify R1 name=FAILMOD;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    // Page type matrix (al-runner: a List page whose OnModifyRecord refuses the save at TestPage.Close()). The steps of the Card
    // tests above, on one page per type: List, Worksheet, ListPlus, Document, ListPart, CardPart, NavigatePage and StandardDialog
    // (pages 93666 to 93673), each opened with OpenEdit on the stored row R1. Per type: the error of the table's OnModify, of the
    // page's OnModifyRecord, and of a codeunit that OnModifyRecord runs with Codeunit.Run (93665), each followed by a field read
    // and a second Close(); a SetValue that removes the cause and a Close(); the page left open at the end of the test (read by
    // the next test); and the TestPage local to a procedure that the error leaves (_InHelper, also on a Card, page 93674), with
    // the next tests reading what the end of that procedure and of the test ran.

    [TryFunction]
    local procedure TryReadList(var P: TestPage "LT Y67 CS List"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetList(var P: TestPage "LT Y67 CS List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT Y67 CS List")
    begin
        P.Close();
    end;

    local procedure FailingList(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS List"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadList(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseList(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperList(NewName: Text)
    var
        P: TestPage "LT Y67 CS List";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadWorksheet(var P: TestPage "LT Y67 CS Worksheet"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetWorksheet(var P: TestPage "LT Y67 CS Worksheet"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseWorksheet(var P: TestPage "LT Y67 CS Worksheet")
    begin
        P.Close();
    end;

    local procedure FailingWorksheet(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS Worksheet"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadWorksheet(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseWorksheet(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperWorksheet(NewName: Text)
    var
        P: TestPage "LT Y67 CS Worksheet";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadListPlus(var P: TestPage "LT Y67 CS ListPlus"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPlus(var P: TestPage "LT Y67 CS ListPlus"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var P: TestPage "LT Y67 CS ListPlus")
    begin
        P.Close();
    end;

    local procedure FailingListPlus(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS ListPlus"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPlus(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseListPlus(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperListPlus(NewName: Text)
    var
        P: TestPage "LT Y67 CS ListPlus";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadDocument(var P: TestPage "LT Y67 CS Document"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetDocument(var P: TestPage "LT Y67 CS Document"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseDocument(var P: TestPage "LT Y67 CS Document")
    begin
        P.Close();
    end;

    local procedure FailingDocument(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS Document"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadDocument(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseDocument(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperDocument(NewName: Text)
    var
        P: TestPage "LT Y67 CS Document";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadListPart(var P: TestPage "LT Y67 CS ListPart"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPart(var P: TestPage "LT Y67 CS ListPart"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPart(var P: TestPage "LT Y67 CS ListPart")
    begin
        P.Close();
    end;

    local procedure FailingListPart(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS ListPart"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPart(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseListPart(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperListPart(NewName: Text)
    var
        P: TestPage "LT Y67 CS ListPart";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadCardPart(var P: TestPage "LT Y67 CS CardPart"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCardPart(var P: TestPage "LT Y67 CS CardPart"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCardPart(var P: TestPage "LT Y67 CS CardPart")
    begin
        P.Close();
    end;

    local procedure FailingCardPart(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS CardPart"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCardPart(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseCardPart(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperCardPart(NewName: Text)
    var
        P: TestPage "LT Y67 CS CardPart";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadNavigate(var P: TestPage "LT Y67 CS Navigate"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetNavigate(var P: TestPage "LT Y67 CS Navigate"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseNavigate(var P: TestPage "LT Y67 CS Navigate")
    begin
        P.Close();
    end;

    local procedure FailingNavigate(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS Navigate"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadNavigate(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseNavigate(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperNavigate(NewName: Text)
    var
        P: TestPage "LT Y67 CS Navigate";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadStdDialog(var P: TestPage "LT Y67 CS StdDialog"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetStdDialog(var P: TestPage "LT Y67 CS StdDialog"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseStdDialog(var P: TestPage "LT Y67 CS StdDialog")
    begin
        P.Close();
    end;

    local procedure FailingStdDialog(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS StdDialog"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadStdDialog(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseStdDialog(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperStdDialog(NewName: Text)
    var
        P: TestPage "LT Y67 CS StdDialog";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [TryFunction]
    local procedure TryReadCardRun(var P: TestPage "LT Y67 CS Card Run"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCardRun(var P: TestPage "LT Y67 CS Card Run"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCardRun(var P: TestPage "LT Y67 CS Card Run")
    begin
        P.Close();
    end;

    local procedure FailingCardRun(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS Card Run"; NewName: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log";
        Row: Record "LT Y67 CS Row";
        Value: Text;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        Log.Add('before close');
        ClearLastError();
        asserterror P.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCardRun(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + Err());
        if SecondClose then begin
            if TryCloseCardRun(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + Err());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
        end;
    end;

    // The page variable is local to this procedure: the failing Close() leaves it open when the procedure ends.
    local procedure HelperCardRun(NewName: Text)
    var
        P: TestPage "LT Y67 CS Card Run";
        Row: Record "LT Y67 CS Row";
    begin
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue(NewName);
        P.Close();
    end;

    [Test]
    procedure List_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS List";
    begin
        FailingList(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS List";
    begin
        FailingList(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS List";
    begin
        FailingList(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS List";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingList(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetList(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseList(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS List";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingList(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure List_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperList('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure List_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperList('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure List_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Worksheet";
    begin
        FailingWorksheet(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Worksheet";
    begin
        FailingWorksheet(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Worksheet";
    begin
        FailingWorksheet(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Worksheet";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingWorksheet(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetWorksheet(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseWorksheet(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Worksheet";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingWorksheet(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure Worksheet_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperWorksheet('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperWorksheet('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure Worksheet_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPlus";
    begin
        FailingListPlus(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPlus";
    begin
        FailingListPlus(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPlus";
    begin
        FailingListPlus(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPlus";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingListPlus(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetListPlus(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseListPlus(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPlus";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingListPlus(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure ListPlus_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperListPlus('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperListPlus('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure ListPlus_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Document";
    begin
        FailingDocument(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Document";
    begin
        FailingDocument(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Document";
    begin
        FailingDocument(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Document";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingDocument(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetDocument(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseDocument(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Document";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingDocument(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure Document_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperDocument('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Document_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperDocument('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure Document_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPart";
    begin
        FailingListPart(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPart";
    begin
        FailingListPart(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPart";
    begin
        FailingListPart(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPart";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingListPart(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetListPart(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseListPart(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS ListPart";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingListPart(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure ListPart_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperListPart('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperListPart('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure ListPart_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS CardPart";
    begin
        FailingCardPart(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS CardPart";
    begin
        FailingCardPart(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS CardPart";
    begin
        FailingCardPart(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS CardPart";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingCardPart(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetCardPart(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseCardPart(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS CardPart";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingCardPart(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure CardPart_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperCardPart('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperCardPart('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure CardPart_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Navigate";
    begin
        FailingNavigate(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Navigate";
    begin
        FailingNavigate(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Navigate";
    begin
        FailingNavigate(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Navigate";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingNavigate(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetNavigate(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseNavigate(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Navigate";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingNavigate(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure Navigate_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperNavigate('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure Navigate_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperNavigate('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure Navigate_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS StdDialog";
    begin
        FailingStdDialog(Observer, P, 'FAILMOD', true);
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS StdDialog";
    begin
        FailingStdDialog(Observer, P, 'FAILPAGE', true);
        Observer.Expect('close error', 'Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS StdDialog";
    begin
        FailingStdDialog(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_TableModifyError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS StdDialog";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingStdDialog(Observer, P, 'FAILMOD', false);
        ClearLastError();
        if TrySetStdDialog(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + Err());
        if TryCloseStdDialog(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', '');
        Observer.Expect('db after fix', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS StdDialog";
        Log: Codeunit "LT Y67 CS Log";
    begin
        FailingStdDialog(Observer, P, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure StdDialog_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperStdDialog('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure StdDialog_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperStdDialog('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure StdDialog_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardRun_RunModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS Card Run";
    begin
        FailingCardRun(Observer, P, 'FAILRUN', true);
        Observer.Expect('close error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after close', 'QC=start R1=start ');
        Observer.Expect('field read', 'ok FAILRUN');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardRun_RunModifyError_InHelper()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperCardRun('FAILRUN');
        Observer.Observe('error', Err());
        Observer.Observe('log after helper', Log.Take());
        Observer.Observe('db after helper', Names());
        Observer.Expect('error', 'Run refused for R1.|TestWrapped');
        Observer.Expect('log after helper', 'open;page modify R1 name=FAILRUN;run R1;');
        Observer.Expect('db after helper', 'QC=start R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure CardRun_RunModifyError_InHelper_TestEnd()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Seed();
        ClearLastError();
        asserterror HelperCardRun('FAILRUN');
        ClearLastError();
        Log.Add('test body end');
        Observer.Discard();
    end;

    [Test]
    procedure CardRun_RunModifyError_InHelper_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'open;page modify R1 name=FAILRUN;run R1;test body end;');
        Observer.Expect('db', 'QC=start R1=start ');
        Observer.Verify();
    end;
}

// local object: the error is raised by a codeunit that OnModifyRecord runs with Codeunit.Run (no return value)
codeunit 93665 "LT Y67 CS Fail Run"
{
    TableNo = "LT Y67 CS Row";

    trigger OnRun()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('run ' + Rec."Code");
        Error('Run refused for %1.', Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93666 "LT Y67 CS List"
{
    PageType = List;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93667 "LT Y67 CS Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93668 "LT Y67 CS ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93669 "LT Y67 CS Document"
{
    PageType = Document;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93670 "LT Y67 CS ListPart"
{
    PageType = ListPart;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93671 "LT Y67 CS CardPart"
{
    PageType = CardPart;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93672 "LT Y67 CS Navigate"
{
    PageType = NavigatePage;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93673 "LT Y67 CS StdDialog"
{
    PageType = StandardDialog;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93674 "LT Y67 CS Card Run"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        if Rec.Name = 'FAILRUN' then
            Codeunit.Run(Codeunit::"LT Y67 CS Fail Run", Rec);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}
