// Probe: the name in the TryFunctionWrite text when the routine that uses a writing TryFunction is a subscriber of a database event, or a
//   ConfirmHandler (AL Runner issue 11124, AL Runner pull request 11148)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 67977 (rows) and 67978 (event source), codeunits 67977 (log), 67978 (seeding), 67979
//   (subscribers), report 67977, page 67977, test codeunit 67980
// Every cell starts with row 1 'stored', committed. "Uses the TryFunction" means `if not TryInsert() then` stands in that subscriber or
//   handler; TryInsert inserts row 2.
// Readings: one value per cell: whether it raised, the TryFunction's result ("-" when it did not return), the error code and text (read
//   right after the TryFunction when it returned), and every row (Id:Tag).
// MEASURED in run 51252689869, the same on BC 27.5, 28.5 and 29.0: every cell as written here except D20 and D11's 'subscriber'
//   observation. The Insert is refused; a database event subscriber reads as InjectedEventMethodScope, Before and After, whoever did the
//   Insert, Validate, Modify, Delete or Rename (D1 to D10, D14 to D17); the page open event raises InvalidFormHandle instead (D11); a page
//   control event raises TestValidation with the same name in its message (D18, D19); a procedure the subscriber calls names the subscriber
//   (D12), a direct call names the caller (D13); a ConfirmHandler or MessageHandler names its caller (C1 to C3), and only a plain Error
//   leaving a handler carries the TestWrapped: prefix (C4).
// PREDICTED, not measured yet: D11's 'subscriber' observation reads ran, and D20 (the control of D11) raises nothing.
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
        Opened: Text;

    procedure Set(NewCall: Text)
    begin
        CallName := NewCall;
        Opened := '';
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

    procedure SetOpened()
    begin
        Opened := 'ran';
    end;

    procedure OpenedReading(): Text
    begin
        exit(Opened);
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
        if Log.Call() = 'D12' then
            FromSubscriber();
        if Log.Call() in ['D1', 'D2', 'D3', 'D13'] then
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

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D8' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AfterDelete(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D9' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnAfterRenameEvent', '', false, false)]
    local procedure AfterRename(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D10' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPT HEN Card", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenCard(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        Log.SetOpened();
        if Log.Call() = 'D11' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D14' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D15' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BeforeRename(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D16' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"RPT HEN Trigger", 'OnBeforeValidateEvent', 'Tag', false, false)]
    local procedure BeforeValidate(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D17' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPT HEN Card", 'OnAfterValidateEvent', 'Tag', false, false)]
    local procedure CardAfterValidate(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D18' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPT HEN Card", 'OnBeforeValidateEvent', 'Tag', false, false)]
    local procedure CardBeforeValidate(var Rec: Record "RPT HEN Trigger")
    var
        Log: Codeunit "RPT HEN Log";
    begin
        if Log.Call() = 'D19' then
            if not TryInsert() then
                Log.SetTry(false)
            else
                Log.SetTry(true);
    end;

    // D13: the subscriber procedure called as a normal procedure.
    procedure CallDirectly()
    var
        Source: Record "RPT HEN Trigger";
    begin
        AfterInsert(Source);
    end;

    // D12: the procedure the subscriber calls uses the TryFunction.
    local procedure FromSubscriber()
    var
        Log: Codeunit "RPT HEN Log";
    begin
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

// local object: the page of D11.
page 67977 "RPT HEN Card"
{
    PageType = Card;
    SourceTable = "RPT HEN Trigger";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            field(Tag; Rec.Tag) { }
        }
    }
}

codeunit 67980 "RPT HEN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Database_AfterInsertByTestMethod_NamesInjectedEventScope()
    // CLAIM: (D1) The test method inserts a row and an OnAfterInsertEvent subscriber uses a TryFunction that inserts: raises
    //   TryFunctionWrite naming InjectedEventMethodScope.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterInsertByHelper_NamesInjectedEventScope()
    // CLAIM: (D2) The same with the insert in a procedure of the test codeunit: the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Database_AfterInsertByRequestPageHandler_NamesInjectedEventScope()
    // CLAIM: (D3) A request page handler inserts a temporary record with Insert(true): the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterValidateByTestMethod_NamesInjectedEventScope()
    // CLAIM: (D4) The test method validates a field and an OnAfterValidateEvent subscriber uses the TryFunction: the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterValidateByHelper_NamesInjectedEventScope()
    // CLAIM: (D5) The same with the Validate in a procedure of the test codeunit: the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHandler')]
    procedure Database_AfterValidateByRequestPageHandler_NamesInjectedEventScope()
    // CLAIM: (D6) The same Validate on a temporary record in a request page handler: the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeInsertByHelper_NamesInjectedEventScope()
    // CLAIM: (D7) An OnBeforeInsertEvent subscriber, the insert in a procedure of the test codeunit: the same name.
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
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
    procedure Handler_ConfirmFromTestMethodUsesTry_KeepsCode()
    // CLAIM: (C2) The test method calls Confirm and the ConfirmHandler uses the TryFunction itself: the code is TryFunctionWrite without a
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
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Handler_ConfirmFromTestMethodUsesTry_KeepsCode'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterModifyByHelper_NamesInjectedEventScope()
    // CLAIM: (D8) The same for an OnAfterModifyEvent subscriber, the modify in a procedure of the test codeunit.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D8');
        asserterror begin
            HelperModifies();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterDeleteByHelper_NamesInjectedEventScope()
    // CLAIM: (D9) The same for an OnAfterDeleteEvent subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D9');
        asserterror begin
            HelperDeletes();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_AfterRenameByHelper_NamesInjectedEventScope()
    // CLAIM: (D10) The same for an OnAfterRenameEvent subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D10');
        asserterror begin
            HelperRenames();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Page_OnOpenPageEvent_RaisesInvalidFormHandle()
    // CLAIM: (D11) An OnOpenPageEvent subscriber of an own page that uses the TryFunction, the page opened through a TestPage in the test
    //   method inside asserterror: the subscriber runs and the call raises InvalidFormHandle, not TryFunctionWrite.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "RPT HEN Card";
        Returned: Text;
    begin
        Initialize('D11');
        asserterror begin
            Card.OpenView();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Observe('subscriber', Log.OpenedReading());
        Observer.Expect('reading', 'raised=Yes; result=-; code=InvalidFormHandle; text=A page with the specified handle has not been registered.; rows=1:stored');
        Observer.Expect('subscriber', 'ran');
        Observer.Verify();
    end;

    [Test]
    procedure Database_SubscriberProcedureUsesTry_NamesSubscriber()
    // CLAIM: (D12) An OnAfterInsertEvent subscriber calls a local procedure of its codeunit and that procedure uses the TryFunction: the
    //   text names the subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D12');
        asserterror begin
            HelperInserts();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''AfterInsert'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_CalledDirectly_NamesCaller()
    // CLAIM: (D13) The subscriber procedure that uses the TryFunction, called as a normal procedure by a public procedure of its codeunit:
    //   the text names that procedure.
    var
        Observer: Codeunit "Probe Observer";
        Subscribers: Codeunit "RPT HEN Subscriber";
        Returned: Text;
    begin
        Initialize('D13');
        asserterror begin
            Subscribers.CallDirectly();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''CallDirectly'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MessageUsesTry')]
    procedure Handler_MessageFromTestMethodUsesTry_KeepsCode()
    // CLAIM: (C3) The test method calls Message and the MessageHandler uses the TryFunction itself: the code is TryFunctionWrite without a
    //   prefix and the text names the test method.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('C3');
        asserterror begin
            Message('hen');
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''Handler_MessageFromTestMethodUsesTry_KeepsCode'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfirmRaises')]
    procedure Handler_ConfirmFromTestMethodRaisesError_WrapsCode()
    // CLAIM: (C4) Control: the test method calls Confirm and the ConfirmHandler raises a plain Error: the code carries the TestWrapped:
    //   prefix.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('C4');
        asserterror begin
            if Confirm('hen') then;
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TestWrapped:Dialog; text=x; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeModifyByHelper_NamesInjectedEventScope()
    // CLAIM: (D14) The same for an OnBeforeModifyEvent subscriber, the modify in a procedure of the test codeunit.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D14');
        asserterror begin
            HelperModifies();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeDeleteByHelper_NamesInjectedEventScope()
    // CLAIM: (D15) The same for an OnBeforeDeleteEvent subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D15');
        asserterror begin
            HelperDeletes();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeRenameByHelper_NamesInjectedEventScope()
    // CLAIM: (D16) The same for an OnBeforeRenameEvent subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D16');
        asserterror begin
            HelperRenames();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Database_BeforeValidateByHelper_NamesInjectedEventScope()
    // CLAIM: (D17) The same for the table field's OnBeforeValidateEvent subscriber.
    var
        Observer: Codeunit "Probe Observer";
        Returned: Text;
    begin
        Initialize('D17');
        asserterror begin
            HelperValidates();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TryFunctionWrite; text=Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction.; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Page_OnAfterValidateEvent_NamesInjectedEventScopeInValidationError()
    // CLAIM: (D18) An own page's OnAfterValidateEvent subscriber of a control that uses the TryFunction, the value set through a TestPage
    //   in the test method: raises TestValidation, whose message carries the TryFunctionWrite text naming InjectedEventMethodScope.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "RPT HEN Card";
        Returned: Text;
    begin
        Initialize('D18');
        asserterror begin
            Card.OpenNew();
            Card.Tag.SetValue('validated');
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TestValidation; text=Validation error for Field: Tag,  Message = ''Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction. (Select Refresh to discard errors)''; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Page_OnBeforeValidateEvent_NamesInjectedEventScopeInValidationError()
    // CLAIM: (D19) An own page's OnBeforeValidateEvent subscriber of a control that uses the TryFunction, the value set through a TestPage
    //   in the test method: raises TestValidation, whose message carries the TryFunctionWrite text naming InjectedEventMethodScope.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "RPT HEN Card";
        Returned: Text;
    begin
        Initialize('D19');
        asserterror begin
            Card.OpenNew();
            Card.Tag.SetValue('validated');
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=Yes; result=-; code=TestValidation; text=Validation error for Field: Tag,  Message = ''Call to the function ''INSERT'' is not allowed inside the call to ''InjectedEventMethodScope'' when it is used as a TryFunction. (Select Refresh to discard errors)''; rows=1:stored');
        Observer.Verify();
    end;

    [Test]
    procedure Page_OnOpenPageEvent_SubscriberDoingNothing_OpensPage()
    // CLAIM: (D20) Control for D11: the same page opened the same way while its OnOpenPageEvent subscriber does nothing: no error.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "RPT HEN Card";
        Returned: Text;
    begin
        Initialize('D20');
        asserterror begin
            Card.OpenView();
            Returned := Listed();
            Error('cell done');
        end;
        Finish(Returned, Observer);
        Observer.Expect('reading', 'raised=No; result=-; code=; text=; rows=1:stored');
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

    local procedure HelperModifies()
    var
        Source: Record "RPT HEN Trigger";
    begin
        Source.Id := 1;
        Source.Insert();
        Source.Tag := 'modified';
        Source.Modify();
    end;

    local procedure HelperDeletes()
    var
        Source: Record "RPT HEN Trigger";
    begin
        Source.Id := 1;
        Source.Insert();
        Source.Delete();
    end;

    local procedure HelperRenames()
    var
        Source: Record "RPT HEN Trigger";
    begin
        Source.Id := 1;
        Source.Insert();
        Source.Rename(2);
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

    [MessageHandler]
    procedure MessageUsesTry(Message: Text[1024])
    begin
        if not TryInsert() then
            Log.SetTry(false)
        else
            Log.SetTry(true);
    end;

    [ConfirmHandler]
    procedure ConfirmRaises(Question: Text[1024]; var Reply: Boolean)
    begin
        Error('x');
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
