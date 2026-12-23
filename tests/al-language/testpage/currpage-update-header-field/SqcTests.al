// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table, pages and codeunits of SqoTests.al
// Probe: the rows a TestPage list holds after a header OnValidate filters the current row out, when a filter of the page is
//   taken away at a chosen moment, and the OpenView twins of the filter sources of SqoTests.al (al-runner issue 6924).
// Object ids 64377 to 64385 (table 64377, pages 64377 and 64378, codeunits 64377, 64379, 64383, 64384, 64385).
// BC versions: 27, 28, 29
// Measured (BC 28.5 standalone; the CI run of this file's pull request measures 27.5 and 29.0): 44 cells.

// local object: probe shape of its own (the moment the filter is taken away varies per cell)
table 64377 "LT SQC Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Moment; Integer) { }
        field(3; FGroup; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

// Moment: 1 = OnInit, 2 = OnOpenPage, 3 = first OnAfterGetRecord, 4 = first OnAfterGetCurrRecord, 0 = a header control or an action.
// local object: probe shape of its own (one per page instance, so that a row trigger takes the filter away once)
codeunit 64377 "LT SQC Clearer"
{
    var
        Done: Boolean;

    procedure SetMoment(Moment: Integer; FGroup: Integer)
    var
        Cfg: Record "LT SQC Cfg";
    begin
        Cfg.DeleteAll();
        Cfg.PK := '';
        Cfg.Moment := Moment;
        Cfg.FGroup := FGroup;
        Cfg.Insert();
    end;

    procedure At(var Row: Record "LT SQO Row"; Moment: Integer)
    var
        Cfg: Record "LT SQC Cfg";
    begin
        if Done or not Cfg.Get('') then
            exit;
        if Cfg.Moment = Moment then begin
            Done := true;
            Take(Row);
        end;
    end;

    procedure Take(var Row: Record "LT SQO Row")
    var
        Cfg: Record "LT SQC Cfg";
    begin
        if not Cfg.Get('') then
            exit;
        Row.FilterGroup(Cfg.FGroup);
        Row.SetRange(Grp);
        Row.FilterGroup(0);
    end;
}

// local object: probe shape of its own (a source filter taken away at a chosen moment)
page 64377 "LT SQC List"
{
    PageType = List;
    SourceTable = "LT SQO Row";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(KClear; KClear)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Clearer.Take(Rec);
                    end;
                }
                field(Measured; Measured)
                {
                    ApplicationArea = All;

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
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ClearAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Clearer.Take(Rec);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 2);
        Clearer.At(Rec, 1);
    end;

    trigger OnOpenPage()
    begin
        Clearer.At(Rec, 2);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Clearer.At(Rec, 4);
        Log.Add('C:' + Rec.Tag);
    end;

    var
        Clearer: Codeunit "LT SQC Clearer";
        KClear: Code[50];
        Measured: Code[50];
}

// local object: probe shape of its own (a source filter taken away at a chosen moment)
page 64378 "LT SQC Rec List"
{
    PageType = List;
    SourceTable = "LT SQO Row";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(KClear; KClear)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Clearer.Take(Rec);
                    end;
                }
                field(Measured; Measured)
                {
                    ApplicationArea = All;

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
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ClearAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Clearer.Take(Rec);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Log.SourceFilter(Rec, 2);
        Clearer.At(Rec, 1);
    end;

    trigger OnOpenPage()
    begin
        Clearer.At(Rec, 2);
    end;

    trigger OnAfterGetRecord()
    begin
        Clearer.At(Rec, 3);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQO Log Mgt";
    begin
        Clearer.At(Rec, 4);
        Log.Add('C:' + Rec.Tag);
    end;

    var
        Clearer: Codeunit "LT SQC Clearer";
        KClear: Code[50];
        Measured: Code[50];
}

codeunit 64379 "LT SQC Clear Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in OnInit, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnInit0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in OnInit, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnInit0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 1, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in OnOpenPage, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnOpen0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in OnOpenPage, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnOpen0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 2, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in the first OnAfterGetCurrRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetCurr0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in the first OnAfterGetCurrRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetCurr0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 4, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in an earlier header control before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Ctl0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 0, true, false, 'KClear', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in an earlier header control before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Ctl0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 0, true, false, 'KClear', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in an earlier header control after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_CtlRead0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 0, true, false, 'R,KClear', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in an earlier header control after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_CtlRead0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 0, true, false, 'R,KClear', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in a page action before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Act0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 0, true, false, 'A', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in a page action before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Act0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 0, true, false, 'A', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in a page action after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_ActRead0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 0, true, false, 'R,A', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in a page action after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_ActRead0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 0, true, false, 'R,A', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in OnInit, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnInit2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 1, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in OnInit, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnInit2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 1, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in OnOpenPage, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnOpen2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 2, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in OnOpenPage, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_OnOpen2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 2, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in the first OnAfterGetCurrRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetCurr2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 4, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in the first OnAfterGetCurrRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetCurr2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 4, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in an earlier header control before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Ctl2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 2, true, false, 'KClear', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in an earlier header control before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Ctl2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 2, true, false, 'KClear', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in an earlier header control after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_CtlRead2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 2, true, false, 'R,KClear', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in an earlier header control after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_CtlRead2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 2, true, false, 'R,KClear', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in a page action before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Act2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 2, true, false, 'A', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in a page action before the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_Act2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 2, true, false, 'A', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in a page action after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_ActRead2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 0, 2, 2, true, false, 'R,A', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in a page action after the test read a value, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_ActRead2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 2, 2, true, false, 'R,A', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQC List"; Ops: Text)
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
                    'KClear':
                    P.KClear.SetValue('V');
                'A':
                    P.ClearAct.Invoke();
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

    local procedure Prep(var P: TestPage "LT SQC List"; ViewMode: Boolean; Moment: Integer; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
        Clearer: Codeunit "LT SQC Clearer";
    begin
        Log.Seed(Src, FGroup, HideA);
        Clearer.SetMoment(Moment, FGroup);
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
    local procedure Cell(ViewMode: Boolean; Moment: Integer; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQC List";
        P2: TestPage "LT SQC List";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Moment, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Moment, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)

codeunit 64383 "LT SQC Rec Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 0 that is taken away in the first OnAfterGetRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetRec0_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that is taken away in the first OnAfterGetRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetRec0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 3, 2, 0, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=A|v=<>A|log=M:start A;M:done A;C:B|cur=B|first=true:B:|rows=BCDEF|next=true:C:C:C|next2=true:D:C:D');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenEdit, row A hidden by a filter of OnInit in filter group 2 that is taken away in the first OnAfterGetRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetRec2_N_leaves_Edit()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(false, 3, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2 that is taken away in the first OnAfterGetRecord, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_C_GetRec2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 3, 2, 2, true, false, '', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    local procedure Steps(var P: TestPage "LT SQC Rec List"; Ops: Text)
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
                    'KClear':
                    P.KClear.SetValue('V');
                'A':
                    P.ClearAct.Invoke();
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

    local procedure Prep(var P: TestPage "LT SQC Rec List"; ViewMode: Boolean; Moment: Integer; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        Current: Text;
        Value: Text;
        Clearer: Codeunit "LT SQC Clearer";
    begin
        Log.Seed(Src, FGroup, HideA);
        Clearer.SetMoment(Moment, FGroup);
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
    local procedure Cell(ViewMode: Boolean; Moment: Integer; Src: Integer; FGroup: Integer; HideA: Boolean; TestFilter: Boolean; Ops: Text; Outcome: Text) Result: Text
    var
        P: TestPage "LT SQC Rec List";
        P2: TestPage "LT SQC Rec List";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := Prep(P, ViewMode, Moment, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Moved := P.First();
        Result += '|first=' + Format(Moved, 0, 9) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value();
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();
        Log.Clear();

        Prep(P2, ViewMode, Moment, Src, FGroup, HideA, TestFilter, Ops, Outcome);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved, 0, 9) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}

// local object: probe shape of its own (row triggers, header controls and source filters vary per cell)

codeunit 64384 "LT SQO Source View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnOpenPage in filter group 0, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 1, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnOpenPage in filter group 2, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnOpen2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 1, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 2, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 2, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of an OnOpenPage subscriber in filter group 0, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 3, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of an OnOpenPage subscriber in filter group 2, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_Sub2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 3, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnAfterGetCurrRecord in filter group 0, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 4, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnAfterGetCurrRecord in filter group 2, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_RowTrig2_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 4, 2, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:C:|rows=CDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of the test, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TestFilter0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, true, true, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that OnOpenPage removes, a header SetValue with filter outcome 'empty': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure OnInit0_OnOpenRemoves_none_empty_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 5, 0, false, false, '', 'empty'));
        Observer.Expect('cell', 'at=A|v=Q|log=M:start A;M:done A|cur=|first=false::|rows=|next=false::|next2=false::');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0 that OnOpenPage removes, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure OnInit0_OnOpenRemoves_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 5, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
        Observer.Verify();
    end;

    // CLAIM: TestPage opened with OpenView, row A hidden by a filter of OnInit in filter group 0, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_OnInit0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 2, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=B|v=<>B|log=M:start B;M:done B;C:C|cur=C|first=true:A:C:A|rows=ACDEF|next=true:D:C:D|next2=true:E:C:E');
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

codeunit 64385 "LT SQO TableView View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQO Log Mgt";

    // CLAIM: TestPage opened with OpenView, row A hidden by the SourceTableView, a header SetValue with filter outcome 'leaves': the log, the rows the page stands on, First(), the rows and Next() twice are as the Expect line states.
    [Test]
    procedure SQ_B_TableView0_N_leaves_View()
    begin
        Observer.Discard();
        Observer.Observe('cell', Cell(true, 0, 0, true, false, 'N', 'leaves'));
        Observer.Expect('cell', 'at=C|v=<>C|log=M:start C;M:done C;C:D|cur=D|first=true:B:C:B|rows=BDEF|next=true:E:C:E|next2=true:F:C:F');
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
