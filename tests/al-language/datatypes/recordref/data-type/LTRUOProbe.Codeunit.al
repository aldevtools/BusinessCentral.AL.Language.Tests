// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-integer-table-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73480 and 73481, pages 73480 and 73481, helper codeunits 73480 and 73483, test codeunits 73481, 73482
//   and 73484
// Probe (AL Runner issue 8254): RecordRef members on a RecordRef that is not open, by the way it came to be not open, and Page.Run with
//   a RecordRef as the record.
//   States (each cell builds its own RecordRef in the state): Fresh (never opened); OpenZero (after Open(0)); GetEmpty (after
//   Get(RecordId) of an empty RecordId); GetMissing (after Get(RecordId) of a RecordId of the row table whose row does not exist);
//   Closed (opened on the row table, then Close()); GetFound (control: after Get(RecordId) of a row that exists).
//   Members: Duplicate (and the Number of the duplicate), ClearMarks, FindFirst, SetLoadFields(1), AddLoadFields(1), SetRecFilter,
//   FilterGroup (read), FilterGroup(2) (set), MarkedOnly, Mark, HasFilter, GetView, Count, FieldCount, ReadPermission and Number.
//   Each cell runs in a TryFunction and records "ok: <result>" (ok alone when the member returns nothing) or "E: <GetLastErrorText> |
//   <GetLastErrorCode>". A test is State_<State>; it starts with state = what building the state returned (Get's result) and
//   number = the RecordRef's Number after it.
//   Page.Run tests (codeunit 73482): Page.Run(<card or list page>, V) and Page.RunModal(<card>, V), V a Variant holding RecRef, with RecRef open on the page's table
//   (positioned on a row, not positioned, on an empty table), Page.Run(0, V) (the table's LookupPageId is the list page), and
//   RecRef not open (never opened, after Open(0), closed, after Get of an empty RecordId and of a missing row) or open on another
//   table. The handlers record which row the page shows. The
//   RecordRef goes in through a Variant (V := RecRef; Page.Run(Id, V)); a control passes a Variant holding a Record.
//   Not probed: Page.Run(Id, RecRef) with the RecordRef itself does not compile (AL0666 under runtime 16, AL0133 "cannot convert
//   from 'RecordRef' to 'Table'" under runtime 18).
//   Already pinned elsewhere, kept here only as part of a state's row: the Fresh and Closed answers of FindFirst, SetLoadFields,
//   SetRecFilter, Count, FieldCount, ReadPermission and Number (UhUnopenedRecordRef.al), and Number, FieldCount and Count after
//   Open(0) (RfTOpen.al). CePageRun.al pins Page.Run and Page.RunModal with a Variant holding a positioned RecordRef, and that the
//   RecordRef form does not compile (must-not-compile cases 1633 and 1634); W4RecordRefGetUnopened.al pins Get of a missing
//   RecordId on a never-opened RecordRef.
//   Measured on BC 29.0 (Linux, W1, en-US session) with an invented app holding these objects, through the dev endpoint's
//   TestRunnerHub (the member tests also through a codeunit run request: the same readings); the values are that run's readings,
//   turned into Expect and Verify by convert.py verbatim. This pull request's CI gave the same values on 27.5, 28.5 and 29.0. The
//   review cells Card_Closed, Card_AfterGetEmpty and Card_AfterGetMissing were measured on a local BC 29.0.54011.57673 on
//   2026-11-28; on BC 27.5 this pull request's CI observe run 46136061483 gave the same readings (both 27.5 legs alike), so they
//   hold on every version with no version guard.
//   Facts (BC 27.5, 28.5 and 29.0):
//   - Every member above but Number fails with 'The record is not open.' (RecordNotOpened) in every state that is not open: Fresh,
//     OpenZero, GetEmpty, GetMissing and Closed, Duplicate and ClearMarks included. Number is 0 in all of them.
//   - Open(0) raises nothing. Get of an empty RecordId and of a RecordId whose row does not exist both return No and leave the
//     RecordRef not open (Number 0): Get does not open the table of the RecordId when the row is missing.
//   - GetFound (control): every member works; Duplicate gives a RecordRef on the same table.
//   - Page.Run(Id, V) with V holding an open RecordRef opens the page on the RecordRef's current row (B after FindLast; the first
//     row A when not positioned; an empty card on an empty table). The list page and Page.Run(0, V) (the LookupPageId list) do the
//     same; Page.RunModal returns LookupOK. The same as a Variant holding a Record.
//   - V holding a RecordRef never opened or after Open(0): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to
//     Microsoft.Dynamics.Nav.Runtime.INavRecordHandle.' (Conversion); open on another table: 'The table IDs do not match.'
//     (TableIdMismatch). The page does not open.
//   How the RecordRef gets into the Variant (codeunit 73482, Card_NotOpen_<Step>, AL Runner issue 10647): Page.Run(<card>, V) for the five states
//   above and ClosedOther (opened on table 73481, which is not the page's table, then Close())
//   and GetMissingOther (after Get of a RecordId of table 73481 whose row does not exist), one test for each step: V := R
//   (Assigned), R passed directly to a by-value Variant parameter (PassedByValue, and on to a second one, PassedByValueTwice), the same
//   after V := R (PassedAfterAssign), V := a function returning the RecordRef or a Variant (ReturnedRecordRef, ReturnedVariant), V := an
//   array element (ArrayOfRecordRef, ArrayOfVariant), V2 := V (VariantCopied), a ternary (Ternary), a copy
//   of R (RecordRefCopied: R2 := R; V := R2; PassedAsRecordRef: a by-value RecordRef parameter), R read back from a List or a
//   Dictionary (ListGet, ListGetResult, ListForEach, DictionaryGet, DictionaryGetResult, ListGetRange,
//   ListSetOldValue, DictionaryValues, DictionarySetOldValue), out of a Variant (TakenOutOfVariant), handed back by a var parameter
//   (VarParameterBack), through an event parameter (EventVariant, EventRecordRef) and from a copied array (ArrayCopied,
//   ArrayByValue). Every cell: the Conversion error above, no page opens.
//   Not a cell: R passed directly to a var Variant parameter does not compile (AL0133, must-not-compile case 6216).
//   Measured on a local BC 28.5.54976.60484 (Linux, W1) with an invented app holding this file; the CI of the pull request measures 27.5 and 29.0.
//   KeyIndex after Close() (codeunit 73484, AL Runner issue 8254): a RecordRef opened on the row table and closed again, then KeyIndex(1),
//   under asserterror and as a plain statement. The plain statement runs in the OnRun of codeunit 73483 called with
//   "if Codeunit.Run", the corpus form of an error that ends the test (CI cannot hold a failing test); codeunit 73484 writes
//   nothing, so Codeunit.Run is not inside a write transaction. Neighbors in the same codeunit: KeyIndex(1) on an open RecordRef
//   (control) and after Open(0) in a TryFunction. KeyIndex on a RecordRef never opened is pinned by UhUnopenedRecordRef.al
//   (Untouched_KeyIndex). Each error cell asserts the text and the code. The code RecordNotOpened is the code of every other
//   not-open cell in this file and of Untouched_KeyIndex; this pull request's CI measures it for these cells on 27.5, 28.5 and 29.0.
//   Measured on BC 28.4 (Linux, W1, a session with no client) with an invented app of the same shape (texts only):
//   - Open, KeyIndex(1): a KeyRef with FieldCount 1.
//   - Open, Close, KeyIndex(1) under asserterror: 'The record is not open.' (caught).
//   - The same without asserterror, as a plain statement in the test method: 'The record is not open.' ends the test. That local
//     reading did not use Codeunit.Run; the Codeunit.Run form here (Run returns false with that text, and the statement after
//     KeyIndex does not run) is measured by this pull request's CI on 27.5, 28.5 and 29.0.
//   - Open(0) in a TryFunction (no error), then KeyIndex(1) under asserterror: 'The record is not open.'.
//   Two more cells in codeunit 73484 (AL Runner issue 8254, a later pull request): Close() on a RecordRef never opened, then
//   KeyIndex(1); and the same Close(), then Open(0) in a TryFunction, then KeyIndex(1). Both under asserterror. Measured on BC 28.4
//   (Linux, W1, a session with no client) with an invented app (Open(0) there a plain statement, which raised no error): both
//   'The record is not open.' (RecordNotOpened), as the Open, Close and the Open(0) cells above in the same run. The TryFunction
//   form here is measured by this pull request's CI.
// BC versions: 27, 28, 29 by CI
table 73480 "LT RUO Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT RUO List";
    DrillDownPageId = "LT RUO List";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 73481 "LT RUO Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 73480 "LT RUO Card"
{
    PageType = Card;
    SourceTable = "LT RUO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 73481 "LT RUO List"
{
    PageType = List;
    SourceTable = "LT RUO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 73480 "LT RUO Probe"
{
    // Rows A and B in the row table, nothing in the other table.
    procedure Seed()
    var
        Row: Record "LT RUO Row";
        Other: Record "LT RUO Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'Alpha';
        Row.Insert();
        Row."No." := 'B';
        Row.Name := 'Beta';
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryOpenZero(var R: RecordRef)
    begin
        R.Open(0);
    end;

    // Puts R into the state; returns what building it returned.
    procedure MakeState(var R: RecordRef; State: Text): Text
    var
        Row: Record "LT RUO Row";
        Empty: RecordId;
        Id: RecordId;
    begin
        case State of
            'Fresh':
                exit('ok');
            'OpenZero':
                begin
                    if TryOpenZero(R) then
                        exit('ok');
                    exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
                end;
            'GetEmpty':
                exit(Format(R.Get(Empty)));
            'GetMissing':
                begin
                    Row."No." := 'GONE';
                    Id := Row.RecordId();
                    exit(Format(R.Get(Id)));
                end;
            'Closed':
                begin
                    R.Open(Database::"LT RUO Row");
                    R.Close();
                    exit('ok');
                end;
            'GetFound':
                begin
                    Row.Get('B');
                    Id := Row.RecordId();
                    exit(Format(R.Get(Id)));
                end;
        end;
    end;

    [TryFunction]
    local procedure TryMember(var R: RecordRef; Member: Text; var Result: Text)
    var
        R2: RecordRef;
    begin
        case Member of
            'Duplicate':
                begin
                    R2 := R.Duplicate();
                    Result := Format(R2.Number());
                end;
            'ClearMarks':
                R.ClearMarks();
            'FindFirst':
                Result := Format(R.FindFirst());
            'SetLoadFields':
                R.SetLoadFields(1);
            'AddLoadFields':
                R.AddLoadFields(1);
            'SetRecFilter':
                R.SetRecFilter();
            'FilterGroupGet':
                Result := Format(R.FilterGroup());
            'FilterGroupSet':
                R.FilterGroup(2);
            'MarkedOnly':
                Result := Format(R.MarkedOnly());
            'Mark':
                Result := Format(R.Mark());
            'HasFilter':
                Result := Format(R.HasFilter());
            'GetView':
                Result := R.GetView();
            'Count':
                Result := Format(R.Count());
            'FieldCount':
                Result := Format(R.FieldCount());
            'ReadPermission':
                Result := Format(R.ReadPermission());
            'Number':
                Result := Format(R.Number());
        end;
    end;

    procedure Outcome(Ok: Boolean; Result: Text): Text
    var
        T: Text;
    begin
        if Ok then begin
            if Result = '' then
                exit('ok');
            exit('ok: ' + Result);
        end;
        T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(T);
    end;

    // One cell: a new RecordRef in the state, then the member.
    procedure Cell(var Observer: Codeunit "Probe Observer"; State: Text; Member: Text)
    var
        R: RecordRef;
        Result: Text;
        Ok: Boolean;
    begin
        MakeState(R, State);
        ClearLastError();
        Ok := TryMember(R, Member, Result);
        Observer.Observe(Member, Outcome(Ok, Result));
    end;

    [TryFunction]
    local procedure TryNumber(var R: RecordRef; var Result: Text)
    begin
        Result := Format(R.Number());
    end;

    // The state's row: what building it returned, the Number after it, then every member.
    procedure Row(var Observer: Codeunit "Probe Observer"; State: Text)
    var
        R: RecordRef;
        Result: Text;
        Ok: Boolean;
    begin
        Seed();
        Observer.Observe('state', MakeState(R, State));
        Ok := TryNumber(R, Result);
        Observer.Observe('number', Outcome(Ok, Result));
        Cell(Observer, State, 'Duplicate');
        Cell(Observer, State, 'ClearMarks');
        Cell(Observer, State, 'FindFirst');
        Cell(Observer, State, 'SetLoadFields');
        Cell(Observer, State, 'AddLoadFields');
        Cell(Observer, State, 'SetRecFilter');
        Cell(Observer, State, 'FilterGroupGet');
        Cell(Observer, State, 'FilterGroupSet');
        Cell(Observer, State, 'MarkedOnly');
        Cell(Observer, State, 'Mark');
        Cell(Observer, State, 'HasFilter');
        Cell(Observer, State, 'GetView');
        Cell(Observer, State, 'Count');
        Cell(Observer, State, 'FieldCount');
        Cell(Observer, State, 'ReadPermission');
        Cell(Observer, State, 'Number');
    end;

    // The subscribers of the two events of codeunit 73482 (a test codeunit cannot hold them: AL0501).
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RUO Page Run Tests", 'OnPassVariant', '', false, false)]
    local procedure PassVariantSubscriber(V: Variant)
    begin
        Page.Run(Page::"LT RUO Card", V);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT RUO Page Run Tests", 'OnPassRecordRef', '', false, false)]
    local procedure PassRecordRefSubscriber(R: RecordRef)
    var
        V: Variant;
    begin
        V := R;
        Page.Run(Page::"LT RUO Card", V);
    end;
}

codeunit 73481 "LT RUO Not Open Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure State_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'Fresh');
        Observer.Expect('state', 'ok');
        Observer.Expect('number', 'ok: 0');
        Observer.Expect('Duplicate', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ClearMarks', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FindFirst', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('AddLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetRecFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupGet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupSet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('MarkedOnly', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Mark', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('HasFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('GetView', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Count', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FieldCount', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ReadPermission', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Number', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure State_OpenZero()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'OpenZero');
        Observer.Expect('state', 'ok');
        Observer.Expect('number', 'ok: 0');
        Observer.Expect('Duplicate', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ClearMarks', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FindFirst', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('AddLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetRecFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupGet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupSet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('MarkedOnly', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Mark', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('HasFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('GetView', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Count', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FieldCount', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ReadPermission', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Number', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure State_GetEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'GetEmpty');
        Observer.Expect('state', 'No');
        Observer.Expect('number', 'ok: 0');
        Observer.Expect('Duplicate', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ClearMarks', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FindFirst', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('AddLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetRecFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupGet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupSet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('MarkedOnly', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Mark', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('HasFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('GetView', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Count', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FieldCount', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ReadPermission', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Number', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure State_GetMissing()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'GetMissing');
        Observer.Expect('state', 'No');
        Observer.Expect('number', 'ok: 0');
        Observer.Expect('Duplicate', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ClearMarks', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FindFirst', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('AddLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetRecFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupGet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupSet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('MarkedOnly', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Mark', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('HasFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('GetView', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Count', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FieldCount', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ReadPermission', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Number', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure State_Closed()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'Closed');
        Observer.Expect('state', 'ok');
        Observer.Expect('number', 'ok: 0');
        Observer.Expect('Duplicate', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ClearMarks', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FindFirst', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('AddLoadFields', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('SetRecFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupGet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FilterGroupSet', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('MarkedOnly', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Mark', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('HasFilter', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('GetView', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Count', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('FieldCount', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('ReadPermission', 'E: The record is not open. | RecordNotOpened');
        Observer.Expect('Number', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure State_GetFound()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Row(Observer, 'GetFound');
        Observer.Expect('state', 'Yes');
        Observer.Expect('number', 'ok: 73480');
        Observer.Expect('Duplicate', 'ok: 73480');
        Observer.Expect('ClearMarks', 'ok');
        Observer.Expect('FindFirst', 'ok: Yes');
        Observer.Expect('SetLoadFields', 'ok');
        Observer.Expect('AddLoadFields', 'ok');
        Observer.Expect('SetRecFilter', 'ok');
        Observer.Expect('FilterGroupGet', 'ok: 0');
        Observer.Expect('FilterGroupSet', 'ok');
        Observer.Expect('MarkedOnly', 'ok: No');
        Observer.Expect('Mark', 'ok: No');
        Observer.Expect('HasFilter', 'ok: No');
        Observer.Expect('GetView', 'ok: VERSION(1) SORTING(No.)');
        Observer.Expect('Count', 'ok: 2');
        Observer.Expect('FieldCount', 'ok: 2');
        Observer.Expect('ReadPermission', 'ok: Yes');
        Observer.Expect('Number', 'ok: 73480');
        Observer.Verify();
    end;
}

codeunit 73482 "LT RUO Page Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Text;

    [PageHandler]
    procedure CardHandler(var Card: TestPage "LT RUO Card")
    begin
        Seen += 'card:' + Card."No.".Value() + ';';
    end;

    [PageHandler]
    procedure ListHandler(var List: TestPage "LT RUO List")
    begin
        Seen += 'list:' + List."No.".Value() + ';';
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var Card: TestPage "LT RUO Card")
    begin
        Seen += 'modal card:' + Card."No.".Value() + ';';
        Card.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(PageId: Integer; var V: Variant)
    begin
        Page.Run(PageId, V);
    end;

    // Page.Run(PageId, V), V a Variant holding R.
    local procedure RunCell(var Observer: Codeunit "Probe Observer"; PageId: Integer; var R: RecordRef)
    var
        V: Variant;
    begin
        V := R;
        RunVariantCell(Observer, PageId, V);
    end;

    local procedure RunVariantCell(var Observer: Codeunit "Probe Observer"; PageId: Integer; var V: Variant)
    var
        Probe: Codeunit "LT RUO Probe";
        Ok: Boolean;
    begin
        Seen := '';
        ClearLastError();
        Ok := TryRun(PageId, V);
        Observer.Observe('run', Probe.Outcome(Ok, ''));
        Observer.Observe('seen', Seen);
    end;

    // Open on the row table and positioned on row B (FindLast), the card page.
    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_OpenPositioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Row");
        R.FindLast();
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'card:B;');
        Observer.Verify();
    end;

    // Open on the row table, no Find: the card page.
    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_OpenNotPositioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Row");
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'card:A;');
        Observer.Verify();
    end;

    // Open on the row table with no rows: the card page.
    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_OpenEmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        Row: Record "LT RUO Row";
        R: RecordRef;
    begin
        Probe.Seed();
        Row.DeleteAll();
        R.Open(Database::"LT RUO Row");
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'card:;');
        Observer.Verify();
    end;

    // Open on the row table and positioned on row B: the list page.
    [Test]
    [HandlerFunctions('ListHandler')]
    procedure List_OpenPositioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Row");
        R.FindLast();
        RunCell(Observer, Page::"LT RUO List", R);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'list:B;');
        Observer.Verify();
    end;

    // Page.Run(0, V), V a Variant holding the RecordRef: the table's LookupPageId is the list page.
    [Test]
    [HandlerFunctions('ListHandler')]
    procedure PageZero_OpenPositioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Row");
        R.FindLast();
        RunCell(Observer, 0, R);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'list:B;');
        Observer.Verify();
    end;

    // Page.RunModal with a RecordRef positioned on row B: the card page; also the action it returns.
    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure CardModal_OpenPositioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
        V: Variant;
        Result: Action;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Row");
        R.FindLast();
        V := R;
        Seen := '';
        Result := Page.RunModal(Page::"LT RUO Card", V);
        Observer.Observe('action', Format(Result));
        Observer.Observe('seen', Seen);
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('seen', 'modal card:B;');
        Observer.Verify();
    end;

    // Control: a Variant holding a Record positioned on row B, the card page.
    [Test]
    [HandlerFunctions('CardHandler')]
    procedure Card_VariantRecord()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        Row: Record "LT RUO Row";
        V: Variant;
    begin
        Probe.Seed();
        Row.FindLast();
        V := Row;
        RunVariantCell(Observer, Page::"LT RUO Card", V);
        Observer.Expect('run', 'ok');
        Observer.Expect('seen', 'card:B;');
        Observer.Verify();
    end;

    // A RecordRef never opened: the card page (no handler: the page is not expected to open).
    [Test]
    procedure Card_NeverOpened()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    // A RecordRef after Open(0): the card page (no handler).
    [Test]
    procedure Card_AfterOpenZero()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(0);
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    // A RecordRef open on another table than the page's: the card page (no handler).
    [Test]
    procedure Card_OtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        R.Open(Database::"LT RUO Other");
        RunCell(Observer, Page::"LT RUO Card", R);
        Observer.Expect('run', 'E: The table IDs do not match. | TableIdMismatch');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    // A RecordRef in the state State (closed, after Get of an empty RecordId, after Get of a missing row): the card page, no handler.
    local procedure StateCell(var Observer: Codeunit "Probe Observer"; State: Text)
    var
        Probe: Codeunit "LT RUO Probe";
        R: RecordRef;
    begin
        Probe.Seed();
        Observer.Observe('state', Probe.MakeState(R, State));
        RunCell(Observer, Page::"LT RUO Card", R);
    end;

    [Test]
    procedure Card_Closed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StateCell(Observer, 'Closed');
        Observer.Expect('state', 'ok');
        Observer.Expect('run', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AfterGetEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StateCell(Observer, 'GetEmpty');
        Observer.Expect('state', 'No');
        Observer.Expect('run', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AfterGetMissing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StateCell(Observer, 'GetMissing');
        Observer.Expect('state', 'No');
        Observer.Expect('run', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    // How the RecordRef gets into the Variant (AL Runner issue 10647): V := R (control), or another step, for each state that is
    // not open. ClosedOther: opened on table 73481, which is not the page's table, then Close().
    // GetMissingOther: after Get of a RecordId of table 73481 whose row does not exist.
    [TryFunction]
    local procedure TryRunByValue(V: Variant)
    begin
        Page.Run(Page::"LT RUO Card", V);
    end;

    [TryFunction]
    local procedure TryPassOn(V: Variant)
    begin
        PassOn(V);
    end;

    local procedure PassOn(V: Variant)
    begin
        Page.Run(Page::"LT RUO Card", V);
    end;

    local procedure RefOf(var R: RecordRef): RecordRef
    begin
        exit(R);
    end;

    local procedure VariantOf(var R: RecordRef): Variant
    begin
        exit(R);
    end;

    // V := R.
    local procedure RunAssigned(var R: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := R;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // R passed directly to a by-value Variant parameter, which runs Page.Run.
    local procedure RunPassedByValue(var R: RecordRef): Boolean
    begin
        exit(TryRunByValue(R));
    end;

    // R passed directly to a by-value Variant parameter, and that parameter on to another.
    local procedure RunPassedByValueTwice(var R: RecordRef): Boolean
    begin
        exit(TryPassOn(R));
    end;

    // V := R first, then R itself (not V) passed directly to a by-value Variant parameter.
    local procedure RunPassedAfterAssign(var R: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := R;
        exit(TryRunByValue(R));
    end;

    // V := a function that returns the RecordRef.
    local procedure RunReturnedRecordRef(var R: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := RefOf(R);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := a function that returns a Variant and ends with exit(R).
    local procedure RunReturnedVariant(var R: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := VariantOf(R);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := element 1 of an array of RecordRef.
    local procedure RunArrayOfRecordRef(var R: RecordRef): Boolean
    var
        V: Variant;
        Refs: array[2] of RecordRef;
    begin
        Refs[1] := R;
        V := Refs[1];
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // element 1 of an array of Variant := R, then V := that element.
    local procedure RunArrayOfVariant(var R: RecordRef): Boolean
    var
        V: Variant;
        Variants: array[2] of Variant;
    begin
        Variants[1] := R;
        V := Variants[1];
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := R, then V2 := V.
    local procedure RunVariantCopied(var R: RecordRef): Boolean
    var
        V: Variant;
        V2: Variant;
    begin
        V := R;
        V2 := V;
        exit(TryRun(Page::"LT RUO Card", V2));
    end;

    // V := a ternary, both arms R.
    local procedure RunTernary(var R: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := Seen = '' ? R : R;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // R2 := R, then V := R2.
    local procedure RunRecordRefCopied(var R: RecordRef): Boolean
    var
        R2: RecordRef;
        V: Variant;
    begin
        R2 := R;
        V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // R passed to a by-value RecordRef parameter P, then V := P.
    local procedure RunPassedAsRecordRef(var R: RecordRef): Boolean
    begin
        exit(AssignAndRun(R));
    end;

    local procedure AssignAndRun(P: RecordRef): Boolean
    var
        V: Variant;
    begin
        V := P;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // L.Get(1, R2), L a List of [RecordRef] holding R, then V := R2.
    local procedure RunListGet(var R: RecordRef): Boolean
    var
        L: List of [RecordRef];
        R2: RecordRef;
        V: Variant;
    begin
        L.Add(R);
        L.Get(1, R2);
        V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := L.Get(1).
    local procedure RunListGetResult(var R: RecordRef): Boolean
    var
        L: List of [RecordRef];
        V: Variant;
    begin
        L.Add(R);
        V := L.Get(1);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // foreach R2 in L, then V := R2.
    local procedure RunListForEach(var R: RecordRef): Boolean
    var
        L: List of [RecordRef];
        R2: RecordRef;
        V: Variant;
    begin
        L.Add(R);
        foreach R2 in L do
            V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // D.Get(1, R2), D a Dictionary of [Integer, RecordRef] holding R, then V := R2.
    local procedure RunDictionaryGet(var R: RecordRef): Boolean
    var
        D: Dictionary of [Integer, RecordRef];
        R2: RecordRef;
        V: Variant;
    begin
        D.Add(1, R);
        D.Get(1, R2);
        V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := D.Get(1).
    local procedure RunDictionaryGetResult(var R: RecordRef): Boolean
    var
        D: Dictionary of [Integer, RecordRef];
        V: Variant;
    begin
        D.Add(1, R);
        V := D.Get(1);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // CopyArray of an array of RecordRef, then V := element 1 of the copy.
    local procedure RunArrayCopied(var R: RecordRef): Boolean
    var
        Refs: array[2] of RecordRef;
        Copied: array[2] of RecordRef;
        V: Variant;
    begin
        Refs[1] := R;
        CopyArray(Copied, Refs, 1);
        V := Copied[1];
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // An array of RecordRef passed by value to parameter X, then V := X[1].
    local procedure RunArrayByValue(var R: RecordRef): Boolean
    var
        Refs: array[2] of RecordRef;
    begin
        Refs[1] := R;
        exit(ElementAndRun(Refs));
    end;

    local procedure ElementAndRun(X: array[2] of RecordRef): Boolean
    var
        V: Variant;
    begin
        V := X[1];
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := element 1 of L.GetRange(1, 1).
    local procedure RunListGetRange(var R: RecordRef): Boolean
    var
        L: List of [RecordRef];
        V: Variant;
    begin
        L.Add(R);
        V := L.GetRange(1, 1).Get(1);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // L.Set(1, New, Old) hands back R as the old value, then V := Old.
    local procedure RunListSetOldValue(var R: RecordRef): Boolean
    var
        L: List of [RecordRef];
        New: RecordRef;
        Old: RecordRef;
        V: Variant;
    begin
        L.Add(R);
        L.Set(1, New, Old);
        V := Old;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V := element 1 of D.Values().
    local procedure RunDictionaryValues(var R: RecordRef): Boolean
    var
        D: Dictionary of [Integer, RecordRef];
        V: Variant;
    begin
        D.Add(1, R);
        V := D.Values().Get(1);
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // D.Set(1, New, Old) hands back R as the old value, then V := Old.
    local procedure RunDictionarySetOldValue(var R: RecordRef): Boolean
    var
        D: Dictionary of [Integer, RecordRef];
        New: RecordRef;
        Old: RecordRef;
        V: Variant;
    begin
        D.Add(1, R);
        D.Set(1, New, Old);
        V := Old;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // V2 := R, R2 := V2, then V := R2.
    local procedure RunTakenOutOfVariant(var R: RecordRef): Boolean
    var
        V2: Variant;
        R2: RecordRef;
        V: Variant;
    begin
        V2 := R;
        R2 := V2;
        V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    // a var RecordRef parameter that takes R in the callee, then V := the caller's variable.
    local procedure RunVarParameterBack(var R: RecordRef): Boolean
    var
        R2: RecordRef;
        V: Variant;
    begin
        HandOut(R, R2);
        V := R2;
        exit(TryRun(Page::"LT RUO Card", V));
    end;

    local procedure HandOut(var Source: RecordRef; var Target: RecordRef)
    begin
        Target := Source;
    end;

    // R passed to a by-value Variant parameter of an event; the subscriber runs Page.Run.
    local procedure RunEventVariant(var R: RecordRef): Boolean
    begin
        exit(TryRaiseVariant(R));
    end;

    [TryFunction]
    local procedure TryRaiseVariant(var R: RecordRef)
    begin
        OnPassVariant(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPassVariant(V: Variant)
    begin
    end;

    // R passed to a by-value RecordRef parameter of an event; the subscriber does V := R and runs Page.Run.
    local procedure RunEventRecordRef(var R: RecordRef): Boolean
    begin
        exit(TryRaiseRecordRef(R));
    end;

    [TryFunction]
    local procedure TryRaiseRecordRef(var R: RecordRef)
    begin
        OnPassRecordRef(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPassRecordRef(R: RecordRef)
    begin
    end;

    local procedure RunStep(Step: Text; var R: RecordRef): Boolean
    begin
        case Step of
            'Assigned':
                exit(RunAssigned(R));
            'PassedByValue':
                exit(RunPassedByValue(R));
            'PassedByValueTwice':
                exit(RunPassedByValueTwice(R));
            'PassedAfterAssign':
                exit(RunPassedAfterAssign(R));
            'ReturnedRecordRef':
                exit(RunReturnedRecordRef(R));
            'ReturnedVariant':
                exit(RunReturnedVariant(R));
            'ArrayOfRecordRef':
                exit(RunArrayOfRecordRef(R));
            'ArrayOfVariant':
                exit(RunArrayOfVariant(R));
            'VariantCopied':
                exit(RunVariantCopied(R));
            'Ternary':
                exit(RunTernary(R));
            'RecordRefCopied':
                exit(RunRecordRefCopied(R));
            'PassedAsRecordRef':
                exit(RunPassedAsRecordRef(R));
            'ListGet':
                exit(RunListGet(R));
            'ListGetResult':
                exit(RunListGetResult(R));
            'ListForEach':
                exit(RunListForEach(R));
            'DictionaryGet':
                exit(RunDictionaryGet(R));
            'DictionaryGetResult':
                exit(RunDictionaryGetResult(R));
            'ArrayCopied':
                exit(RunArrayCopied(R));
            'ArrayByValue':
                exit(RunArrayByValue(R));
            'ListGetRange':
                exit(RunListGetRange(R));
            'ListSetOldValue':
                exit(RunListSetOldValue(R));
            'DictionaryValues':
                exit(RunDictionaryValues(R));
            'DictionarySetOldValue':
                exit(RunDictionarySetOldValue(R));
            'TakenOutOfVariant':
                exit(RunTakenOutOfVariant(R));
            'VarParameterBack':
                exit(RunVarParameterBack(R));
            'EventVariant':
                exit(RunEventVariant(R));
            'EventRecordRef':
                exit(RunEventRecordRef(R));
        end;
    end;

    local procedure StepCell(var Observer: Codeunit "Probe Observer"; Step: Text; State: Text)
    var
        Probe: Codeunit "LT RUO Probe";
        Other: Record "LT RUO Other";
        R: RecordRef;
        Id: RecordId;
    begin
        case State of
            'ClosedOther':
                begin
                    R.Open(Database::"LT RUO Other");
                    R.Close();
                end;
            'GetMissingOther':
                begin
                    Other.Id := 1;
                    Id := Other.RecordId();
                    if R.Get(Id) then
                        Error('found');
                end;
            else
                Probe.MakeState(R, State);
        end;
        Seen := '';
        ClearLastError();
        Observer.Observe(State, Probe.Outcome(RunStep(Step, R), ''));
        Observer.Observe(State + '|seen', Seen);
    end;

    local procedure StepRow(var Observer: Codeunit "Probe Observer"; Step: Text)
    var
        Probe: Codeunit "LT RUO Probe";
    begin
        Probe.Seed();
        StepCell(Observer, Step, 'Fresh');
        StepCell(Observer, Step, 'OpenZero');
        StepCell(Observer, Step, 'Closed');
        StepCell(Observer, Step, 'GetEmpty');
        StepCell(Observer, Step, 'GetMissing');
        StepCell(Observer, Step, 'ClosedOther');
        StepCell(Observer, Step, 'GetMissingOther');
    end;

    [Test]
    procedure Card_NotOpen_Assigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'Assigned');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_PassedByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'PassedByValue');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_PassedByValueTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'PassedByValueTwice');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_PassedAfterAssign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'PassedAfterAssign');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ReturnedRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ReturnedRecordRef');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ReturnedVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ReturnedVariant');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ArrayOfRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ArrayOfRecordRef');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ArrayOfVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ArrayOfVariant');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_VariantCopied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'VariantCopied');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_Ternary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'Ternary');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_RecordRefCopied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'RecordRefCopied');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_PassedAsRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'PassedAsRecordRef');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ListGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ListGet');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ListGetResult()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ListGetResult');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ListForEach()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ListForEach');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_DictionaryGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'DictionaryGet');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_DictionaryGetResult()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'DictionaryGetResult');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ArrayCopied()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ArrayCopied');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ArrayByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ArrayByValue');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ListGetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ListGetRange');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_ListSetOldValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'ListSetOldValue');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_DictionaryValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'DictionaryValues');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_DictionarySetOldValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'DictionarySetOldValue');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_TakenOutOfVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'TakenOutOfVariant');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_VarParameterBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'VarParameterBack');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_EventVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'EventVariant');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NotOpen_EventRecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StepRow(Observer, 'EventRecordRef');
        Observer.Expect('Fresh', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Fresh|seen', '');
        Observer.Expect('OpenZero', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('OpenZero|seen', '');
        Observer.Expect('Closed', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('Closed|seen', '');
        Observer.Expect('GetEmpty', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetEmpty|seen', '');
        Observer.Expect('GetMissing', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissing|seen', '');
        Observer.Expect('ClosedOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('ClosedOther|seen', '');
        Observer.Expect('GetMissingOther', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordRef to Microsoft.Dynamics.Nav.Runtime.INavRecordHandle. | Conversion');
        Observer.Expect('GetMissingOther|seen', '');
        Observer.Verify();
    end;
}

// local object: runs KeyIndex(1) on a closed RecordRef as a plain statement in its OnRun, so the error ends a Codeunit.Run call.
codeunit 73483 "LT RUO Closed KeyIndex Run"
{
    var
        Reached: Text;

    trigger OnRun()
    var
        R: RecordRef;
        KR: KeyRef;
    begin
        Reached := 'no';
        R.Open(Database::"LT RUO Row");
        R.Close();
        KR := R.KeyIndex(1);
        Reached := 'yes: ' + Format(KR.FieldCount());
    end;

    procedure ReachedAfter(): Text
    begin
        exit(Reached);
    end;
}

// KeyIndex(1) after Close() (AL Runner issue 8254). Writes nothing, so "if Codeunit.Run" is not inside a write transaction.
codeunit 73484 "LT RUO Closed KeyIndex Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryOpenZero(var R: RecordRef)
    begin
        R.Open(0);
    end;

    // Control: KeyIndex(1) on a RecordRef open on the row table.
    [Test]
    procedure RecordRef_KeyIndex_Open_ReturnsPrimaryKey()
    var
        Observer: Codeunit "Probe Observer";
        R: RecordRef;
        KR: KeyRef;
    begin
        R.Open(Database::"LT RUO Row");
        KR := R.KeyIndex(1);
        Observer.Observe('fieldcount', Format(KR.FieldCount()));
        Observer.Expect('fieldcount', '1');
        Observer.Verify();
    end;

    // Open, Close, then KeyIndex(1) under asserterror.
    [Test]
    procedure RecordRef_KeyIndex_AfterClose_AssertError_NotOpen()
    var
        Observer: Codeunit "Probe Observer";
        R: RecordRef;
        KR: KeyRef;
    begin
        R.Open(Database::"LT RUO Row");
        R.Close();
        asserterror KR := R.KeyIndex(1);
        Observer.Observe('keyindex|text', GetLastErrorText());
        Observer.Observe('keyindex|code', GetLastErrorCode());
        Observer.Expect('keyindex|text', 'The record is not open.');
        Observer.Expect('keyindex|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    // Open, Close, then KeyIndex(1) as a plain statement: the error ends the Codeunit.Run call of codeunit 73483.
    [Test]
    procedure RecordRef_KeyIndex_AfterClose_Plain_EndsRun()
    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "LT RUO Closed KeyIndex Run";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := Runner.Run();
        Observer.Observe('run', Format(Ok));
        Observer.Observe('run|text', GetLastErrorText());
        Observer.Observe('run|code', GetLastErrorCode());
        Observer.Observe('reached', Runner.ReachedAfter());
        Observer.Expect('run', 'No');
        Observer.Expect('run|text', 'The record is not open.');
        Observer.Expect('run|code', 'RecordNotOpened');
        Observer.Expect('reached', 'no');
        Observer.Verify();
    end;

    // Open(0) in a TryFunction, then KeyIndex(1) under asserterror.
    [Test]
    procedure RecordRef_KeyIndex_AfterOpenZero_AssertError_NotOpen()
    var
        Observer: Codeunit "Probe Observer";
        R: RecordRef;
        KR: KeyRef;
    begin
        Observer.Observe('open0', Format(TryOpenZero(R)));
        asserterror KR := R.KeyIndex(1);
        Observer.Observe('keyindex|text', GetLastErrorText());
        Observer.Observe('keyindex|code', GetLastErrorCode());
        Observer.Expect('open0', 'Yes');
        Observer.Expect('keyindex|text', 'The record is not open.');
        Observer.Expect('keyindex|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    // Close() on a RecordRef never opened, then KeyIndex(1) under asserterror.
    [Test]
    procedure RecordRef_KeyIndex_CloseNeverOpened_AssertError_NotOpen()
    var
        Observer: Codeunit "Probe Observer";
        R: RecordRef;
        KR: KeyRef;
    begin
        R.Close();
        asserterror KR := R.KeyIndex(1);
        Observer.Observe('keyindex|text', GetLastErrorText());
        Observer.Observe('keyindex|code', GetLastErrorCode());
        Observer.Expect('keyindex|text', 'The record is not open.');
        Observer.Expect('keyindex|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    // Close() on a RecordRef never opened, then Open(0) in a TryFunction, then KeyIndex(1) under asserterror.
    [Test]
    procedure RecordRef_KeyIndex_CloseNeverOpened_OpenZero_AssertError_NotOpen()
    var
        Observer: Codeunit "Probe Observer";
        R: RecordRef;
        KR: KeyRef;
    begin
        R.Close();
        Observer.Observe('open0', Format(TryOpenZero(R)));
        asserterror KR := R.KeyIndex(1);
        Observer.Observe('keyindex|text', GetLastErrorText());
        Observer.Observe('keyindex|code', GetLastErrorCode());
        Observer.Expect('open0', 'Yes');
        Observer.Expect('keyindex|text', 'The record is not open.');
        Observer.Expect('keyindex|code', 'RecordNotOpened');
        Observer.Verify();
    end;
}
