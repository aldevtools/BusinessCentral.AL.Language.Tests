// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473SaveObjects.al
// Probe: al-runner pull request 12473, review round 3: where an error goes when the platform saves a typed row, raised by
//   the page's OnModifyRecord (FieldError, failed Get) or by a page OnModifyRecordEvent subscriber (Error, TestField).
// Traces: act/other = the error after the action (NOERR = none), subs/acted = subscriber and action runs so far,
//   vec = ValidationErrorCount, close = the error after Close, stored = Txt of row A.
// Not measured: FieldError or a failed Get inside a subscriber; a subscriber with an action on its own page; a Document or
//   ListPlus page; OnQueryClosePage together with the error; a page opened by RunModal for the subscriber cells.
// Not explained by these cells: the subscriber runs again at Close for TestField and Error(''), not for Error('boom').
// Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 87513 "RVQ S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ S Log";
        Res: Text;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E01TrapCardFieldError()
    begin
        Trapped(true, 1, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E02TrapCardGetFail()
    begin
        Trapped(true, 2, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E03TrapListFieldError()
    begin
        Trapped(false, 1, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E04TrapListGetFail()
    begin
        Trapped(false, 2, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('CardHandler')]
    procedure E05HandlerCardFieldError()
    begin
        Handled(true, 1, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a run:NOERR');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('CardHandler')]
    procedure E06HandlerCardGetFail()
    begin
        Handled(true, 2, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a run:NOERR');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ListHandler')]
    procedure E07HandlerListFieldError()
    begin
        Handled(false, 1, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a run:NOERR');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ListHandler')]
    procedure E08HandlerListGetFail()
    begin
        Handled(false, 2, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a run:NOERR');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E09OpenedCardFieldError()
    begin
        Opened(true, 1, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure E10OpenedListGetFail()
    begin
        Opened(false, 2, 'act:NOERR subs=0 acted=0 vec=1 close:NOERR stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M01CardError()
    begin
        Subscriber(true, 3, 'other:NOERR subs=1 acted=1 stored=a vec=1 close:NOERR subs=1 acted=1 stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M02CardTestField()
    begin
        Subscriber(true, 4, 'other:NOERR subs=1 acted=1 stored=a vec=1 close:NOERR subs=2 acted=1 stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M03CardErrorEmpty()
    begin
        Subscriber(true, 5, 'other:NOERR subs=1 acted=1 stored=a vec=0 close:NOERR subs=2 acted=1 stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M04ListError()
    begin
        Subscriber(false, 3, 'other:NOERR subs=1 acted=1 stored=a vec=1 close:NOERR subs=1 acted=1 stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M05ListTestField()
    begin
        Subscriber(false, 4, 'other:NOERR subs=1 acted=1 stored=a vec=1 close:NOERR subs=2 acted=1 stored=a');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure M06ListErrorEmpty()
    begin
        Subscriber(false, 5, 'other:NOERR subs=1 acted=1 stored=a vec=0 close:NOERR subs=2 acted=1 stored=a');
    end;

    [PageHandler]
    procedure CardHandler(var Card: TestPage "RVQ S Card")
    begin
        DriveCard(Card);
    end;

    [PageHandler]
    procedure ListHandler(var List: TestPage "RVQ S List")
    begin
        DriveList(List);
    end;

    local procedure Rows()
    var
        Row: Record "RVQ S Row";
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Txt := 'a';
        Row.Insert();
        Row."No." := 'B';
        Row.Insert();
        Commit();
    end;

    local procedure Stored(): Text
    var
        Row: Record "RVQ S Row";
    begin
        if Row.Get('A') then
            exit(Row.Txt);
        exit('gone');
    end;

    // the typed page's own action, then Close
    local procedure DriveCard(var Card: TestPage "RVQ S Card")
    begin
        Card.Txt.SetValue('typed');
        ClearLastError();
        Res := 'act:';
        asserterror
        begin
            Card.Act.Invoke();
            Error('NOERR');
        end;
        Res += GetLastErrorText() + ' ' + Log.Counts();
        Res += StrSubstNo(' vec=%1', Card.ValidationErrorCount());
        ClearLastError();
        Res += ' close:';
        asserterror
        begin
            Card.Close();
            Error('NOERR');
        end;
        Res += GetLastErrorText() + ' stored=' + Stored();
    end;

    local procedure DriveList(var List: TestPage "RVQ S List")
    begin
        List.Txt.SetValue('typed');
        ClearLastError();
        Res := 'act:';
        asserterror
        begin
            List.Act.Invoke();
            Error('NOERR');
        end;
        Res += GetLastErrorText() + ' ' + Log.Counts();
        Res += StrSubstNo(' vec=%1', List.ValidationErrorCount());
        ClearLastError();
        Res += ' close:';
        asserterror
        begin
            List.Close();
            Error('NOERR');
        end;
        Res += GetLastErrorText() + ' stored=' + Stored();
    end;

    local procedure Trapped(OnCard: Boolean; Kind: Integer; Expected: Text)
    var
        Card: TestPage "RVQ S Card";
        List: TestPage "RVQ S List";
        Row: Record "RVQ S Row";
    begin
        Rows();
        Log.SetRaise(Kind);
        if OnCard then begin
            Card.Trap();
            Row.Get('A');
            Page.Run(Page::"RVQ S Card", Row);
            DriveCard(Card);
        end else begin
            List.Trap();
            Page.Run(Page::"RVQ S List");
            DriveList(List);
        end;
        Log.SetRaise(0);
        Assert.AreEqual(Expected, Res, 'trapped page');
    end;

    local procedure Handled(OnCard: Boolean; Kind: Integer; Expected: Text)
    var
        Row: Record "RVQ S Row";
        After: Text;
    begin
        Rows();
        Log.SetRaise(Kind);
        ClearLastError();
        Commit();
        asserterror
        begin
            if OnCard then begin
                Row.Get('A');
                Page.Run(Page::"RVQ S Card", Row);
            end else
                Page.Run(Page::"RVQ S List");
            Error('NOERR');
        end;
        After := GetLastErrorText();
        Log.SetRaise(0);
        Assert.AreEqual(Expected, Res + ' run:' + After, 'handled page');
    end;

    local procedure Opened(OnCard: Boolean; Kind: Integer; Expected: Text)
    var
        Card: TestPage "RVQ S Card";
        List: TestPage "RVQ S List";
    begin
        Rows();
        Log.SetRaise(Kind);
        if OnCard then begin
            Card.OpenEdit();
            Card.GoToKey('A');
            DriveCard(Card);
        end else begin
            List.OpenEdit();
            DriveList(List);
        end;
        Log.SetRaise(0);
        Assert.AreEqual(Expected, Res, 'opened page');
    end;

    // a raising OnModifyRecordEvent subscriber, then an action on another page
    local procedure Subscriber(OnCard: Boolean; Kind: Integer; Expected: Text)
    var
        Card: TestPage "RVQ S Sub Card";
        List: TestPage "RVQ S Sub List";
        Other: TestPage "RVQ S Other";
        Actual: Text;
    begin
        Rows();
        if OnCard then begin
            Card.OpenEdit();
            Card.GoToKey('A');
        end else
            List.OpenEdit();
        Other.OpenEdit();
        Log.SetRaise(Kind);
        if OnCard then
            Card.Txt.SetValue('typed')
        else
            List.Txt.SetValue('typed');
        ClearLastError();
        Actual := 'other:';
        asserterror
        begin
            Other.Act.Invoke();
            Error('NOERR');
        end;
        Actual += StrSubstNo('%1 %2 stored=%3', GetLastErrorText(), Log.Counts(), Stored());
        if OnCard then
            Actual += StrSubstNo(' vec=%1', Card.ValidationErrorCount())
        else
            Actual += StrSubstNo(' vec=%1', List.ValidationErrorCount());
        ClearLastError();
        Actual += ' close:';
        asserterror
        begin
            if OnCard then
                Card.Close()
            else
                List.Close();
            Error('NOERR');
        end;
        Actual += StrSubstNo('%1 %2 stored=%3', GetLastErrorText(), Log.Counts(), Stored());
        Log.SetRaise(0);
        Assert.AreEqual(Expected, Actual, 'subscriber');
    end;
}
