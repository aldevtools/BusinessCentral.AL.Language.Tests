// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: which rows a TestPage list holds after a header control's OnValidate saves, filters and calls CurrPage.Update(false) (al-runner issue 6924).
// Object ids 64370 to 64376 (tables 64370 to 64372, pages 64370 and 64371, codeunits 64371 to 64376).
// BC versions: 27, 28, 29
// Measured (BC 27.5, 28.5 and 29.0 standalone, equal on all three; the CI run of this file's pull request is the evidence): 238 cells over
//   (a) the TestPage calls before the measured SetValue (Last, Next, Previous, First, GoToKey, other header writes, DeleteAll of another table),
//   (b) who set a filter that stood before it (OnInit, OnOpenPage, subscriber, row trigger, SourceTableView, TestPage filter),
//   (c) what an earlier header OnValidate did. The measured OnValidate is always SaveRecord, SetFilter in filter group 0, Update(false).
//   Rows 1 to 6 with Tag A to F. Calls in a test name and CLAIM: L Last, N Next, P Previous, F First, G GoToKey(3), R a value read,
//   W another header SetValue, X DeleteAll of the log table, K... an earlier header control. Log: M = the measured OnValidate, C = OnAfterGetCurrRecord.
// Not measured: other page types; a measured OnValidate other than the one above; OpenNew; page parts; page extensions;
//   OpenView crossed, for most cells, with earlier controls and log gaps (the filter sources under OpenView: SqcTests.al); a case that tells whether an OnValidate that
//   leaves the filters as they were makes the page read its rows again.

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
table 64370 "LT SQO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Code[10]) { }
        field(3; Grp; Code[10]) { }
        field(4; Other; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
table 64371 "LT SQO Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
table 64372 "LT SQO Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Src; Integer) { }
        field(3; FGroup; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

// Src: 1 = OnOpenPage, 2 = OnInit, 3 = OnOpenPage subscriber, 4 = OnAfterGetCurrRecord.
// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64371 "LT SQO Log Mgt"
{
    procedure Add(Value: Text)
    var
        Log: Record "LT SQO Log";
    begin
        Log.Line := CopyStr(Value, 1, 250);
        Log.Insert();
    end;

    procedure Take() Result: Text
    var
        Log: Record "LT SQO Log";
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Line;
            until Log.Next() = 0;
        Log.DeleteAll();
    end;

    procedure Clear()
    var
        Log: Record "LT SQO Log";
    begin
        Log.DeleteAll();
    end;

    // Six rows 1..6 with Tag A..F. HideA: row A has Grp H, every other row Grp S.
    procedure Seed(Src: Integer; FGroup: Integer; HideA: Boolean)
    var
        Row: Record "LT SQO Row";
        Cfg: Record "LT SQO Cfg";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 6 do begin
            Row."No." := I;
            Row.Tag := CopyStr(CopyStr('ABCDEF', I, 1), 1, 10);
            Row.Grp := 'S';
            if HideA and (I = 1) then
                Row.Grp := 'H';
            Row.Other := 'O';
            Row.Insert();
        end;
        Cfg.DeleteAll();
        Cfg.PK := '';
        Cfg.Src := Src;
        Cfg.FGroup := FGroup;
        Cfg.Insert();
    end;

    procedure SourceFilter(var Row: Record "LT SQO Row"; Src: Integer)
    var
        Cfg: Record "LT SQO Cfg";
    begin
        if not Cfg.Get('') then
            exit;
        if Cfg.Src <> Src then
            exit;
        Row.FilterGroup(Cfg.FGroup);
        Row.SetRange(Grp, 'S');
        Row.FilterGroup(0);
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64372 "LT SQO Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"LT SQO List", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpen(var Rec: Record "LT SQO Row")
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 3);
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
page 64370 "LT SQO List"
{
    Caption = 'SQ List';
    DelayedInsert = true;
    PageType = List;
    SourceTable = "LT SQO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field(WBase; WBase)
                {
                    ApplicationArea = All;
                    Caption = 'WBase';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetFilter(Other, '<>%1', WBase);
                        CurrPage.Update(false);
                    end;
                }
                field(KStore; KStore)
                {
                    ApplicationArea = All;
                    Caption = 'KStore';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Log.Add('K:' + Rec.Tag);
                    end;
                }
                field(KNoTrig; KNoTrig)
                {
                    ApplicationArea = All;
                    Caption = 'KNoTrig';
                }
                field(KSave; KSave)
                {
                    ApplicationArea = All;
                    Caption = 'KSave';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                    end;
                }
                field(KUpdTrue; KUpdTrue)
                {
                    ApplicationArea = All;
                    Caption = 'KUpdTrue';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.Update(true);
                    end;
                }
                field(KUpdFalse; KUpdFalse)
                {
                    ApplicationArea = All;
                    Caption = 'KUpdFalse';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(KFindLast; KFindLast)
                {
                    ApplicationArea = All;
                    Caption = 'KFindLast';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.FindLast();
                    end;
                }
                field(KGet; KGet)
                {
                    ApplicationArea = All;
                    Caption = 'KGet';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.Get(3);
                    end;
                }
                field(KFilt; KFilt)
                {
                    ApplicationArea = All;
                    Caption = 'KFilt';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.SetFilter(Other, '<>%1', KFilt);
                    end;
                }
                field(KSaveUpd; KSaveUpd)
                {
                    ApplicationArea = All;
                    Caption = 'KSaveUpd';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
                }
                field(Measured; Measured)
                {
                    ApplicationArea = All;
                    Caption = 'Measured';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Log.Add('M:start ' + Rec.Tag);
                        CurrPage.SaveRecord();
                        Rec.SetFilter(Tag, Measured);
                        CurrPage.Update(false);
                        Log.Add('M:done ' + Rec.Tag);
                    end;
                }
            }
            repeater(Control1)
            {
                ShowCaption = false;
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 2);
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 4);
        Log.Add('C:' + Rec.Tag);
    end;

    var
        WBase: Code[50];
        KStore: Code[50];
        KNoTrig: Code[50];
        KSave: Code[50];
        KUpdTrue: Code[50];
        KUpdFalse: Code[50];
        KFindLast: Code[50];
        KGet: Code[50];
        KFilt: Code[50];
        KSaveUpd: Code[50];
        Measured: Code[50];
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
page 64371 "LT SQO List View"
{
    Caption = 'SQ List View';
    DelayedInsert = true;
    PageType = List;
    SourceTable = "LT SQO Row";
    SourceTableView = where(Grp = const('S'));
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field(WBase; WBase)
                {
                    ApplicationArea = All;
                    Caption = 'WBase';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetFilter(Other, '<>%1', WBase);
                        CurrPage.Update(false);
                    end;
                }
                field(KStore; KStore)
                {
                    ApplicationArea = All;
                    Caption = 'KStore';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Log.Add('K:' + Rec.Tag);
                    end;
                }
                field(KNoTrig; KNoTrig)
                {
                    ApplicationArea = All;
                    Caption = 'KNoTrig';
                }
                field(KSave; KSave)
                {
                    ApplicationArea = All;
                    Caption = 'KSave';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                    end;
                }
                field(KUpdTrue; KUpdTrue)
                {
                    ApplicationArea = All;
                    Caption = 'KUpdTrue';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.Update(true);
                    end;
                }
                field(KUpdFalse; KUpdFalse)
                {
                    ApplicationArea = All;
                    Caption = 'KUpdFalse';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(KFindLast; KFindLast)
                {
                    ApplicationArea = All;
                    Caption = 'KFindLast';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.FindLast();
                    end;
                }
                field(KGet; KGet)
                {
                    ApplicationArea = All;
                    Caption = 'KGet';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.Get(3);
                    end;
                }
                field(KFilt; KFilt)
                {
                    ApplicationArea = All;
                    Caption = 'KFilt';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Rec.SetFilter(Other, '<>%1', KFilt);
                    end;
                }
                field(KSaveUpd; KSaveUpd)
                {
                    ApplicationArea = All;
                    Caption = 'KSaveUpd';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
                }
                field(Measured; Measured)
                {
                    ApplicationArea = All;
                    Caption = 'Measured';

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT SQO Log Mgt";
                    begin
                        Log.Add('M:start ' + Rec.Tag);
                        CurrPage.SaveRecord();
                        Rec.SetFilter(Tag, Measured);
                        CurrPage.Update(false);
                        Log.Add('M:done ' + Rec.Tag);
                    end;
                }
            }
            repeater(Control1)
            {
                ShowCaption = false;
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 2);
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 1);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 4);
        Log.Add('C:' + Rec.Tag);
    end;

    var
        WBase: Code[50];
        KStore: Code[50];
        KNoTrig: Code[50];
        KSave: Code[50];
        KUpdTrue: Code[50];
        KUpdFalse: Code[50];
        KFindLast: Code[50];
        KGet: Code[50];
        KFilt: Code[50];
        KSaveUpd: Code[50];
        Measured: Code[50];
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64373 "LT SQO Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, '', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue '', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, '', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue '', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue '', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_none_empty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L', 'leaves'));
        Observer.Expect('cell', 'at=F|v=<>F|log=M:start F;M:done F;C:E|cur=E|first=true:A:C:A|rows=ABCDE|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L', 'empty'));
        Observer.Expect('cell', 'at=F|v=Q|log=M:start F;M:done F;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L', 'leaves'));
        Observer.Expect('cell', 'at=F|v=<>F|log=M:start F;M:done F;C:E|cur=E|first=true:A:C:A|rows=ABCDE|next=false:E:|next2=false:E:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_L_empty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L', 'empty'));
        Observer.Expect('cell', 'at=F|v=Q|log=M:start F;M:done F|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_empty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,N', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,N', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,N', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,N', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N,N', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N,N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N,N', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NN_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N,N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_P_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'P', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'P', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_P_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'P', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'P', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_P_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'P', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_P_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'P', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'F', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_F_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'F', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'F', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_F_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'F', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'F', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_F_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'F', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'F', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_F_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'F', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_empty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,W', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,W', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,W', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,W', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,W', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,W', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,W', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,W', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,W', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GW_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,W', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,G', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,G', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,G', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,G', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,G', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,G', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'W,G', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'W,G', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'W,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'W,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,L', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,L', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,L', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,L', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,L', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,L', 'leaves'));
        Observer.Expect('cell', 'at=F|v=<>F|log=M:start F;M:done F;C:E|cur=E|first=true:A:C:A|rows=ABCDE|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,L', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,L', 'empty'));
        Observer.Expect('cell', 'at=F|v=Q|log=M:start F;M:done F;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'W,L', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'W,L', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'W,L', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WL_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'W,L', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_W_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_W_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_W_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_W_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'W', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,W', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,W', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,W', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,W', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,W', 'leaves'));
        Observer.Expect('cell', 'at=F|v=<>F|log=M:start F;M:done F;C:E|cur=E|first=true:A:C:A|rows=ABCDE|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,W', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,W', 'empty'));
        Observer.Expect('cell', 'at=F|v=Q|log=M:start F;M:done F;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L,W', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L,W', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L,W', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L,W', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=false:F:|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NP_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,P', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,P', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NP_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,P', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,P', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NP_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,P', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'N,P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NP_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'N,P', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,P', 'first'));
        Observer.Expect('cell', 'at=E|v=E..|log=M:start E;M:done E;C:E|cur=E|first=true:E:|rows=EF|next=true:F:C:F|next2=true::C:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,P', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,P', 'later'));
        Observer.Expect('cell', 'at=E|v=D..|log=M:start E;M:done E;C:E|cur=E|first=true:D:C:D|rows=DEF|next=true:F:C:F|next2=true::C:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,P', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,P', 'leaves'));
        Observer.Expect('cell', 'at=E|v=<>E|log=M:start E;M:done E;C:F|cur=F|first=true:A:C:A|rows=ABCDF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,P', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,P', 'empty'));
        Observer.Expect('cell', 'at=E|v=Q|log=M:start E;M:done E;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L,P', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L,P', 'first'));
        Observer.Expect('cell', 'at=E|v=E..|log=M:start E;M:done E;C:E|cur=E|first=true:E:|rows=EF|next=true:F:C:F|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'L,P', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LP_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'L,P', 'later'));
        Observer.Expect('cell', 'at=E|v=D..|log=M:start E;M:done E;C:E|cur=E|first=true:D:C:D|rows=DEF|next=true:F:C:F|next2=false:F:');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'R', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_R_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'R', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'R', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_R_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'R', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'R', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_R_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'R', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'R', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_R_first_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'R', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,X', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_GX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,X', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,G,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XGX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,G,X', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,G,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XGX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,G,X', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,X', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_NX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,X', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,N,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XNX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,N,X', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,N,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XNX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,N,X', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,L,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XLX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,L,X', 'first'));
        Observer.Expect('cell', 'at=F|v=F..|log=M:start F;M:done F;C:F|cur=F|first=true:F:|rows=F|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,L,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XLX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,L,X', 'later'));
        Observer.Expect('cell', 'at=F|v=E..|log=M:start F;M:done F;C:F|cur=F|first=true:E:C:E|rows=EF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,W,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XWX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,W,X', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,G,W,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XGWX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,G,W,X', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,G,W,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XGWX_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,G,W,X', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'X,R,X', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XRX_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'X,R,X', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'X,G,X', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_XGX_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'X,G,X', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', filter outcome 'same': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_N_same_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N', 'same'));
        Observer.Expect('cell', 'at=B|v=|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G', filter outcome 'same': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_G_same_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G', 'same'));
        Observer.Expect('cell', 'at=C|v=|log=M:start C;M:done C;C:C|cur=C|first=true:A:C:A|rows=ABCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'L,W', filter outcome 'same': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_LW_same_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'L,W', 'same'));
        Observer.Expect('cell', 'at=F|v=|log=M:start F;M:done F;C:F|cur=F|first=true:A:C:A|rows=ABCDEF|next=true::C:|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'W,G', filter outcome 'same': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_A_WG_same_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'W,G', 'same'));
        Observer.Expect('cell', 'at=C|v=|log=M:start C;M:done C;C:C|cur=C|first=true:A:C:A|rows=ABCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQO List"; Ops: Text)
    var
        Op: Text;
        Dummy: Text;
    begin
        foreach Op in Ops.Split(',') do
            case Op of
                '':
                    ;
                'L':
                    P.Last();
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
                'G':
                    P.GoToKey(3);
                'R':
                    Dummy := P.Tag.Value();
                'X':
                    Log.Clear();
                'W':
                    P.WBase.SetValue('V');
                'KStore':
                P.KStore.SetValue('V');
            'KNoTrig':
                P.KNoTrig.SetValue('V');
            'KSave':
                P.KSave.SetValue('V');
            'KUpdTrue':
                P.KUpdTrue.SetValue('V');
            'KUpdFalse':
                P.KUpdFalse.SetValue('V');
            'KFindLast':
                P.KFindLast.SetValue('V');
            'KGet':
                P.KGet.SetValue('V');
            'KFilt':
                P.KFilt.SetValue('V');
            'KSaveUpd':
                P.KSaveUpd.SetValue('V');
            else
                    Error('APP unknown op %1', Op);
            end;
    end;

    local procedure MeasuredText(Outcome: Text; Current: Text): Text
    var
        Pos: Integer;
    begin
        if Current = '' then
            Current := 'A';
        case Outcome of
            'first':
                exit(Current + '..');
            'later':
                begin
                    Pos := StrPos('ABCDEF', Current);
                    if Pos > 1 then
                        Pos -= 1;
                    exit(CopyStr('ABCDEF', Pos, 1) + '..');
                end;
            'leaves':
                exit('<>' + Current);
            'empty':
                exit('Q');
            'same':
                exit('');
        end;
        Error('APP unknown outcome %1', Outcome);
    end;

    local procedure Cut(Full: Text): Text
    var
        Pos: Integer;
    begin
        Pos := StrPos(Full, 'M:start');
        if Pos = 0 then
            exit('noM ' + Full);
        exit(CopyStr(Full, Pos));
    end;

    local procedure Prep(var P: TestPage "LT SQO List"; ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
    begin
        Log.Seed(Src, FGroup, HideA);
        Log.Clear();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        if TestFilter then
            P.Filter.SetFilter(Grp, 'S');
        Steps(P, Ops);
        Current := P.Tag.Value();
        Value := MeasuredText(Outcome, Current);
        Result := 'at=' + Current + '|v=' + Value;
        P.Measured.SetValue(Value);
        Result += '|log=' + Cut(Log.Take()) + '|cur=' + P.Tag.Value();
    end;

    // One cell: two runs of the same steps. Run 1 reads First() with its log and every row; run 2 reads Next twice.
    local procedure Cell(ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQO List";
        P2: TestPage "LT SQO List";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64374 "LT SQO Source Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 0, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnOpenPage in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, '', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:A|cur=A|first=true:A:|rows=ABCDEF|next=true:B:C:B|next2=true:C:C:C');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 0, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 0, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnInit in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 2, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnInit in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 0, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of an OnOpenPage subscriber in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, '', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 0, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, '', 'first'));
        Observer.Expect('cell', 'at=A|v=A..|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter the test sets on the TestPage, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter the test sets on the TestPage, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by a filter the test sets on the TestPage, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter the test sets on the TestPage, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter the test sets on the TestPage, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter the test sets on the TestPage, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by a filter the test sets on the TestPage, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, true, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQO List"; Ops: Text)
    var
        Op: Text;
        Dummy: Text;
    begin
        foreach Op in Ops.Split(',') do
            case Op of
                '':
                    ;
                'L':
                    P.Last();
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
                'G':
                    P.GoToKey(3);
                'R':
                    Dummy := P.Tag.Value();
                'X':
                    Log.Clear();
                'W':
                    P.WBase.SetValue('V');
                'KStore':
                P.KStore.SetValue('V');
            'KNoTrig':
                P.KNoTrig.SetValue('V');
            'KSave':
                P.KSave.SetValue('V');
            'KUpdTrue':
                P.KUpdTrue.SetValue('V');
            'KUpdFalse':
                P.KUpdFalse.SetValue('V');
            'KFindLast':
                P.KFindLast.SetValue('V');
            'KGet':
                P.KGet.SetValue('V');
            'KFilt':
                P.KFilt.SetValue('V');
            'KSaveUpd':
                P.KSaveUpd.SetValue('V');
            else
                    Error('APP unknown op %1', Op);
            end;
    end;

    local procedure MeasuredText(Outcome: Text; Current: Text): Text
    var
        Pos: Integer;
    begin
        if Current = '' then
            Current := 'A';
        case Outcome of
            'first':
                exit(Current + '..');
            'later':
                begin
                    Pos := StrPos('ABCDEF', Current);
                    if Pos > 1 then
                        Pos -= 1;
                    exit(CopyStr('ABCDEF', Pos, 1) + '..');
                end;
            'leaves':
                exit('<>' + Current);
            'empty':
                exit('Q');
            'same':
                exit('');
        end;
        Error('APP unknown outcome %1', Outcome);
    end;

    local procedure Cut(Full: Text): Text
    var
        Pos: Integer;
    begin
        Pos := StrPos(Full, 'M:start');
        if Pos = 0 then
            exit('noM ' + Full);
        exit(CopyStr(Full, Pos));
    end;

    local procedure Prep(var P: TestPage "LT SQO List"; ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
    begin
        Log.Seed(Src, FGroup, HideA);
        Log.Clear();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        if TestFilter then
            P.Filter.SetFilter(Grp, 'S');
        Steps(P, Ops);
        Current := P.Tag.Value();
        Value := MeasuredText(Outcome, Current);
        Result := 'at=' + Current + '|v=' + Value;
        P.Measured.SetValue(Value);
        Result += '|log=' + Cut(Log.Take()) + '|cur=' + P.Tag.Value();
    end;

    // One cell: two runs of the same steps. Run 1 reads First() with its log and every row; run 2 reads Next twice.
    local procedure Cell(ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQO List";
        P2: TestPage "LT SQO List";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64375 "LT SQO Table View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by the SourceTableView, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_none_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, '', 'first'));
        Observer.Expect('cell', 'at=B|v=B..|log=M:start B;M:done B;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by the SourceTableView, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_none_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue '', row A hidden by the SourceTableView, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_none_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, '', 'empty'));
        Observer.Expect('cell', 'at=B|v=Q|log=M:start B;M:done B;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by the SourceTableView, filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_N_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, 'N', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by the SourceTableView, filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_N_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, 'N', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by the SourceTableView, filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N', row A hidden by the SourceTableView, filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_N_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, true, false, 'N', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQO List View"; Ops: Text)
    var
        Op: Text;
        Dummy: Text;
    begin
        foreach Op in Ops.Split(',') do
            case Op of
                '':
                    ;
                'L':
                    P.Last();
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
                'G':
                    P.GoToKey(3);
                'R':
                    Dummy := P.Tag.Value();
                'X':
                    Log.Clear();
                'W':
                    P.WBase.SetValue('V');
                'KStore':
                P.KStore.SetValue('V');
            'KNoTrig':
                P.KNoTrig.SetValue('V');
            'KSave':
                P.KSave.SetValue('V');
            'KUpdTrue':
                P.KUpdTrue.SetValue('V');
            'KUpdFalse':
                P.KUpdFalse.SetValue('V');
            'KFindLast':
                P.KFindLast.SetValue('V');
            'KGet':
                P.KGet.SetValue('V');
            'KFilt':
                P.KFilt.SetValue('V');
            'KSaveUpd':
                P.KSaveUpd.SetValue('V');
            else
                    Error('APP unknown op %1', Op);
            end;
    end;

    local procedure MeasuredText(Outcome: Text; Current: Text): Text
    var
        Pos: Integer;
    begin
        if Current = '' then
            Current := 'A';
        case Outcome of
            'first':
                exit(Current + '..');
            'later':
                begin
                    Pos := StrPos('ABCDEF', Current);
                    if Pos > 1 then
                        Pos -= 1;
                    exit(CopyStr('ABCDEF', Pos, 1) + '..');
                end;
            'leaves':
                exit('<>' + Current);
            'empty':
                exit('Q');
            'same':
                exit('');
        end;
        Error('APP unknown outcome %1', Outcome);
    end;

    local procedure Cut(Full: Text): Text
    var
        Pos: Integer;
    begin
        Pos := StrPos(Full, 'M:start');
        if Pos = 0 then
            exit('noM ' + Full);
        exit(CopyStr(Full, Pos));
    end;

    local procedure Prep(var P: TestPage "LT SQO List View"; ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
    begin
        Log.Seed(Src, FGroup, HideA);
        Log.Clear();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        if TestFilter then
            P.Filter.SetFilter(Grp, 'S');
        Steps(P, Ops);
        Current := P.Tag.Value();
        Value := MeasuredText(Outcome, Current);
        Result := 'at=' + Current + '|v=' + Value;
        P.Measured.SetValue(Value);
        Result += '|log=' + Cut(Log.Take()) + '|cur=' + P.Tag.Value();
    end;

    // One cell: two runs of the same steps. Run 1 reads First() with its log and every row; run 2 reads Next twice.
    local procedure Cell(ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQO List View";
        P2: TestPage "LT SQO List View";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)
codeunit 64376 "LT SQO Earlier Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KStore', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKStore_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KStore', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KStore', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKStore_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KStore', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KStore', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKStore_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KStore', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KStore', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKStore_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KStore', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KStore', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKStore_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KStore', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KStore,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KStoreG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KStore,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KStore', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKStore_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KStore', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KNoTrig', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKNoTrig_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KNoTrig', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KNoTrig', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKNoTrig_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KNoTrig', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KNoTrig', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKNoTrig_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KNoTrig', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KNoTrig', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKNoTrig_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KNoTrig', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KNoTrig', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKNoTrig_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KNoTrig', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KNoTrig,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KNoTrigG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KNoTrig,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KNoTrig', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKNoTrig_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KNoTrig', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSave', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSave_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSave', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSave', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSave_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSave', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSave', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSave_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSave', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSave', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSave_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSave', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KSave', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSave_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KSave', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KSave,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KSaveG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KSave,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KSave', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKSave_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KSave', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdTrue', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdTrue_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdTrue', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdTrue', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdTrue_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdTrue', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdTrue', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdTrue_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdTrue', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdTrue', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdTrue_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdTrue', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KUpdTrue', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdTrue_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KUpdTrue', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KUpdTrue,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KUpdTrueG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KUpdTrue,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KUpdTrue', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKUpdTrue_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KUpdTrue', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdFalse', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdFalse_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdFalse', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdFalse', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdFalse_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdFalse', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdFalse', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdFalse_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdFalse', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KUpdFalse', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdFalse_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KUpdFalse', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KUpdFalse', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKUpdFalse_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KUpdFalse', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KUpdFalse,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KUpdFalseG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KUpdFalse,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KUpdFalse', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKUpdFalse_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KUpdFalse', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFindLast', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFindLast_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFindLast', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFindLast', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFindLast_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFindLast', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFindLast', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFindLast_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFindLast', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFindLast', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFindLast_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFindLast', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KFindLast', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFindLast_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KFindLast', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KFindLast,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KFindLastG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KFindLast,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KFindLast', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKFindLast_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KFindLast', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KGet', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKGet_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KGet', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KGet', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKGet_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KGet', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KGet', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKGet_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KGet', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KGet', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKGet_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KGet', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KGet', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKGet_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KGet', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KGet,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KGetG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KGet,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KGet', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKGet_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KGet', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFilt', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFilt_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFilt', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFilt', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFilt_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFilt', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFilt', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFilt_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFilt', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KFilt', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFilt_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KFilt', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KFilt', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKFilt_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KFilt', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KFilt,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KFiltG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KFilt,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KFilt', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKFilt_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KFilt', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSaveUpd', filter outcome 'first': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSaveUpd_first_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSaveUpd', 'first'));
        Observer.Expect('cell', 'at=C|v=C..|log=M:start C;M:done C;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSaveUpd', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSaveUpd_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSaveUpd', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSaveUpd', filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSaveUpd_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSaveUpd', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:A:C:A|rows=ABDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'G,KSaveUpd', filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSaveUpd_empty_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'G,KSaveUpd', 'empty'));
        Observer.Expect('cell', 'at=C|v=Q|log=M:start C;M:done C;C:;C:|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, calls before the measured header SetValue 'G,KSaveUpd', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GKSaveUpd_later_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, false, false, 'G,KSaveUpd', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'KSaveUpd,G', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_KSaveUpdG_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'KSaveUpd,G', 'later'));
        Observer.Expect('cell', 'at=C|v=B..|log=M:start C;M:done C;C:C|cur=C|first=true:B:C:B|rows=BCDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, calls before the measured header SetValue 'N,KSaveUpd', filter outcome 'later': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_NKSaveUpd_later_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 0, false, false, 'N,KSaveUpd', 'later'));
        Observer.Expect('cell', 'at=B|v=A..|log=M:start B;M:done B;C:B|cur=B|first=true:A:C:A|rows=ABCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQO List"; Ops: Text)
    var
        Op: Text;
        Dummy: Text;
    begin
        foreach Op in Ops.Split(',') do
            case Op of
                '':
                    ;
                'L':
                    P.Last();
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
                'G':
                    P.GoToKey(3);
                'R':
                    Dummy := P.Tag.Value();
                'X':
                    Log.Clear();
                'W':
                    P.WBase.SetValue('V');
                'KStore':
                P.KStore.SetValue('V');
            'KNoTrig':
                P.KNoTrig.SetValue('V');
            'KSave':
                P.KSave.SetValue('V');
            'KUpdTrue':
                P.KUpdTrue.SetValue('V');
            'KUpdFalse':
                P.KUpdFalse.SetValue('V');
            'KFindLast':
                P.KFindLast.SetValue('V');
            'KGet':
                P.KGet.SetValue('V');
            'KFilt':
                P.KFilt.SetValue('V');
            'KSaveUpd':
                P.KSaveUpd.SetValue('V');
            else
                    Error('APP unknown op %1', Op);
            end;
    end;

    local procedure MeasuredText(Outcome: Text; Current: Text): Text
    var
        Pos: Integer;
    begin
        if Current = '' then
            Current := 'A';
        case Outcome of
            'first':
                exit(Current + '..');
            'later':
                begin
                    Pos := StrPos('ABCDEF', Current);
                    if Pos > 1 then
                        Pos -= 1;
                    exit(CopyStr('ABCDEF', Pos, 1) + '..');
                end;
            'leaves':
                exit('<>' + Current);
            'empty':
                exit('Q');
            'same':
                exit('');
        end;
        Error('APP unknown outcome %1', Outcome);
    end;

    local procedure Cut(Full: Text): Text
    var
        Pos: Integer;
    begin
        Pos := StrPos(Full, 'M:start');
        if Pos = 0 then
            exit('noM ' + Full);
        exit(CopyStr(Full, Pos));
    end;

    local procedure Prep(var P: TestPage "LT SQO List"; ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
    begin
        Log.Seed(Src, FGroup, HideA);
        Log.Clear();
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        if TestFilter then
            P.Filter.SetFilter(Grp, 'S');
        Steps(P, Ops);
        Current := P.Tag.Value();
        Value := MeasuredText(Outcome, Current);
        Result := 'at=' + Current + '|v=' + Value;
        P.Measured.SetValue(Value);
        Result += '|log=' + Cut(Log.Take()) + '|cur=' + P.Tag.Value();
    end;

    // One cell: two runs of the same steps. Run 1 reads First() with its log and every row; run 2 reads Next twice.
    local procedure Cell(ViewMode: Boolean; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQO List";
        P2: TestPage "LT SQO List";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}
