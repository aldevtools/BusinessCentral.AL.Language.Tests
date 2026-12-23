// Probe: the name in the TryFunctionWrite text when the routine that uses a writing TryFunction is a subscriber of a database event, or a
//   ConfirmHandler (AL Runner issue 11124, AL Runner pull request 11148)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 67977 (rows) and 67978 (event source), codeunits 67977 (log), 67978 (seeding), 67979
//   (subscribers), report 67977, test codeunit 67980
// Every cell starts with row 1 'stored', committed. "Uses the TryFunction" means `if not TryInsert() then` stands in that subscriber or
//   handler; TryInsert inserts row 2.
// Readings: one value per cell: whether it raised, the TryFunction's result ("-" when it did not return), the error code and text (read
//   right after the TryFunction when it returned), and every row (Id:Tag).
// PREDICTED, not measured yet: every cell. Each refuses the Insert and names the caller of the subscriber or handler: the routine that did
//   the Insert or Validate (D1 to D7), the request page handler (C1) or the test method, with the TestWrapped: prefix on the code (C2).
// BC versions: 27, 28, 29 by CI

// local object: the rows the TryFunction writes into.
table 67977 "RPT HEN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the table whose database events the subscribers take.
table 67978 "RPT HEN Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the cell's call and the result of the TryFunction; a single instance, so the subscribers see it.
codeunit 67977 "RPT HEN Log"
{
    SingleInstance = true;

    var
        CallName: Text;
        Tried: Text;
        TriedCode: Text;
        TriedText: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
        Tried := '-';
        TriedCode := '';
        TriedText := '';
    end;

    procedure Call(): Text
    begin
        exit(CallName);
    end;

    procedure SetTry(Value: Boolean)
    begin
        TriedCode := GetLastErrorCode();
        TriedText := GetLastErrorText();
        Tried := Format(Value);
    end;

    procedure TryReading(): Text
    begin
        exit('result=' + Tried + '; code=' + TriedCode + '; text=' + TriedText);
    end;
}

// local object: the row every cell starts with, committed through a used Codeunit.Run.
codeunit 67978 "RPT HEN Seeder"
{
    trigger OnRun()
    var
        Row: Record "RPT HEN Row";
        Source: Record "RPT HEN Trigger";
    begin
        Source.DeleteAll();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Tag := 'stored';
        Row.Insert();
    end;
}

// local object: the database event subscribers; each uses the TryFunction itself, in its own cells.
codeunit 67979 "RPT HEN Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BeforeInsert(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D7' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsert(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() in ['D1', 'D2', 'D3'] then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnAfterValidateEvent', 'Tag', false, false)]
    local procedure AfterValidate(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() in ['D4', 'D5', 'D6'] then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [TryFunction]
    local procedure TryInsert()
    var
        Row: Record "RPT HEN Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;
}

// local object: a processing report with a request page.
report 67977 "RPT HEN Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
        }
    }
}

codeunit 67980 "RPT HEN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Database_AfterInsertByTestMethod_NamesTestMethod()
    // CLAIM: (D1) The test method inserts a row and an OnAfterInsertEvent subscriber uses a TryFunction that inserts: raises
    //   TryFunctionWrite naming the test method.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RPT HEN Trigger";
        Returned: Text;
    begin
        Initialize('D1');
        asserterror begin
            Row.Id := 1;
            Row.Insert();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Database_AfterInsertByTestMethod_NamesTestMethod'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterInsertByHelper_NamesHelper()
    // CLAIM: (D2) The same with the insert in a procedure of the test codeunit: the text names that procedure.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D2');
        asserterror begin
            HelperInserts();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''HelperInserts'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Database_AfterInsertByRequestPageHandler_NamesHandler()
    // CLAIM: (D3) A request page handler inserts a temporary record with Insert(true): the text names the handler.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D3');
        asserterror begin
            Report.Run(Report::"RPT HEN Report");
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterValidateByTestMethod_NamesTestMethod()
    // CLAIM: (D4) The test method validates a field and an OnAfterValidateEvent subscriber uses the TryFunction: the text names the test
    //   method.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "RPT HEN Trigger";
        Returned: Text;
    begin
        Initialize('D4');
        asserterror begin
            Row.Validate(Tag, 'validated');
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Database_AfterValidateByTestMethod_NamesTestMethod'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterValidateByHelper_NamesHelper()
    // CLAIM: (D5) The same with the Validate in a procedure of the test codeunit: the text names that procedure.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D5');
        asserterror begin
            HelperValidates();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''HelperValidates'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Database_AfterValidateByRequestPageHandler_NamesHandler()
    // CLAIM: (D6) The same Validate on a temporary record in a request page handler: the text names the handler.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D6');
        asserterror begin
            Report.Run(Report::"RPT HEN Report");
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeInsertByHelper_NamesHelper()
    // CLAIM: (D7) An OnBeforeInsertEvent subscriber, the insert in a procedure of the test codeunit: the text names that procedure.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D7');
        asserterror begin
            HelperInserts();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''HelperInserts'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler,ConfirmUsesTry')]
    procedure Handler_ConfirmFromRequestPageHandlerUsesTry_NamesHandler()
    // CLAIM: (C1) A request page handler calls Confirm and the ConfirmHandler uses the TryFunction itself: raises TryFunctionWrite, without
    //   a prefix, naming the request page handler.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('C1');
        asserterror begin
            Report.Run(Report::"RPT HEN Report");
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''PlainHandler'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmUsesTry')]
    procedure Handler_ConfirmFromTestMethodUsesTry_RaisesWrapped()
    // CLAIM: (C2) The test method calls Confirm and the ConfirmHandler uses the TryFunction itself: the code carries the TestWrapped:
    //   prefix and the text names the test method.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('C2');
        asserterror begin
            if Confirm('hen') then;
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TestWrapped:TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Handler_ConfirmFromTestMethodUsesTry_RaisesWrapped'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    var
        Log: Codeunit "RPT HEN Log";

    // Every test starts here: the call of the cell, and row 1 'stored', committed.
    local procedure Initialize(Call: Text)
    begin
        Log.Set(Call);
        if not Codeunit.Run(Codeunit::"RPT HEN Seeder") then
            Error(GetLastErrorText());
        ClearLastError();
    end;

    // Returned holds the rows of a call that returned; a raise leaves them to be read after the rollback.
    local procedure Finish(Returned: Text; var Observer: Codeunit "Probe Observer")
    var
        Reading: Text;
    begin
        if GetLastErrorText() = 'cell done' then
            Reading := 'raised=No; ' + Log.TryReading() + '; rows=' + Returned
        else
            Reading := 'raised=Yes; result=-; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + '; rows=' + Listed();
        Observer.Observe('reading', Reading);
    end;

    local procedure HelperInserts()
    var
        Source: Record "RPT HEN Trigger";
    begin
        Source.Id := 1;
        Source.Insert();
    end;

    local procedure HelperValidates()
    var
        Source: Record "RPT HEN Trigger";
    begin
        Source.Validate(Tag, 'validated');
    end;

    local procedure Listed(): Text
    var
        Row: Record "RPT HEN Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += Format(Row.Id) + ':' + Row.Tag;
            until Row.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryInsert()
    var
        Row: Record "RPT HEN Row";
    begin
        Row.Id := 2;
        Row.Tag := 'try';
        Row.Insert();
    end;

    [RequestPageHandler]
    procedure PlainHandler(var RequestPage: TestRequestPage "RPT HEN Report")
    var
        Temporary: Record "RPT HEN Trigger" temporary;
    begin
        case Log.Call() of
            'D3':
                begin
                    Temporary.Id := 1;
                    Temporary.Insert(true);
                end;
            'D6':
                Temporary.Validate(Tag, 'validated');
            'C1':
                if Confirm('hen') then;
        end;
        RequestPage.OK().Invoke();
    end;

    [ConfirmHandler]
    procedure ConfirmUsesTry(Question: Text[1024]; var Reply: Boolean)
    begin
        if not TryInsert() then
            Log.SetTry(false)
        else
            Log.SetTry(true);
        Reply := true;
    end;
}
