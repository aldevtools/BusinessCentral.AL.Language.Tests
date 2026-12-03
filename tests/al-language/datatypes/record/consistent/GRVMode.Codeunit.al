// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-commitbehavior-attribute
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 88447-88477 (GRV Kind, GRV Act Type, GRV X, GRV Y, GRV W, GRV D,
//   GRV A3, GRV S2, GRV Order Card, GRV Invoice Card, GRV Credit Memo Card, GRV Return Order Card, GRV Mode, GRV Steps, GRV Inner D,
//   GRV Inner A3, GRV Inner S2, GRV Preview, GRV YesNo, GRV Tests, GRV W Holder, GRV Seq Mgt, GRV Preview Handler, GRV GL Post,
//   GRV To GL, GRV Item Post, GRV Post Invoice, GRV Inner Post, GRV Post YesNo, GRV Inv Posting, GRV E), 88478-88481 (GRV V, GRV U,
//   GRV OV Steps, GRV GV Post) and the interface "GRV Invoice Posting"
// Probe: from al-runner issue 9469 (guarded Codeunit.Run with Consistent(false), follow-up of ConsistentGuardedRunRecTwoKey.al and
//   ConsistentGuardedRunPageConst.al). The posting preview flow: a page action or the test calls a "Yes/No" codeunit's Preview(Rec),
//   which binds itself and calls Preview(Subscriber, RecVar) of a preview codeunit; its [CommitBehavior(CommitBehavior::Error)]
//   procedure raises an integration event; the bound subscriber copies RecVar into a local record and runs the inner codeunit
//   guarded (Result := Inner.Run(Rec)); then the preview codeunit logs the result, calls Consistent(true) on a new variable of the
//   preview state table (the StopPreviewMode shape) and raises Error('END').
// Area: the cells (the preview under asserterror; then a Commit in the caller; then the durable rows):
//   - Doc_<Page>_Again / _AgainLifted: the argument is the Rec of a Document page on GRV D (key: Doc Kind Enum, No. Code) whose
//     SourceTableView is where("Doc Kind" = filter(<member>)), member Order (1), Invoice (2), Credit Memo (3) or Return Order (5),
//     and whose OnOpenPage sets SetRange("Date Filter", 0D, WorkDate()); the page is opened by Page.Run(Page, Rec) under Trap
//     (InvoiceTpFilter: OpenEdit and the TestPage filter No. = 1 instead). Steps: Again = startx,fya,fyc,err; AgainLifted =
//     startx,fwa,twa,fwa,twa,fya,fyc,err (W is marked and lifted twice by the same variable before).
//     Two variables of GRV W (each page): _AgainLiftedTwoVars = startx,fwa,twa,fwb,twb,fya,fyc,err (two locals);
//     _AgainLiftedTwoHolders = startx,hfa,hta,hfb,htb,fya,fyc,err (the global W of two instances of GRV W Holder, the shape of
//     two posting codeunit instances with their own global entry record). Invoice only: _AgainLiftedTwoHoldersInterleaved =
//     startx,hfa,hfb,hta,htb,fya,fyc,err; _AgainLiftedTwoVarsTwoRows = startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err.
//   - A3_ThreeKey_ReleasedThenHeld: the argument is a GRV A3 record (key: Activity Type Enum, No. Code, Line No. Integer) with
//     SetRange("Source Type", 39), SetRange("Source No.", 'S1'), SetRange("Activity Type", Put-away), called from the test.
//     Steps startx,txb,fya,err. A3_ThreeKeyInvt_ReleasedThenHeld: the same with SetRange("Activity Type", "Invt. Put-away") (4).
//     The inventory pick cells (the shape of Microsoft's inventory pick posting preview of a sales order) add the rows of
//     InsertPickRows and use the same steps: A3_ThreeKeyInvtPick_ReleasedThenHeld = SetRange("Source Type", 37) (Sales Line),
//     SetRange("Source No.", 'S1'), SetRange("Activity Type", "Invt. Pick") (5); its neighbors _ThreeKeyInvtPickPurch_ (39 with
//     5), _ThreeKeyInvtSales_ (37 with Invt. Put-away, 4) and _ThreeKeyPickSales_ (37 with Pick, 2).
//   - S2_KeyFirst_AgainThenHeld / _StartAgainThenHeld: the argument is a GRV S2 record (key: No. Code, Line No. Integer) with
//     SetRange("No.", '1'), called from the test. Steps fxa,txb,fxc,fya,err / startx,txb,fxc,fya,err.
//   - D_NoFilter_CommitProhibited: the argument is a GRV D record without a filter, called from the test. Steps startx,fya,commit.
//   - Post_InvoiceCard_CommitThenFieldError: not the preview: the Invoice card's Post action calls a table procedure of GRV D that
//     runs the inner codeunit guarded on Rec (if not Codeunit.Run(Inner, Rec)), with no CommitBehavior; the page is opened with
//     OpenEdit and GoToRecord. Steps commit,fwa,twa,fwa,ferr (ferr = FieldError on a GRV Y record). Post_InvoiceCard_TwoCommits
//     ThenFieldError: commit,commit,fwa,twa,fwa,ferr; Post_InvoiceCard_CommitAfterLiftThenFieldError: commit,fwa,twa,commit,fwa,ferr.
//     The same three with the end mark set by another variable than the lifted one: ...OtherVariable (fwb instead of the last fwa)
//     and ...OtherHolder (hfa,hta lift, hfb marks at the end).
//   - Doc_<Page>_DeepHolders / _DeepHoldersFirst (kind 'dd'; the call structure of Microsoft's purchase posting preview): the
//     subscriber runs GRV Inner Post guarded. Steps: seqactive = the SingleInstance GRV Seq Mgt state is active from an earlier
//     preview; seqstart = its preview start (lifts an active state with Consistent(true), then inserts and marks Consistent(false) on
//     a local of the SingleInstance codeunit); pcloc = a local GRV Preview Handler instance marks GRV Y; item = GRV Item Post inserts
//     GRV E with Insert(true), so the bound GRV Preview Handler instance marks GRV Y again; deferred = holder A (the global GRV W of the
//     GRV GL Post held by GRV To GL held by GRV Item Post) marks, inserts, marks, then lifts, inserts, lifts; blf/bl = holder B (the
//     global GRV GL Post of GRV Inner Post, passed by var through the interface held in a global) marks twice / lifts twice.
//     DeepHolders = seqactive,seqstart,pcloc,item,deferred,blf,bl,err (Order, Invoice, CreditMemo, ReturnOrder, InvoiceTpFilter);
//     DeepHoldersFirst = the same without seqactive (Invoice, InvoiceTpFilter); InvoiceTpFilter only: _DeepHoldersBMarkedTwice
//     (blf twice) and _DeepStartThenError (seqstart,err). Order, CreditMemo, ReturnOrder and InvoiceTpFilter also get the
//     _AgainLiftedTwoHoldersInterleaved and _AgainLiftedTwoVarsTwoRows cells of the Invoice page.
//   - Post_InvoiceCard_DeepHoldersCommitsThenFieldError: the Invoice card's PostDeep action: Commit, then the guarded run of
//     GRV Post YesNo through a codeunit id in a variable, which runs GRV Inner Post unguarded. Steps seqstop,commit,commit,
//     deferred,blf,ferr.
//   Steps: startx = insert a row into GRV X and Consistent(false) on that local variable (gone when the step returns);
//   fxa/fxc/fya/fyc/fwa/fwb = Consistent(false) on the variable XA/XC/YA/YC/WA/WB; txb/twa/twb = Consistent(true) on XB/WA/WB;
//   hfa/hfb = Consistent(false) and hta/htb = Consistent(true) on the global W of the holder instance HA/HB; iwa1/iwb2 = insert
//   GRV W row 1/2 through WA/WB; commit = Commit();
//   err = Error('inner failed'); ferr = YA.FieldError(Name). The step variables are locals of the step procedure.
//   - OV_<Path>_<Category>_<Table>_<Arm> (other variables): only Consistent calls should change a table's mark; these cells run
//     record methods on variables that never call Consistent. Path Preview = the Order card's Preview action (prefix startx in
//     the Err arms), Post = the Invoice card's Post action (prefix commit). GRV V is marked by mva/mvc = Consistent(false) on the
//     step locals VA/VC and lifted by lva = Consistent(true) on VA. Arms: HeldErr = mva,<b>,mvc,<a>,err; LiftedErr =
//     mva,<b>,lva,<a>,err; HeldEnd = mva,<b>,mvc,<a> (the run ends with the mark held); LiftedEnd = mva,<b>,lva,<a> (set back
//     to true). <b> (between the marks) and <a> (after the last Consistent call) run one category on VZ (another step local of
//     GRV V, table Marked) or on UZ (a step local of GRV U, never marked, table Unmarked), through GRV OV Steps (passed by var):
//     Read = Get, FindFirst, FindLast, Find('-'), FindSet/Next, IsEmpty, Count; Filter = SetRange, SetFilter, SetCurrentKey,
//     FilterGroup(2)/SetRange/FilterGroup(0), Reset; Write/WriteTrig = Insert, Modify, Delete, Insert (RunTrigger false/true);
//     Bulk/BulkTrig = two Inserts, ModifyAll, DeleteAll (RunTrigger false/true); Validate = Get, Validate of a field with
//     OnValidate; TestField = Get, TestField(Name, value), TestField(Id); LockTable; Copy = Copy from VA (Marked) or another
//     GRV U local (Unmarked), then TransferFields from UZ (Marked) or from VA (Unmarked); RecRef = Get, RecordRef.GetTable,
//     FieldRef value, RecordRef.Modify. FieldError cells end with Get and FieldError on VZ / UZ instead of err (Err arms only).
//     None = no other-variable method (the control). Both tables have insert, modify, delete and OnValidate triggers that log.
//   - OVP_<Path>_<Category>_<Table>_<Relation> (other variables on the paths of Microsoft's put-away, direct transfer shipment
//     and sales previews): Path A3Invt = the A3 record with Invt. Put-away, steps startx,<b>,txb,mva,<a>,err; S2 = the S2 record,
//     startx,<b>,txb,fxc,mva,<a>,err; NoFilter = the GRV D record without a filter, startx,<b>,mva,<a>,commit (mva instead of the
//     fya of the A3, S2 and D_NoFilter cells: GRV V holds the end mark). <b> runs right after the first mark, <a> after the last
//     Consistent call. Relation: Local = VZ / UZ (other DoSteps locals, through GRV OV Steps, as the OV cells); Global = the
//     globals GV / GU of GRV GV Post, an instance in a local of DoSteps, methods called directly in that codeunit; HeldGlobal = the
//     same through an instance in a global of GRV Steps; Temp = temporary GRV V / GRV U locals of DoSteps (row 1 inserted at their
//     first step), through GRV OV Steps. Categories as the OV cells, plus Assign = Get, field assignments, Init, field
//     assignments, a record assignment (from VA, or from another GRV U variable), no Modify; Meta = SetLoadFields, ReadIsolation,
//     Get, IsTemporary, RecordId, FieldCaption, TableCaption, FieldName, FieldNo, SetRange, GetFilter, GetFilters, CopyFilters,
//     Ascending, ReadPermission, Get, Mark, MarkedOnly, Count, ClearMarks, CalcSums, Clear. FieldError cells (A3Invt and S2 only)
//     end with Get and FieldError on the variable instead of err. None = the path's control. Path A3InvtPick = every A3Invt cell
//     with the inventory pick argument of A3_ThreeKeyInvtPick_ReleasedThenHeld (same steps).
//   Each cell reads: the error the asserterror sees, the log (the inner codeunit's view of the argument, the run's return value,
//   last error text and code, the argument's view after the run), the error of a later Commit, and the durable rows.
// What BC did: every cell: the guarded run returns false, the error stays Dialog-coded inside the run's last error, the caller's
//   asserterror sees END (the page cells as TestWrapped:Dialog), a later Commit in the caller works (END, Dialog), and no write of the
//   run is durable (x=0); the argument keeps the caller's filters and FilterGroup 0 after the run.
//   - Doc, A3 (Put-away, Invt. Put-away, and the inventory pick cells: Invt. Pick of a Sales Line (37) or of 39, Invt. Put-away
//     and Pick of 37), S2 cells: run=No, text 'inner failed', code Dialog; marks held at the end or
//     lifted before do not change it, also when two different variables of GRV W (two locals, two holder instances,
//     interleaved, on two different rows) set and lift the marks.
//   - D_NoFilter_CommitProhibited: the Commit inside the run under the caller's CommitBehavior Error ends the run with run=No,
//     text 'Commit is prohibited in the current scope. ...', code DB:Ok.
//   - Post_InvoiceCard_CommitThenFieldError: no CommitBehavior; the Commit inside the run works, then the FieldError ends the run
//     with run=No, code NCLCSRTS:TableErrorStr. The same with two Commits before the marks (TwoCommits) and with the second Commit
//     after the lift (CommitAfterLift), and in all three when the end mark comes from another variable than the lifted one.
//   - The deep cells give the same result: run=No, text 'inner failed', code Dialog for every Doc deep cell (also the seqactive
//     variant, holder B marked twice, and the start-then-error cell); no row of GRV E is durable (e=0). The deep Post cell gives
//     run=No with text "Name must not be y1 in GRV Y Id='1'." and code NCLCSRTS:TableErrorStr after its two Commits.
//   - OV cells: the record methods on the other variables change nothing about the run's end, in every category, on both
//     tables, in both paths (each arm gives the result of its None control; only the trigger log lines and the rows written
//     differ): HeldErr and LiftedErr: run=No, text 'inner failed', code Dialog (FieldError cells: "Name must not be v1 in GRV V
//     Id='1'." / u1 in GRV U, code NCLCSRTS:TableErrorStr), nothing durable. HeldEnd: the run raises past the guard: the caller
//     sees "The transaction cannot be completed because it will cause inconsistencies in the GRV V table. ..." (code
//     TestWrapped:CSide, no run= log line), nothing durable. LiftedEnd: run=Yes with empty last error, and the run's writes are
//     durable in both paths (also under the preview's CommitBehavior Error): Write 12:kb, 13:ka; Bulk 22:bb, 32:ba; RecRef row 1
//     named rra; Validate without Modify writes nothing.
//   - OVP cells: the record methods on the other variables change nothing about the run's end, in every category, relation and
//     table, on all four paths (each cell gives its path's None control; only the trigger log lines differ): A3Invt, A3InvtPick and S2:
//     run=No, text 'inner failed', code Dialog; NoFilter: run=No, the Commit-prohibited text, code DB:Ok; FieldError cells:
//     run=No, "Name must not be v1 in GRV V Id='1'." / u1 in GRV U, code NCLCSRTS:TableErrorStr. Nothing is durable (v=1:v1:
//     u=1:u1:), and a later Commit in the caller works.
//   The log shows the work date as WORKDATE (it differs between BC builds).
// local object: the tests must commit (a guarded Codeunit.Run commits), and the preview flow is the code under test.
// BC versions: 27.5, 28.5, 29.0

enum 88447 "GRV Kind"
{
    Extensible = false;

    value(0; Quote) { }
    value(1; Order) { }
    value(2; Invoice) { }
    value(3; "Credit Memo") { }
    value(4; "Blanket Order") { }
    value(5; "Return Order") { }
}

enum 88448 "GRV Act Type"
{
    Extensible = false;

    value(0; " ") { }
    value(1; "Put-away") { }
    value(2; Pick) { }
    value(3; Movement) { }
    value(4; "Invt. Put-away") { }
    value(5; "Invt. Pick") { }
}

table 88449 "GRV X"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88450 "GRV Y"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88451 "GRV W"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88452 "GRV D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Kind"; Enum "GRV Kind") { }
        field(2; "No."; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; "Doc Kind", "No.") { Clustered = true; }
    }

    // The SendToPosting shape: the guarded run on the record itself, without a CommitBehavior.
    procedure SendToPosting()
    var
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
        Ok: Boolean;
    begin
        Ok := Codeunit.Run(Codeunit::"GRV Inner D", Rec);
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        RecRef.GetTable(Rec);
        Mode.Log('arg ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        ClearLastError();
        Error('END');
    end;

    // The deep SendToPosting shape: a Commit, then the guarded run of a posting codeunit whose id is in a variable; that codeunit
    // runs the inner posting codeunit unguarded (a nested Codeunit.Run).
    procedure SendToPostingDeep()
    var
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
        PostingCodeunitID: Integer;
        Ok: Boolean;
    begin
        PostingCodeunitID := Codeunit::"GRV Post YesNo";
        Commit();
        Ok := Codeunit.Run(PostingCodeunitID, Rec);
        Mode.Log('run=' + Format(Ok));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        RecRef.GetTable(Rec);
        Mode.Log('arg ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        ClearLastError();
        Error('END');
    end;
}

// The entry table of the deep shape: the item posting codeunit inserts into it with Insert(true); the bound preview handler
// subscribes to its OnAfterInsertEvent.
table 88477 "GRV E"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The invoice posting interface of the deep shape: the inner posting codeunit holds it in a global and passes its own global
// GRV GL Post instance by var.
interface "GRV Invoice Posting"
{
    procedure PostLines(var GLPost: Codeunit "GRV GL Post"; Balanced: Boolean);
    procedure PostLedgerEntry(var GLPost: Codeunit "GRV GL Post");
}

enum 88476 "GRV Inv Posting" implements "GRV Invoice Posting"
{
    Extensible = false;

    value(0; Default) { Implementation = "GRV Invoice Posting" = "GRV Post Invoice"; }
}

table 88453 "GRV A3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Activity Type"; Enum "GRV Act Type") { }
        field(2; "No."; Code[20]) { }
        field(3; "Line No."; Integer) { }
        field(4; "Source Type"; Integer) { }
        field(5; "Source No."; Code[20]) { }
        field(6; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Activity Type", "No.", "Line No.") { Clustered = true; }
    }
}

table 88454 "GRV S2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.", "Line No.") { Clustered = true; }
    }
}

// The marked table of the other-variable cells (the steps mva, mvc, lva mark and lift it). Its triggers and the OnValidate of Name
// log that they ran.
table 88478 "GRV V"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Mode: Codeunit "GRV Mode";
            begin
                Upper := UpperCase(Name);
                Mode.Log('V.OnValidate');
            end;
        }
        field(3; Upper; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(NameKey; Name) { }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('V.OnInsert');
    end;

    trigger OnModify()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('V.OnModify');
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('V.OnDelete');
    end;
}

// The table no step marks in the other-variable cells; the same fields and triggers as GRV V.
table 88479 "GRV U"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Mode: Codeunit "GRV Mode";
            begin
                Upper := UpperCase(Name);
                Mode.Log('U.OnValidate');
            end;
        }
        field(3; Upper; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(NameKey; Name) { }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('U.OnInsert');
    end;

    trigger OnModify()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('U.OnModify');
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "GRV Mode";
    begin
        Mode.Log('U.OnDelete');
    end;
}

page 88455 "GRV Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRV D";
    SourceTableView = where("Doc Kind" = filter(Order));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Preview)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    YesNo: Codeunit "GRV YesNo";
                begin
                    YesNo.Preview(Rec);
                end;
            }
            action(Post)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPosting();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

page 88456 "GRV Invoice Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRV D";
    SourceTableView = where("Doc Kind" = filter(Invoice));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Preview)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    YesNo: Codeunit "GRV YesNo";
                begin
                    YesNo.Preview(Rec);
                end;
            }
            action(Post)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPosting();
                end;
            }
            action(PostDeep)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPostingDeep();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

page 88457 "GRV Credit Memo Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRV D";
    SourceTableView = where("Doc Kind" = filter("Credit Memo"));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Preview)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    YesNo: Codeunit "GRV YesNo";
                begin
                    YesNo.Preview(Rec);
                end;
            }
            action(Post)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPosting();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

page 88458 "GRV Return Order Card"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "GRV D";
    SourceTableView = where("Doc Kind" = filter("Return Order"));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Preview)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    YesNo: Codeunit "GRV YesNo";
                begin
                    YesNo.Preview(Rec);
                end;
            }
            action(Post)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SendToPosting();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Date Filter", 0D, WorkDate());
    end;
}

// The steps, the argument kind and a log (a SingleInstance codeunit is not rolled back).
codeunit 88459 "GRV Mode"
{
    SingleInstance = true;

    var
        Steps: Text;
        Kind: Text;
        LogText: Text;

    procedure Set(NewSteps: Text; NewKind: Text)
    begin
        Steps := NewSteps;
        Kind := NewKind;
        LogText := '';
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;

    procedure GetKind(): Text
    begin
        exit(Kind);
    end;

    procedure Log(Line: Text)
    begin
        LogText += Line + ';';
    end;

    procedure GetLog(): Text
    begin
        exit(LogText);
    end;

    // The filter state of a record: the FilterGroup it reports, the filters of groups 0, 1, 2, 4, 6 and the filtered count.
    procedure Describe(var RecRef: RecordRef; Fg: Integer): Text
    var
        Groups: List of [Integer];
        G: Integer;
        Original: Integer;
        Result: Text;
    begin
        Groups.Add(0);
        Groups.Add(1);
        Groups.Add(2);
        Groups.Add(4);
        Groups.Add(6);
        Original := RecRef.FilterGroup();
        Result := 'fg=' + Format(Fg);
        foreach G in Groups do begin
            RecRef.FilterGroup(G);
            Result += ' g' + Format(G) + '=[' + RecRef.GetFilters() + ']';
        end;
        RecRef.FilterGroup(Original);
        Result += ' count=' + Format(RecRef.Count());
        // The work date differs between BC builds: the log shows it as WORKDATE.
        Result := Result.Replace(Format(WorkDate()), 'WORKDATE');
        exit(Result);
    end;
}

// The step interpreter: runs the steps of "GRV Mode", comma separated (see the header).
codeunit 88460 "GRV Steps"
{
    var
        // The holder of the codeunit-global cells held in a global of this codeunit (steps h-...).
        GPH: Codeunit "GRV GV Post";

    procedure DoSteps()
    var
        Mode: Codeunit "GRV Mode";
        XA: Record "GRV X";
        XB: Record "GRV X";
        XC: Record "GRV X";
        YA: Record "GRV Y";
        YC: Record "GRV Y";
        WA: Record "GRV W";
        WB: Record "GRV W";
        HA: Codeunit "GRV W Holder";
        HB: Codeunit "GRV W Holder";
        VA: Record "GRV V";
        VC: Record "GRV V";
        VZ: Record "GRV V";
        UZ: Record "GRV U";
        UZ2: Record "GRV U";
        OV: Codeunit "GRV OV Steps";
        GP: Codeunit "GRV GV Post";
        TV: Record "GRV V" temporary;
        TU: Record "GRV U" temporary;
        TU2: Record "GRV U" temporary;
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(',') do
            case Step of
                'startx':
                    StartX();
                'fxa':
                    XA.Consistent(false);
                'fxc':
                    XC.Consistent(false);
                'txb':
                    XB.Consistent(true);
                'fya':
                    YA.Consistent(false);
                'fyc':
                    YC.Consistent(false);
                'fwa':
                    WA.Consistent(false);
                'twa':
                    WA.Consistent(true);
                'fwb':
                    WB.Consistent(false);
                'twb':
                    WB.Consistent(true);
                'iwa1':
                    InsertW(WA, 1);
                'iwb2':
                    InsertW(WB, 2);
                'hfa':
                    HA.Mark();
                'hta':
                    HA.Lift();
                'hfb':
                    HB.Mark();
                'htb':
                    HB.Lift();
                'commit':
                    Commit();
                'err':
                    Error('inner failed');
                'ferr':
                    begin
                        YA.Get(1);
                        YA.FieldError(Name);
                    end;
                'mva':
                    VA.Consistent(false);
                'mvc':
                    VC.Consistent(false);
                'lva':
                    VA.Consistent(true);
                else
                    case CopyStr(Step, 1, 2) of
                        'g-':
                            GP.DoStep(Step, VA);
                        'h-':
                            GPH.DoStep(Step, VA);
                        't-':
                            begin
                                SeedTemp(TV, TU);
                                if CopyStr(Step, 3, 3) = 'fe-' then
                                    OV.DoStep('ofe-' + CopyStr(Step, 6, 1), VA, TV, TU, TU2)
                                else
                                    OV.DoStep('o-' + CopyStr(Step, 3), VA, TV, TU, TU2);
                            end;
                        else
                            OV.DoStep(Step, VA, VZ, UZ, UZ2);
                    end;
            end;
    end;

    // The temporary cells (steps t-...): the temporary GRV V and GRV U records get row 1 (v1 / u1) at their first step.
    local procedure SeedTemp(var TV: Record "GRV V" temporary; var TU: Record "GRV U" temporary)
    begin
        if not TV.Get(1) then begin
            TV.Init();
            TV.Id := 1;
            TV.Name := 'v1';
            TV.Insert();
        end;
        if not TU.Get(1) then begin
            TU.Init();
            TU.Id := 1;
            TU.Name := 'u1';
            TU.Insert();
        end;
    end;

    // Puts the variable on its own new row of GRV W (the two variables then point at different rows).
    local procedure InsertW(var W: Record "GRV W"; Id: Integer)
    begin
        W.Init();
        W.Id := Id;
        W.Name := 'w';
        W.Insert();
    end;

    // The preview state shape: insert a row and mark the table from a local variable that is gone when the procedure returns.
    local procedure StartX()
    var
        X: Record "GRV X";
    begin
        X.Init();
        X.Id := 50;
        X.Name := 'state';
        X.Insert();
        X.Consistent(false);
    end;
}

// One instance holds its own global GRV W variable (the shape of a posting codeunit's global entry record): two instances
// mark and lift GRV W through two different variables.
codeunit 88467 "GRV W Holder"
{
    var
        W: Record "GRV W";

    procedure Mark()
    begin
        W.Consistent(false);
    end;

    procedure Lift()
    begin
        W.Consistent(true);
    end;
}

// The inner codeunit for a record of GRV D. It logs the filter state of its argument, then runs the steps.
codeunit 88461 "GRV Inner D"
{
    TableNo = "GRV D";

    trigger OnRun()
    var
        Steps: Codeunit "GRV Steps";
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.Log('inner ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        Steps.DoSteps();
    end;
}

// The inner codeunit for a record of GRV A3. It logs the filter state of its argument, then runs the steps.
codeunit 88462 "GRV Inner A3"
{
    TableNo = "GRV A3";

    trigger OnRun()
    var
        Steps: Codeunit "GRV Steps";
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.Log('inner ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        Steps.DoSteps();
    end;
}

// The inner codeunit for a record of GRV S2. It logs the filter state of its argument, then runs the steps.
codeunit 88463 "GRV Inner S2"
{
    TableNo = "GRV S2";

    trigger OnRun()
    var
        Steps: Codeunit "GRV Steps";
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.Log('inner ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        Steps.DoSteps();
    end;
}

// The preview codeunit: Preview -> PreviewStart (CommitBehavior Error) -> RunPreview -> the OnRunPreview event; after the run it logs
// the result, ends the preview state with Consistent(true) on a new variable of GRV X, and raises Error('END').
codeunit 88464 "GRV Preview"
{
    var
        // Bound for the deep cells only (kind 'dd'), as the preview codeunit binds its preview event handler.
        PreviewHandler: Codeunit "GRV Preview Handler";

    procedure Preview(Subscriber: Variant; RecVar: Variant)
    begin
        PreviewStart(Subscriber, RecVar);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure PreviewStart(Subscriber: Variant; RecVar: Variant)
    var
        Mode: Codeunit "GRV Mode";
        RunResult: Boolean;
    begin
        if Mode.GetKind() = 'dd' then
            BindSubscription(PreviewHandler);
        RunResult := RunPreview(Subscriber, RecVar);
        Mode.Log('run=' + Format(RunResult));
        Mode.Log('text=' + GetLastErrorText());
        Mode.Log('code=' + GetLastErrorCode());
        StopX();
        ClearLastError();
        Error('END');
    end;

    local procedure RunPreview(Subscriber: Variant; RecVar: Variant): Boolean
    var
        Result: Boolean;
    begin
        OnRunPreview(Result, Subscriber, RecVar);
        exit(Result);
    end;

    local procedure StopX()
    var
        X: Record "GRV X";
    begin
        X.Consistent(true);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    begin
    end;
}

// The "Yes/No" codeunit: binds an instance of itself and calls the preview; its subscriber copies RecVar and runs the inner
// codeunit guarded.
codeunit 88465 "GRV YesNo"
{
    EventSubscriberInstance = Manual;

    procedure Preview(var D: Record "GRV D")
    var
        GRVPreview: Codeunit "GRV Preview";
        YesNo: Codeunit "GRV YesNo";
    begin
        BindSubscription(YesNo);
        GRVPreview.Preview(YesNo, D);
    end;

    procedure PreviewA3(var A3: Record "GRV A3")
    var
        GRVPreview: Codeunit "GRV Preview";
        YesNo: Codeunit "GRV YesNo";
    begin
        BindSubscription(YesNo);
        GRVPreview.Preview(YesNo, A3);
    end;

    procedure PreviewS2(var S2: Record "GRV S2")
    var
        GRVPreview: Codeunit "GRV Preview";
        YesNo: Codeunit "GRV YesNo";
    begin
        BindSubscription(YesNo);
        GRVPreview.Preview(YesNo, S2);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"GRV Preview", 'OnRunPreview', '', false, false)]
    local procedure OnRunPreview(var Result: Boolean; Subscriber: Variant; RecVar: Variant)
    var
        D: Record "GRV D";
        A3: Record "GRV A3";
        S2: Record "GRV S2";
        InnerD: Codeunit "GRV Inner D";
        InnerA3: Codeunit "GRV Inner A3";
        InnerS2: Codeunit "GRV Inner S2";
        InnerPost: Codeunit "GRV Inner Post";
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
    begin
        case Mode.GetKind() of
            'dd':
                begin
                    D.Copy(RecVar);
                    Result := InnerPost.Run(D);
                    RecRef.GetTable(D);
                    Mode.Log('arg ' + Mode.Describe(RecRef, D.FilterGroup()) + ' name=' + D.Name);
                end;
            'd':
                begin
                    D.Copy(RecVar);
                    Result := InnerD.Run(D);
                    RecRef.GetTable(D);
                    Mode.Log('arg ' + Mode.Describe(RecRef, D.FilterGroup()) + ' name=' + D.Name);
                end;
            'a3':
                begin
                    A3.Copy(RecVar);
                    Result := InnerA3.Run(A3);
                    RecRef.GetTable(A3);
                    Mode.Log('arg ' + Mode.Describe(RecRef, A3.FilterGroup()) + ' name=' + A3.Name);
                end;
            's2':
                begin
                    S2.Copy(RecVar);
                    Result := InnerS2.Run(S2);
                    RecRef.GetTable(S2);
                    Mode.Log('arg ' + Mode.Describe(RecRef, S2.FilterGroup()) + ' name=' + S2.Name);
                end;
        end;
    end;
}

// The deep shape (the call structure of a purchase posting preview): the number series codeunit is SingleInstance and marks
// and lifts the preview state table GRV X through locals of its procedures.
codeunit 88468 "GRV Seq Mgt"
{
    SingleInstance = true;

    var
        Active: Boolean;

    procedure Reset()
    begin
        Active := false;
    end;

    // A preview that was not stopped before: the next start lifts the state first.
    procedure SetActive()
    begin
        Active := true;
    end;

    procedure SetPreviewMode(NewPreviewMode: Boolean)
    begin
        if NewPreviewMode then
            StartPreviewMode()
        else
            StopPreviewMode();
    end;

    local procedure StartPreviewMode()
    var
        X: Record "GRV X";
    begin
        if Active then
            StopPreviewMode();
        X.Init();
        X.Id := 60;
        X.Name := 'seq';
        X.Insert();
        X.Consistent(false);
        Active := true;
    end;

    local procedure StopPreviewMode()
    var
        X: Record "GRV X";
    begin
        Active := false;
        if X.Get(60) then
            X.Delete();
        X.Consistent(true);
    end;
}

// The preview event handler: PreventCommit marks GRV Y once per instance through a local; one instance is a local of the
// inner posting codeunit's procedure, the other is the instance the preview codeunit bound (it subscribes to the insert of GRV E).
codeunit 88469 "GRV Preview Handler"
{
    EventSubscriberInstance = Manual;

    var
        CommitPrevented: Boolean;

    procedure PreventCommit()
    var
        Y: Record "GRV Y";
    begin
        if CommitPrevented then
            exit;
        Y.Init();
        Y.Consistent(false);
        CommitPrevented := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"GRV E", OnAfterInsertEvent, '', false, false)]
    local procedure OnInsertEntry(var Rec: Record "GRV E"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary() then
            exit;
        PreventCommit();
    end;
}

// The general ledger posting codeunit: its global GRV W is the entry record; each posting ends with FinishPosting, which calls
// Consistent(Balanced) on it, inserts a new GRV W row through it, and calls Consistent(Balanced) again.
codeunit 88470 "GRV GL Post"
{
    var
        GlobalW: Record "GRV W";

    procedure RunWithCheck(Balanced: Boolean)
    begin
        Code(Balanced);
    end;

    local procedure Code(Balanced: Boolean)
    begin
        FinishPosting(Balanced);
    end;

    local procedure FinishPosting(Balanced: Boolean)
    var
        LastW: Record "GRV W";
        NextId: Integer;
    begin
        GlobalW.Consistent(Balanced);
        NextId := 100;
        if LastW.FindLast() then
            if LastW.Id >= NextId then
                NextId := LastW.Id + 1;
        GlobalW.Init();
        GlobalW.Id := NextId;
        GlobalW.Name := 'entry';
        GlobalW.Insert();
        GlobalW.Consistent(Balanced);
    end;
}

// The inventory to G/L codeunit: holds its own GRV GL Post instance in a global and posts one unbalanced, then one balanced line.
codeunit 88471 "GRV To GL"
{
    var
        GLPost: Codeunit "GRV GL Post";

    procedure PostBuf()
    begin
        PostGenJnlLine(false);
        PostGenJnlLine(true);
    end;

    local procedure PostGenJnlLine(Balanced: Boolean)
    begin
        GLPost.RunWithCheck(Balanced);
    end;
}

// The item posting codeunit: holds GRV To GL in a global. RunWithCheck inserts a GRV E row with Insert(true); PostDeferredToGL
// posts its value entries to the G/L through GRV To GL.
codeunit 88472 "GRV Item Post"
{
    var
        ToGL: Codeunit "GRV To GL";

    procedure RunWithCheck()
    begin
        Code();
    end;

    local procedure Code()
    begin
        InsertEntry();
    end;

    local procedure InsertEntry()
    var
        E: Record "GRV E";
        NextId: Integer;
    begin
        NextId := 1;
        if E.FindLast() then
            NextId := E.Id + 1;
        E.Init();
        E.Id := NextId;
        E.Name := 'entry';
        E.Insert(true);
    end;

    procedure PostDeferredToGL()
    begin
        PostValueEntryToGL();
    end;

    local procedure PostValueEntryToGL()
    begin
        ToGL.PostBuf();
    end;
}

// The invoice posting implementation: posts through the GRV GL Post instance the caller passes by var.
codeunit 88473 "GRV Post Invoice" implements "GRV Invoice Posting"
{
    procedure PostLines(var GLPost: Codeunit "GRV GL Post"; Balanced: Boolean)
    begin
        RunGLPost(GLPost, Balanced);
    end;

    procedure PostLedgerEntry(var GLPost: Codeunit "GRV GL Post")
    begin
        GLPost.RunWithCheck(true);
    end;

    local procedure RunGLPost(var GLPost: Codeunit "GRV GL Post"; Balanced: Boolean)
    begin
        GLPost.RunWithCheck(Balanced);
    end;
}

// The inner posting codeunit of the deep cells. Its globals: GRV GL Post (holder B), GRV Item Post (which holds GRV To GL, which
// holds another GRV GL Post: holder A) and the invoice posting interface. It logs the filter state of its argument, then runs
// the deep steps (see the header).
codeunit 88474 "GRV Inner Post"
{
    TableNo = "GRV D";

    var
        GLPost: Codeunit "GRV GL Post";
        ItemPost: Codeunit "GRV Item Post";
        InvoicePosting: Interface "GRV Invoice Posting";

    trigger OnRun()
    var
        Mode: Codeunit "GRV Mode";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Mode.Log('inner ' + Mode.Describe(RecRef, Rec.FilterGroup()) + ' name=' + Rec.Name);
        RunWithCheck(Rec);
    end;

    local procedure RunWithCheck(var D: Record "GRV D")
    var
        SeqMgt: Codeunit "GRV Seq Mgt";
        Mode: Codeunit "GRV Mode";
        YA: Record "GRV Y";
        Step: Text;
    begin
        InvoicePosting := Enum::"GRV Inv Posting"::Default;
        foreach Step in Mode.GetSteps().Split(',') do
            case Step of
                'seqactive':
                    SeqMgt.SetActive();
                'seqstart':
                    SeqMgt.SetPreviewMode(true);
                'seqstop':
                    SeqMgt.SetPreviewMode(false);
                'pcloc':
                    CheckAndUpdate();
                'item':
                    PostItemLine();
                'deferred':
                    PostDeferred();
                'blf':
                    PostInvoiceLines();
                'bl':
                    PostLedgerEntry();
                'commit':
                    Commit();
                'err':
                    Error('inner failed');
                'ferr':
                    begin
                        YA.Get(1);
                        YA.FieldError(Name);
                    end;
            end;
    end;

    local procedure CheckAndUpdate()
    begin
        InsertPostedHeaders();
    end;

    local procedure InsertPostedHeaders()
    var
        PreviewHandler: Codeunit "GRV Preview Handler";
    begin
        PreviewHandler.PreventCommit();
    end;

    local procedure PostItemLine()
    begin
        ItemPost.RunWithCheck();
    end;

    local procedure PostDeferred()
    begin
        ItemPost.PostDeferredToGL();
    end;

    local procedure PostInvoiceLines()
    begin
        InvoicePosting.PostLines(GLPost, false);
    end;

    local procedure PostLedgerEntry()
    begin
        InvoicePosting.PostLedgerEntry(GLPost);
    end;
}

// The posting "Yes/No" codeunit of the deep Post cell: finds its record, copies it and runs the inner posting codeunit
// unguarded on the copy.
codeunit 88475 "GRV Post YesNo"
{
    TableNo = "GRV D";

    trigger OnRun()
    var
        D: Record "GRV D";
    begin
        if not Rec.Find() then
            Error('nothing to post');
        D.Copy(Rec);
        Code(D);
        Rec := D;
    end;

    local procedure Code(var D: Record "GRV D")
    begin
        Codeunit.Run(Codeunit::"GRV Inner Post", D);
    end;
}

// The steps of the other-variable cells (see the header): every record variable is a local of "GRV Steps".DoSteps passed by var;
// o-<category>-<v|u>-<b|a> runs one category of record methods on VZ (GRV V, the marked table) or UZ (GRV U, never marked);
// ofe-v / ofe-u end the run with a FieldError on VZ / UZ.
codeunit 88480 "GRV OV Steps"
{
    procedure DoStep(Step: Text; var VA: Record "GRV V"; var VZ: Record "GRV V"; var UZ: Record "GRV U"; var UZ2: Record "GRV U")
    var
        Parts: List of [Text];
    begin
        case Step of
            'ofe-v':
                begin
                    VZ.Get(1);
                    VZ.FieldError(Name);
                end;
            'ofe-u':
                begin
                    UZ.Get(1);
                    UZ.FieldError(Name);
                end;
            else begin
                Parts := Step.Split('-');
                if Parts.Get(3) = 'v' then
                    OpV(Parts.Get(2), Parts.Get(4), VZ, VA, UZ)
                else
                    OpU(Parts.Get(2), Parts.Get(4), UZ, UZ2, VA);
            end;
        end;
    end;

    // One category of record methods on R (a variable of GRV V that never calls Consistent); Pos b = between the marks (row ids 2,
    // 12, 21, 22), a = after the last Consistent call (row ids 3, 13, 31, 32).
    local procedure OpV(Cat: Text; Pos: Text; var R: Record "GRV V"; var CopyFrom: Record "GRV V"; var TransferFrom: Record "GRV U")
    var
        RecRef: RecordRef;
        K: Integer;
        N: Integer;
        T: Text;
    begin
        K := 2;
        if Pos = 'a' then
            K := 3;
        case Cat of
            'read':
                begin
                    R.Get(1);
                    R.FindFirst();
                    R.FindLast();
                    R.Find('-');
                    if R.FindSet() then
                        repeat
                            N += 1;
                        until R.Next() = 0;
                    if R.IsEmpty() then
                        N += 100;
                    N += R.Count();
                end;
            'filter':
                begin
                    R.SetRange(Id, 1);
                    R.SetFilter(Name, '<>%1', '');
                    R.SetCurrentKey(Name);
                    R.FilterGroup(2);
                    R.SetRange(Id, 1, 5);
                    R.FilterGroup(0);
                    R.Reset();
                end;
            'write', 'writetrig':
                begin
                    R.Init();
                    R.Id := K;
                    R.Name := 'n' + Pos;
                    R.Insert(Cat = 'writetrig');
                    R.Name := 'm' + Pos;
                    R.Modify(Cat = 'writetrig');
                    R.Delete(Cat = 'writetrig');
                    R.Init();
                    R.Id := 10 + K;
                    R.Name := 'k' + Pos;
                    R.Insert(Cat = 'writetrig');
                end;
            'bulk', 'bulktrig':
                begin
                    R.Init();
                    R.Id := 10 * K + 1;
                    R.Insert();
                    R.Id := 10 * K + 2;
                    R.Insert();
                    R.SetRange(Id, 10 * K + 1, 10 * K + 2);
                    R.ModifyAll(Name, 'b' + Pos, Cat = 'bulktrig');
                    R.SetRange(Id, 10 * K + 1);
                    R.DeleteAll(Cat = 'bulktrig');
                    R.Reset();
                end;
            'validate':
                begin
                    R.Get(1);
                    R.Validate(Name, 'val' + Pos);
                end;
            'testfield':
                begin
                    R.Get(1);
                    R.TestField(Name, 'v1');
                    R.TestField(Id);
                end;
            'locktable':
                R.LockTable();
            'copy':
                begin
                    R.Copy(CopyFrom);
                    R.TransferFields(TransferFrom);
                end;
            'recref':
                begin
                    R.Get(1);
                    RecRef.GetTable(R);
                    RecRef.Field(2).Value := 'rr' + Pos;
                    RecRef.Modify();
                end;
            'assign':
                begin
                    R.Get(1);
                    R.Name := 'as' + Pos;
                    R.Upper := 'AS';
                    R.Init();
                    R.Id := 40 + K;
                    R.Name := 'ai' + Pos;
                    R := CopyFrom;
                end;
            'meta':
                begin
                    R.SetLoadFields(Name);
                    R.ReadIsolation(IsolationLevel::ReadCommitted);
                    R.Get(1);
                    if R.IsTemporary() then
                        N += 1;
                    T := Format(R.RecordId());
                    T := R.FieldCaption(Name) + R.TableCaption() + R.FieldName(Name) + Format(R.FieldNo(Name));
                    R.SetRange(Id, 1);
                    T := R.GetFilter(Id) + R.GetFilters();
                    R.CopyFilters(CopyFrom);
                    R.Ascending(false);
                    if R.ReadPermission() then
                        N += 1;
                    R.Get(1);
                    R.Mark(true);
                    R.MarkedOnly(true);
                    N += R.Count();
                    R.MarkedOnly(false);
                    R.ClearMarks();
                    R.CalcSums(Id);
                    Clear(R);
                end;
        end;
    end;

    // One category of record methods on R (a variable of GRV U that never calls Consistent); Pos b = between the marks (row ids 2,
    // 12, 21, 22), a = after the last Consistent call (row ids 3, 13, 31, 32).
    local procedure OpU(Cat: Text; Pos: Text; var R: Record "GRV U"; var CopyFrom: Record "GRV U"; var TransferFrom: Record "GRV V")
    var
        RecRef: RecordRef;
        K: Integer;
        N: Integer;
        T: Text;
    begin
        K := 2;
        if Pos = 'a' then
            K := 3;
        case Cat of
            'read':
                begin
                    R.Get(1);
                    R.FindFirst();
                    R.FindLast();
                    R.Find('-');
                    if R.FindSet() then
                        repeat
                            N += 1;
                        until R.Next() = 0;
                    if R.IsEmpty() then
                        N += 100;
                    N += R.Count();
                end;
            'filter':
                begin
                    R.SetRange(Id, 1);
                    R.SetFilter(Name, '<>%1', '');
                    R.SetCurrentKey(Name);
                    R.FilterGroup(2);
                    R.SetRange(Id, 1, 5);
                    R.FilterGroup(0);
                    R.Reset();
                end;
            'write', 'writetrig':
                begin
                    R.Init();
                    R.Id := K;
                    R.Name := 'n' + Pos;
                    R.Insert(Cat = 'writetrig');
                    R.Name := 'm' + Pos;
                    R.Modify(Cat = 'writetrig');
                    R.Delete(Cat = 'writetrig');
                    R.Init();
                    R.Id := 10 + K;
                    R.Name := 'k' + Pos;
                    R.Insert(Cat = 'writetrig');
                end;
            'bulk', 'bulktrig':
                begin
                    R.Init();
                    R.Id := 10 * K + 1;
                    R.Insert();
                    R.Id := 10 * K + 2;
                    R.Insert();
                    R.SetRange(Id, 10 * K + 1, 10 * K + 2);
                    R.ModifyAll(Name, 'b' + Pos, Cat = 'bulktrig');
                    R.SetRange(Id, 10 * K + 1);
                    R.DeleteAll(Cat = 'bulktrig');
                    R.Reset();
                end;
            'validate':
                begin
                    R.Get(1);
                    R.Validate(Name, 'val' + Pos);
                end;
            'testfield':
                begin
                    R.Get(1);
                    R.TestField(Name, 'u1');
                    R.TestField(Id);
                end;
            'locktable':
                R.LockTable();
            'copy':
                begin
                    R.Copy(CopyFrom);
                    R.TransferFields(TransferFrom);
                end;
            'recref':
                begin
                    R.Get(1);
                    RecRef.GetTable(R);
                    RecRef.Field(2).Value := 'rr' + Pos;
                    RecRef.Modify();
                end;
            'assign':
                begin
                    R.Get(1);
                    R.Name := 'as' + Pos;
                    R.Upper := 'AS';
                    R.Init();
                    R.Id := 40 + K;
                    R.Name := 'ai' + Pos;
                    R := CopyFrom;
                end;
            'meta':
                begin
                    R.SetLoadFields(Name);
                    R.ReadIsolation(IsolationLevel::ReadCommitted);
                    R.Get(1);
                    if R.IsTemporary() then
                        N += 1;
                    T := Format(R.RecordId());
                    T := R.FieldCaption(Name) + R.TableCaption() + R.FieldName(Name) + Format(R.FieldNo(Name));
                    R.SetRange(Id, 1);
                    T := R.GetFilter(Id) + R.GetFilters();
                    R.CopyFilters(CopyFrom);
                    R.Ascending(false);
                    if R.ReadPermission() then
                        N += 1;
                    R.Get(1);
                    R.Mark(true);
                    R.MarkedOnly(true);
                    N += R.Count();
                    R.MarkedOnly(false);
                    R.ClearMarks();
                    R.CalcSums(Id);
                    Clear(R);
                end;
        end;
    end;
}

// Holds never-marking records in its globals (the shape of a posting codeunit's global records) and runs record methods directly
// on them: steps <g|h>-<category>-<v|u>-<b|a> (the categories of GRV OV Steps) and <g|h>-fe-<v|u>-x (Get and FieldError).
// GRV Steps holds one instance in a local of DoSteps (g) and one in its own global (h).
codeunit 88481 "GRV GV Post"
{
    var
        GV: Record "GRV V";
        GU: Record "GRV U";
        GU2: Record "GRV U";

    procedure DoStep(Step: Text; var VA: Record "GRV V")
    var
        Parts: List of [Text];
    begin
        Parts := Step.Split('-');
        if Parts.Get(2) = 'fe' then begin
            if Parts.Get(3) = 'v' then begin
                GV.Get(1);
                GV.FieldError(Name);
            end else begin
                GU.Get(1);
                GU.FieldError(Name);
            end;
            exit;
        end;
        if Parts.Get(3) = 'v' then
            OpV(Parts.Get(2), Parts.Get(4), VA)
        else
            OpU(Parts.Get(2), Parts.Get(4), VA);
    end;

    // One category on the global GV (GRV V); Copy, assign and CopyFilters read VA (the marking local of GRV Steps), TransferFields
    // reads GU.
    local procedure OpV(Cat: Text; Pos: Text; var VA: Record "GRV V")
    var
        RecRef: RecordRef;
        K: Integer;
        N: Integer;
        T: Text;
    begin
        K := 2;
        if Pos = 'a' then
            K := 3;
        case Cat of
            'read':
                begin
                    GV.Get(1);
                    GV.FindFirst();
                    GV.FindLast();
                    GV.Find('-');
                    if GV.FindSet() then
                        repeat
                            N += 1;
                        until GV.Next() = 0;
                    if GV.IsEmpty() then
                        N += 100;
                    N += GV.Count();
                end;
            'filter':
                begin
                    GV.SetRange(Id, 1);
                    GV.SetFilter(Name, '<>%1', '');
                    GV.SetCurrentKey(Name);
                    GV.FilterGroup(2);
                    GV.SetRange(Id, 1, 5);
                    GV.FilterGroup(0);
                    GV.Reset();
                end;
            'write', 'writetrig':
                begin
                    GV.Init();
                    GV.Id := K;
                    GV.Name := 'n' + Pos;
                    GV.Insert(Cat = 'writetrig');
                    GV.Name := 'm' + Pos;
                    GV.Modify(Cat = 'writetrig');
                    GV.Delete(Cat = 'writetrig');
                    GV.Init();
                    GV.Id := 10 + K;
                    GV.Name := 'k' + Pos;
                    GV.Insert(Cat = 'writetrig');
                end;
            'bulk', 'bulktrig':
                begin
                    GV.Init();
                    GV.Id := 10 * K + 1;
                    GV.Insert();
                    GV.Id := 10 * K + 2;
                    GV.Insert();
                    GV.SetRange(Id, 10 * K + 1, 10 * K + 2);
                    GV.ModifyAll(Name, 'b' + Pos, Cat = 'bulktrig');
                    GV.SetRange(Id, 10 * K + 1);
                    GV.DeleteAll(Cat = 'bulktrig');
                    GV.Reset();
                end;
            'validate':
                begin
                    GV.Get(1);
                    GV.Validate(Name, 'val' + Pos);
                end;
            'testfield':
                begin
                    GV.Get(1);
                    GV.TestField(Name, 'v1');
                    GV.TestField(Id);
                end;
            'locktable':
                GV.LockTable();
            'copy':
                begin
                    GV.Copy(VA);
                    GV.TransferFields(GU);
                end;
            'recref':
                begin
                    GV.Get(1);
                    RecRef.GetTable(GV);
                    RecRef.Field(2).Value := 'rr' + Pos;
                    RecRef.Modify();
                end;
            'assign':
                begin
                    GV.Get(1);
                    GV.Name := 'as' + Pos;
                    GV.Upper := 'AS';
                    GV.Init();
                    GV.Id := 40 + K;
                    GV.Name := 'ai' + Pos;
                    GV := VA;
                end;
            'meta':
                begin
                    GV.SetLoadFields(Name);
                    GV.ReadIsolation(IsolationLevel::ReadCommitted);
                    GV.Get(1);
                    if GV.IsTemporary() then
                        N += 1;
                    T := Format(GV.RecordId());
                    T := GV.FieldCaption(Name) + GV.TableCaption() + GV.FieldName(Name) + Format(GV.FieldNo(Name));
                    GV.SetRange(Id, 1);
                    T := GV.GetFilter(Id) + GV.GetFilters();
                    GV.CopyFilters(VA);
                    GV.Ascending(false);
                    if GV.ReadPermission() then
                        N += 1;
                    GV.Get(1);
                    GV.Mark(true);
                    GV.MarkedOnly(true);
                    N += GV.Count();
                    GV.MarkedOnly(false);
                    GV.ClearMarks();
                    GV.CalcSums(Id);
                    Clear(GV);
                end;
        end;
    end;

    // One category on the global GU (GRV U); Copy, assign and CopyFilters read the global GU2, TransferFields reads VA.
    local procedure OpU(Cat: Text; Pos: Text; var VA: Record "GRV V")
    var
        RecRef: RecordRef;
        K: Integer;
        N: Integer;
        T: Text;
    begin
        K := 2;
        if Pos = 'a' then
            K := 3;
        case Cat of
            'read':
                begin
                    GU.Get(1);
                    GU.FindFirst();
                    GU.FindLast();
                    GU.Find('-');
                    if GU.FindSet() then
                        repeat
                            N += 1;
                        until GU.Next() = 0;
                    if GU.IsEmpty() then
                        N += 100;
                    N += GU.Count();
                end;
            'filter':
                begin
                    GU.SetRange(Id, 1);
                    GU.SetFilter(Name, '<>%1', '');
                    GU.SetCurrentKey(Name);
                    GU.FilterGroup(2);
                    GU.SetRange(Id, 1, 5);
                    GU.FilterGroup(0);
                    GU.Reset();
                end;
            'write', 'writetrig':
                begin
                    GU.Init();
                    GU.Id := K;
                    GU.Name := 'n' + Pos;
                    GU.Insert(Cat = 'writetrig');
                    GU.Name := 'm' + Pos;
                    GU.Modify(Cat = 'writetrig');
                    GU.Delete(Cat = 'writetrig');
                    GU.Init();
                    GU.Id := 10 + K;
                    GU.Name := 'k' + Pos;
                    GU.Insert(Cat = 'writetrig');
                end;
            'bulk', 'bulktrig':
                begin
                    GU.Init();
                    GU.Id := 10 * K + 1;
                    GU.Insert();
                    GU.Id := 10 * K + 2;
                    GU.Insert();
                    GU.SetRange(Id, 10 * K + 1, 10 * K + 2);
                    GU.ModifyAll(Name, 'b' + Pos, Cat = 'bulktrig');
                    GU.SetRange(Id, 10 * K + 1);
                    GU.DeleteAll(Cat = 'bulktrig');
                    GU.Reset();
                end;
            'validate':
                begin
                    GU.Get(1);
                    GU.Validate(Name, 'val' + Pos);
                end;
            'testfield':
                begin
                    GU.Get(1);
                    GU.TestField(Name, 'u1');
                    GU.TestField(Id);
                end;
            'locktable':
                GU.LockTable();
            'copy':
                begin
                    GU.Copy(GU2);
                    GU.TransferFields(VA);
                end;
            'recref':
                begin
                    GU.Get(1);
                    RecRef.GetTable(GU);
                    RecRef.Field(2).Value := 'rr' + Pos;
                    RecRef.Modify();
                end;
            'assign':
                begin
                    GU.Get(1);
                    GU.Name := 'as' + Pos;
                    GU.Upper := 'AS';
                    GU.Init();
                    GU.Id := 40 + K;
                    GU.Name := 'ai' + Pos;
                    GU := GU2;
                end;
            'meta':
                begin
                    GU.SetLoadFields(Name);
                    GU.ReadIsolation(IsolationLevel::ReadCommitted);
                    GU.Get(1);
                    if GU.IsTemporary() then
                        N += 1;
                    T := Format(GU.RecordId());
                    T := GU.FieldCaption(Name) + GU.TableCaption() + GU.FieldName(Name) + Format(GU.FieldNo(Name));
                    GU.SetRange(Id, 1);
                    T := GU.GetFilter(Id) + GU.GetFilters();
                    GU.CopyFilters(GU2);
                    GU.Ascending(false);
                    if GU.ReadPermission() then
                        N += 1;
                    GU.Get(1);
                    GU.Mark(true);
                    GU.MarkedOnly(true);
                    N += GU.Count();
                    GU.MarkedOnly(false);
                    GU.ClearMarks();
                    GU.CalcSums(Id);
                    Clear(GU);
                end;
        end;
    end;
}

codeunit 88466 "GRV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "GRV Mode";

    // Every cell starts with committed rows: GRV D (Order, 1) o1, (Invoice, 1) i1, (Invoice, 2) i2, (Credit Memo, 1) c1,
    // (Return Order, 1) r1; GRV A3 (Put-away, 1, 10000, S1) caller, (Put-away, 1, 20000, S1) line2, (Pick, 1, 10000, S1) twin,
    // (Put-away, 2, 10000, S2) other,
    // (Invt. Put-away, 1, 10000, S1) invt, (Invt. Put-away, 1, 20000, S1) invt2; GRV S2 (1, 10000) caller, (1, 20000) line2, (2, 10000) other; GRV Y 1 'y1'.
    local procedure Initialize(Steps: Text; Kind: Text)
    var
        X: Record "GRV X";
        Y: Record "GRV Y";
        W: Record "GRV W";
        D: Record "GRV D";
        A3: Record "GRV A3";
        S2: Record "GRV S2";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        W.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        W.DeleteAll();
        D.DeleteAll();
        A3.DeleteAll();
        S2.DeleteAll();
        InsertD(D."Doc Kind"::Order, '1', 'o1');
        InsertD(D."Doc Kind"::Invoice, '1', 'i1');
        InsertD(D."Doc Kind"::Invoice, '2', 'i2');
        InsertD(D."Doc Kind"::"Credit Memo", '1', 'c1');
        InsertD(D."Doc Kind"::"Return Order", '1', 'r1');
        InsertA3(A3."Activity Type"::"Put-away", '1', 10000, 'S1', 'caller');
        InsertA3(A3."Activity Type"::"Put-away", '1', 20000, 'S1', 'line2');
        InsertA3(A3."Activity Type"::Pick, '1', 10000, 'S1', 'twin');
        InsertA3(A3."Activity Type"::"Put-away", '2', 10000, 'S2', 'other');
        InsertA3(A3."Activity Type"::"Invt. Put-away", '1', 10000, 'S1', 'invt');
        InsertA3(A3."Activity Type"::"Invt. Put-away", '1', 20000, 'S1', 'invt2');
        InsertS2('1', 10000, 'caller');
        InsertS2('1', 20000, 'line2');
        InsertS2('2', 10000, 'other');
        Y.Init();
        Y.Id := 1;
        Y.Name := 'y1';
        Y.Insert();
        Commit();
        ClearLastError();
        Mode.Set(Steps, Kind);
    end;

    local procedure InsertD(DocKind: Enum "GRV Kind"; No: Code[20]; NewName: Text[30])
    var
        D: Record "GRV D";
    begin
        D.Init();
        D."Doc Kind" := DocKind;
        D."No." := No;
        D.Name := NewName;
        D.Insert();
    end;

    local procedure InsertA3(ActivityType: Enum "GRV Act Type"; No: Code[20]; LineNo: Integer; SourceNo: Code[20]; NewName: Text[30])
    var
        A3: Record "GRV A3";
    begin
        A3.Init();
        A3."Activity Type" := ActivityType;
        A3."No." := No;
        A3."Line No." := LineNo;
        A3."Source Type" := 39;
        A3."Source No." := SourceNo;
        A3.Name := NewName;
        A3.Insert();
    end;

    local procedure InsertS2(No: Code[20]; LineNo: Integer; NewName: Text[30])
    var
        S2: Record "GRV S2";
    begin
        S2.Init();
        S2."No." := No;
        S2."Line No." := LineNo;
        S2.Name := NewName;
        S2.Insert();
    end;

    // The rows a commit made durable: an unrelated error undoes every write since the last commit.
    local procedure DurableRows(): Text
    var
        X: Record "GRV X";
        Y: Record "GRV Y";
        W: Record "GRV W";
        D: Record "GRV D";
        A3: Record "GRV A3";
        S2: Record "GRV S2";
    begin
        asserterror Error('unrelated');
        ClearLastError();
        exit(StrSubstNo('x=%1 y=%2 w=%3 d=%4 a3=%5 s2=%6', X.Count(), Y.Count(), W.Count(), D.Count(), A3.Count(), S2.Count()));
    end;

    local procedure CommitThenEnd()
    begin
        Commit();
        Error('END');
    end;

    // Opens the Document page of the cell and invokes Preview (or Post).
    local procedure DocThenEnd(Shape: Text)
    var
        D: Record "GRV D";
        OrderCard: TestPage "GRV Order Card";
        InvoiceCard: TestPage "GRV Invoice Card";
        CreditMemoCard: TestPage "GRV Credit Memo Card";
        ReturnOrderCard: TestPage "GRV Return Order Card";
    begin
        case Shape of
            'Order':
                begin
                    D.Get(D."Doc Kind"::Order, '1');
                    OrderCard.Trap();
                    Page.Run(Page::"GRV Order Card", D);
                    OrderCard.Preview.Invoke();
                end;
            'Invoice':
                begin
                    D.Get(D."Doc Kind"::Invoice, '1');
                    InvoiceCard.Trap();
                    Page.Run(Page::"GRV Invoice Card", D);
                    InvoiceCard.Preview.Invoke();
                end;
            'CreditMemo':
                begin
                    D.Get(D."Doc Kind"::"Credit Memo", '1');
                    CreditMemoCard.Trap();
                    Page.Run(Page::"GRV Credit Memo Card", D);
                    CreditMemoCard.Preview.Invoke();
                end;
            'ReturnOrder':
                begin
                    D.Get(D."Doc Kind"::"Return Order", '1');
                    ReturnOrderCard.Trap();
                    Page.Run(Page::"GRV Return Order Card", D);
                    ReturnOrderCard.Preview.Invoke();
                end;
            'InvoiceTpFilter':
                begin
                    InvoiceCard.OpenEdit();
                    InvoiceCard.Filter.SetFilter("No.", '1');
                    InvoiceCard.Preview.Invoke();
                end;
            'PostInvoice':
                begin
                    D.Get(D."Doc Kind"::Invoice, '1');
                    InvoiceCard.OpenEdit();
                    InvoiceCard.GoToRecord(D);
                    InvoiceCard.Post.Invoke();
                end;
        end;
        Error('NOT REACHED');
    end;

    // Hands a record from the test to the preview.
    local procedure RecThenEnd(Shape: Text)
    var
        D: Record "GRV D";
        A3: Record "GRV A3";
        S2: Record "GRV S2";
        YesNo: Codeunit "GRV YesNo";
    begin
        case Shape of
            'ThreeKey':
                begin
                    A3.SetRange("Source Type", 39);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::"Put-away");
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'ThreeKeyInvt':
                begin
                    A3.SetRange("Source Type", 39);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::"Invt. Put-away");
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'ThreeKeyInvtPick':
                begin
                    A3.SetRange("Source Type", 37);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::"Invt. Pick");
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'ThreeKeyInvtPickPurch':
                begin
                    A3.SetRange("Source Type", 39);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::"Invt. Pick");
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'ThreeKeyInvtSales':
                begin
                    A3.SetRange("Source Type", 37);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::"Invt. Put-away");
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'ThreeKeyPickSales':
                begin
                    A3.SetRange("Source Type", 37);
                    A3.SetRange("Source No.", 'S1');
                    A3.SetRange("Activity Type", A3."Activity Type"::Pick);
                    A3.FindFirst();
                    YesNo.PreviewA3(A3);
                end;
            'KeyFirst':
                begin
                    S2.SetRange("No.", '1');
                    S2.FindFirst();
                    YesNo.PreviewS2(S2);
                end;
            'NoFilter':
                begin
                    D.Get(D."Doc Kind"::Invoice, '1');
                    YesNo.Preview(D);
                end;
        end;
        Error('NOT REACHED');
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Kind: Text; Shape: Text; Steps: Text)
    begin
        Initialize(Steps, Kind);
        if Kind = 'd' then
            asserterror DocThenEnd(Shape)
        else
            asserterror RecThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // The doc cells hand the page's Rec (kind 'd'); the D_NoFilter cell hands a GRV D record from the test (kind 'dr').
    local procedure RecCell(var Observer: Codeunit "Probe Observer"; Kind: Text; Shape: Text; Steps: Text)
    begin
        Initialize(Steps, Kind);
        if Kind = 'dr' then
            Mode.Set(Steps, 'd');
        asserterror RecThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // The deep cells (kind 'dd'): the SingleInstance number series state starts inactive, GRV E starts empty.
    local procedure DeepCell(var Observer: Codeunit "Probe Observer"; Shape: Text; Steps: Text)
    var
        SeqMgt: Codeunit "GRV Seq Mgt";
        E: Record "GRV E";
    begin
        SeqMgt.Reset();
        E.DeleteAll();
        Initialize(Steps, 'dd');
        if Shape = 'PostDeepInvoice' then
            asserterror DeepPostThenEnd()
        else
            asserterror DocThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
        Observer.Observe('durable e', DurableE());
        SeqMgt.Reset();
    end;

    local procedure DurableE(): Text
    var
        E: Record "GRV E";
    begin
        asserterror Error('unrelated');
        ClearLastError();
        exit(StrSubstNo('e=%1', E.Count()));
    end;

    // The deep Post shape: the Invoice card opened with OpenEdit and GoToRecord, then its PostDeep action.
    local procedure DeepPostThenEnd()
    var
        D: Record "GRV D";
        InvoiceCard: TestPage "GRV Invoice Card";
    begin
        D.Get(D."Doc Kind"::Invoice, '1');
        InvoiceCard.OpenEdit();
        InvoiceCard.GoToRecord(D);
        InvoiceCard.PostDeep.Invoke();
        Error('NOT REACHED');
    end;

    [Test]
    procedure Doc_Order_Again()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_AgainLifted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,fwa,twa,fwa,twa,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_Again()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_AgainLifted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,fwa,twa,fwa,twa,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_Again()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_AgainLifted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,fwa,twa,fwa,twa,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_Again()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_AgainLifted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,fwa,twa,fwa,twa,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_Again()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_AgainLifted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,fwa,twa,fwa,twa,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKey_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RecCell(Observer, 'a3', 'ThreeKey', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[Activity Type: Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKeyInvt_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RecCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKeyInvtPick_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKeyInvtPickPurch_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PickCell(Observer, 'ThreeKeyInvtPickPurch', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=pick39;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=pick39;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKeyInvtSales_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PickCell(Observer, 'ThreeKeyInvtSales', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=invt37;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=invt37;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure A3_ThreeKeyPickSales_ReleasedThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PickCell(Observer, 'ThreeKeyPickSales', 'startx,txb,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=pick37;arg fg=0 g0=[Activity Type: Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=1 name=pick37;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure S2_KeyFirst_AgainThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RecCell(Observer, 's2', 'KeyFirst', 'fxa,txb,fxc,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure S2_KeyFirst_StartAgainThenHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RecCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,fya,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure D_NoFilter_CommitProhibited()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RecCell(Observer, 'dr', 'NoFilter', 'startx,fya,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitThenFieldError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,fwa,twa,fwa,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_TwoCommitsThenFieldError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,commit,fwa,twa,fwa,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitAfterLiftThenFieldError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,fwa,twa,commit,fwa,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_AgainLiftedTwoVars()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_AgainLiftedTwoHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,hfa,hta,hfb,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_AgainLiftedTwoVars()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_AgainLiftedTwoHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,hfa,hta,hfb,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_AgainLiftedTwoVars()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_AgainLiftedTwoHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,hfa,hta,hfb,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_AgainLiftedTwoVars()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_AgainLiftedTwoHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,hfa,hta,hfb,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_AgainLiftedTwoVars()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_AgainLiftedTwoHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,hfa,hta,hfb,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_AgainLiftedTwoHoldersInterleaved()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,hfa,hfb,hta,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_AgainLiftedTwoVarsTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Invoice', 'startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitThenFieldErrorOtherVariable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,fwa,twa,fwb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitThenFieldErrorOtherHolder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,hfa,hta,hfb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_TwoCommitsThenFieldErrorOtherVariable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,commit,fwa,twa,fwb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_TwoCommitsThenFieldErrorOtherHolder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,commit,hfa,hta,hfb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitAfterLiftThenFieldErrorOtherVariable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,fwa,twa,commit,fwb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_CommitAfterLiftThenFieldErrorOtherHolder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'PostInvoice', 'commit,hfa,hta,commit,hfb,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_DeepHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'Order', 'seqactive,seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_DeepHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'Invoice', 'seqactive,seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_DeepHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'CreditMemo', 'seqactive,seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_DeepHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'ReturnOrder', 'seqactive,seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_DeepHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'InvoiceTpFilter', 'seqactive,seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Invoice_DeepHoldersFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'Invoice', 'seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_DeepHoldersFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'InvoiceTpFilter', 'seqstart,pcloc,item,deferred,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_DeepHoldersBMarkedTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'InvoiceTpFilter', 'seqstart,pcloc,item,deferred,blf,blf,bl,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_DeepStartThenError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'InvoiceTpFilter', 'seqstart,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Post_InvoiceCard_DeepHoldersCommitsThenFieldError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DeepCell(Observer, 'PostDeepInvoice', 'seqstop,commit,commit,deferred,blf,ferr');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be y1 in GRV Y Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable e', 'e=0');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_AgainLiftedTwoHoldersInterleaved()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,hfa,hfb,hta,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Order_AgainLiftedTwoVarsTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'Order', 'startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_AgainLiftedTwoHoldersInterleaved()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,hfa,hfb,hta,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_CreditMemo_AgainLiftedTwoVarsTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'CreditMemo', 'startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Credit Memo] g4=[] g6=[] count=1 name=c1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_AgainLiftedTwoHoldersInterleaved()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,hfa,hfb,hta,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_ReturnOrder_AgainLiftedTwoVarsTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'ReturnOrder', 'startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Return Order] g4=[] g6=[] count=1 name=r1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_AgainLiftedTwoHoldersInterleaved()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,hfa,hfb,hta,htb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_InvoiceTpFilter_AgainLiftedTwoVarsTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'd', 'InvoiceTpFilter', 'startx,iwa1,iwb2,fwa,twa,fwb,twb,fya,fyc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;arg fg=0 g0=[No.: 1, Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=1 name=i1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Verify();
    end;

    // The other-variable cells: GRV V and GRV U start with the committed row 1 (v1 / u1), unmarked; then the cell's Initialize.
    local procedure OVInitialize(Steps: Text)
    var
        V: Record "GRV V";
        U: Record "GRV U";
    begin
        V.Consistent(true);
        U.Consistent(true);
        V.DeleteAll();
        U.DeleteAll();
        V.Init();
        V.Id := 1;
        V.Name := 'v1';
        V.Insert();
        U.Init();
        U.Id := 1;
        U.Name := 'u1';
        U.Insert();
        Initialize(Steps, 'd');
    end;

    // The durable rows of GRV V and GRV U: the ids and names in key order.
    local procedure OVDurable(): Text
    var
        V: Record "GRV V";
        U: Record "GRV U";
        Result: Text;
    begin
        asserterror Error('unrelated');
        ClearLastError();
        Result := 'v=';
        if V.FindSet() then
            repeat
                Result += Format(V.Id) + ':' + V.Name + ':' + V.Upper + ' ';
            until V.Next() = 0;
        Result += 'u=';
        if U.FindSet() then
            repeat
                Result += Format(U.Id) + ':' + U.Name + ':' + U.Upper + ' ';
            until U.Next() = 0;
        exit(Result);
    end;

    // Shape Order = the Order card's Preview action (the preview path), PostInvoice = the Invoice card's Post action.
    local procedure OVCell(var Observer: Codeunit "Probe Observer"; Shape: Text; Steps: Text)
    begin
        OVInitialize(Steps);
        asserterror DocThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
        Observer.Observe('durable vu', OVDurable());
    end;

    // The inventory pick rows of the pick cells (committed after Initialize): GRV A3 (Invt. Pick, 1, 10000, 37, S1) pick,
    // (Invt. Pick, 1, 20000, 37, S1) pick2, (Invt. Pick, 2, 10000, 39, S1) pick39, (Invt. Put-away, 3, 10000, 37, S1) invt37,
    // (Pick, 3, 10000, 37, S1) pick37.
    local procedure InsertPickRows()
    begin
        InsertA3Source(Enum::"GRV Act Type"::"Invt. Pick", '1', 10000, 37, 'pick');
        InsertA3Source(Enum::"GRV Act Type"::"Invt. Pick", '1', 20000, 37, 'pick2');
        InsertA3Source(Enum::"GRV Act Type"::"Invt. Pick", '2', 10000, 39, 'pick39');
        InsertA3Source(Enum::"GRV Act Type"::"Invt. Put-away", '3', 10000, 37, 'invt37');
        InsertA3Source(Enum::"GRV Act Type"::Pick, '3', 10000, 37, 'pick37');
        Commit();
        ClearLastError();
    end;

    local procedure InsertA3Source(ActivityType: Enum "GRV Act Type"; No: Code[20]; LineNo: Integer; SourceType: Integer; NewName: Text[30])
    var
        A3: Record "GRV A3";
    begin
        A3.Init();
        A3."Activity Type" := ActivityType;
        A3."No." := No;
        A3."Line No." := LineNo;
        A3."Source Type" := SourceType;
        A3."Source No." := 'S1';
        A3.Name := NewName;
        A3.Insert();
    end;

    // The A3 cells of the inventory pick shapes: as RecCell, with the pick rows.
    local procedure PickCell(var Observer: Codeunit "Probe Observer"; Shape: Text; Steps: Text)
    begin
        Initialize(Steps, 'a3');
        InsertPickRows();
        asserterror RecThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
    end;

    // The other-variable cells of the inventory pick shape: as OVPCell, with the pick rows.
    local procedure OVPPickCell(var Observer: Codeunit "Probe Observer"; Shape: Text; Steps: Text)
    begin
        OVInitialize(Steps);
        InsertPickRows();
        Mode.Set(Steps, 'a3');
        asserterror RecThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
        Observer.Observe('durable vu', OVDurable());
    end;

    // The other-variable cells on the A3, S2 and NoFilter paths: GRV V and GRV U start as in the OV cells; Kind a3, s2 or d picks
    // the subscriber's branch.
    local procedure OVPCell(var Observer: Codeunit "Probe Observer"; Kind: Text; Shape: Text; Steps: Text)
    begin
        OVInitialize(Steps);
        Mode.Set(Steps, Kind);
        asserterror RecThenEnd(Shape);
        Observer.ObserveError('run end');
        Observer.Observe('log', Mode.GetLog());
        asserterror CommitThenEnd();
        Observer.ObserveError('commit');
        Observer.Observe('durable rows', DurableRows());
        Observer.Observe('durable vu', OVDurable());
    end;

    [Test]
    procedure OV_Preview_Read_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-read-v-b,mvc,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-read-v-b,lva,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-read-v-b,mvc,o-read-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-read-v-b,lva,o-read-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-filter-v-b,mvc,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-filter-v-b,lva,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-filter-v-b,mvc,o-filter-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-filter-v-b,lva,o-filter-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-write-v-b,mvc,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-write-v-b,lva,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-write-v-b,mvc,o-write-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-write-v-b,lva,o-write-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 12:kb: 13:ka: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-writetrig-v-b,mvc,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-writetrig-v-b,lva,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-writetrig-v-b,mvc,o-writetrig-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-writetrig-v-b,lva,o-writetrig-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 12:kb: 13:ka: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulk-v-b,mvc,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulk-v-b,lva,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulk-v-b,mvc,o-bulk-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulk-v-b,lva,o-bulk-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 22:bb: 32:ba: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulktrig-v-b,mvc,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulktrig-v-b,lva,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulktrig-v-b,mvc,o-bulktrig-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulktrig-v-b,lva,o-bulktrig-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 22:bb: 32:ba: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-validate-v-b,mvc,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnValidate;V.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-validate-v-b,lva,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnValidate;V.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-validate-v-b,mvc,o-validate-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnValidate;V.OnValidate;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-validate-v-b,lva,o-validate-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;V.OnValidate;V.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-testfield-v-b,mvc,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-testfield-v-b,lva,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-testfield-v-b,mvc,o-testfield-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-testfield-v-b,lva,o-testfield-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-locktable-v-b,mvc,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-locktable-v-b,lva,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-locktable-v-b,mvc,o-locktable-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-locktable-v-b,lva,o-locktable-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-copy-v-b,mvc,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-copy-v-b,lva,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-copy-v-b,mvc,o-copy-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-copy-v-b,lva,o-copy-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-recref-v-b,mvc,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-recref-v-b,lva,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-recref-v-b,mvc,o-recref-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-recref-v-b,lva,o-recref-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:rra: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_FieldError_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,mvc,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_FieldError_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,lva,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-read-u-b,mvc,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-read-u-b,lva,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-read-u-b,mvc,o-read-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Read_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-read-u-b,lva,o-read-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-filter-u-b,mvc,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-filter-u-b,lva,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-filter-u-b,mvc,o-filter-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Filter_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-filter-u-b,lva,o-filter-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-write-u-b,mvc,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-write-u-b,lva,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-write-u-b,mvc,o-write-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Write_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-write-u-b,lva,o-write-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 12:kb: 13:ka: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-writetrig-u-b,mvc,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-writetrig-u-b,lva,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-writetrig-u-b,mvc,o-writetrig-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_WriteTrig_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-writetrig-u-b,lva,o-writetrig-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 12:kb: 13:ka: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulk-u-b,mvc,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulk-u-b,lva,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulk-u-b,mvc,o-bulk-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Bulk_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulk-u-b,lva,o-bulk-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 22:bb: 32:ba: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulktrig-u-b,mvc,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-bulktrig-u-b,lva,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulktrig-u-b,mvc,o-bulktrig-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_BulkTrig_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-bulktrig-u-b,lva,o-bulktrig-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 22:bb: 32:ba: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-validate-u-b,mvc,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnValidate;U.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-validate-u-b,lva,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnValidate;U.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-validate-u-b,mvc,o-validate-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnValidate;U.OnValidate;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Validate_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-validate-u-b,lva,o-validate-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;U.OnValidate;U.OnValidate;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-testfield-u-b,mvc,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-testfield-u-b,lva,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-testfield-u-b,mvc,o-testfield-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_TestField_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-testfield-u-b,lva,o-testfield-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-locktable-u-b,mvc,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-locktable-u-b,lva,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-locktable-u-b,mvc,o-locktable-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_LockTable_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-locktable-u-b,lva,o-locktable-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-copy-u-b,mvc,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-copy-u-b,lva,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-copy-u-b,mvc,o-copy-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_Copy_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-copy-u-b,lva,o-copy-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-recref-u-b,mvc,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,o-recref-u-b,lva,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-recref-u-b,mvc,o-recref-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_RecRef_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,o-recref-u-b,lva,o-recref-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:rra: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_FieldError_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,mvc,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_FieldError_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,lva,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,mvc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'startx,mva,lva,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,mvc');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Preview_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'Order', 'mva,lva');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Order] g4=[] g6=[] count=1 name=o1;run=Yes;text=;code=;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-v-b,mvc,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-v-b,lva,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-v-b,mvc,o-read-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-v-b,lva,o-read-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-v-b,mvc,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-v-b,lva,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-v-b,mvc,o-filter-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-v-b,lva,o-filter-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-v-b,mvc,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-v-b,lva,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-v-b,mvc,o-write-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-v-b,lva,o-write-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 12:kb: 13:ka: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-v-b,mvc,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-v-b,lva,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-v-b,mvc,o-writetrig-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-v-b,lva,o-writetrig-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 12:kb: 13:ka: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-v-b,mvc,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-v-b,lva,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-v-b,mvc,o-bulk-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-v-b,lva,o-bulk-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 22:bb: 32:ba: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-v-b,mvc,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-v-b,lva,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-v-b,mvc,o-bulktrig-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-v-b,lva,o-bulktrig-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: 22:bb: 32:ba: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-v-b,mvc,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnValidate;V.OnValidate;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-v-b,lva,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnValidate;V.OnValidate;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-v-b,mvc,o-validate-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnValidate;V.OnValidate;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-v-b,lva,o-validate-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;V.OnValidate;V.OnValidate;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-v-b,mvc,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-v-b,lva,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-v-b,mvc,o-testfield-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-v-b,lva,o-testfield-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-v-b,mvc,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-v-b,lva,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-v-b,mvc,o-locktable-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-v-b,lva,o-locktable-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-v-b,mvc,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-v-b,lva,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-v-b,mvc,o-copy-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-v-b,lva,o-copy-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-v-b,mvc,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-v-b,lva,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Marked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-v-b,mvc,o-recref-v-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Marked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-v-b,lva,o-recref-v-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:rra: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_FieldError_Marked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,mvc,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_FieldError_Marked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,lva,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-u-b,mvc,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-u-b,lva,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-u-b,mvc,o-read-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Read_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-read-u-b,lva,o-read-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-u-b,mvc,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-u-b,lva,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-u-b,mvc,o-filter-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Filter_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-filter-u-b,lva,o-filter-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-u-b,mvc,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-u-b,lva,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-u-b,mvc,o-write-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Write_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-write-u-b,lva,o-write-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 12:kb: 13:ka: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-u-b,mvc,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-u-b,lva,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-u-b,mvc,o-writetrig-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_WriteTrig_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-writetrig-u-b,lva,o-writetrig-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 12:kb: 13:ka: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-u-b,mvc,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-u-b,lva,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-u-b,mvc,o-bulk-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Bulk_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulk-u-b,lva,o-bulk-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 22:bb: 32:ba: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-u-b,mvc,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-u-b,lva,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-u-b,mvc,o-bulktrig-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_BulkTrig_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-bulktrig-u-b,lva,o-bulktrig-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: 22:bb: 32:ba: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-u-b,mvc,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnValidate;U.OnValidate;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-u-b,lva,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnValidate;U.OnValidate;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-u-b,mvc,o-validate-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnValidate;U.OnValidate;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Validate_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-validate-u-b,lva,o-validate-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;U.OnValidate;U.OnValidate;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-u-b,mvc,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-u-b,lva,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-u-b,mvc,o-testfield-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_TestField_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-testfield-u-b,lva,o-testfield-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-u-b,mvc,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-u-b,lva,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-u-b,mvc,o-locktable-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_LockTable_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-locktable-u-b,lva,o-locktable-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-u-b,mvc,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-u-b,lva,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-u-b,mvc,o-copy-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_Copy_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-copy-u-b,lva,o-copy-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-u-b,mvc,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-u-b,lva,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Unmarked_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-u-b,mvc,o-recref-u-a');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_RecRef_Unmarked_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,o-recref-u-b,lva,o-recref-u-a');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:rra: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_FieldError_Unmarked_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,mvc,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_FieldError_Unmarked_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,lva,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_None_HeldErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,mvc,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_None_LiftedErr()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,lva,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=No;text=inner failed;code=Dialog;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_None_HeldEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,mvc');
        Observer.Expect('run end|text', 'The transaction cannot be completed because it will cause inconsistencies in the GRV V table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
        Observer.Expect('run end|code', 'TestWrapped:CSide');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OV_Post_None_LiftedEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVCell(Observer, 'PostInvoice', 'commit,mva,lva');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'TestWrapped:Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;run=Yes;text=;code=;arg fg=0 g0=[Date Filter: ''''..WORKDATE] g1=[] g2=[Doc Kind: Invoice] g4=[] g6=[] count=2 name=i1;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-read-v-b,txb,mva,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-filter-v-b,txb,mva,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-write-v-b,txb,mva,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-writetrig-v-b,txb,mva,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-bulk-v-b,txb,mva,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-bulktrig-v-b,txb,mva,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-validate-v-b,txb,mva,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-testfield-v-b,txb,mva,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-locktable-v-b,txb,mva,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-copy-v-b,txb,mva,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-recref-v-b,txb,mva,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-assign-v-b,txb,mva,o-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-meta-v-b,txb,mva,o-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-read-u-b,txb,mva,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-filter-u-b,txb,mva,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-write-u-b,txb,mva,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-writetrig-u-b,txb,mva,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-bulk-u-b,txb,mva,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-bulktrig-u-b,txb,mva,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-validate-u-b,txb,mva,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-testfield-u-b,txb,mva,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-locktable-u-b,txb,mva,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-copy-u-b,txb,mva,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-recref-u-b,txb,mva,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-assign-u-b,txb,mva,o-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,o-meta-u-b,txb,mva,o-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-read-v-b,txb,mva,g-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-filter-v-b,txb,mva,g-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-write-v-b,txb,mva,g-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-writetrig-v-b,txb,mva,g-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-bulk-v-b,txb,mva,g-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-bulktrig-v-b,txb,mva,g-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-validate-v-b,txb,mva,g-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-testfield-v-b,txb,mva,g-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-locktable-v-b,txb,mva,g-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-copy-v-b,txb,mva,g-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-recref-v-b,txb,mva,g-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-assign-v-b,txb,mva,g-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-meta-v-b,txb,mva,g-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,g-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-read-u-b,txb,mva,g-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-filter-u-b,txb,mva,g-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-write-u-b,txb,mva,g-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-writetrig-u-b,txb,mva,g-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-bulk-u-b,txb,mva,g-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-bulktrig-u-b,txb,mva,g-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-validate-u-b,txb,mva,g-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-testfield-u-b,txb,mva,g-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-locktable-u-b,txb,mva,g-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-copy-u-b,txb,mva,g-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-recref-u-b,txb,mva,g-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-assign-u-b,txb,mva,g-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,g-meta-u-b,txb,mva,g-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,g-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-read-v-b,txb,mva,h-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-filter-v-b,txb,mva,h-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-write-v-b,txb,mva,h-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-writetrig-v-b,txb,mva,h-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-bulk-v-b,txb,mva,h-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-bulktrig-v-b,txb,mva,h-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-validate-v-b,txb,mva,h-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-testfield-v-b,txb,mva,h-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-locktable-v-b,txb,mva,h-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-copy-v-b,txb,mva,h-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-recref-v-b,txb,mva,h-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-assign-v-b,txb,mva,h-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-meta-v-b,txb,mva,h-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,h-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-read-u-b,txb,mva,h-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-filter-u-b,txb,mva,h-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-write-u-b,txb,mva,h-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-writetrig-u-b,txb,mva,h-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-bulk-u-b,txb,mva,h-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-bulktrig-u-b,txb,mva,h-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-validate-u-b,txb,mva,h-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-testfield-u-b,txb,mva,h-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-locktable-u-b,txb,mva,h-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-copy-u-b,txb,mva,h-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-recref-u-b,txb,mva,h-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-assign-u-b,txb,mva,h-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,h-meta-u-b,txb,mva,h-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,h-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-read-v-b,txb,mva,t-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-filter-v-b,txb,mva,t-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-write-v-b,txb,mva,t-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-writetrig-v-b,txb,mva,t-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-bulk-v-b,txb,mva,t-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-bulktrig-v-b,txb,mva,t-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-validate-v-b,txb,mva,t-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-testfield-v-b,txb,mva,t-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-locktable-v-b,txb,mva,t-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-copy-v-b,txb,mva,t-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-recref-v-b,txb,mva,t-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-assign-v-b,txb,mva,t-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-meta-v-b,txb,mva,t-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,t-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Read_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-read-u-b,txb,mva,t-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Filter_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-filter-u-b,txb,mva,t-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Write_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-write-u-b,txb,mva,t-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_WriteTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-writetrig-u-b,txb,mva,t-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Bulk_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-bulk-u-b,txb,mva,t-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_BulkTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-bulktrig-u-b,txb,mva,t-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Validate_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-validate-u-b,txb,mva,t-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_TestField_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-testfield-u-b,txb,mva,t-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_LockTable_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-locktable-u-b,txb,mva,t-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Copy_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-copy-u-b,txb,mva,t-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_RecRef_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-recref-u-b,txb,mva,t-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Assign_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-assign-u-b,txb,mva,t-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_Meta_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,t-meta-u-b,txb,mva,t-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_FieldError_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,t-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3Invt_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'a3', 'ThreeKeyInvt', 'startx,txb,mva,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;arg fg=0 g0=[Activity Type: Invt. Put-away, Source Type: 39, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=invt;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-read-v-b,txb,mva,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-filter-v-b,txb,mva,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-write-v-b,txb,mva,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-writetrig-v-b,txb,mva,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-bulk-v-b,txb,mva,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-bulktrig-v-b,txb,mva,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-validate-v-b,txb,mva,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-testfield-v-b,txb,mva,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-locktable-v-b,txb,mva,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-copy-v-b,txb,mva,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-recref-v-b,txb,mva,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-assign-v-b,txb,mva,o-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-meta-v-b,txb,mva,o-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-read-u-b,txb,mva,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-filter-u-b,txb,mva,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-write-u-b,txb,mva,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-writetrig-u-b,txb,mva,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-bulk-u-b,txb,mva,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-bulktrig-u-b,txb,mva,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-validate-u-b,txb,mva,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-testfield-u-b,txb,mva,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-locktable-u-b,txb,mva,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-copy-u-b,txb,mva,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-recref-u-b,txb,mva,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-assign-u-b,txb,mva,o-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,o-meta-u-b,txb,mva,o-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-read-v-b,txb,mva,g-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-filter-v-b,txb,mva,g-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-write-v-b,txb,mva,g-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-writetrig-v-b,txb,mva,g-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-bulk-v-b,txb,mva,g-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-bulktrig-v-b,txb,mva,g-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-validate-v-b,txb,mva,g-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-testfield-v-b,txb,mva,g-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-locktable-v-b,txb,mva,g-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-copy-v-b,txb,mva,g-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-recref-v-b,txb,mva,g-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-assign-v-b,txb,mva,g-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-meta-v-b,txb,mva,g-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,g-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-read-u-b,txb,mva,g-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-filter-u-b,txb,mva,g-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-write-u-b,txb,mva,g-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-writetrig-u-b,txb,mva,g-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-bulk-u-b,txb,mva,g-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-bulktrig-u-b,txb,mva,g-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-validate-u-b,txb,mva,g-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-testfield-u-b,txb,mva,g-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-locktable-u-b,txb,mva,g-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-copy-u-b,txb,mva,g-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-recref-u-b,txb,mva,g-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-assign-u-b,txb,mva,g-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,g-meta-u-b,txb,mva,g-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,g-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-read-v-b,txb,mva,h-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-filter-v-b,txb,mva,h-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-write-v-b,txb,mva,h-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-writetrig-v-b,txb,mva,h-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-bulk-v-b,txb,mva,h-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-bulktrig-v-b,txb,mva,h-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-validate-v-b,txb,mva,h-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-testfield-v-b,txb,mva,h-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-locktable-v-b,txb,mva,h-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-copy-v-b,txb,mva,h-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-recref-v-b,txb,mva,h-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-assign-v-b,txb,mva,h-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-meta-v-b,txb,mva,h-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,h-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-read-u-b,txb,mva,h-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-filter-u-b,txb,mva,h-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-write-u-b,txb,mva,h-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-writetrig-u-b,txb,mva,h-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-bulk-u-b,txb,mva,h-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-bulktrig-u-b,txb,mva,h-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-validate-u-b,txb,mva,h-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-testfield-u-b,txb,mva,h-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-locktable-u-b,txb,mva,h-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-copy-u-b,txb,mva,h-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-recref-u-b,txb,mva,h-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-assign-u-b,txb,mva,h-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,h-meta-u-b,txb,mva,h-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,h-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-read-v-b,txb,mva,t-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-filter-v-b,txb,mva,t-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-write-v-b,txb,mva,t-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-writetrig-v-b,txb,mva,t-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-bulk-v-b,txb,mva,t-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-bulktrig-v-b,txb,mva,t-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-validate-v-b,txb,mva,t-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;V.OnValidate;V.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-testfield-v-b,txb,mva,t-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-locktable-v-b,txb,mva,t-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-copy-v-b,txb,mva,t-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-recref-v-b,txb,mva,t-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-assign-v-b,txb,mva,t-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-meta-v-b,txb,mva,t-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,t-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Read_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-read-u-b,txb,mva,t-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Filter_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-filter-u-b,txb,mva,t-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Write_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-write-u-b,txb,mva,t-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_WriteTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-writetrig-u-b,txb,mva,t-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Bulk_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-bulk-u-b,txb,mva,t-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_BulkTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-bulktrig-u-b,txb,mva,t-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Validate_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-validate-u-b,txb,mva,t-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;U.OnValidate;U.OnValidate;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_TestField_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-testfield-u-b,txb,mva,t-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_LockTable_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-locktable-u-b,txb,mva,t-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Copy_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-copy-u-b,txb,mva,t-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_RecRef_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-recref-u-b,txb,mva,t-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Assign_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-assign-u-b,txb,mva,t-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_Meta_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,t-meta-u-b,txb,mva,t-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_FieldError_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,t-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_A3InvtPick_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPPickCell(Observer, 'ThreeKeyInvtPick', 'startx,txb,mva,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;arg fg=0 g0=[Activity Type: Invt. Pick, Source Type: 37, Source No.: S1] g1=[] g2=[] g4=[] g6=[] count=2 name=pick;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=11 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-read-v-b,txb,fxc,mva,o-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-filter-v-b,txb,fxc,mva,o-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-write-v-b,txb,fxc,mva,o-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-writetrig-v-b,txb,fxc,mva,o-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-bulk-v-b,txb,fxc,mva,o-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-bulktrig-v-b,txb,fxc,mva,o-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-validate-v-b,txb,fxc,mva,o-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnValidate;V.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-testfield-v-b,txb,fxc,mva,o-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-locktable-v-b,txb,fxc,mva,o-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-copy-v-b,txb,fxc,mva,o-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-recref-v-b,txb,fxc,mva,o-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-assign-v-b,txb,fxc,mva,o-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-meta-v-b,txb,fxc,mva,o-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,ofe-v');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-read-u-b,txb,fxc,mva,o-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-filter-u-b,txb,fxc,mva,o-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-write-u-b,txb,fxc,mva,o-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-writetrig-u-b,txb,fxc,mva,o-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-bulk-u-b,txb,fxc,mva,o-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-bulktrig-u-b,txb,fxc,mva,o-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-validate-u-b,txb,fxc,mva,o-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnValidate;U.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-testfield-u-b,txb,fxc,mva,o-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-locktable-u-b,txb,fxc,mva,o-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-copy-u-b,txb,fxc,mva,o-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-recref-u-b,txb,fxc,mva,o-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-assign-u-b,txb,fxc,mva,o-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,o-meta-u-b,txb,fxc,mva,o-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,ofe-u');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-read-v-b,txb,fxc,mva,g-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-filter-v-b,txb,fxc,mva,g-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-write-v-b,txb,fxc,mva,g-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-writetrig-v-b,txb,fxc,mva,g-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-bulk-v-b,txb,fxc,mva,g-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-bulktrig-v-b,txb,fxc,mva,g-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-validate-v-b,txb,fxc,mva,g-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnValidate;V.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-testfield-v-b,txb,fxc,mva,g-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-locktable-v-b,txb,fxc,mva,g-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-copy-v-b,txb,fxc,mva,g-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-recref-v-b,txb,fxc,mva,g-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-assign-v-b,txb,fxc,mva,g-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-meta-v-b,txb,fxc,mva,g-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,g-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-read-u-b,txb,fxc,mva,g-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-filter-u-b,txb,fxc,mva,g-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-write-u-b,txb,fxc,mva,g-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-writetrig-u-b,txb,fxc,mva,g-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-bulk-u-b,txb,fxc,mva,g-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-bulktrig-u-b,txb,fxc,mva,g-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-validate-u-b,txb,fxc,mva,g-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnValidate;U.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-testfield-u-b,txb,fxc,mva,g-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-locktable-u-b,txb,fxc,mva,g-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-copy-u-b,txb,fxc,mva,g-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-recref-u-b,txb,fxc,mva,g-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-assign-u-b,txb,fxc,mva,g-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,g-meta-u-b,txb,fxc,mva,g-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,g-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-read-v-b,txb,fxc,mva,h-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-filter-v-b,txb,fxc,mva,h-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-write-v-b,txb,fxc,mva,h-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-writetrig-v-b,txb,fxc,mva,h-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-bulk-v-b,txb,fxc,mva,h-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-bulktrig-v-b,txb,fxc,mva,h-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-validate-v-b,txb,fxc,mva,h-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnValidate;V.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-testfield-v-b,txb,fxc,mva,h-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-locktable-v-b,txb,fxc,mva,h-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-copy-v-b,txb,fxc,mva,h-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-recref-v-b,txb,fxc,mva,h-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-assign-v-b,txb,fxc,mva,h-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-meta-v-b,txb,fxc,mva,h-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,h-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-read-u-b,txb,fxc,mva,h-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-filter-u-b,txb,fxc,mva,h-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-write-u-b,txb,fxc,mva,h-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-writetrig-u-b,txb,fxc,mva,h-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-bulk-u-b,txb,fxc,mva,h-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-bulktrig-u-b,txb,fxc,mva,h-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-validate-u-b,txb,fxc,mva,h-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnValidate;U.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-testfield-u-b,txb,fxc,mva,h-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-locktable-u-b,txb,fxc,mva,h-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-copy-u-b,txb,fxc,mva,h-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-recref-u-b,txb,fxc,mva,h-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-assign-u-b,txb,fxc,mva,h-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,h-meta-u-b,txb,fxc,mva,h-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,h-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-read-v-b,txb,fxc,mva,t-read-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-filter-v-b,txb,fxc,mva,t-filter-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-write-v-b,txb,fxc,mva,t-write-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-writetrig-v-b,txb,fxc,mva,t-writetrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-bulk-v-b,txb,fxc,mva,t-bulk-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-bulktrig-v-b,txb,fxc,mva,t-bulktrig-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-validate-v-b,txb,fxc,mva,t-validate-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;V.OnValidate;V.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-testfield-v-b,txb,fxc,mva,t-testfield-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-locktable-v-b,txb,fxc,mva,t-locktable-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-copy-v-b,txb,fxc,mva,t-copy-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-recref-v-b,txb,fxc,mva,t-recref-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-assign-v-b,txb,fxc,mva,t-assign-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-meta-v-b,txb,fxc,mva,t-meta-v-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,t-fe-v-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be v1 in GRV V Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Read_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-read-u-b,txb,fxc,mva,t-read-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Filter_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-filter-u-b,txb,fxc,mva,t-filter-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Write_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-write-u-b,txb,fxc,mva,t-write-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_WriteTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-writetrig-u-b,txb,fxc,mva,t-writetrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Bulk_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-bulk-u-b,txb,fxc,mva,t-bulk-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_BulkTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-bulktrig-u-b,txb,fxc,mva,t-bulktrig-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Validate_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-validate-u-b,txb,fxc,mva,t-validate-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;U.OnValidate;U.OnValidate;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_TestField_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-testfield-u-b,txb,fxc,mva,t-testfield-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_LockTable_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-locktable-u-b,txb,fxc,mva,t-locktable-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Copy_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-copy-u-b,txb,fxc,mva,t-copy-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_RecRef_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-recref-u-b,txb,fxc,mva,t-recref-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Assign_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-assign-u-b,txb,fxc,mva,t-assign-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_Meta_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,t-meta-u-b,txb,fxc,mva,t-meta-u-a,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_FieldError_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,t-fe-u-x');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=Name must not be u1 in GRV U Id=''1''.;code=NCLCSRTS:TableErrorStr;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_S2_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 's2', 'KeyFirst', 'startx,txb,fxc,mva,err');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;arg fg=0 g0=[No.: 1] g1=[] g2=[] g4=[] g6=[] count=2 name=caller;run=No;text=inner failed;code=Dialog;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-read-v-b,mva,o-read-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-filter-v-b,mva,o-filter-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-write-v-b,mva,o-write-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-writetrig-v-b,mva,o-writetrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-bulk-v-b,mva,o-bulk-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-bulktrig-v-b,mva,o-bulktrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-validate-v-b,mva,o-validate-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnValidate;V.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-testfield-v-b,mva,o-testfield-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-locktable-v-b,mva,o-locktable-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-copy-v-b,mva,o-copy-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-recref-v-b,mva,o-recref-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-assign-v-b,mva,o-assign-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Marked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-meta-v-b,mva,o-meta-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-read-u-b,mva,o-read-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-filter-u-b,mva,o-filter-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-write-u-b,mva,o-write-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-writetrig-u-b,mva,o-writetrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-bulk-u-b,mva,o-bulk-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-bulktrig-u-b,mva,o-bulktrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-validate-u-b,mva,o-validate-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnValidate;U.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-testfield-u-b,mva,o-testfield-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-locktable-u-b,mva,o-locktable-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-copy-u-b,mva,o-copy-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-recref-u-b,mva,o-recref-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-assign-u-b,mva,o-assign-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Unmarked_Local()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,o-meta-u-b,mva,o-meta-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-read-v-b,mva,g-read-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-filter-v-b,mva,g-filter-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-write-v-b,mva,g-write-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-writetrig-v-b,mva,g-writetrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-bulk-v-b,mva,g-bulk-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-bulktrig-v-b,mva,g-bulktrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-validate-v-b,mva,g-validate-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnValidate;V.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-testfield-v-b,mva,g-testfield-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-locktable-v-b,mva,g-locktable-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-copy-v-b,mva,g-copy-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-recref-v-b,mva,g-recref-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-assign-v-b,mva,g-assign-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Marked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-meta-v-b,mva,g-meta-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-read-u-b,mva,g-read-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-filter-u-b,mva,g-filter-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-write-u-b,mva,g-write-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-writetrig-u-b,mva,g-writetrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-bulk-u-b,mva,g-bulk-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-bulktrig-u-b,mva,g-bulktrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-validate-u-b,mva,g-validate-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnValidate;U.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-testfield-u-b,mva,g-testfield-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-locktable-u-b,mva,g-locktable-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-copy-u-b,mva,g-copy-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-recref-u-b,mva,g-recref-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-assign-u-b,mva,g-assign-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Unmarked_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,g-meta-u-b,mva,g-meta-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-read-v-b,mva,h-read-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-filter-v-b,mva,h-filter-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-write-v-b,mva,h-write-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-writetrig-v-b,mva,h-writetrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-bulk-v-b,mva,h-bulk-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-bulktrig-v-b,mva,h-bulktrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-validate-v-b,mva,h-validate-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnValidate;V.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-testfield-v-b,mva,h-testfield-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-locktable-v-b,mva,h-locktable-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-copy-v-b,mva,h-copy-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-recref-v-b,mva,h-recref-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-assign-v-b,mva,h-assign-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Marked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-meta-v-b,mva,h-meta-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-read-u-b,mva,h-read-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-filter-u-b,mva,h-filter-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-write-u-b,mva,h-write-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-writetrig-u-b,mva,h-writetrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-bulk-u-b,mva,h-bulk-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-bulktrig-u-b,mva,h-bulktrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-validate-u-b,mva,h-validate-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnValidate;U.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-testfield-u-b,mva,h-testfield-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-locktable-u-b,mva,h-locktable-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-copy-u-b,mva,h-copy-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-recref-u-b,mva,h-recref-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-assign-u-b,mva,h-assign-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Unmarked_HeldGlobal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,h-meta-u-b,mva,h-meta-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-read-v-b,mva,t-read-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-filter-v-b,mva,t-filter-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-write-v-b,mva,t-write-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-writetrig-v-b,mva,t-writetrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;V.OnInsert;V.OnModify;V.OnDelete;V.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-bulk-v-b,mva,t-bulk-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-bulktrig-v-b,mva,t-bulktrig-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnModify;V.OnModify;V.OnDelete;V.OnModify;V.OnModify;V.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-validate-v-b,mva,t-validate-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;V.OnValidate;V.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-testfield-v-b,mva,t-testfield-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-locktable-v-b,mva,t-locktable-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-copy-v-b,mva,t-copy-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-recref-v-b,mva,t-recref-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-assign-v-b,mva,t-assign-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Marked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-meta-v-b,mva,t-meta-v-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Read_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-read-u-b,mva,t-read-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Filter_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-filter-u-b,mva,t-filter-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Write_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-write-u-b,mva,t-write-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_WriteTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-writetrig-u-b,mva,t-writetrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;U.OnInsert;U.OnModify;U.OnDelete;U.OnInsert;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Bulk_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-bulk-u-b,mva,t-bulk-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_BulkTrig_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-bulktrig-u-b,mva,t-bulktrig-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnModify;U.OnModify;U.OnDelete;U.OnModify;U.OnModify;U.OnDelete;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Validate_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-validate-u-b,mva,t-validate-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;U.OnValidate;U.OnValidate;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_TestField_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-testfield-u-b,mva,t-testfield-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_LockTable_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-locktable-u-b,mva,t-locktable-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Copy_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-copy-u-b,mva,t-copy-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_RecRef_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-recref-u-b,mva,t-recref-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Assign_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-assign-u-b,mva,t-assign-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_Meta_Unmarked_Temp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,t-meta-u-b,mva,t-meta-u-a,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;

    [Test]
    procedure OVP_NoFilter_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OVPCell(Observer, 'd', 'NoFilter', 'startx,mva,commit');
        Observer.Expect('run end|text', 'END');
        Observer.Expect('run end|code', 'Dialog');
        Observer.Expect('log', 'inner fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;arg fg=0 g0=[] g1=[] g2=[] g4=[] g6=[] count=5 name=i1;run=No;text=Commit is prohibited in the current scope. The operation cannot continue. Contact your system administrator.;code=DB:Ok;');
        Observer.Expect('commit|text', 'END');
        Observer.Expect('commit|code', 'Dialog');
        Observer.Expect('durable rows', 'x=0 y=1 w=0 d=5 a3=6 s2=3');
        Observer.Expect('durable vu', 'v=1:v1: u=1:u1: ');
        Observer.Verify();
    end;
}
