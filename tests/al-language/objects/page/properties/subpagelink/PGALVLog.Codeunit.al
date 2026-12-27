// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 64740 64741 64742, log codeunit 64743, part pages 64744..64747, host pages
//   64748..64752, test codeunit 64753
// Probe (values from the CI runs on BC 27.5, 28.5 and 29.0, the same on all three). Area: a part whose link value fails its validation when the host opens on a row without lines. Pinned only for a
//   Document host and a part with both AutoSplitKey and DelayedInsert or neither (pages/parts/QjPartPropagation.al:3766
//   QT_ValPartSplit_Empty_Last_KeyValidateErrors, :3825): the error is swallowed, OnNewRecord and OnAfterGetCurrRecord run once on the
//   stamped line, Last() answers No and a write raises TestRowNotFound. Not pinned: a Card host, a ListPlus host, a part with only
//   AutoSplitKey or only DelayedInsert, and a part linked through Provider to a part that shows no row, whose link field validation fails
//   for the blank value (Page.Run of a Card on a new header, al-runner issue 7392).
// Steps: open (OpenEdit and GoToKey, or Page.Run with a PageHandler), Last() on the part, SetValue on the part, Close; the stored lines.
// Observed: ok or the error text and code of each step, and the log (V = the link field's OnValidate in the table, NEW/AGCR = the part's
//   OnNewRecord and OnAfterGetCurrRecord, I = the table's OnInsert).
// local object: the part shapes, their links and the failing link validation are what the test checks
// Not kept: the Card whose linked part follows a Provider part on a header without lines (OpenEdit, and Page.Run with a PageHandler)
//   ends on BC 27.5, 28.5 and 29.0 with "Unexpected CLR exception thrown.: Microsoft.Dynamics.Framework.UI.FormAbortException: Page
//   <caption> has to close.", which a TryFunction does not catch, so those two tests could not record values.
// Second part (tests Shape_*, tables, log, pages and events "PGA LV Shape ..." and the other objects behind the test codeunit; values from BC
//   28.5, checked by the CI on 27.5, 28.5 and 29.0). Area: the same failing link value with one changed fact per test: page type of the host, AutoSplitKey
//   and DelayedInsert, the part and its control, code on the host and on the part, the kind of the error and what OnValidate did before it, the
//   number of hosts and parts, the way the page opens, and the calls afterwards.
//   One step differs between the versions: GoToKey onto the row the host stands on, after a line was inserted (Shape_*_LineInserted_GoToSame).
//   BC 29.0 build 54011.55816, which the CI uses, reads the part again and shows the line; 27.5, 28.5 and the newer 29.0 build 54011.60511
//   (local run) do not.
// A second link on a field outside the key of the part's table (Shape_CardTwoLinks_SecondLinkNotValidated) never runs that field's OnValidate, so
//   nothing fails there. Two links on key fields (Shape_*_TwoKeyLinks_*) are validated in the order of the primary key until the first one fails.
// Not kept, because BC ends the test with "Unexpected CLR exception thrown.", which neither a TryFunction nor asserterror catches:
//   - FormAbortException "Page <caption> has to close.": OnValidate fails with TestField or a division by zero; after the failed link value
//     OnNewRecord or OnAfterGetCurrRecord of the part fails with TestField; the host opens with OpenNew;
//   - RowEntryCollectionException "New item cannot be inserted or added to this collection, because the binding manager does not allow this.":
//     the host moves to another row (GoToKey or Next) after the failed link value, or from a row whose stored line the part shows to one
//     whose link value fails.
// BC versions: 27, 28, 29

table 64740 "PGA LV Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 64741 "PGA LV Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Log";
            begin
                Log.Add('V(' + "Head Code" + ' ln=' + Format("Line No.") + ')');
                if Log.Fail() then
                    Error('The link value %1 is refused.', "Head Code");
            end;
        }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('I(' + "Head Code" + ' ' + Format("Line No.") + ')');
    end;
}

table 64742 "PGA LV Filter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Log";
            begin
                Log.Add('FV(' + "Head Code" + ' ln=' + Format("Line No.") + ')');
                TestField("Line No.");
            end;
        }
        field(3; "Filter No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.", "Filter No.") { Clustered = true; }
    }
}

codeunit 64743 "PGA LV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FailLink: Boolean;

    procedure Reset(NewFail: Boolean)
    begin
        Entries := '';
        FailLink := NewFail;
    end;

    procedure Fail(): Boolean
    begin
        exit(FailLink);
    end;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 64744 "PGA LV Part Split"
{
    PageType = ListPart;
    SourceTable = "PGA LV Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;
}

page 64745 "PGA LV Part Delayed"
{
    PageType = ListPart;
    SourceTable = "PGA LV Line";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;
}

page 64746 "PGA LV Part Both"
{
    PageType = ListPart;
    SourceTable = "PGA LV Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('P.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;
}

page 64747 "PGA LV Filter Part"
{
    PageType = ListPart;
    SourceTable = "PGA LV Filter";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('F.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Log";
    begin
        Log.Add('F.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;
}

page 64748 "PGA LV Card Split"
{
    PageType = Card;
    SourceTable = "PGA LV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 64749 "PGA LV Card Delayed"
{
    PageType = Card;
    SourceTable = "PGA LV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 64750 "PGA LV Card Both"
{
    PageType = Card;
    SourceTable = "PGA LV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 64751 "PGA LV ListPlus Both"
{
    PageType = ListPlus;
    SourceTable = "PGA LV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 64752 "PGA LV Card Provider"
{
    PageType = Card;
    SourceTable = "PGA LV Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Filters; "PGA LV Filter Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head Code" = field("Head Code"), "Line No." = field("Line No.");
                UpdatePropagation = Both;
            }
        }
    }
}

codeunit 64753 "PGA LV Link Validate Hosts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PGA LV Log";
        ShapeLog: Codeunit "PGA LV Shape Log";

    local procedure Initialize(Fail: Boolean)
    var
        Head: Record "PGA LV Head";
        Line: Record "PGA LV Line";
        Flt: Record "PGA LV Filter";
    begin
        Observer.Discard();
        Flt.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        Head.Init();
        Head."Code" := 'H1';
        Head.Insert();
        Log.Reset(Fail);
    end;

    local procedure Lines(): Text
    var
        Line: Record "PGA LV Line";
        Flt: Record "PGA LV Filter";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Head Code" + ':' + Format(Line."Line No.") + ':' + Line.Descr + ';';
            until Line.Next() = 0;
        if Flt.FindSet() then
            repeat
                Result += 'F' + Flt."Head Code" + ':' + Format(Flt."Line No.") + ':' + Format(Flt."Filter No.") + ';';
            until Flt.Next() = 0;
        exit('[' + Result + ']');
    end;

    [TryFunction]
    local procedure TryOpenCardSplit(var P: TestPage "PGA LV Card Split")
    begin
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryLastCardSplit(var P: TestPage "PGA LV Card Split"; var Result: Boolean)
    begin
        Result := P.Lines.Last();
    end;

    [TryFunction]
    local procedure TryTypeCardSplit(var P: TestPage "PGA LV Card Split")
    begin
        P.Lines.Descr.SetValue('typed');
    end;

    [Test]
    procedure CardSplit_EmptyLines_LinkValidateFails()
    var
        P: TestPage "PGA LV Card Split";
        Result: Boolean;
    begin
        Initialize(true);
        if TryOpenCardSplit(P) then
            Observer.Observe('open', 'ok')
        else
            Observer.ObserveError('open');
        Observer.Observe('log-open', Log.Take());
        if TryLastCardSplit(P, Result) then
            Observer.Observe('last', 'ok ' + Format(Result))
        else
            Observer.ObserveError('last');
        Observer.Observe('log-last', Log.Take());
        if TryTypeCardSplit(P) then
            Observer.Observe('type', 'ok')
        else
            Observer.ObserveError('type');
        Observer.Observe('log-type', Log.Take());
        P.Close();
        Observer.Observe('log-close', Log.Take());
        Observer.Observe('lines-after-close', Lines());
        Observer.Expect('open', 'ok');
        Observer.Expect('log-open', 'V(H1 ln=0) P.NEW(H1 0) P.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('lines-after-close', '[]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenCardDelayed(var P: TestPage "PGA LV Card Delayed")
    begin
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryLastCardDelayed(var P: TestPage "PGA LV Card Delayed"; var Result: Boolean)
    begin
        Result := P.Lines.Last();
    end;

    [TryFunction]
    local procedure TryTypeCardDelayed(var P: TestPage "PGA LV Card Delayed")
    begin
        P.Lines.Descr.SetValue('typed');
    end;

    [Test]
    procedure CardDelayed_EmptyLines_LinkValidateFails()
    var
        P: TestPage "PGA LV Card Delayed";
        Result: Boolean;
    begin
        Initialize(true);
        if TryOpenCardDelayed(P) then
            Observer.Observe('open', 'ok')
        else
            Observer.ObserveError('open');
        Observer.Observe('log-open', Log.Take());
        if TryLastCardDelayed(P, Result) then
            Observer.Observe('last', 'ok ' + Format(Result))
        else
            Observer.ObserveError('last');
        Observer.Observe('log-last', Log.Take());
        if TryTypeCardDelayed(P) then
            Observer.Observe('type', 'ok')
        else
            Observer.ObserveError('type');
        Observer.Observe('log-type', Log.Take());
        P.Close();
        Observer.Observe('log-close', Log.Take());
        Observer.Observe('lines-after-close', Lines());
        Observer.Expect('open', 'ok');
        Observer.Expect('log-open', 'V(H1 ln=0) P.NEW(H1 0) P.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('lines-after-close', '[]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenCardBoth(var P: TestPage "PGA LV Card Both")
    begin
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryLastCardBoth(var P: TestPage "PGA LV Card Both"; var Result: Boolean)
    begin
        Result := P.Lines.Last();
    end;

    [TryFunction]
    local procedure TryTypeCardBoth(var P: TestPage "PGA LV Card Both")
    begin
        P.Lines.Descr.SetValue('typed');
    end;

    [Test]
    procedure CardBoth_EmptyLines_LinkValidateFails()
    var
        P: TestPage "PGA LV Card Both";
        Result: Boolean;
    begin
        Initialize(true);
        if TryOpenCardBoth(P) then
            Observer.Observe('open', 'ok')
        else
            Observer.ObserveError('open');
        Observer.Observe('log-open', Log.Take());
        if TryLastCardBoth(P, Result) then
            Observer.Observe('last', 'ok ' + Format(Result))
        else
            Observer.ObserveError('last');
        Observer.Observe('log-last', Log.Take());
        if TryTypeCardBoth(P) then
            Observer.Observe('type', 'ok')
        else
            Observer.ObserveError('type');
        Observer.Observe('log-type', Log.Take());
        P.Close();
        Observer.Observe('log-close', Log.Take());
        Observer.Observe('lines-after-close', Lines());
        Observer.Expect('open', 'ok');
        Observer.Expect('log-open', 'V(H1 ln=0) P.NEW(H1 0) P.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('lines-after-close', '[]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenListPlusBoth(var P: TestPage "PGA LV ListPlus Both")
    begin
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryLastListPlusBoth(var P: TestPage "PGA LV ListPlus Both"; var Result: Boolean)
    begin
        Result := P.Lines.Last();
    end;

    [TryFunction]
    local procedure TryTypeListPlusBoth(var P: TestPage "PGA LV ListPlus Both")
    begin
        P.Lines.Descr.SetValue('typed');
    end;

    [Test]
    procedure ListPlusBoth_EmptyLines_LinkValidateFails()
    var
        P: TestPage "PGA LV ListPlus Both";
        Result: Boolean;
    begin
        Initialize(true);
        if TryOpenListPlusBoth(P) then
            Observer.Observe('open', 'ok')
        else
            Observer.ObserveError('open');
        Observer.Observe('log-open', Log.Take());
        if TryLastListPlusBoth(P, Result) then
            Observer.Observe('last', 'ok ' + Format(Result))
        else
            Observer.ObserveError('last');
        Observer.Observe('log-last', Log.Take());
        if TryTypeListPlusBoth(P) then
            Observer.Observe('type', 'ok')
        else
            Observer.ObserveError('type');
        Observer.Observe('log-type', Log.Take());
        P.Close();
        Observer.Observe('log-close', Log.Take());
        Observer.Observe('lines-after-close', Lines());
        Observer.Expect('open', 'ok');
        Observer.Expect('log-open', 'V(H1 ln=0) P.NEW(H1 0) P.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('lines-after-close', '[]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenCardProvider(var P: TestPage "PGA LV Card Provider")
    begin
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryLastCardProvider(var P: TestPage "PGA LV Card Provider"; var Result: Boolean)
    begin
        Result := P.Lines.Last();
    end;

    [TryFunction]
    local procedure TryTypeCardProvider(var P: TestPage "PGA LV Card Provider")
    begin
        P.Lines.Descr.SetValue('typed');
    end;

    [PageHandler]
    procedure ProviderPageHandler(var P: TestPage "PGA LV Card Provider")
    var
        Result: Boolean;
    begin
        Observer.Observe('log-open', Log.Take());
        if TryLastCardProvider(P, Result) then
            Observer.Observe('last', 'ok ' + Format(Result))
        else
            Observer.ObserveError('last');
        P.Close();
    end;

    local procedure SeedShapes(Mode: Text; Heads: Integer; LineOf: Code[10])
    var
        Head: Record "PGA LV Shape Head";
        Line: Record "PGA LV Shape Line";
        Note: Record "PGA LV Shape Note";
        NumberHead: Record "PGA LV Number Head";
        NumberLine: Record "PGA LV Number Line";
        HeardLine: Record "PGA LV Heard Line";
        QuietLine: Record "PGA LV Quiet Line";
        OrderLine: Record "PGA LV Order Line";
        i: Integer;
    begin
        Line.DeleteAll();
        Note.DeleteAll();
        NumberLine.DeleteAll();
        NumberHead.DeleteAll();
        HeardLine.DeleteAll();
        QuietLine.DeleteAll();
        OrderLine.DeleteAll();
        Head.DeleteAll();
        for i := 1 to Heads do begin
            Head.Init();
            Head."Code" := 'H' + Format(i);
            Head.Note := 'note ' + Format(i);
            Head.Kind := 'K' + Format(i);
            Head.Insert();
        end;
        NumberHead."No." := 7;
        NumberHead.Insert();
        if LineOf <> '' then
            InsertLine(LineOf);
        ShapeLog.Reset(Mode);
    end;

    local procedure InsertLine(HeadCode: Code[10])
    var
        Line: Record "PGA LV Shape Line";
    begin
        Line.Init();
        Line."Head Code" := HeadCode;
        Line."Line No." := 10000;
        Line.Descr := 'stored';
        Line.Insert();
    end;

    local procedure ObserveStep(StepName: Text; Succeeded: Boolean; Result: Text)
    begin
        if Succeeded then
            Observer.Observe(StepName, 'ok ' + Result)
        else
            Observer.ObserveError(StepName);
        Observer.Observe('log-' + StepName, ShapeLog.Take());
    end;

    local procedure ObserveShapeEnd()
    var
        Head: Record "PGA LV Shape Head";
        Line: Record "PGA LV Shape Line";
        Note: Record "PGA LV Shape Note";
        QuietLine: Record "PGA LV Quiet Line";
        Stored: Text;
    begin
        Observer.Observe('log-close', ShapeLog.Take());
        if Head.FindSet() then
            repeat
                Stored += Head."Code" + ':' + Head.Note + ';';
            until Head.Next() = 0;
        if Line.FindSet() then
            repeat
                Stored += Line."Head Code" + ':' + Format(Line."Line No.") + ':' + Line.Descr + ';';
            until Line.Next() = 0;
        if QuietLine.FindSet() then
            repeat
                Stored += 'Q' + QuietLine."Head Code" + ':' + Format(QuietLine."Line No.") + ':' + QuietLine.Descr + ';';
            until QuietLine.Next() = 0;
        Observer.Observe('stored', '[' + Stored + ']' + Format(Note.Count()));
    end;

    [TryFunction]
    local procedure TryShape1(var P: TestPage "PGA LV Card Shape Neither"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape2(var P: TestPage "PGA LV Card Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape3(var P: TestPage "PGA LV Card Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape4(var P: TestPage "PGA LV Card Shape Split"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape5(var P: TestPage "PGA LV Card Shape Split"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape6(var P: TestPage "PGA LV Card Shape Split"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape7(var P: TestPage "PGA LV Card Shape Delayed"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape8(var P: TestPage "PGA LV Card Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape9(var P: TestPage "PGA LV Card Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape10(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape11(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape12(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape13(var P: TestPage "PGA LV Document Shape Neither"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape14(var P: TestPage "PGA LV Document Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape15(var P: TestPage "PGA LV Document Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape16(var P: TestPage "PGA LV Document Shape Split"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape17(var P: TestPage "PGA LV Document Shape Split"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape18(var P: TestPage "PGA LV Document Shape Split"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape19(var P: TestPage "PGA LV Document Shape Delayed"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape20(var P: TestPage "PGA LV Document Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape21(var P: TestPage "PGA LV Document Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape22(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape23(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape24(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape25(var P: TestPage "PGA LV ListPlus Shape Neither"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape26(var P: TestPage "PGA LV ListPlus Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape27(var P: TestPage "PGA LV ListPlus Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape28(var P: TestPage "PGA LV ListPlus Shape Split"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape29(var P: TestPage "PGA LV ListPlus Shape Split"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape30(var P: TestPage "PGA LV ListPlus Shape Split"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape31(var P: TestPage "PGA LV ListPlus Shape Delayed"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape32(var P: TestPage "PGA LV ListPlus Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape33(var P: TestPage "PGA LV ListPlus Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape34(var P: TestPage "PGA LV ListPlus Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape35(var P: TestPage "PGA LV ListPlus Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape36(var P: TestPage "PGA LV ListPlus Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape37(var P: TestPage "PGA LV Worksheet Shape Neither"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape38(var P: TestPage "PGA LV Worksheet Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape39(var P: TestPage "PGA LV Worksheet Shape Neither"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape40(var P: TestPage "PGA LV Worksheet Shape Split"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape41(var P: TestPage "PGA LV Worksheet Shape Split"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape42(var P: TestPage "PGA LV Worksheet Shape Split"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape43(var P: TestPage "PGA LV Worksheet Shape Delayed"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape44(var P: TestPage "PGA LV Worksheet Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape45(var P: TestPage "PGA LV Worksheet Shape Delayed"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape46(var P: TestPage "PGA LV Worksheet Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape47(var P: TestPage "PGA LV Worksheet Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape48(var P: TestPage "PGA LV Worksheet Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape49(var P: TestPage "PGA LV List Shape"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape50(var P: TestPage "PGA LV List Shape"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape51(var P: TestPage "PGA LV List Shape"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape52(var P: TestPage "PGA LV StandardDialog Shape"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape53(var P: TestPage "PGA LV StandardDialog Shape"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape54(var P: TestPage "PGA LV StandardDialog Shape"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape55(var P: TestPage "PGA LV NavigatePage Shape"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape56(var P: TestPage "PGA LV NavigatePage Shape"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape57(var P: TestPage "PGA LV NavigatePage Shape"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape58(var P: TestPage "PGA LV Card No Propagation"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape59(var P: TestPage "PGA LV Card No Propagation"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape60(var P: TestPage "PGA LV Card No Propagation"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape61(var P: TestPage "PGA LV Card Part Visible"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape62(var P: TestPage "PGA LV Card Part Visible"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape63(var P: TestPage "PGA LV Card Part Visible"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape64(var P: TestPage "PGA LV Card Part Hidden"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape65(var P: TestPage "PGA LV Card Part Hidden"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape66(var P: TestPage "PGA LV Card Part Hidden"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape67(var P: TestPage "PGA LV Card Part Locked"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape68(var P: TestPage "PGA LV Card Part Locked"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape69(var P: TestPage "PGA LV Card Part Locked"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape70(var P: TestPage "PGA LV Card Part View"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape71(var P: TestPage "PGA LV Card Part View"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape72(var P: TestPage "PGA LV Card Part View"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape73(var P: TestPage "PGA LV Card Two Links"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape74(var P: TestPage "PGA LV Card Two Links"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape75(var P: TestPage "PGA LV Card Two Links"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape76(var P: TestPage "PGA LV Card Const Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape77(var P: TestPage "PGA LV Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape78(var P: TestPage "PGA LV Card Const Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape79(var P: TestPage "PGA LV Card Host Code"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape80(var P: TestPage "PGA LV Card Host Code"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape81(var P: TestPage "PGA LV Card Host Code"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape82(var P: TestPage "PGA LV Document Host Code"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape83(var P: TestPage "PGA LV Document Host Code"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape84(var P: TestPage "PGA LV Document Host Code"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape85(var P: TestPage "PGA LV Card Part xRec"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape86(var P: TestPage "PGA LV Card Part xRec"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape87(var P: TestPage "PGA LV Card Part xRec"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape88(var P: TestPage "PGA LV Card Part Code"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape89(var P: TestPage "PGA LV Card Part Code"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape90(var P: TestPage "PGA LV Card Part Code"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape91(var P: TestPage "PGA LV Card Part New Assigns"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape92(var P: TestPage "PGA LV Card Part New Assigns"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape93(var P: TestPage "PGA LV Card Part New Assigns"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape94(var P: TestPage "PGA LV Card Part New Raises"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape95(var P: TestPage "PGA LV Card Part New Raises"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape96(var P: TestPage "PGA LV Card Part New Raises"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape97(var P: TestPage "PGA LV Card Part New Writes"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape98(var P: TestPage "PGA LV Card Part New Writes"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape99(var P: TestPage "PGA LV Card Part New Writes"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape100(var P: TestPage "PGA LV Card Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape101(var P: TestPage "PGA LV Card Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape102(var P: TestPage "PGA LV Card Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape103(var P: TestPage "PGA LV Card Part Curr Assigns"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape104(var P: TestPage "PGA LV Card Part Curr Assigns"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape105(var P: TestPage "PGA LV Card Part Curr Assigns"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape106(var P: TestPage "PGA LV Card Part Curr Raises"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape107(var P: TestPage "PGA LV Card Part Curr Raises"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape108(var P: TestPage "PGA LV Card Part Curr Raises"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape109(var P: TestPage "PGA LV Doc Part New Assigns"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape110(var P: TestPage "PGA LV Doc Part New Assigns"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape111(var P: TestPage "PGA LV Doc Part New Assigns"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape112(var P: TestPage "PGA LV Doc Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape113(var P: TestPage "PGA LV Doc Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape114(var P: TestPage "PGA LV Doc Part Curr Updates"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape115(var P: TestPage "PGA LV Doc Part New Raises"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape116(var P: TestPage "PGA LV Doc Part New Raises"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape117(var P: TestPage "PGA LV Doc Part New Raises"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape118(var P: TestPage "PGA LV Card Number"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape119(var P: TestPage "PGA LV Card Number"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape120(var P: TestPage "PGA LV Card Number"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey(7);
    end;

    [TryFunction]
    local procedure TryShape121(var P: TestPage "PGA LV Card Heard"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape122(var P: TestPage "PGA LV Card Heard"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape123(var P: TestPage "PGA LV Card Heard"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape124(var P: TestPage "PGA LV Card Quiet After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape125(var P: TestPage "PGA LV Card Quiet After"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape126(var P: TestPage "PGA LV Card Quiet After"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryShape127(var P: TestPage "PGA LV Card Quiet After"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryShape128(var P: TestPage "PGA LV Card Quiet After"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape129(var P: TestPage "PGA LV Card Quiet Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape130(var P: TestPage "PGA LV Card Quiet Before"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape131(var P: TestPage "PGA LV Card Quiet Before"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryShape132(var P: TestPage "PGA LV Card Quiet Before"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryShape133(var P: TestPage "PGA LV Card Quiet Before"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape134(var P: TestPage "PGA LV Card Three Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape135(var P: TestPage "PGA LV Card Three Parts"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape136(var P: TestPage "PGA LV Card Three Parts"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Quiet.Last());
    end;

    [TryFunction]
    local procedure TryShape137(var P: TestPage "PGA LV Card Three Parts"; var Result: Text)
    begin
        Result := '';
        P.Quiet.Descr.SetValue('q');
    end;

    [TryFunction]
    local procedure TryShape138(var P: TestPage "PGA LV Card Three Parts"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape139(var P: TestPage "PGA LV Card Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape140(var P: TestPage "PGA LV Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape141(var P: TestPage "PGA LV Card Both Fail"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines2.Last());
    end;

    [TryFunction]
    local procedure TryShape142(var P: TestPage "PGA LV Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.Lines2.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape143(var P: TestPage "PGA LV Card Both Fail"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape144(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H2'));
    end;

    [TryFunction]
    local procedure TryShape145(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryShape146(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Note.Value();
    end;

    [TryFunction]
    local procedure TryShape147(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H1'));
    end;

    [TryFunction]
    local procedure TryShape148(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    var
        Head: Record "PGA LV Shape Head";
    begin
        Result := '';
        Head.Get('H1');
        Result := Format(P.GoToRecord(Head));
    end;

    [TryFunction]
    local procedure TryShape149(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryShape150(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines."Line No.".Value();
    end;

    [TryFunction]
    local procedure TryShape151(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryShape152(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Visible());
    end;

    [TryFunction]
    local procedure TryShape153(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryShape154(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryShape155(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryShape156(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryShape157(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryShape158(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryShape159(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.First());
    end;

    [TryFunction]
    local procedure TryShape160(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Last());
    end;

    [TryFunction]
    local procedure TryShape161(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.New();
    end;

    [TryFunction]
    local procedure TryShape162(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryShape163(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines."Line No.".SetValue(5);
    end;

    [TryFunction]
    local procedure TryShape164(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('');
    end;

    [TryFunction]
    local procedure TryShape165(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('0123456789012345678901234567890123456789');
    end;

    [TryFunction]
    local procedure TryShape166(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        if TryShape12(P, Result) then
            Result := 'inner ok'
        else
            Result := 'inner failed';
    end;

    [TryFunction]
    local procedure TryShape167(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H2'));
    end;

    [TryFunction]
    local procedure TryShape168(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Next());
    end;

    [TryFunction]
    local procedure TryShape169(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Note.Value();
    end;

    [TryFunction]
    local procedure TryShape170(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H1'));
    end;

    [TryFunction]
    local procedure TryShape171(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    var
        Head: Record "PGA LV Shape Head";
    begin
        Result := '';
        Head.Get('H1');
        Result := Format(P.GoToRecord(Head));
    end;

    [TryFunction]
    local procedure TryShape172(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines.Descr.Value();
    end;

    [TryFunction]
    local procedure TryShape173(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Lines."Line No.".Value();
    end;

    [TryFunction]
    local procedure TryShape174(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Editable());
    end;

    [TryFunction]
    local procedure TryShape175(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Visible());
    end;

    [TryFunction]
    local procedure TryShape176(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Descr.Editable());
    end;

    [TryFunction]
    local procedure TryShape177(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.First());
    end;

    [TryFunction]
    local procedure TryShape178(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Next());
    end;

    [TryFunction]
    local procedure TryShape179(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Previous());
    end;

    [TryFunction]
    local procedure TryShape180(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.New();
    end;

    [TryFunction]
    local procedure TryShape181(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Note.SetValue('n');
    end;

    [TryFunction]
    local procedure TryShape182(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.First());
    end;

    [TryFunction]
    local procedure TryShape183(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Last());
    end;

    [TryFunction]
    local procedure TryShape184(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.New();
    end;

    [TryFunction]
    local procedure TryShape185(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryShape186(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines."Line No.".SetValue(5);
    end;

    [TryFunction]
    local procedure TryShape187(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('');
    end;

    [TryFunction]
    local procedure TryShape188(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('0123456789012345678901234567890123456789');
    end;

    [TryFunction]
    local procedure TryShape189(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        if TryShape24(P, Result) then
            Result := 'inner ok'
        else
            Result := 'inner failed';
    end;

    [TryFunction]
    local procedure TryShape190(var P: TestPage "PGA LV Card Part Card Part"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape191(var P: TestPage "PGA LV Card Part Card Part"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape192(var P: TestPage "PGA LV Card Part Card Part"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape193(var P: TestPage "PGA LV Card Part Temporary"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape194(var P: TestPage "PGA LV Card Part Temporary"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape195(var P: TestPage "PGA LV Card Part Temporary"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape196(var P: TestPage "PGA LV Card Part Filtered"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape197(var P: TestPage "PGA LV Card Part Filtered"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape198(var P: TestPage "PGA LV Card Part Filtered"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape199(var P: TestPage "PGA LV Card Part In Factbox"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape200(var P: TestPage "PGA LV Card Part In Factbox"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape201(var P: TestPage "PGA LV Card Part In Factbox"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape202(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryShape203(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", 'H1');
    end;

    [TryFunction]
    local procedure TryShape204(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Caption();
    end;

    [TryFunction]
    local procedure TryShape205(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Editable());
    end;

    [TryFunction]
    local procedure TryShape206(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryShape207(var P: TestPage "PGA LV Card Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H9'));
    end;

    [TryFunction]
    local procedure TryShape208(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Previous());
    end;

    [TryFunction]
    local procedure TryShape209(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        P.Filter.SetFilter("Code", 'H1');
    end;

    [TryFunction]
    local procedure TryShape210(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := P.Caption();
    end;

    [TryFunction]
    local procedure TryShape211(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Editable());
    end;

    [TryFunction]
    local procedure TryShape212(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Note.Editable());
    end;

    [TryFunction]
    local procedure TryShape213(var P: TestPage "PGA LV Document Shape Both"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.GoToKey('H9'));
    end;

    [TryFunction]
    local procedure TryShape214(var P: TestPage "PGA LV Card Host View"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape215(var P: TestPage "PGA LV Card Host View"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape216(var P: TestPage "PGA LV Card Host View"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape217(var P: TestPage "PGA LV Card Extended"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape218(var P: TestPage "PGA LV Card Extended"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape219(var P: TestPage "PGA LV Card Extended"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape220(var P: TestPage "PGA LV Card Two Keys"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape221(var P: TestPage "PGA LV Card Two Keys"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape222(var P: TestPage "PGA LV Card Two Keys"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape223(var P: TestPage "PGA LV Document Two Keys"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape224(var P: TestPage "PGA LV Document Two Keys"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape225(var P: TestPage "PGA LV Document Two Keys"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape226(var P: TestPage "PGA LV Card Page Events"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape227(var P: TestPage "PGA LV Card Page Events"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape228(var P: TestPage "PGA LV Card Page Events"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape229(var P: TestPage "PGA LV Document Page Events"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape230(var P: TestPage "PGA LV Document Page Events"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape231(var P: TestPage "PGA LV Document Page Events"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape232(var P: TestPage "PGA LV Card Part Writes Raises"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape233(var P: TestPage "PGA LV Card Part Writes Raises"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape234(var P: TestPage "PGA LV Card Part Writes Raises"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape235(var P: TestPage "PGA LV Card Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape236(var P: TestPage "PGA LV Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryShape237(var P: TestPage "PGA LV Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape238(var P: TestPage "PGA LV Card Kind Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape239(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryShape240(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape241(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape242(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape243(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryShape244(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.SaveHost.Invoke();
    end;

    [TryFunction]
    local procedure TryShape245(var P: TestPage "PGA LV Card Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdatePart.Invoke();
    end;

    [TryFunction]
    local procedure TryShape246(var P: TestPage "PGA LV Document Kind Link"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape247(var P: TestPage "PGA LV Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Kind.SetValue('K9');
    end;

    [TryFunction]
    local procedure TryShape248(var P: TestPage "PGA LV Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape249(var P: TestPage "PGA LV Document Kind Link"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape250(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdateFalse.Invoke();
    end;

    [TryFunction]
    local procedure TryShape251(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        Result := Format(P.Lines.Last());
    end;

    [TryFunction]
    local procedure TryShape252(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.Lines.Descr.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryShape253(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.OpenEdit();
        P.GoToKey('H1');
    end;

    [TryFunction]
    local procedure TryShape254(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdateTrue.Invoke();
    end;

    [TryFunction]
    local procedure TryShape255(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.SaveHost.Invoke();
    end;

    [TryFunction]
    local procedure TryShape256(var P: TestPage "PGA LV Document Refresh"; var Result: Text)
    begin
        Result := '';
        P.UpdatePart.Invoke();
    end;

    [Test]
    procedure Shape_CardNeither_LinkFails()
    var
        P: TestPage "PGA LV Card Shape Neither";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape3(P, Result), Result);
        ObserveStep('last', TryShape1(P, Result), Result);
        ObserveStep('type', TryShape2(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardSplit_LinkFails()
    var
        P: TestPage "PGA LV Card Shape Split";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape6(P, Result), Result);
        ObserveStep('last', TryShape4(P, Result), Result);
        ObserveStep('type', TryShape5(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardDelayed_LinkFails()
    var
        P: TestPage "PGA LV Card Shape Delayed";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape9(P, Result), Result);
        ObserveStep('last', TryShape7(P, Result), Result);
        ObserveStep('type', TryShape8(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardBoth_LinkFails()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentNeither_LinkFails()
    var
        P: TestPage "PGA LV Document Shape Neither";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape15(P, Result), Result);
        ObserveStep('last', TryShape13(P, Result), Result);
        ObserveStep('type', TryShape14(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentSplit_LinkFails()
    var
        P: TestPage "PGA LV Document Shape Split";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape18(P, Result), Result);
        ObserveStep('last', TryShape16(P, Result), Result);
        ObserveStep('type', TryShape17(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentDelayed_LinkFails()
    var
        P: TestPage "PGA LV Document Shape Delayed";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape21(P, Result), Result);
        ObserveStep('last', TryShape19(P, Result), Result);
        ObserveStep('type', TryShape20(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentBoth_LinkFails()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_ListPlusNeither_LinkFails()
    var
        P: TestPage "PGA LV ListPlus Shape Neither";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape27(P, Result), Result);
        ObserveStep('last', TryShape25(P, Result), Result);
        ObserveStep('type', TryShape26(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_ListPlusSplit_LinkFails()
    var
        P: TestPage "PGA LV ListPlus Shape Split";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape30(P, Result), Result);
        ObserveStep('last', TryShape28(P, Result), Result);
        ObserveStep('type', TryShape29(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_ListPlusDelayed_LinkFails()
    var
        P: TestPage "PGA LV ListPlus Shape Delayed";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape33(P, Result), Result);
        ObserveStep('last', TryShape31(P, Result), Result);
        ObserveStep('type', TryShape32(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_ListPlusBoth_LinkFails()
    var
        P: TestPage "PGA LV ListPlus Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape36(P, Result), Result);
        ObserveStep('last', TryShape34(P, Result), Result);
        ObserveStep('type', TryShape35(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_WorksheetNeither_LinkFails()
    var
        P: TestPage "PGA LV Worksheet Shape Neither";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape39(P, Result), Result);
        ObserveStep('last', TryShape37(P, Result), Result);
        ObserveStep('type', TryShape38(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_WorksheetSplit_LinkFails()
    var
        P: TestPage "PGA LV Worksheet Shape Split";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape42(P, Result), Result);
        ObserveStep('last', TryShape40(P, Result), Result);
        ObserveStep('type', TryShape41(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_WorksheetDelayed_LinkFails()
    var
        P: TestPage "PGA LV Worksheet Shape Delayed";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape45(P, Result), Result);
        ObserveStep('last', TryShape43(P, Result), Result);
        ObserveStep('type', TryShape44(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_WorksheetBoth_LinkFails()
    var
        P: TestPage "PGA LV Worksheet Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape48(P, Result), Result);
        ObserveStep('last', TryShape46(P, Result), Result);
        ObserveStep('type', TryShape47(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_ListBoth_LinkFails()
    var
        P: TestPage "PGA LV List Shape";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape51(P, Result), Result);
        ObserveStep('last', TryShape49(P, Result), Result);
        ObserveStep('type', TryShape50(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_StandardDialogBoth_LinkFails()
    var
        P: TestPage "PGA LV StandardDialog Shape";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape54(P, Result), Result);
        ObserveStep('last', TryShape52(P, Result), Result);
        ObserveStep('type', TryShape53(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NavigatePageBoth_LinkFails()
    var
        P: TestPage "PGA LV NavigatePage Shape";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape57(P, Result), Result);
        ObserveStep('last', TryShape55(P, Result), Result);
        ObserveStep('type', TryShape56(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'I(H1 10000)');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardNoPropagation()
    var
        P: TestPage "PGA LV Card No Propagation";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape60(P, Result), Result);
        ObserveStep('last', TryShape58(P, Result), Result);
        ObserveStep('type', TryShape59(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartVisible()
    var
        P: TestPage "PGA LV Card Part Visible";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape63(P, Result), Result);
        ObserveStep('last', TryShape61(P, Result), Result);
        ObserveStep('type', TryShape62(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartHidden()
    var
        P: TestPage "PGA LV Card Part Hidden";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape66(P, Result), Result);
        ObserveStep('last', TryShape64(P, Result), Result);
        ObserveStep('type', TryShape65(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', '');
        Observer.Expect('last|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('last|code', 'TestPartNotFound');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The part with ID = n was not found on the page.');
        Observer.Expect('type|code', 'TestPartNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartLocked()
    var
        P: TestPage "PGA LV Card Part Locked";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape69(P, Result), Result);
        ObserveStep('last', TryShape67(P, Result), Result);
        ObserveStep('type', TryShape68(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartView()
    var
        P: TestPage "PGA LV Card Part View";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape72(P, Result), Result);
        ObserveStep('last', TryShape70(P, Result), Result);
        ObserveStep('type', TryShape71(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardTwoLinks()
    var
        P: TestPage "PGA LV Card Two Links";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape75(P, Result), Result);
        ObserveStep('last', TryShape73(P, Result), Result);
        ObserveStep('type', TryShape74(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardTwoLinks_SecondLinkNotValidated()
    var
        P: TestPage "PGA LV Card Two Links";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('second', 1, '');
        ObserveStep('open', TryShape75(P, Result), Result);
        ObserveStep('last', TryShape73(P, Result), Result);
        ObserveStep('type', TryShape74(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'I(H1 10000)');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardConstLink()
    var
        P: TestPage "PGA LV Card Const Link";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape78(P, Result), Result);
        ObserveStep('last', TryShape76(P, Result), Result);
        ObserveStep('type', TryShape77(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardHostCode()
    var
        P: TestPage "PGA LV Card Host Code";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape81(P, Result), Result);
        ObserveStep('last', TryShape79(P, Result), Result);
        ObserveStep('type', TryShape80(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'H.OPEN() H.AGR(H1) H.AGCR(H1) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) H.AGR(H1) H.AGCR(H1)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'H.CLOSE(H1)');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentHostCode()
    var
        P: TestPage "PGA LV Document Host Code";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape84(P, Result), Result);
        ObserveStep('last', TryShape82(P, Result), Result);
        ObserveStep('type', TryShape83(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'H.OPEN() H.AGR(H1) H.AGCR(H1) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) H.AGR(H1) H.AGCR(H1)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'H.CLOSE(H1)');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartxRec()
    var
        P: TestPage "PGA LV Card Part xRec";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape87(P, Result), Result);
        ObserveStep('last', TryShape85(P, Result), Result);
        ObserveStep('type', TryShape86(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 x= 0 below=Yes) AGCR(H1 0 x=H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartCode()
    var
        P: TestPage "PGA LV Card Part Code";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape90(P, Result), Result);
        ObserveStep('last', TryShape88(P, Result), Result);
        ObserveStep('type', TryShape89(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'P.OPEN() V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'P.CLOSE(H1)');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartNewAssigns()
    var
        P: TestPage "PGA LV Card Part New Assigns";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape93(P, Result), Result);
        ObserveStep('last', TryShape91(P, Result), Result);
        ObserveStep('type', TryShape92(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1) AGCR(H1 0 d=assigned)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartNewRaises()
    var
        P: TestPage "PGA LV Card Part New Raises";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape96(P, Result), Result);
        ObserveStep('last', TryShape94(P, Result), Result);
        ObserveStep('type', TryShape95(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartNewWrites()
    var
        P: TestPage "PGA LV Card Part New Writes";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape99(P, Result), Result);
        ObserveStep('last', TryShape97(P, Result), Result);
        ObserveStep('type', TryShape98(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]1');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartCurrUpdates()
    var
        P: TestPage "PGA LV Card Part Curr Updates";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape102(P, Result), Result);
        ObserveStep('last', TryShape100(P, Result), Result);
        ObserveStep('type', TryShape101(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartCurrAssigns()
    var
        P: TestPage "PGA LV Card Part Curr Assigns";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape105(P, Result), Result);
        ObserveStep('last', TryShape103(P, Result), Result);
        ObserveStep('type', TryShape104(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartCurrRaises()
    var
        P: TestPage "PGA LV Card Part Curr Raises";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape108(P, Result), Result);
        ObserveStep('last', TryShape106(P, Result), Result);
        ObserveStep('type', TryShape107(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentPartNewAssigns()
    var
        P: TestPage "PGA LV Doc Part New Assigns";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape111(P, Result), Result);
        ObserveStep('last', TryShape109(P, Result), Result);
        ObserveStep('type', TryShape110(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1) AGCR(H1 0 d=assigned)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentPartCurrUpdates()
    var
        P: TestPage "PGA LV Doc Part Curr Updates";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape114(P, Result), Result);
        ObserveStep('last', TryShape112(P, Result), Result);
        ObserveStep('type', TryShape113(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_DocumentPartNewRaises()
    var
        P: TestPage "PGA LV Doc Part New Raises";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape117(P, Result), Result);
        ObserveStep('last', TryShape115(P, Result), Result);
        ObserveStep('type', TryShape116(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardNumber()
    var
        P: TestPage "PGA LV Card Number";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape120(P, Result), Result);
        ObserveStep('last', TryShape118(P, Result), Result);
        ObserveStep('type', TryShape119(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(7 0) NEW(7 0 d=) AGCR(7 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardHeard()
    var
        P: TestPage "PGA LV Card Heard";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape123(P, Result), Result);
        ObserveStep('last', TryShape121(P, Result), Result);
        ObserveStep('type', TryShape122(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'E(H1) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Assign()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Assign()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_AssignLine()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign-line', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_AssignLine()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign-line', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_AssignLink()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign-link', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_AssignLink()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('assign-link', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Write()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('write', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]1');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Write()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('write', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]1');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Commit()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('commit', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        // The committed rows would stay for the tests after this one.
        SeedShapes('', 0, '');
        Commit();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]1');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Fielderror()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('fielderror', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveShapeEnd();
        Observer.Expect('open|text', 'Head Code must not be H1 in PGA LV Shape Line Head Code=''H1'',Line No.=''0''.');
        Observer.Expect('open|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('log-open', 'V(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Fielderror()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('fielderror', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveShapeEnd();
        Observer.Expect('open|text', 'Head Code must not be H1 in PGA LV Shape Line Head Code=''H1'',Line No.=''0''.');
        Observer.Expect('open|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('log-open', 'V(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Called()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('called', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Called()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('called', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Empty()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('empty', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Empty()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('empty', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Errorinfo()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('errorinfo', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_Error_Get()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('get', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) V(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'I(H1 10000)');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_Error_Get()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('get', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) V(H1 0 d=) V(H1 0 d=)');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', 'I(H1 10000)');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardQuietAfter()
    var
        P: TestPage "PGA LV Card Quiet After";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape128(P, Result), Result);
        ObserveStep('last', TryShape124(P, Result), Result);
        ObserveStep('type', TryShape125(P, Result), Result);
        ObserveStep('quiet-last', TryShape126(P, Result), Result);
        ObserveStep('quiet-type', TryShape127(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardQuietBefore()
    var
        P: TestPage "PGA LV Card Quiet Before";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape133(P, Result), Result);
        ObserveStep('last', TryShape129(P, Result), Result);
        ObserveStep('type', TryShape130(P, Result), Result);
        ObserveStep('quiet-last', TryShape131(P, Result), Result);
        ObserveStep('quiet-type', TryShape132(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardThreeParts()
    var
        P: TestPage "PGA LV Card Three Parts";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape138(P, Result), Result);
        ObserveStep('last', TryShape134(P, Result), Result);
        ObserveStep('type', TryShape135(P, Result), Result);
        ObserveStep('quiet-last', TryShape136(P, Result), Result);
        ObserveStep('quiet-type', TryShape137(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('quiet-last', 'ok No');
        Observer.Expect('log-quiet-last', '');
        Observer.Expect('quiet-type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('quiet-type|code', 'TestRowNotFound');
        Observer.Expect('log-quiet-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardBothFail()
    var
        P: TestPage "PGA LV Card Both Fail";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape143(P, Result), Result);
        ObserveStep('last', TryShape139(P, Result), Result);
        ObserveStep('type', TryShape140(P, Result), Result);
        ObserveStep('last2', TryShape141(P, Result), Result);
        ObserveStep('type2', TryShape142(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last2', 'ok No');
        Observer.Expect('log-last2', '');
        Observer.Expect('type2|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type2|code', 'TestRowNotFound');
        Observer.Expect('log-type2', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_TwoHeads()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 2, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_ThreeHeads()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 3, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;H3:note 3;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_SecondHeadFails()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('only-h2', 2, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('goto-h2', TryShape144(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', 'V(H2 0 d=) NEW(H2 0 d=) AGCR(H2 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_SecondHeadFails_Next()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('only-h2', 2, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('next', TryShape145(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'V(H2 0 d=) NEW(H2 0 d=) AGCR(H2 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_TypeFirst_LastTwice()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_ReadHost_GoToSame()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('host-read', TryShape146(P, Result), Result);
        ObserveStep('goto-h1', TryShape147(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('goto-record', TryShape148(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-read', 'ok note 1');
        Observer.Expect('log-host-read', '');
        Observer.Expect('goto-h1', 'ok Yes');
        Observer.Expect('log-goto-h1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('goto-record', 'ok Yes');
        Observer.Expect('log-goto-record', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_ReadPart()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('value', TryShape149(P, Result), Result);
        ObserveStep('line-value', TryShape150(P, Result), Result);
        ObserveStep('editable', TryShape151(P, Result), Result);
        ObserveStep('visible', TryShape152(P, Result), Result);
        ObserveStep('field-editable', TryShape153(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('line-value', 'ok ');
        Observer.Expect('log-line-value', '');
        Observer.Expect('editable', 'ok Yes');
        Observer.Expect('log-editable', '');
        Observer.Expect('visible', 'ok Yes');
        Observer.Expect('log-visible', '');
        Observer.Expect('field-editable', 'ok No');
        Observer.Expect('log-field-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_MovePart()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('first', TryShape154(P, Result), Result);
        ObserveStep('part-next', TryShape155(P, Result), Result);
        ObserveStep('previous', TryShape156(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('part-next', 'ok No');
        Observer.Expect('log-part-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_NewLine()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('new', TryShape157(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = PGA LV Shape Both, Id = 56612.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-new', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_WriteHost()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('host-write', TryShape158(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-write', 'ok ');
        Observer.Expect('log-host-write', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:n;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_MoveHost()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('host-first', TryShape159(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('host-last', TryShape160(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('host-next', TryShape145(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-next', 'ok No');
        Observer.Expect('log-host-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_NewHost()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('host-new', TryShape161(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-new|text', 'New method failed because Insert is not allowed. Page = PGA LV Card Shape Both - H1, Id = 56626.');
        Observer.Expect('host-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-host-new', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OK()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('ok', TryShape162(P, Result), Result);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('ok', 'ok ');
        Observer.Expect('log-ok', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_LineInserted()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_LineInserted_GoToSame()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('goto-h1', TryShape147(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('goto-h1', 'ok Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when GoToKey stays on the row, and shows the new line
        Observer.Expect('log-goto-h1', 'AGCR(H1 10000 d=stored) AGCR(H1 10000 d=stored)');
        Observer.Expect('last', 'ok Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
#else
        Observer.Expect('log-goto-h1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OtherValues()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('type-key', TryShape163(P, Result), Result);
        ObserveStep('type-empty', TryShape164(P, Result), Result);
        ObserveStep('type-long', TryShape165(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('type-key|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-key|code', 'TestRowNotFound');
        Observer.Expect('log-type-key', '');
        Observer.Expect('type-empty|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-empty|code', 'TestRowNotFound');
        Observer.Expect('log-type-empty', '');
        Observer.Expect('type-long|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-long|code', 'TestRowNotFound');
        Observer.Expect('log-type-long', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_LastErrorText()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ClearLastError();
        ObserveStep('open', TryShape12(P, Result), Result);
        Observer.Observe('last-error', GetLastErrorText());
        ObserveStep('last', TryShape10(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last-error', 'The link value H1 is refused.');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OpenDirect()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        P.OpenEdit();
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OpenView()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        P.OpenView();
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardRunHandlerHandler')]
    procedure Shape_Card_RunHandler()
    var
        Head: Record "PGA LV Shape Head";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Page.Run(Page::"PGA LV Card Shape Both", Head);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CardRunHandlerHandler(var P: TestPage "PGA LV Card Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
    end;

    [Test]
    [HandlerFunctions('CardRunModalHandlerHandler')]
    procedure Shape_Card_RunModalHandler()
    var
        Head: Record "PGA LV Shape Head";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Page.RunModal(Page::"PGA LV Card Shape Both", Head);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CardRunModalHandlerHandler(var P: TestPage "PGA LV Card Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
    end;

    [Test]
    procedure Shape_Card_RunTrapped()
    var
        Head: Record "PGA LV Shape Head";
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        P.Trap();
        Page.Run(Page::"PGA LV Card Shape Both", Head);
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OpenAssertError()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Commit();
        asserterror
        begin
            P.OpenEdit();
            Error('The open went on.');
        end;
        ObserveStep('open', false, '');
        ObserveShapeEnd();
        // The committed rows would stay for the tests after this one.
        SeedShapes('', 0, '');
        Commit();
        Observer.Expect('open|text', 'The open went on.');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_OpenInNestedTry()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape166(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok inner ok');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_TwoHeads()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 2, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_ThreeHeads()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 3, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;H3:note 3;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_SecondHeadFails()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('only-h2', 2, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('goto-h2', TryShape167(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('goto-h2', 'ok Yes');
        Observer.Expect('log-goto-h2', 'V(H2 0 d=) NEW(H2 0 d=) AGCR(H2 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_SecondHeadFails_Next()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('only-h2', 2, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('next', TryShape168(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('next', 'ok Yes');
        Observer.Expect('log-next', 'V(H2 0 d=) NEW(H2 0 d=) AGCR(H2 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_TypeFirst_LastTwice()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_ReadHost_GoToSame()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('host-read', TryShape169(P, Result), Result);
        ObserveStep('goto-h1', TryShape170(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('goto-record', TryShape171(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-read', 'ok note 1');
        Observer.Expect('log-host-read', '');
        Observer.Expect('goto-h1', 'ok Yes');
        Observer.Expect('log-goto-h1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('goto-record', 'ok Yes');
        Observer.Expect('log-goto-record', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_ReadPart()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('value', TryShape172(P, Result), Result);
        ObserveStep('line-value', TryShape173(P, Result), Result);
        ObserveStep('editable', TryShape174(P, Result), Result);
        ObserveStep('visible', TryShape175(P, Result), Result);
        ObserveStep('field-editable', TryShape176(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('value', 'ok ');
        Observer.Expect('log-value', '');
        Observer.Expect('line-value', 'ok ');
        Observer.Expect('log-line-value', '');
        Observer.Expect('editable', 'ok Yes');
        Observer.Expect('log-editable', '');
        Observer.Expect('visible', 'ok Yes');
        Observer.Expect('log-visible', '');
        Observer.Expect('field-editable', 'ok No');
        Observer.Expect('log-field-editable', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_MovePart()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('first', TryShape177(P, Result), Result);
        ObserveStep('part-next', TryShape178(P, Result), Result);
        ObserveStep('previous', TryShape179(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('first', 'ok No');
        Observer.Expect('log-first', '');
        Observer.Expect('part-next', 'ok No');
        Observer.Expect('log-part-next', '');
        Observer.Expect('previous', 'ok No');
        Observer.Expect('log-previous', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_NewLine()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('new', TryShape180(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = PGA LV Shape Both, Id = 56612.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-new', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_WriteHost()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('host-write', TryShape181(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-write', 'ok ');
        Observer.Expect('log-host-write', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:n;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_MoveHost()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('host-first', TryShape182(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('host-last', TryShape183(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('host-next', TryShape168(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-first', 'ok Yes');
        Observer.Expect('log-host-first', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-last', 'ok Yes');
        Observer.Expect('log-host-last', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-next', 'ok No');
        Observer.Expect('log-host-next', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_NewHost()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('host-new', TryShape184(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-new|text', 'New method failed because Insert is not allowed. Page = PGA LV Document Shape Both - H1, Id = 56630.');
        Observer.Expect('host-new|code', 'DB:ClientInsertDenied');
        Observer.Expect('log-host-new', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OK()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('ok', TryShape185(P, Result), Result);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('ok', 'ok ');
        Observer.Expect('log-ok', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_LineInserted()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_LineInserted_GoToSame()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('goto-h1', TryShape170(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('goto-h1', 'ok Yes');
#if BC29PLUS // BC 29.0 (build 54011.55816) reads the part again when GoToKey stays on the row, and shows the new line
        Observer.Expect('log-goto-h1', 'AGCR(H1 10000 d=stored) AGCR(H1 10000 d=stored)');
        Observer.Expect('last', 'ok Yes');
        Observer.Expect('log-last', '');
        Observer.Expect('type', 'ok ');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:typed;]0');
#else
        Observer.Expect('log-goto-h1', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OtherValues()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('type-key', TryShape186(P, Result), Result);
        ObserveStep('type-empty', TryShape187(P, Result), Result);
        ObserveStep('type-long', TryShape188(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('type-key|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-key|code', 'TestRowNotFound');
        Observer.Expect('log-type-key', '');
        Observer.Expect('type-empty|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-empty|code', 'TestRowNotFound');
        Observer.Expect('log-type-empty', '');
        Observer.Expect('type-long|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type-long|code', 'TestRowNotFound');
        Observer.Expect('log-type-long', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_LastErrorText()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ClearLastError();
        ObserveStep('open', TryShape24(P, Result), Result);
        Observer.Observe('last-error', GetLastErrorText());
        ObserveStep('last', TryShape22(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last-error', 'The link value H1 is refused.');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OpenDirect()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        P.OpenEdit();
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OpenView()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        P.OpenView();
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentRunHandlerHandler')]
    procedure Shape_Document_RunHandler()
    var
        Head: Record "PGA LV Shape Head";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Page.Run(Page::"PGA LV Document Shape Both", Head);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure DocumentRunHandlerHandler(var P: TestPage "PGA LV Document Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
    end;

    [Test]
    [HandlerFunctions('DocumentRunModalHandlerHandler')]
    procedure Shape_Document_RunModalHandler()
    var
        Head: Record "PGA LV Shape Head";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Page.RunModal(Page::"PGA LV Document Shape Both", Head);
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DocumentRunModalHandlerHandler(var P: TestPage "PGA LV Document Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
    end;

    [Test]
    procedure Shape_Document_RunTrapped()
    var
        Head: Record "PGA LV Shape Head";
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        P.Trap();
        Page.Run(Page::"PGA LV Document Shape Both", Head);
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OpenAssertError()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Commit();
        asserterror
        begin
            P.OpenEdit();
            Error('The open went on.');
        end;
        ObserveStep('open', false, '');
        ObserveShapeEnd();
        // The committed rows would stay for the tests after this one.
        SeedShapes('', 0, '');
        Commit();
        Observer.Expect('open|text', 'The open went on.');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_OpenInNestedTry()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape189(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok inner ok');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartCardPart()
    var
        P: TestPage "PGA LV Card Part Card Part";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape192(P, Result), Result);
        ObserveStep('last', TryShape190(P, Result), Result);
        ObserveStep('type', TryShape191(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartTemporary()
    var
        P: TestPage "PGA LV Card Part Temporary";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape195(P, Result), Result);
        ObserveStep('last', TryShape193(P, Result), Result);
        ObserveStep('type', TryShape194(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartFiltered()
    var
        P: TestPage "PGA LV Card Part Filtered";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape198(P, Result), Result);
        ObserveStep('last', TryShape196(P, Result), Result);
        ObserveStep('type', TryShape197(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartInFactbox()
    var
        P: TestPage "PGA LV Card Part In Factbox";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape201(P, Result), Result);
        ObserveStep('last', TryShape199(P, Result), Result);
        ObserveStep('type', TryShape200(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_FilterHost()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('host-previous', TryShape202(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('host-filter', TryShape203(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-previous', 'ok No');
        Observer.Expect('log-host-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_ReadHostState()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('caption', TryShape204(P, Result), Result);
        ObserveStep('host-editable', TryShape205(P, Result), Result);
        ObserveStep('host-field-editable', TryShape206(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('caption', 'ok PGA LV Card Shape Both - H1');
        Observer.Expect('log-caption', '');
        Observer.Expect('host-editable', 'ok Yes');
        Observer.Expect('log-host-editable', '');
        Observer.Expect('host-field-editable', 'ok No');
        Observer.Expect('log-host-field-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_GoToMissing()
    var
        P: TestPage "PGA LV Card Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape12(P, Result), Result);
        ObserveStep('goto-missing', TryShape207(P, Result), Result);
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('goto-missing', 'ok No');
        Observer.Expect('log-goto-missing', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_FilterHost()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('host-previous', TryShape208(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('host-filter', TryShape209(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('host-previous', 'ok No');
        Observer.Expect('log-host-previous', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-filter', 'ok ');
        Observer.Expect('log-host-filter', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_ReadHostState()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('caption', TryShape210(P, Result), Result);
        ObserveStep('host-editable', TryShape211(P, Result), Result);
        ObserveStep('host-field-editable', TryShape212(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('caption', 'ok PGA LV Document Shape Both - H1');
        Observer.Expect('log-caption', '');
        Observer.Expect('host-editable', 'ok Yes');
        Observer.Expect('log-host-editable', '');
        Observer.Expect('host-field-editable', 'ok No');
        Observer.Expect('log-host-field-editable', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_GoToMissing()
    var
        P: TestPage "PGA LV Document Shape Both";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape24(P, Result), Result);
        ObserveStep('goto-missing', TryShape213(P, Result), Result);
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('goto-missing', 'ok No');
        Observer.Expect('log-goto-missing', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardHostView()
    var
        P: TestPage "PGA LV Card Host View";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 2, '');
        ObserveStep('open', TryShape216(P, Result), Result);
        ObserveStep('last', TryShape214(P, Result), Result);
        ObserveStep('type', TryShape215(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H2:note 2;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardExtended()
    var
        P: TestPage "PGA LV Card Extended";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape219(P, Result), Result);
        ObserveStep('last', TryShape217(P, Result), Result);
        ObserveStep('type', TryShape218(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=) X.AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardRunLookupHandlerHandler')]
    procedure Shape_Card_RunLookupHandler()
    var
        Head: Record "PGA LV Shape Head";
        Host: Page "PGA LV Card Shape Both";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Commit();
        Head.Get('H1');
        Host.SetRecord(Head);
        Host.LookupMode(true);
        asserterror Host.RunModal();
        ObserveStep('run', false, '');
        ObserveShapeEnd();
        // The committed rows would stay for the tests after this one.
        SeedShapes('', 0, '');
        Commit();
        Observer.Expect('run|text', 'The link value H1 is refused.');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('log-run', 'V(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CardRunLookupHandlerHandler(var P: TestPage "PGA LV Card Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
    end;

    [Test]
    [HandlerFunctions('CardRunVariableHandlerHandler')]
    procedure Shape_Card_RunVariableHandler()
    var
        Head: Record "PGA LV Shape Head";
        Host: Page "PGA LV Card Shape Both";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Host.SetRecord(Head);
        Host.RunModal();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CardRunVariableHandlerHandler(var P: TestPage "PGA LV Card Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape10(P, Result), Result);
        ObserveStep('type', TryShape11(P, Result), Result);
    end;

    [Test]
    [HandlerFunctions('DocumentRunLookupHandlerHandler')]
    procedure Shape_Document_RunLookupHandler()
    var
        Head: Record "PGA LV Shape Head";
        Host: Page "PGA LV Document Shape Both";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Commit();
        Head.Get('H1');
        Host.SetRecord(Head);
        Host.LookupMode(true);
        asserterror Host.RunModal();
        ObserveStep('run', false, '');
        ObserveShapeEnd();
        // The committed rows would stay for the tests after this one.
        SeedShapes('', 0, '');
        Commit();
        Observer.Expect('run|text', 'The link value H1 is refused.');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('log-run', 'V(H1 0 d=)');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DocumentRunLookupHandlerHandler(var P: TestPage "PGA LV Document Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
    end;

    [Test]
    [HandlerFunctions('DocumentRunVariableHandlerHandler')]
    procedure Shape_Document_RunVariableHandler()
    var
        Head: Record "PGA LV Shape Head";
        Host: Page "PGA LV Document Shape Both";
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        Head.Get('H1');
        Host.SetRecord(Head);
        Host.RunModal();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DocumentRunVariableHandlerHandler(var P: TestPage "PGA LV Document Shape Both")
    var
        Result: Text;
    begin
        ObserveStep('open', true, '');
        ObserveStep('last', TryShape22(P, Result), Result);
        ObserveStep('type', TryShape23(P, Result), Result);
    end;

    [Test]
    procedure Shape_Card_TwoKeyLinks_FirstFails()
    var
        P: TestPage "PGA LV Card Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('first', 1, '');
        ObserveStep('open', TryShape222(P, Result), Result);
        ObserveStep('last', TryShape220(P, Result), Result);
        ObserveStep('type', TryShape221(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_TwoKeyLinks_SecondFails()
    var
        P: TestPage "PGA LV Card Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('second', 1, '');
        ObserveStep('open', TryShape222(P, Result), Result);
        ObserveStep('last', TryShape220(P, Result), Result);
        ObserveStep('type', TryShape221(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1 d=from kind) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_TwoKeyLinks_BothFails()
    var
        P: TestPage "PGA LV Card Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('both', 1, '');
        ObserveStep('open', TryShape222(P, Result), Result);
        ObserveStep('last', TryShape220(P, Result), Result);
        ObserveStep('type', TryShape221(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_TwoKeyLinks_FirstFails()
    var
        P: TestPage "PGA LV Document Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('first', 1, '');
        ObserveStep('open', TryShape225(P, Result), Result);
        ObserveStep('last', TryShape223(P, Result), Result);
        ObserveStep('type', TryShape224(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_TwoKeyLinks_SecondFails()
    var
        P: TestPage "PGA LV Document Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('second', 1, '');
        ObserveStep('open', TryShape225(P, Result), Result);
        ObserveStep('last', TryShape223(P, Result), Result);
        ObserveStep('type', TryShape224(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) V(K1 H1 d=from kind) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_TwoKeyLinks_BothFails()
    var
        P: TestPage "PGA LV Document Two Keys";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('both', 1, '');
        ObserveStep('open', TryShape225(P, Result), Result);
        ObserveStep('last', TryShape223(P, Result), Result);
        ObserveStep('type', TryShape224(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'K(K1 H1) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_PageEvent_Listens()
    var
        P: TestPage "PGA LV Card Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape228(P, Result), Result);
        ObserveStep('last', TryShape226(P, Result), Result);
        ObserveStep('type', TryShape227(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW AGCR(H1 0 d=) E.AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_PageEvent_NewRaises()
    var
        P: TestPage "PGA LV Card Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('new-event', 1, '');
        ObserveStep('open', TryShape228(P, Result), Result);
        ObserveStep('last', TryShape226(P, Result), Result);
        ObserveStep('type', TryShape227(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_PageEvent_CurrRaises()
    var
        P: TestPage "PGA LV Card Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('current-event', 1, '');
        ObserveStep('open', TryShape228(P, Result), Result);
        ObserveStep('last', TryShape226(P, Result), Result);
        ObserveStep('type', TryShape227(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW AGCR(H1 0 d=) E.AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_PageEvent_Listens()
    var
        P: TestPage "PGA LV Document Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape231(P, Result), Result);
        ObserveStep('last', TryShape229(P, Result), Result);
        ObserveStep('type', TryShape230(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW AGCR(H1 0 d=) E.AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_PageEvent_NewRaises()
    var
        P: TestPage "PGA LV Document Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('new-event', 1, '');
        ObserveStep('open', TryShape231(P, Result), Result);
        ObserveStep('last', TryShape229(P, Result), Result);
        ObserveStep('type', TryShape230(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_PageEvent_CurrRaises()
    var
        P: TestPage "PGA LV Document Page Events";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('current-event', 1, '');
        ObserveStep('open', TryShape231(P, Result), Result);
        ObserveStep('last', TryShape229(P, Result), Result);
        ObserveStep('type', TryShape230(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) E.NEW AGCR(H1 0 d=) E.AGCR');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_CardPartWritesRaises()
    var
        P: TestPage "PGA LV Card Part Writes Raises";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape234(P, Result), Result);
        ObserveStep('last', TryShape232(P, Result), Result);
        ObserveStep('type', TryShape233(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]1');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_LinkedHostFieldChanges()
    var
        P: TestPage "PGA LV Card Kind Link";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape238(P, Result), Result);
        ObserveStep('last', TryShape235(P, Result), Result);
        ObserveStep('host-write-kind', TryShape236(P, Result), Result);
        ObserveStep('last', TryShape235(P, Result), Result);
        ObserveStep('type', TryShape237(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 0 d=) NEW(K1 0 d=) AGCR(K1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-write-kind', 'ok ');
        Observer.Expect('log-host-write-kind', 'V(K9 0 d=) NEW(K9 0 d=) AGCR(K9 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdateFalse()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        ObserveStep('refresh', TryShape239(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdateFalse_LineInserted()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape239(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdateTrue()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        ObserveStep('refresh', TryShape243(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdateTrue_LineInserted()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape243(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_SaveHost()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        ObserveStep('refresh', TryShape244(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_SaveHost_LineInserted()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape244(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdatePart()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        ObserveStep('refresh', TryShape245(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Card_UpdatePart_LineInserted()
    var
        P: TestPage "PGA LV Card Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape242(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape245(P, Result), Result);
        ObserveStep('last', TryShape240(P, Result), Result);
        ObserveStep('type', TryShape241(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_LinkedHostFieldChanges()
    var
        P: TestPage "PGA LV Document Kind Link";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape249(P, Result), Result);
        ObserveStep('last', TryShape246(P, Result), Result);
        ObserveStep('host-write-kind', TryShape247(P, Result), Result);
        ObserveStep('last', TryShape246(P, Result), Result);
        ObserveStep('type', TryShape248(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(K1 0 d=) NEW(K1 0 d=) AGCR(K1 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('host-write-kind', 'ok ');
        Observer.Expect('log-host-write-kind', 'V(K9 0 d=) NEW(K9 0 d=) AGCR(K9 0 d=)');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdateFalse()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        ObserveStep('refresh', TryShape250(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdateFalse_LineInserted()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape250(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdateTrue()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        ObserveStep('refresh', TryShape254(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdateTrue_LineInserted()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape254(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_SaveHost()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        ObserveStep('refresh', TryShape255(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_SaveHost_LineInserted()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape255(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdatePart()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        ObserveStep('refresh', TryShape256(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;]0');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_Document_UpdatePart_LineInserted()
    var
        P: TestPage "PGA LV Document Refresh";
        Result: Text;
    begin
        Initialize(false);
        SeedShapes('error', 1, '');
        ObserveStep('open', TryShape253(P, Result), Result);
        InsertLine('H1');
        ObserveStep('insert', true, '');
        ObserveStep('refresh', TryShape256(P, Result), Result);
        ObserveStep('last', TryShape251(P, Result), Result);
        ObserveStep('type', TryShape252(P, Result), Result);
        P.Close();
        ObserveShapeEnd();
        Observer.Expect('open', 'ok ');
        Observer.Expect('log-open', 'V(H1 0 d=) NEW(H1 0 d=) AGCR(H1 0 d=)');
        Observer.Expect('insert', 'ok ');
        Observer.Expect('log-insert', '');
        Observer.Expect('refresh', 'ok ');
        Observer.Expect('log-refresh', '');
        Observer.Expect('last', 'ok No');
        Observer.Expect('log-last', '');
        Observer.Expect('type|text', 'The row does not exist on the TestPage.');
        Observer.Expect('type|code', 'TestRowNotFound');
        Observer.Expect('log-type', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', '[H1:note 1;H1:10000:stored;]0');
        Observer.Verify();
    end;
}

table 56601 "PGA LV Shape Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Kind; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 56602 "PGA LV Shape Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Head: Record "PGA LV Shape Head";
                Note: Record "PGA LV Shape Note";
                Log: Codeunit "PGA LV Shape Log";

            begin
                Log.Add('V(' + "Head Code" + ' ' + Format("Line No.") + ' d=' + Descr + ')');
                case Log.Mode() of
                    'error', 'new-event', 'current-event':
                        Error('The link value %1 is refused.', "Head Code");
                    'only-h2':
                        if "Head Code" = 'H2' then
                            Error('The link value %1 is refused.', "Head Code");
                    'assign':
                        begin
                            Descr := 'validated';
                            Error('The link value %1 is refused.', "Head Code");
                        end;
                    'assign-line':
                        begin
                            "Line No." := 7;
                            Error('The link value %1 is refused.', "Head Code");
                        end;
                    'assign-link':
                        begin
                            "Head Code" := 'X';
                            Error('The link value %1 is refused.', 'H1');
                        end;
                    'write':
                        begin
                            Note.Init();
                            Note."No." := 1;
                            Note.Insert();
                            Error('The link value %1 is refused.', "Head Code");
                        end;
                    'commit':
                        begin
                            Note.Init();
                            Note."No." := 1;
                            Note.Insert();
                            Commit();
                            Error('The link value %1 is refused.', "Head Code");
                        end;
                    'fielderror':
                        FieldError("Head Code");
                    'called':
                        Log.Raise();
                    'empty':
                        Error('');
                    'errorinfo':
                        Error(ErrorInfo.Create('The link value is refused.'));
                    'get':
                        Head.Get('NONE');
                end;
            end;
        }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
        field(4; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Shape Log";
            begin
                Log.Add('K(' + Kind + ' ' + "Head Code" + ')');
                if Log.Mode() = 'second' then
                    Error('The kind %1 is refused.', Kind);
            end;
        }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('I(' + "Head Code" + ' ' + Format("Line No.") + ')');
    end;
}

table 56603 "PGA LV Shape Note"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 56604 "PGA LV Number Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 56605 "PGA LV Number Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Shape Log";
            begin
                Log.Add('V(' + Format("Head No.") + ' ' + Format("Line No.") + ')');
                Error('The link value %1 is refused.', "Head No.");
            end;
        }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }
}

table 56606 "PGA LV Heard Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

codeunit 56004 "PGA LV Shape Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        How: Text;

    procedure Reset(NewMode: Text)
    begin
        Entries := '';
        How := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(How);
    end;

    procedure Raise()
    begin
        Error('The link value is refused.');
    end;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 56005 "PGA LV Heard Line Events"
{
    [EventSubscriber(ObjectType::Table, Database::"PGA LV Heard Line", 'OnAfterValidateEvent', 'Head Code', false, false)]
    local procedure RefuseHeadCode(var Rec: Record "PGA LV Heard Line")
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('E(' + Rec."Head Code" + ')');
        Error('The link value %1 is refused.', Rec."Head Code");
    end;
}

page 56609 "PGA LV Shape Neither"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56610 "PGA LV Shape Split"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56611 "PGA LV Shape Delayed"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56612 "PGA LV Shape Both"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56613 "PGA LV Part xRec"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' x=' + xRec."Head Code" + ' ' + Format(xRec."Line No.") + ' below=' + Format(BelowxRec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' x=' + xRec."Head Code" + ' ' + Format(xRec."Line No.") + ')');
    end;
}

page 56614 "PGA LV Part Code"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('P.OPEN(' + Rec."Head Code" + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('P.AGR(' + Rec."Head Code" + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('P.INS(' + Rec."Head Code" + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('P.CLOSE(' + Rec."Head Code" + ')');
    end;
}

page 56615 "PGA LV Part New Assigns"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Rec.Descr := 'assigned';
        Log.Add('NEW(' + Rec."Head Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56616 "PGA LV Part New Raises"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW');
        Error('The new line is refused.');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56617 "PGA LV Part New Writes"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
        Note: Record "PGA LV Shape Note";
    begin
        Log.Add('NEW');
        Note.Init();
        Note."No." := 2;
        Note.Insert();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56618 "PGA LV Part Curr Updates"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ')');
        CurrPage.Update(false);
    end;
}

page 56619 "PGA LV Part Curr Assigns"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Rec.Descr := 'current';
        Log.Add('AGCR(' + Rec."Head Code" + ')');
    end;
}

page 56620 "PGA LV Part Curr Raises"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR');
        Error('The current line is refused.');
    end;
}

page 56621 "PGA LV Number Part"
{
    PageType = ListPart;
    SourceTable = "PGA LV Number Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Format(Rec."Head No.") + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Format(Rec."Head No.") + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56622 "PGA LV Heard Part"
{
    PageType = ListPart;
    SourceTable = "PGA LV Heard Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56623 "PGA LV Card Shape Neither"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Neither")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56624 "PGA LV Card Shape Split"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56625 "PGA LV Card Shape Delayed"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56626 "PGA LV Card Shape Both"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56627 "PGA LV Document Shape Neither"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Neither")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56628 "PGA LV Document Shape Split"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56629 "PGA LV Document Shape Delayed"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56630 "PGA LV Document Shape Both"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56631 "PGA LV ListPlus Shape Neither"
{
    PageType = ListPlus;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Neither")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56632 "PGA LV ListPlus Shape Split"
{
    PageType = ListPlus;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56633 "PGA LV ListPlus Shape Delayed"
{
    PageType = ListPlus;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56634 "PGA LV ListPlus Shape Both"
{
    PageType = ListPlus;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56635 "PGA LV Worksheet Shape Neither"
{
    PageType = Worksheet;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Neither")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56636 "PGA LV Worksheet Shape Split"
{
    PageType = Worksheet;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Split")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56637 "PGA LV Worksheet Shape Delayed"
{
    PageType = Worksheet;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Delayed")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56638 "PGA LV Worksheet Shape Both"
{
    PageType = Worksheet;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56639 "PGA LV List Shape"
{
    PageType = List;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56640 "PGA LV StandardDialog Shape"
{
    PageType = StandardDialog;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56641 "PGA LV NavigatePage Shape"
{
    PageType = NavigatePage;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56642 "PGA LV Card No Propagation"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 56643 "PGA LV Card Part Visible"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
                Visible = true;
            }
        }
    }
}

page 56644 "PGA LV Card Part Hidden"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
                Visible = false;
            }
        }
    }
}

page 56645 "PGA LV Card Part Locked"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
                Editable = false;
            }
        }
    }
}

page 56646 "PGA LV Card Part View"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
                SubPageView = sorting("Head Code", "Line No.") order(descending);
            }
        }
    }
}

page 56647 "PGA LV Card Two Links"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }
}

page 56648 "PGA LV Card Const Link"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code"), Kind = const('K1');
                UpdatePropagation = Both;
            }
        }
    }
}

page 56649 "PGA LV Card Host Code"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.OPEN(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.AGR(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.AGCR(' + Rec."Code" + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.CLOSE(' + Rec."Code" + ')');
    end;
}

page 56650 "PGA LV Document Host Code"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.OPEN(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.AGR(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.AGCR(' + Rec."Code" + ')');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('H.CLOSE(' + Rec."Code" + ')');
    end;
}

page 56651 "PGA LV Card Part xRec"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part xRec")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56652 "PGA LV Card Part Code"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Code")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56653 "PGA LV Card Part New Assigns"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part New Assigns")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56654 "PGA LV Card Part New Raises"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part New Raises")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56655 "PGA LV Card Part New Writes"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part New Writes")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56656 "PGA LV Card Part Curr Updates"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Curr Updates")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56657 "PGA LV Card Part Curr Assigns"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Curr Assigns")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56658 "PGA LV Card Part Curr Raises"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Curr Raises")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56659 "PGA LV Doc Part New Assigns"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part New Assigns")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56660 "PGA LV Doc Part Curr Updates"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Curr Updates")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56661 "PGA LV Doc Part New Raises"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part New Raises")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56662 "PGA LV Card Number"
{
    PageType = Card;
    SourceTable = "PGA LV Number Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Number Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56663 "PGA LV Card Heard"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Heard Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

table 56664 "PGA LV Quiet Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Head Code", "Line No.") { Clustered = true; }
    }
}

page 56665 "PGA LV Quiet Part"
{
    PageType = ListPart;
    SourceTable = "PGA LV Quiet Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('Q.NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('Q.AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ')');
    end;
}

page 56666 "PGA LV Card Quiet After"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet; "PGA LV Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56667 "PGA LV Card Quiet Before"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Quiet; "PGA LV Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56668 "PGA LV Card Three Parts"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Quiet; "PGA LV Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Quiet2; "PGA LV Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56669 "PGA LV Card Both Fail"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
            part(Lines2; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56670 "PGA LV Part Extended"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

pageextension 56671 "PGA LV Part Extension" extends "PGA LV Part Extended"
{
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('X.AGCR');
    end;
}

page 56672 "PGA LV Part Card Part"
{
    PageType = CardPart;
    SourceTable = "PGA LV Shape Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56673 "PGA LV Part Temporary"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56674 "PGA LV Part Filtered"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    SourceTableView = where(Descr = const('x'));
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56675 "PGA LV Card Part Card Part"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56676 "PGA LV Card Part Temporary"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Temporary")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56677 "PGA LV Card Part Filtered"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Filtered")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56678 "PGA LV Card Part In Factbox"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56679 "PGA LV Card Host View"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    SourceTableView = sorting("Code") where(Note = const('note 1'));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56680 "PGA LV Card Extended"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Extended")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

table 56681 "PGA LV Order Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Shape Log";
            begin
                Log.Add('K(' + Kind + ' ' + "Head Code" + ')');
                if Log.Mode() in ['first', 'both'] then
                    Error('The kind %1 is refused.', Kind);
                Descr := 'from kind';
            end;
        }
        field(2; "Head Code"; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "PGA LV Shape Log";
            begin
                Log.Add('V(' + Kind + ' ' + "Head Code" + ' d=' + Descr + ')');
                if Log.Mode() in ['second', 'both'] then
                    Error('The link value %1 is refused.', "Head Code");
            end;
        }
        field(3; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(4; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Kind, "Head Code", "Line No.") { Clustered = true; }
    }
}

page 56682 "PGA LV Order Part"
{
    PageType = ListPart;
    SourceTable = "PGA LV Order Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56683 "PGA LV Card Two Keys"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Order Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56684 "PGA LV Document Two Keys"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Order Part")
            {
                ApplicationArea = All;
                SubPageLink = Kind = field(Kind), "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56685 "PGA LV Part Page Events"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('NEW(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

codeunit 56006 "PGA LV Part Page Events"
{
    [EventSubscriber(ObjectType::Page, Page::"PGA LV Part Page Events", 'OnNewRecordEvent', '', false, false)]
    local procedure RefuseNewRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('E.NEW');
        if Log.Mode() = 'new-event' then
            Error('The subscriber refuses the new line.');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA LV Part Page Events", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure RefuseCurrentRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('E.AGCR');
        if Log.Mode() = 'current-event' then
            Error('The subscriber refuses the current line.');
    end;
}

page 56687 "PGA LV Card Page Events"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Page Events")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56688 "PGA LV Document Page Events"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Page Events")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56689 "PGA LV Part Writes Raises"
{
    PageType = ListPart;
    SourceTable = "PGA LV Shape Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA LV Shape Log";
        Note: Record "PGA LV Shape Note";
    begin
        Log.Add('NEW');
        Note.Init();
        Note."No." := 2;
        Note.Insert();
        Error('The new line is refused.');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA LV Shape Log";
    begin
        Log.Add('AGCR(' + Rec."Head Code" + ' ' + Format(Rec."Line No.") + ' d=' + Rec.Descr + ')');
    end;
}

page 56690 "PGA LV Card Part Writes Raises"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Part Writes Raises")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }
}

page 56691 "PGA LV Card Kind Link"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }
}

page 56692 "PGA LV Card Refresh"
{
    PageType = Card;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(UpdateTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
            action(SaveHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(UpdatePart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Update(false);
                end;
            }
        }
    }
}

page 56693 "PGA LV Document Kind Link"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Kind);
                UpdatePropagation = Both;
            }
        }
    }
}

page 56694 "PGA LV Document Refresh"
{
    PageType = Document;
    SourceTable = "PGA LV Shape Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGA LV Shape Both")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
                UpdatePropagation = Both;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(UpdateFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(UpdateTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(true);
                end;
            }
            action(SaveHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                end;
            }
            action(UpdatePart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Update(false);
                end;
            }
        }
    }
}
