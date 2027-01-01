// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope
// Fixtures used: own objects in this file (names start with LT CGR)
// Area: Page.GetRecord after a modal close of a Card with one ListPart and no repeater, when the part refuses or raises.
// Probe: from al-runner issue 11616.
// What BC did (measured on 28.5): GetRecord gives the row the page stands on at the time of the close, with the values the
//   page holds, whether the close succeeded, was refused or raised, as long as RunModal returns. LookupMode does not change
//   the record. Only the returned action differs: LookupOK or OK on success, None after a refusal or an error.
// BC versions: 27, 28, 29
// Kinds: P no failure, V the part's subscriber sets AllowClose to false, TS the part's OnQueryClosePage calls Error,
//   SA the part's subscriber calls Error.
// Not measured: 27.5 and 29.0. A refusal or an error of the host page. A part error at Cancel. Page.RunModal(0, Rec) and
//   TestField.Lookup on a Card. A changed value that was never saved. A part without a row dependency (SubPageLink).

table 95330 "LT CGR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 95330 "LT CGR Log"
{
    SingleInstance = true;

    var
        Kind: Text;
        Change: Boolean;

    procedure Arm(NewKind: Text; NewChange: Boolean)
    begin
        Kind := NewKind;
        Change := NewChange;
    end;

    procedure GetKind(): Text
    begin
        exit(Kind);
    end;

    procedure GetChange(): Boolean
    begin
        exit(Change);
    end;
}

page 95330 "LT CGR Part"
{
    PageType = ListPart;
    SourceTable = "LT CGR Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT CGR Log";
    begin
        if Log.GetKind() = 'TS' then
            Error('TRIGERR');
        exit(true);
    end;
}

codeunit 95331 "LT CGR Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT CGR Part", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryClose(var Rec: Record "LT CGR Row"; var AllowClose: Boolean)
    var
        Log: Codeunit "LT CGR Log";
    begin
        if Log.GetKind() = 'V' then
            AllowClose := false;
        if Log.GetKind() = 'SA' then
            Error('SUBERR');
    end;
}

page 95331 "LT CGR Card"
{
    PageType = Card;
    SourceTable = "LT CGR Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT CGR Part") { ApplicationArea = All; }
        }
    }
}

// One test codeunit: the log codeunit is SingleInstance.
// Every test: rows 1, 2, 3 (n1, n2, n3) are committed, the Card gets row 2 by SetRecord, the handler calls Last(), on the
// Changed tests sets Name to CHG, then invokes OK.
codeunit 95332 "LT CGR Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure CardGetRec_Changed_V()
    begin
        CheckClose('V', true, true, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_Changed_TS_MH()
    begin
        CheckClose('TS', true, true, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_Changed_SA_MH()
    begin
        CheckClose('SA', true, true, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure CardGetRec_NoLookup_V()
    begin
        CheckClose('V', false, false, Action::None, 'n3');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_NoLookup_TS_MH()
    begin
        CheckClose('TS', false, false, Action::None, 'n3');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_NoLookup_SA_MH()
    begin
        CheckClose('SA', false, false, Action::None, 'n3');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure CardGetRec_NoLookup_Changed_V()
    begin
        CheckClose('V', true, false, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_NoLookup_Changed_TS_MH()
    begin
        CheckClose('TS', true, false, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler,MessageSink')]
    procedure CardGetRec_NoLookup_Changed_SA_MH()
    begin
        CheckClose('SA', true, false, Action::None, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure CardGetRec_Changed_Control()
    begin
        CheckClose('P', true, true, Action::LookupOK, 'CHG');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure CardGetRec_NoLookup_Control()
    begin
        CheckClose('P', true, false, Action::OK, 'CHG');
    end;

    local procedure CheckClose(Kind: Text; Change: Boolean; Lookup: Boolean; ExpectedAction: Action; ExpectedName: Text)
    var
        Row: Record "LT CGR Row";
        Result: Record "LT CGR Row";
        Log: Codeunit "LT CGR Log";
        Card: Page "LT CGR Card";
        Closed: Action;
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Name := 'n' + Format(I);
            Row.Insert();
        end;
        Commit();
        Log.Arm(Kind, Change);

        Result.Id := 99;
        Result.Name := 'PRE';
        Row.Get(2);
        Card.SetRecord(Row);
        Card.LookupMode(Lookup);
        asserterror begin
            Closed := Card.RunModal();
            Card.GetRecord(Result);
            Error('BACK');
        end;

        Assert.AreEqual('BACK', GetLastErrorText(), 'RunModal and GetRecord return');
        Assert.AreEqual(Format(ExpectedAction), Format(Closed), 'action of RunModal');
        Assert.AreEqual(3, Result.Id, 'Id from GetRecord');
        Assert.AreEqual(ExpectedName, Result.Name, 'Name from GetRecord');
    end;

    [ModalPageHandler]
    procedure CardHandler(var Card: TestPage "LT CGR Card")
    var
        Log: Codeunit "LT CGR Log";
    begin
        Card.Last();
        if Log.GetChange() then
            Card.Name.SetValue('CHG');
        Card.OK().Invoke();
    end;

    [MessageHandler]
    procedure MessageSink(Message: Text[1024])
    begin
    end;
}
