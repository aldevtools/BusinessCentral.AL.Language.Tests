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


// ---------------------------------------------------------------------------------------------------------------------------------
// Round 2 (review of the al-runner pull request that serves TestPage.Close() with a failing save): the cells of the page type matrix
// that the first part of this file does not measure. Everything below the test codeunit 93648 above is new; no line above moved.
//   A  page types the first part has no cell for: a page without a PageType property, ConfirmationDialog, PromptDialog, HeadlinePart,
//      API and ConfigurationDialog (RoleCenter has no source table of its own and is not part of the matrix): the table's OnModify
//      error and the page's OnModifyRecord error at Close(), the field read, the second Close(), the page left open at the test end.
//   B  the save is an INSERT (OpenEdit, New(), values, Close()): a table OnInsert error and a page OnInsertRecord error, on the eight
//      page types and the Card. Two shapes: a page without DelayedInsert (the row is inserted when the key is set, or at Close() when
//      only the key was set) and a page with DelayedInsert (the row is inserted at Close() with every value set).
//   C  OpenView, with and without the Edit action, a changed value, Close() with a table OnModify error.
//   D  a TestPage variable of the test codeunit (global) left open by a failing Close(), read and closed by the NEXT test.
// Cells that BC does not let a test assert (the test fails inside BC) are not tests here; the pull request body lists them.
// The observations of a test are the pairs of Observer.Expect() calls; every value was measured on BC, none was typed by hand.
// ---------------------------------------------------------------------------------------------------------------------------------

// local object: the log of the objects below (a SingleInstance codeunit is used by one test codeunit only)
codeunit 93676 "LT Y67 CS Log2"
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

// the test codeunit of the round 2 cells
codeunit 93677 "LT Y67 CS Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GList: TestPage "LT Y67 CS R2 List";
        GWorksheet: TestPage "LT Y67 CS R2 Worksheet";
        GListPlus: TestPage "LT Y67 CS R2 ListPlus";
        GDocument: TestPage "LT Y67 CS R2 Document";
        GListPart: TestPage "LT Y67 CS R2 ListPart";
        GCardPart: TestPage "LT Y67 CS R2 CardPart";
        GNavigate: TestPage "LT Y67 CS R2 Navigate";
        GStdDialog: TestPage "LT Y67 CS R2 StdDialog";
        GCard: TestPage "LT Y67 CS R2 Card";

    local procedure Seed()
    var
        Row: Record "LT Y67 CS Row2";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Row.DeleteAll();
        Commit();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Note := '';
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
        Row: Record "LT Y67 CS Row2";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure ErrCode(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    // A page of its own, without triggers: the first interaction with another page after a delayed insert failed at Close().
    local procedure OtherPage(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT Y67 CS Log2";
        Q: TestPage "LT Y67 CS R2 Plain";
        Row: Record "LT Y67 CS Row2";
    begin
        Row.Get('R1');
        Q.OpenEdit();
        Q.GoToRecord(Row);
        Observer.Observe('log after other page open', Log.Take());
        Q.Note.SetValue('a');
        Observer.Observe('log after first value on other page', Log.Take());
        Q.Note.SetValue('b');
        Observer.Observe('log after second value on other page', Log.Take());
        Q.Close();
        Observer.Observe('log after other page close', Log.Take());
        Observer.Observe('db after other page', Names());
    end;

    [TryFunction]
    local procedure TryReadList(var P: TestPage "LT Y67 CS R2 List"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetList(var P: TestPage "LT Y67 CS R2 List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseList(var P: TestPage "LT Y67 CS R2 List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewList(var P: TestPage "LT Y67 CS R2 List")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingList(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 List"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseList(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadList(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseList(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadList(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadWorksheet(var P: TestPage "LT Y67 CS R2 Worksheet"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetWorksheet(var P: TestPage "LT Y67 CS R2 Worksheet"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseWorksheet(var P: TestPage "LT Y67 CS R2 Worksheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewWorksheet(var P: TestPage "LT Y67 CS R2 Worksheet")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingWorksheet(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Worksheet"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseWorksheet(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadWorksheet(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseWorksheet(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadWorksheet(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadListPlus(var P: TestPage "LT Y67 CS R2 ListPlus"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPlus(var P: TestPage "LT Y67 CS R2 ListPlus"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPlus(var P: TestPage "LT Y67 CS R2 ListPlus")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewListPlus(var P: TestPage "LT Y67 CS R2 ListPlus")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingListPlus(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ListPlus"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseListPlus(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPlus(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseListPlus(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadListPlus(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadDocument(var P: TestPage "LT Y67 CS R2 Document"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetDocument(var P: TestPage "LT Y67 CS R2 Document"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseDocument(var P: TestPage "LT Y67 CS R2 Document")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewDocument(var P: TestPage "LT Y67 CS R2 Document")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingDocument(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Document"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseDocument(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadDocument(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseDocument(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadDocument(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadListPart(var P: TestPage "LT Y67 CS R2 ListPart"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPart(var P: TestPage "LT Y67 CS R2 ListPart"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPart(var P: TestPage "LT Y67 CS R2 ListPart")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewListPart(var P: TestPage "LT Y67 CS R2 ListPart")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingListPart(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ListPart"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseListPart(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPart(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseListPart(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadListPart(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadCardPart(var P: TestPage "LT Y67 CS R2 CardPart"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCardPart(var P: TestPage "LT Y67 CS R2 CardPart"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCardPart(var P: TestPage "LT Y67 CS R2 CardPart")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCardPart(var P: TestPage "LT Y67 CS R2 CardPart")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingCardPart(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 CardPart"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseCardPart(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCardPart(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseCardPart(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadCardPart(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadNavigate(var P: TestPage "LT Y67 CS R2 Navigate"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetNavigate(var P: TestPage "LT Y67 CS R2 Navigate"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseNavigate(var P: TestPage "LT Y67 CS R2 Navigate")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewNavigate(var P: TestPage "LT Y67 CS R2 Navigate")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingNavigate(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Navigate"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseNavigate(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadNavigate(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseNavigate(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadNavigate(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadStdDialog(var P: TestPage "LT Y67 CS R2 StdDialog"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetStdDialog(var P: TestPage "LT Y67 CS R2 StdDialog"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseStdDialog(var P: TestPage "LT Y67 CS R2 StdDialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewStdDialog(var P: TestPage "LT Y67 CS R2 StdDialog")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingStdDialog(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 StdDialog"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseStdDialog(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadStdDialog(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseStdDialog(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadStdDialog(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadCard(var P: TestPage "LT Y67 CS R2 Card"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCard(var P: TestPage "LT Y67 CS R2 Card"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "LT Y67 CS R2 Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCard(var P: TestPage "LT Y67 CS R2 Card")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingCard(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Card"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCard(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseCard(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadCard(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadListD(var P: TestPage "LT Y67 CS R2 List D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListD(var P: TestPage "LT Y67 CS R2 List D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListD(var P: TestPage "LT Y67 CS R2 List D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewListD(var P: TestPage "LT Y67 CS R2 List D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingListD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 List D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseListD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseListD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadListD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadWorksheetD(var P: TestPage "LT Y67 CS R2 Worksheet D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetWorksheetD(var P: TestPage "LT Y67 CS R2 Worksheet D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseWorksheetD(var P: TestPage "LT Y67 CS R2 Worksheet D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewWorksheetD(var P: TestPage "LT Y67 CS R2 Worksheet D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingWorksheetD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Worksheet D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseWorksheetD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadWorksheetD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseWorksheetD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadWorksheetD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadListPlusD(var P: TestPage "LT Y67 CS R2 ListPlus D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPlusD(var P: TestPage "LT Y67 CS R2 ListPlus D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPlusD(var P: TestPage "LT Y67 CS R2 ListPlus D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewListPlusD(var P: TestPage "LT Y67 CS R2 ListPlus D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingListPlusD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ListPlus D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseListPlusD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPlusD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseListPlusD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadListPlusD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadDocumentD(var P: TestPage "LT Y67 CS R2 Document D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetDocumentD(var P: TestPage "LT Y67 CS R2 Document D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseDocumentD(var P: TestPage "LT Y67 CS R2 Document D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewDocumentD(var P: TestPage "LT Y67 CS R2 Document D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingDocumentD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Document D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseDocumentD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadDocumentD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseDocumentD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadDocumentD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadListPartD(var P: TestPage "LT Y67 CS R2 ListPart D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetListPartD(var P: TestPage "LT Y67 CS R2 ListPart D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseListPartD(var P: TestPage "LT Y67 CS R2 ListPart D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewListPartD(var P: TestPage "LT Y67 CS R2 ListPart D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingListPartD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ListPart D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseListPartD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadListPartD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseListPartD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadListPartD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadCardPartD(var P: TestPage "LT Y67 CS R2 CardPart D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCardPartD(var P: TestPage "LT Y67 CS R2 CardPart D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCardPartD(var P: TestPage "LT Y67 CS R2 CardPart D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCardPartD(var P: TestPage "LT Y67 CS R2 CardPart D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingCardPartD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 CardPart D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseCardPartD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCardPartD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseCardPartD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadCardPartD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadNavigateD(var P: TestPage "LT Y67 CS R2 Navigate D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetNavigateD(var P: TestPage "LT Y67 CS R2 Navigate D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseNavigateD(var P: TestPage "LT Y67 CS R2 Navigate D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewNavigateD(var P: TestPage "LT Y67 CS R2 Navigate D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingNavigateD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Navigate D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseNavigateD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadNavigateD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseNavigateD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadNavigateD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadStdDialogD(var P: TestPage "LT Y67 CS R2 StdDialog D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetStdDialogD(var P: TestPage "LT Y67 CS R2 StdDialog D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseStdDialogD(var P: TestPage "LT Y67 CS R2 StdDialog D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewStdDialogD(var P: TestPage "LT Y67 CS R2 StdDialog D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingStdDialogD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 StdDialog D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseStdDialogD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadStdDialogD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseStdDialogD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadStdDialogD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadCardD(var P: TestPage "LT Y67 CS R2 Card D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetCardD(var P: TestPage "LT Y67 CS R2 Card D"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseCardD(var P: TestPage "LT Y67 CS R2 Card D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCardD(var P: TestPage "LT Y67 CS R2 Card D")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingCardD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Card D"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseCardD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadCardD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseCardD(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadCardD(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadDefault(var P: TestPage "LT Y67 CS R2 Default"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetDefault(var P: TestPage "LT Y67 CS R2 Default"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseDefault(var P: TestPage "LT Y67 CS R2 Default")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewDefault(var P: TestPage "LT Y67 CS R2 Default")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingDefault(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Default"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseDefault(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadDefault(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseDefault(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadDefault(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingConfirmDlg(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ConfirmDlg"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseConfirmDlg(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlg(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseConfirmDlg(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadConfirmDlg(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadPrompt(var P: TestPage "LT Y67 CS R2 Prompt"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetPrompt(var P: TestPage "LT Y67 CS R2 Prompt"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryClosePrompt(var P: TestPage "LT Y67 CS R2 Prompt")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewPrompt(var P: TestPage "LT Y67 CS R2 Prompt")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingPrompt(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Prompt"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadPrompt(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryClosePrompt(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadPrompt(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadHeadline(var P: TestPage "LT Y67 CS R2 Headline"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetHeadline(var P: TestPage "LT Y67 CS R2 Headline"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseHeadline(var P: TestPage "LT Y67 CS R2 Headline")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewHeadline(var P: TestPage "LT Y67 CS R2 Headline")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingHeadline(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Headline"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseHeadline(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadHeadline(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseHeadline(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadHeadline(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadApi(var P: TestPage "LT Y67 CS R2 Api"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetApi(var P: TestPage "LT Y67 CS R2 Api"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseApi(var P: TestPage "LT Y67 CS R2 Api")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewApi(var P: TestPage "LT Y67 CS R2 Api")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingApi(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Api"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseApi(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadApi(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseApi(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadApi(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [TryFunction]
    local procedure TryReadConfigDlg(var P: TestPage "LT Y67 CS R2 ConfigDlg"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TrySetConfigDlg(var P: TestPage "LT Y67 CS R2 ConfigDlg"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure TryCloseConfigDlg(var P: TestPage "LT Y67 CS R2 ConfigDlg")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewConfigDlg(var P: TestPage "LT Y67 CS R2 ConfigDlg")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := Value.  2: OpenEdit, Name := Value (no row to go to).  3: OpenView, GoToRecord R1, Name := Value.
    // 4: OpenView, GoToRecord R1, Edit action, Name := Value.  5: OpenEdit, New(), Code := Value.  6 and 7: OpenEdit, New(), Code := N1, Name := Value (6: the page has DelayedInsert).
    local procedure FailingConfigDlg(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ConfigDlg"; Mode: Integer; Value: Text; SecondClose: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
    begin
        Seed();
        Row.Get('R1');
        if Mode in [3, 4] then
            P.OpenView()
        else
            P.OpenEdit();
        if Mode in [1, 3, 4] then
            P.GoToRecord(Row);
        if Mode = 4 then
            P.Edit().Invoke();
        if Mode in [5, 6, 7] then
            P.New();
        if Mode = 5 then
            P."Code".SetValue(Value);
        if Mode in [6, 7] then begin
            P."Code".SetValue('N1');
            P.Name.SetValue(Value);
        end;
        if Mode in [1, 2, 3, 4] then
            P.Name.SetValue(Value);
        Observer.Observe('log before close', Log.Take());
        ClearLastError();
        if TryCloseConfigDlg(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfigDlg(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if SecondClose then begin
            if TryCloseConfigDlg(P) then
                Observer.Observe('second close', 'ok')
            else
                Observer.Observe('second close', 'error ' + ErrCode());
            Observer.Observe('log after second close', Log.Take());
            Observer.Observe('db after second close', Names());
            if TryReadConfigDlg(P, Read) then
                Observer.Observe('field read after second close', 'ok ' + Read)
            else
                Observer.Observe('field read after second close', 'error ' + ErrCode());
            if Mode = 6 then
                OtherPage(Observer);
        end;
    end;

    [Test]
    procedure A_Default_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Default";
        Value: Text;
    begin
        FailingDefault(Observer, P, 1, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Default_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Default";
        Value: Text;
    begin
        FailingDefault(Observer, P, 1, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Default_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Default";
        Value: Text;
    begin
        FailingDefault(Observer, P, 1, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_Default_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfirmDlg_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfirmDlg";
        Value: Text;
    begin
        FailingConfirmDlg(Observer, P, 1, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfirmDlg_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfirmDlg";
        Value: Text;
    begin
        FailingConfirmDlg(Observer, P, 1, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfirmDlg_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfirmDlg";
        Value: Text;
    begin
        FailingConfirmDlg(Observer, P, 1, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_ConfirmDlg_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure A_Prompt_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
        Value: Text;
    begin
        FailingPrompt(Observer, P, 7, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;page new;page new;page insert N1 name=;table insert N1 name=;');
        Observer.Expect('close', 'error Table modify refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page modify N1 name=FAILMOD;table modify N1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Prompt_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
        Value: Text;
    begin
        FailingPrompt(Observer, P, 7, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;page new;page insert N1 name=;table insert N1 name=;');
        Observer.Expect('close', 'error Page modify refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page modify N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Prompt_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
        Value: Text;
    begin
        FailingPrompt(Observer, P, 7, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_Prompt_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure A_Headline_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Headline";
        Value: Text;
    begin
        FailingHeadline(Observer, P, 1, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Headline_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Headline";
        Value: Text;
    begin
        FailingHeadline(Observer, P, 1, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Headline_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Headline";
        Value: Text;
    begin
        FailingHeadline(Observer, P, 1, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_Headline_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure A_Api_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Api";
        Value: Text;
    begin
        FailingApi(Observer, P, 1, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Api_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Api";
        Value: Text;
    begin
        FailingApi(Observer, P, 1, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_Api_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Api";
        Value: Text;
    begin
        FailingApi(Observer, P, 1, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_Api_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfigDlg_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfigDlg";
        Value: Text;
    begin
        FailingConfigDlg(Observer, P, 1, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfigDlg_PageModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfigDlg";
        Value: Text;
    begin
        FailingConfigDlg(Observer, P, 1, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Page modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure A_ConfigDlg_PageModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ConfigDlg";
        Value: Text;
    begin
        FailingConfigDlg(Observer, P, 1, 'FAILPAGE', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure A_ConfigDlg_PageModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_List_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_List_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_List_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_List_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_Worksheet_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet";
        Value: Text;
    begin
        FailingWorksheet(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Worksheet_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet";
        Value: Text;
    begin
        FailingWorksheet(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Worksheet_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet";
        Value: Text;
    begin
        FailingWorksheet(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_Worksheet_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPlus_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPlus_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPlus_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_ListPlus_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_Document_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Document_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Document_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_Document_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPart_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart";
        Value: Text;
    begin
        FailingListPart(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPart_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart";
        Value: Text;
    begin
        FailingListPart(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_ListPart_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart";
        Value: Text;
    begin
        FailingListPart(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_ListPart_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_CardPart_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart";
        Value: Text;
    begin
        FailingCardPart(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_CardPart_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart";
        Value: Text;
    begin
        FailingCardPart(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_CardPart_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart";
        Value: Text;
    begin
        FailingCardPart(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_CardPart_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_Navigate_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate";
        Value: Text;
    begin
        FailingNavigate(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Navigate_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate";
        Value: Text;
    begin
        FailingNavigate(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Navigate_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate";
        Value: Text;
    begin
        FailingNavigate(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_Navigate_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_StdDialog_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog";
        Value: Text;
    begin
        FailingStdDialog(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_StdDialog_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog";
        Value: Text;
    begin
        FailingStdDialog(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_StdDialog_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog";
        Value: Text;
    begin
        FailingStdDialog(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_StdDialog_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure B_Card_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 5, 'BADINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for BADINS.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADINS name=;table insert BADINS name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Card_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 5, 'BADPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for BADPAGE.|TestWrapped');
        Observer.Expect('log after close', 'page insert BADPAGE name=;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure B_Card_TableInsertError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 5, 'BADINS', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure B_Card_TableInsertError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_List_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List D";
        Value: Text;
    begin
        FailingListD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_List_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List D";
        Value: Text;
    begin
        FailingListD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_List_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List D";
        Value: Text;
    begin
        FailingListD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetListD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseListD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadListD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Worksheet_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet D";
        Value: Text;
    begin
        FailingWorksheetD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Worksheet_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet D";
        Value: Text;
    begin
        FailingWorksheetD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Worksheet_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet D";
        Value: Text;
    begin
        FailingWorksheetD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetWorksheetD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseWorksheetD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadWorksheetD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPlus_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus D";
        Value: Text;
    begin
        FailingListPlusD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPlus_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus D";
        Value: Text;
    begin
        FailingListPlusD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPlus_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus D";
        Value: Text;
    begin
        FailingListPlusD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetListPlusD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseListPlusD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadListPlusD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Document_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document D";
        Value: Text;
    begin
        FailingDocumentD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Document_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document D";
        Value: Text;
    begin
        FailingDocumentD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Document_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document D";
        Value: Text;
    begin
        FailingDocumentD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetDocumentD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseDocumentD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadDocumentD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPart_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart D";
        Value: Text;
    begin
        FailingListPartD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPart_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart D";
        Value: Text;
    begin
        FailingListPartD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_ListPart_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart D";
        Value: Text;
    begin
        FailingListPartD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetListPartD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseListPartD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadListPartD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_CardPart_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart D";
        Value: Text;
    begin
        FailingCardPartD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_CardPart_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart D";
        Value: Text;
    begin
        FailingCardPartD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_CardPart_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart D";
        Value: Text;
    begin
        FailingCardPartD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetCardPartD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseCardPartD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadCardPartD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Navigate_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate D";
        Value: Text;
    begin
        FailingNavigateD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Navigate_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate D";
        Value: Text;
    begin
        FailingNavigateD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Navigate_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate D";
        Value: Text;
    begin
        FailingNavigateD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetNavigateD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseNavigateD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadNavigateD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_StdDialog_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog D";
        Value: Text;
    begin
        FailingStdDialogD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_StdDialog_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog D";
        Value: Text;
    begin
        FailingStdDialogD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_StdDialog_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog D";
        Value: Text;
    begin
        FailingStdDialogD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetStdDialogD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseStdDialogD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadStdDialogD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose Cancel N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Card_TableInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card D";
        Value: Text;
    begin
        FailingCardD(Observer, P, 6, 'FAILINS', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Card_PageInsertError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card D";
        Value: Text;
    begin
        FailingCardD(Observer, P, 6, 'FAILPAGE', true);
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Page insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILPAGE');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Expect('log after other page open', '');
        Observer.Expect('log after first value on other page', 'page insert N1 name=FAILPAGE;');
        Observer.Expect('log after second value on other page', '');
        Observer.Expect('log after other page close', 'table modify R1 name=start;');
        Observer.Expect('db after other page', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure BD_Card_TableInsertError_CorrectedThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card D";
        Value: Text;
    begin
        FailingCardD(Observer, P, 6, 'FAILINS', false);
        ClearLastError();
        if TrySetCardD(P, 'fixed') then
            Observer.Observe('setvalue after failed close', 'ok')
        else
            Observer.Observe('setvalue after failed close', 'error ' + ErrCode());
        if TryCloseCardD(P) then
            Observer.Observe('close after fix', 'ok')
        else
            Observer.Observe('close after fix', 'error ' + Err());
        Observer.Observe('log after fix', Log.Take());
        Observer.Observe('db after fix', Names());
        if TryReadCardD(P, Value) then
            Observer.Observe('field read after fix', 'ok ' + Value)
        else
            Observer.Observe('field read after fix', 'error ' + ErrCode());
        Observer.Expect('log before close', 'open;page new;');
        Observer.Expect('close', 'error Table insert refused for N1.|TestWrapped');
        Observer.Expect('log after close', 'page insert N1 name=FAILINS;table insert N1 name=FAILINS;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILINS');
        Observer.Expect('setvalue after failed close', 'ok');
        Observer.Expect('close after fix', 'ok');
        Observer.Expect('log after fix', 'page insert N1 name=fixed;table insert N1 name=fixed;queryclose OK N1;close N1;');
        Observer.Expect('db after fix', 'N1=fixed R1=start ');
        Observer.Expect('field read after fix', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_List_EditAction_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 4, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_List_EditAction_TableModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 4, 'FAILMOD', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure C_List_EditAction_TableModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure C_List_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 List";
        Value: Text;
    begin
        FailingList(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Worksheet_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Worksheet";
        Value: Text;
    begin
        FailingWorksheet(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_ListPlus_EditAction_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 4, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_ListPlus_EditAction_TableModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 4, 'FAILMOD', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure C_ListPlus_EditAction_TableModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure C_ListPlus_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPlus";
        Value: Text;
    begin
        FailingListPlus(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Document_EditAction_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 4, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Document_EditAction_TableModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 4, 'FAILMOD', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure C_Document_EditAction_TableModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure C_Document_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Document";
        Value: Text;
    begin
        FailingDocument(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_ListPart_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 ListPart";
        Value: Text;
    begin
        FailingListPart(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_CardPart_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 CardPart";
        Value: Text;
    begin
        FailingCardPart(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Navigate_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Navigate";
        Value: Text;
    begin
        FailingNavigate(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_StdDialog_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 StdDialog";
        Value: Text;
    begin
        FailingStdDialog(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Card_EditAction_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 4, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure C_Card_EditAction_TableModifyError_LeftOpen()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 4, 'FAILMOD', false);
        Log.Add('test body end');
        Observer.Discard();
        // no more Close(): the page is left open when the test ends
    end;

    [Test]
    procedure C_Card_EditAction_TableModifyError_LeftOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('db', Names());
        Observer.Expect('log', 'test body end;');
        Observer.Expect('db', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure C_Card_ViewNoEdit_TableModifyError_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
        Value: Text;
    begin
        FailingCard(Observer, P, 3, 'FAILMOD', true);
        Observer.Expect('log before close', 'open;');
        Observer.Expect('close', 'error Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Expect('field read after second close', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_List_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GList.OpenEdit();
        GList.GoToRecord(Row);
        GList.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GList.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_List_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadList(GList, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetList(GList, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseList(GList) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseList(GList) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_Worksheet_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GWorksheet.OpenEdit();
        GWorksheet.GoToRecord(Row);
        GWorksheet.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GWorksheet.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_Worksheet_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadWorksheet(GWorksheet, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetWorksheet(GWorksheet, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseWorksheet(GWorksheet) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseWorksheet(GWorksheet) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_ListPlus_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GListPlus.OpenEdit();
        GListPlus.GoToRecord(Row);
        GListPlus.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GListPlus.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_ListPlus_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadListPlus(GListPlus, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetListPlus(GListPlus, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseListPlus(GListPlus) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseListPlus(GListPlus) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_Document_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GDocument.OpenEdit();
        GDocument.GoToRecord(Row);
        GDocument.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GDocument.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_Document_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadDocument(GDocument, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetDocument(GDocument, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseDocument(GDocument) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseDocument(GDocument) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_ListPart_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GListPart.OpenEdit();
        GListPart.GoToRecord(Row);
        GListPart.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GListPart.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_ListPart_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadListPart(GListPart, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetListPart(GListPart, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseListPart(GListPart) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseListPart(GListPart) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_CardPart_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GCardPart.OpenEdit();
        GCardPart.GoToRecord(Row);
        GCardPart.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GCardPart.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_CardPart_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadCardPart(GCardPart, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetCardPart(GCardPart, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseCardPart(GCardPart) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseCardPart(GCardPart) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_Navigate_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GNavigate.OpenEdit();
        GNavigate.GoToRecord(Row);
        GNavigate.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GNavigate.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_Navigate_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadNavigate(GNavigate, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetNavigate(GNavigate, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseNavigate(GNavigate) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseNavigate(GNavigate) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_StdDialog_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GStdDialog.OpenEdit();
        GStdDialog.GoToRecord(Row);
        GStdDialog.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GStdDialog.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_StdDialog_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadStdDialog(GStdDialog, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetStdDialog(GStdDialog, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseStdDialog(GStdDialog) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseStdDialog(GStdDialog) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure D_Card_FailedClose_GlobalPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
    begin
        Seed();
        Row.Get('R1');
        GCard.OpenEdit();
        GCard.GoToRecord(Row);
        GCard.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        asserterror GCard.Close();
        Observer.Observe('close error', Err());
        Observer.Observe('log after close', Log.Take());
        Log.Add('test body end');
        Observer.Expect('close error', 'Table modify refused for R1.|TestWrapped');
        Observer.Expect('log after close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Verify();
        // the page variable belongs to the test codeunit: it is not closed when the test ends
    end;

    [Test]
    procedure D_Card_FailedClose_GlobalPage_Later()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        Value: Text;
    begin
        Observer.Observe('log at test start', Log.Take());
        if TryReadCard(GCard, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        ClearLastError();
        if TrySetCard(GCard, 'fixed') then
            Observer.Observe('setvalue', 'ok')
        else
            Observer.Observe('setvalue', 'error ' + ErrCode());
        if TryCloseCard(GCard) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryCloseCard(GCard) then
            Observer.Observe('close again', 'ok')
        else
            Observer.Observe('close again', 'error ' + ErrCode());
        Observer.Expect('log at test start', 'test body end;');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('setvalue', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', '');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('close again', 'error TestPageNotOpened');
        Observer.Verify();
    end;

}

// local object: own table with an OnInsert and an OnModify error, for the insert and the view-then-edit cells
table 93675 "LT Y67 CS Row2"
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

    trigger OnInsert()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('table insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILINS') or (Rec."Code" = 'BADINS') then
            Error('Table insert refused for %1.', Rec."Code");
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('Table modify refused for %1.', Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93716 "LT Y67 CS R2 List"
{
    PageType = List;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93717 "LT Y67 CS R2 Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93718 "LT Y67 CS R2 ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93719 "LT Y67 CS R2 Document"
{
    PageType = Document;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93720 "LT Y67 CS R2 ListPart"
{
    PageType = ListPart;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93721 "LT Y67 CS R2 CardPart"
{
    PageType = CardPart;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93722 "LT Y67 CS R2 Navigate"
{
    PageType = NavigatePage;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93723 "LT Y67 CS R2 StdDialog"
{
    PageType = StandardDialog;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93724 "LT Y67 CS R2 Card"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93725 "LT Y67 CS R2 List D"
{
    PageType = List;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93726 "LT Y67 CS R2 Worksheet D"
{
    PageType = Worksheet;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93727 "LT Y67 CS R2 ListPlus D"
{
    PageType = ListPlus;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93728 "LT Y67 CS R2 Document D"
{
    PageType = Document;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93729 "LT Y67 CS R2 ListPart D"
{
    PageType = ListPart;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93730 "LT Y67 CS R2 CardPart D"
{
    PageType = CardPart;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93731 "LT Y67 CS R2 Navigate D"
{
    PageType = NavigatePage;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93732 "LT Y67 CS R2 StdDialog D"
{
    PageType = StandardDialog;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93733 "LT Y67 CS R2 Card D"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row2";
    DelayedInsert = true;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93734 "LT Y67 CS R2 Default"
{
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93735 "LT Y67 CS R2 ConfirmDlg"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93736 "LT Y67 CS R2 Prompt"
{
    PageType = PromptDialog;
    SourceTable = "LT Y67 CS Row2";
    Extensible = false;
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Prompt)
        {
            field(Name; Rec.Name) { ApplicationArea = All; ShowCaption = false; }
        }
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93737 "LT Y67 CS R2 Headline"
{
    PageType = HeadlinePart;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93738 "LT Y67 CS R2 Api"
{
    PageType = API;
    SourceTable = "LT Y67 CS Row2";
    APIPublisher = 'ltprobe';
    APIGroup = 'ltprobe';
    APIVersion = 'v1.0';
    EntityName = 'ltY67Row';
    EntitySetName = 'ltY67Rows';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93739 "LT Y67 CS R2 ConfigDlg"
{
    PageType = ConfigurationDialog;
    SourceTable = "LT Y67 CS Row2";
    Extensible = false;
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: a page without triggers, for the first interaction with another page
page 93740 "LT Y67 CS R2 Plain"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row2";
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
}

// ---------------------------------------------------------------------------------------------------------------------------------
// Round 3 (the second part of this file measured a Close() whose save FAILS and found that on a ConfirmationDialog and on an API page no
// OnModifyRecord runs and nothing is saved): the same steps with a save that does NOT fail. Nothing above moved.
//   E  ConfirmationDialog and API, a page with an OnModifyRecord trigger (the round 2 pages) and a copy without any OnModifyRecord trigger:
//      OpenEdit, GoToRecord, SetValue of a non-key field, Close() with no error anywhere; and OpenEdit, New(), key and value, Close().
//   F  PromptDialog: how often OnNewRecord runs at OpenEdit + New(), at OpenNew and at OpenEdit alone, with a Card as the control.
// The observations of a test are the pairs of Observer.Expect() calls; every value was measured on BC, none was typed by hand.
// ---------------------------------------------------------------------------------------------------------------------------------
// local object: the page type is the cell under test; a copy of the round 2 page without its OnModifyRecord trigger
page 93777 "LT Y67 CS R3 ConfirmDlg NoMod"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row2";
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
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}
// local object: the page type is the cell under test; a copy of the round 2 page without its OnModifyRecord trigger
page 93778 "LT Y67 CS R3 Api NoMod"
{
    PageType = API;
    SourceTable = "LT Y67 CS Row2";
    APIPublisher = 'ltprobe';
    APIGroup = 'ltprobe';
    APIVersion = 'v1.0';
    EntityName = 'ltY67RowNoMod';
    EntitySetName = 'ltY67RowsNoMod';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}
// the test codeunit of the round 3 cells
codeunit 93779 "LT Y67 CS Tests 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y67 CS Row2";
        Log: Codeunit "LT Y67 CS Log2";
    begin
        Row.DeleteAll();
        Commit();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Note := '';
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

    local procedure ErrCode(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure Names(): Text
    var
        Row: Record "LT Y67 CS Row2";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlg(var P: TestPage "LT Y67 CS R2 ConfirmDlg")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowConfirmDlg(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 ConfirmDlg"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewConfirmDlg(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlg(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlg(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlg(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowConfirmDlgNoMod(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewConfirmDlgNoMod(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlgNoMod(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlgNoMod(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlgNoMod(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadApi(var P: TestPage "LT Y67 CS R2 Api"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseApi(var P: TestPage "LT Y67 CS R2 Api")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewApi(var P: TestPage "LT Y67 CS R2 Api")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowApi(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R2 Api"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewApi(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseApi(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadApi(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseApi(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowApiNoMod(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R3 Api NoMod"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log2";
        Row: Record "LT Y67 CS Row2";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewApiNoMod(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseApiNoMod(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadApiNoMod(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseApiNoMod(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryOpenNewPrompt(var P: TestPage "LT Y67 CS R2 Prompt")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryNewPrompt(var P: TestPage "LT Y67 CS R2 Prompt")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryClosePrompt(var P: TestPage "LT Y67 CS R2 Prompt")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCard(var P: TestPage "LT Y67 CS R2 Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryNewCard(var P: TestPage "LT Y67 CS R2 Card")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "LT Y67 CS R2 Card")
    begin
        P.Close();
    end;

    [Test]
    procedure E_ConfirmDlg_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R2 ConfirmDlg";
    begin
        FlowConfirmDlg(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ConfirmDlg_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R2 ConfirmDlg";
    begin
        FlowConfirmDlg(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel N1;close N1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ConfirmDlgNoMod_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod";
    begin
        FlowConfirmDlgNoMod(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ConfirmDlgNoMod_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod";
    begin
        FlowConfirmDlgNoMod(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel N1;close N1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_Api_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R2 Api";
    begin
        FlowApi(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_Api_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R2 Api";
    begin
        FlowApi(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'error DB:ClientInsertDenied');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ApiNoMod_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 Api NoMod";
    begin
        FlowApiNoMod(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ApiNoMod_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 Api NoMod";
    begin
        FlowApiNoMod(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'error DB:ClientInsertDenied');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenEditNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new', 'ok')
        else
            Observer.Observe('new', 'error ' + Err());
        Observer.Observe('log after new', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('log after open', 'open;page new;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after new', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
    begin
        Seed();
        if TryOpenNewPrompt(P) then
            Observer.Observe('open new', 'ok')
        else
            Observer.Observe('open new', 'error ' + Err());
        Observer.Observe('log after open new', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('open new', 'ok');
        Observer.Expect('log after open new', 'open;page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenEditNewNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Prompt";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new 1', 'ok')
        else
            Observer.Observe('new 1', 'error ' + Err());
        Observer.Observe('log after new 1', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new 2', 'ok')
        else
            Observer.Observe('new 2', 'error ' + Err());
        Observer.Observe('log after new 2', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Expect('log after open', 'open;page new;');
        Observer.Expect('new 1', 'ok');
        Observer.Expect('log after new 1', 'page new;');
        Observer.Expect('new 2', 'ok');
        Observer.Expect('log after new 2', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenEditNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new', 'ok')
        else
            Observer.Observe('new', 'error ' + Err());
        Observer.Observe('log after new', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after new', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
    begin
        Seed();
        if TryOpenNewCard(P) then
            Observer.Observe('open new', 'ok')
        else
            Observer.Observe('open new', 'error ' + Err());
        Observer.Observe('log after open new', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('open new', 'ok');
        Observer.Expect('log after open new', 'open;page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenEditNewNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log2";
        P: TestPage "LT Y67 CS R2 Card";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new 1', 'ok')
        else
            Observer.Observe('new 1', 'error ' + Err());
        Observer.Observe('log after new 1', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new 2', 'ok')
        else
            Observer.Observe('new 2', 'error ' + Err());
        Observer.Observe('log after new 2', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new 1', 'ok');
        Observer.Expect('log after new 1', 'page new;');
        Observer.Expect('new 2', 'ok');
        Observer.Expect('log after new 2', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Verify();
    end;

}
