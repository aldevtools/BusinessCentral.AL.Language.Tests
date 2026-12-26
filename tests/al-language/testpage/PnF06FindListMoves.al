// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 73869 (log), table 73870, pages 73871, 73872 and 73873, codeunit 73874; writer QD: pages 86530 to 86533; writer QV: enum 87462, table 87461, pages 87460 and 87463 to 87465; writer RK: pages 88068 to 88073; writer SF: tables 89310 and 89311, codeunit 89312, pages 89313 to 89315; writer WD: codeunit 89316, pages 89317 to 89319, 89325 to 89327, 89329, 89331, 89332, 89334, 89336, 89338 to 89347, 89349, 89357 and 89359, page extensions 89328, 89335, 89337, 89348, 89354 and 89358, enum 89333, reports 89361 to 89363 (layout files testpage/PnF06WideDayRdlc.rdlc and testpage/PnF06WideDayWord.docx)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced, except the cells of
//   writer WD for review round 2 of al-runner PR 10521 (WD_DayReadHost_Trap_Refill_FindForwardFindsNothing_Close, WD_DayReadHost_*_Refill_NoFindFinds_*,
//   WD_DayEffectHost_*, WD_DayReadHost_*_Refill_ThenHostNext_FindForwardFindsNothing_* and _ThenHostNext_NoFindFinds_*): no local tier ran them; the
//   corpus CI legs BC 27.5, 28.5 and 29.0 measured their literals (run 48655410328 on c5b96e9: each cell green on all three legs). The cells of
//   review round 3 (WD_DayEffectHost_*Once_*: an effect of page extension 89358 once, at the refill or at the close) were not run on a local tier
//   either: they were written from al-runner's values and measured by the corpus CI. On BC 29.0 (run 48774759509 on 6cabb86) 36 were green, and
//   the six ErrorOnce cells showed that an error at the refill closes the host ("The TestPage is not open.") and that one at the close comes
//   wrapped in the close's error; those cells now assert BC's values and read or close the host in a TryFunction after an error at the refill.
//   On BC 28.5 (run 48780762608 on bdd0f9c) all 42 are green, and on BC 27.5, 28.5 and 29.0 (run 48787647552 on ee81b4c). Review round 4
//   adds the cells of reports that render (WD_DayEffectHost_*_{Rdlc,Word}ReportOnce_*, reports 89362 and 89363) and what a second Close
//   raises after the close's error (afterClose); written from al-runner's values, they are green on BC 27.5, 28.5 and 29.0 (run 48803762890
//   on a20e2f8). Review round 5 adds the error effect at the close read by other ways of closing the host (WD_DayEffectHost_*_ErrorOnce_AtClose_By*),
//   an error at later reads of the refill and in the part's own triggers (WD_DayEffectHost_*_ErrorAt*_AtRefill_*), a TestField, a Get and a
//   FieldError that fail (WD_DayEffectHost_*_{TestField,FailedGet,FieldError}Once_*), and the error effect at the host's own Next
//   (WD_DayEffectHost_*_ErrorOnce_AtHostNext_*); they were written from al-runner's values where it runs them and otherwise as the round-3
//   error cells. Run 48820986249 on 1c600cb, alike on BC 27.5, 28.5 and 29.0: 47 green; the host's CurrPage.Close() action runs no
//   OnAfterGetRecord of the host before the close read (R30;), Cancel in the modal handler is followed by the close read (R30;), and a
//   failed Get at the refill leaves the host open. Those 7 cells now assert what BC showed and are otherwise as before; a summary line
//   comes first in each WD_VerifyEffectOnce, so a cell that differs shows all its short values in one run. Run 48832654091 on 9d89996,
//   alike on BC 27.5, 28.5 and 29.0, showed the rest of those cells: the CurrPage.Close() action raises the close read's error as it is,
//   not wrapped, and leaves the host open (a second Close raises nothing), and the failed Get's text at the refill starts with ': ';
//   those 6 cells now assert it, and every other cell of the file is green on every leg. Review round 5b adds an
//   error in the part's own OnAfterGetRecord at the close read (WD_DayEffectHost_*_ErrorAtPartRead_AtClose_*), and the close read after
//   Cancel in the modal handler with no effect, a message and each kind of AL error (WD_DayEffectHost_RunModal_*_AtClose_ByCancel)
//   and after an error the handler raises itself (WD_DayEffectHost_RunModal_*_AtClose_ByHandlerError),
//   written from the values BC showed in round 5; run 48832654091 on 9d89996 has those 11 cells green on BC 27.5, 28.5 and 29.0.
//   Review round 6 adds a TestField and a FieldError at each position the round-5 Error cells measure (the walker's SetErrorKind:
//   WD_DayEffectHost_*_{TestField,FieldError}At*_AtRefill_*, and *_{TestField,FieldError}Once_AtHostNext_*), a row not found by
//   FindFirst, Modify, Delete, a relation check (table 73870's field 3), Rename, GetBySystemId, ChangeCompany, a relation to the Field table (field 4), IsolatedStorage.Delete, CopyCompany and a relation whose where() names the whole key (field 5) at the close read and after the modal handler's error
//   (WD_DayEffectHost_*_Failed{FindFirst,Modify,Delete,Relation,Rename,GetBySystemId,ChangeCompany,FieldRelation,IsolatedStorageDelete,CopyCompany,KeyRelation}Once_AtClose_*), and each other effect of the extension at the close
//   read after Cancel in the modal handler and after its own error (WD_DayEffectHost_RunModal_*_AtClose_By{Cancel,HandlerError}).
//   They were written from al-runner's values where it runs them; the FindFirst and relation texts follow the corpus's texts of those
//   errors. The GetBySystemId cells assert '{x}' where the Guid stands: that is the Probe Observer's mask, not BC's text (its Scrub
//   replaces what stands between 'Identification fields and values: {' and '}' with x in each value it records), so the cells do not
//   measure how BC writes the Guid. Run 48873042249 on 740fbe7 has all 98 round-6 cells green on BC 27.5, 28.5 and 29.0
//   with these values, the same on each, so no cell needs a version gate.
//   Review round 7 (69 cells) measures the rest of the error class:
//   - a TestField and a FieldError on the last row read back and in the part's own OnAfterGetRecord at the refill
//     (WD_DayEffectHost_*_{TestField,FieldError}At{LastBackRow,PartRead}_AtRefill_*);
//   - those two and a failed Get (the walker's kind 13) in the part's own OnAfterGetRecord at the close read, also after each exit of
//     the modal handler (..._{TestField,FieldError,FailedGet}AtPartRead_AtClose_*, and ..._ErrorAtPartRead_AtClose_ByHandlerError);
//   - the extension's TestField, FieldError and failed Get once at the close read by OK, Cancel, the modal handler's Close, its return
//     and its own error (..._{TestField,FieldError,FailedGet}Once_AtClose_By{OK,Cancel,Close,Return,HandlerError});
//   - the other exit of the modal handler where one was measured: the message after the handler's own error
//     (..._RunModal_MessageOnce_AtClose_ByHandlerError) and each failed call after Cancel (..._RunModal_Failed*Once_AtClose_ByCancel);
//   - a stored write of the extension at the close read after each exit of the modal handler, and by OK as the control
//     (..._RunModal_StoredWrite_AtClose_{Ok,ByCancel,ByHandlerError}): whether asserterror rolls it back;
//   - a statement IsolatedStorage.Get of a missing key (effect 27) at the close read and after each exit of the modal handler
//     (..._FailedIsolatedStorageGetOnce_AtClose_*).
//   An observe round on commit 45b8421 recorded these values on BC 27.5, 28.5 and 29.0, the same on each, and the cells
//   assert them. The IsolatedStorage.Get text names the App Id of this test app, as BC writes it (the Probe Observer does not mask it).
//   Review round 8 (32 cells) measures the sources and close kinds of the database errors at the close read:
//   - a FindLast, a FindSet, a Find('-') and a Find('+') on a filter that holds no row (effects 28 to 31), at the close read by each
//     route and after each exit of the modal handler (..._Failed{FindLast,FindSet,FindMinus,FindPlus}Once_AtClose_*);
//   - a FindFirst that finds nothing and a plain relation check by OK and Cancel of OpenEdit and Trap, the modal handler's Close and
//     its return (..._Failed{FindFirst,Relation}Once_AtClose_By{OK,Cancel,Close,Return}).
//   An observe round on commit 460082c6 recorded these values on BC 27.5, 28.5 and 29.0, the same on each, and the cells
//   assert them.
//   Not measured: the failed calls other than Get, FindFirst and the plain relation by OK, Cancel, Close and the return (the round-6
//   and round-7 cells measure them at Close, OK and after each exit of the modal handler), and other receivers of the same calls
//   (RecordRef).
//   Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: "Find list" (Page reads after an action, and a list that ends inside its window, corpus bump 7)
// Facts: log of OnFindRecord (F), OnNextRecord (N), OnAfterGetRecord (R) and OnAfterGetCurrRecord (C) when a TestPage opens a list and moves First, Next, Last and Previous,
//   on an ascending view, on a descending view (Rec.Ascending(false) in OnOpenPage) and for a list without OnFindRecord, over 3 and over 25 rows
// Writer SF (al-runner issue 5887; CI legs 27.5, 28.5, 29.0 alike): a list or part without OnAfterGetCurrRecord whose first window is full and
//   whose OnNextRecord(-1) from the first row answers a step: after the window and the read of the first row the client steps back
//   with OnNextRecord(-1) and reads each row above the first until OnNextRecord(-1) answers 0; no OnFindRecord('=') and no second read.
// BC versions: 29 (27 and 28 by CI)



table 73870 "LT PnF FL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        // Review round 6 of al-runner PR 10521: the relation effect 19 of page extension 89358 validates against.
        field(3; "Parent Id"; Integer) { TableRelation = "LT PnF FL Row".Id; }
        // The relation to the Field table effect 23 validates against.
        field(4; "Field No"; Integer) { TableRelation = Field."No." where(TableNo = const(73870)); }
        // The relation whose where() names the whole primary key, effect 26 validates against.
        field(5; "Named Row"; Text[30]) { TableRelation = "LT PnF FL Row".Name where(Id = const(-7)); }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 73871 "LT PnF FL Asc"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

page 73872 "LT PnF FL Desc"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Ascending(false);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

page 73873 "LT PnF FL Plain Desc"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Ascending(false);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

codeunit 73874 "LT PnF Find List Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Rows: Integer)
    var
        Row: Record "LT PnF FL Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Id := i;
            Row.Name := 'n' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure MovesAsc(Rows: Integer; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT PnF FL Asc";
    begin
        Seed(Rows);
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', Log.Take());
        P.Next();
        Observer.Observe(Prefix + 'next', Log.Take());
        P.Last();
        Observer.Observe(Prefix + 'last', Log.Take());
        P.Previous();
        Observer.Observe(Prefix + 'prev', Log.Take());
        P.First();
        Observer.Observe(Prefix + 'first', Log.Take());
        P.Close();
        Log.Take();
    end;

    local procedure MovesDesc(Rows: Integer; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT PnF FL Desc";
    begin
        Seed(Rows);
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', Log.Take());
        P.Next();
        Observer.Observe(Prefix + 'next', Log.Take());
        P.Last();
        Observer.Observe(Prefix + 'last', Log.Take());
        P.Previous();
        Observer.Observe(Prefix + 'prev', Log.Take());
        P.First();
        Observer.Observe(Prefix + 'first', Log.Take());
        P.Close();
        Log.Take();
    end;

    local procedure MovesPlain(Rows: Integer; Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT PnF FL Plain Desc";
    begin
        Seed(Rows);
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', Log.Take());
        P.Next();
        Observer.Observe(Prefix + 'next', Log.Take());
        P.Last();
        Observer.Observe(Prefix + 'last', Log.Take());
        P.Previous();
        Observer.Observe(Prefix + 'prev', Log.Take());
        P.First();
        Observer.Observe(Prefix + 'first', Log.Take());
        P.Close();
        Log.Take();
    end;

    [Test]
    procedure FindList_Ascending_3Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesAsc(3, 'asc3_', Observer);
        Observer.Expect('asc3_open', 'F(=><);R1;N(1);R2;N(1);R3;N(1);R1;N(-1);F(=);R1;C;');
        Observer.Expect('asc3_next', 'R2;F(=);R2;C;');
        Observer.Expect('asc3_last', 'R3;F(=);R3;C;');
        Observer.Expect('asc3_prev', 'R2;F(=);R2;C;');
        Observer.Expect('asc3_first', 'R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure FindList_Ascending_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesAsc(25, 'asc25_', Observer);
        Observer.Expect('asc25_open', 'F(=><);R1;N(1);R2;N(1);R3;N(1);R4;N(1);R5;N(1);R6;N(1);R7;N(1);R8;N(1);R9;N(1);R10;N(1);R11;N(1);R12;N(1);R13;N(1);R14;N(1);R15;N(1);R16;N(1);R17;N(1);R18;N(1);R19;N(1);R20;R1;N(-1);F(=);R1;C;');
        Observer.Expect('asc25_next', 'R2;F(=);R2;C;');
        Observer.Expect('asc25_last', 'R20;N(1);R21;N(1);R22;N(1);R23;N(1);R24;N(1);R25;N(1);F(=);R25;C;');
        Observer.Expect('asc25_prev', 'R24;F(=);R24;C;');
        Observer.Expect('asc25_first', 'R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure FindList_Descending_3Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(3, 'desc3_', Observer);
        Observer.Expect('desc3_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R3;N(-1);R1;F(=);R1;C;');
        Observer.Expect('desc3_next', '');
        Observer.Expect('desc3_last', '');
        Observer.Expect('desc3_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc3_first', 'R3;F(=);R3;C;');
        Observer.Verify();
    end;

    [Test]
    procedure FindList_Descending_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(25, 'desc25_', Observer);
        Observer.Expect('desc25_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R3;N(-1);R4;N(-1);R5;N(-1);R6;N(-1);R7;N(-1);R8;N(-1);R9;N(-1);R10;N(-1);R11;N(-1);R12;N(-1);R13;N(-1);R14;N(-1);R15;N(-1);R16;N(-1);R17;N(-1);R18;N(-1);R19;N(-1);R20;N(-1);R21;R1;F(=);R1;C;');
        Observer.Expect('desc25_next', '');
        Observer.Expect('desc25_last', '');
        Observer.Expect('desc25_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc25_first', 'R21;N(-1);R22;N(-1);R23;N(-1);R24;N(-1);R25;N(-1);F(=);R25;C;');
        Observer.Verify();
    end;

    [Test]
    procedure FindList_PlainDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesPlain(3, 'plain3_', Observer);
        MovesPlain(25, 'plain25_', Observer);
        Observer.Expect('plain3_open', 'R3;R2;R1;R3;R3;C;');
        Observer.Expect('plain3_next', 'R2;R2;C;');
        Observer.Expect('plain3_last', 'R1;R1;C;');
        Observer.Expect('plain3_prev', 'R2;R2;C;');
        Observer.Expect('plain3_first', 'R3;R3;C;');
        Observer.Expect('plain25_open', 'R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R25;R25;C;');
        Observer.Expect('plain25_next', 'R24;R24;C;');
        Observer.Expect('plain25_last', 'R6;R5;R4;R3;R2;R1;R1;C;');
        Observer.Expect('plain25_prev', 'R2;R2;C;');
        Observer.Expect('plain25_first', 'R25;R25;C;');
        Observer.Verify();
    end;
    // Writer PW: trust-refusals probe list "descending find list step back": the open of the descending OnFindRecord list (with
    // OnAfterGetCurrRecord) at 1, 2, 19, 20 and 21 rows (3 and 25 are pinned above), and the ascending list at 19, 20 and 21 rows.
    [Test]
    procedure PW_FindList_Descending_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(1, 'desc1_', Observer);
        Observer.Expect('desc1_open', 'F(=><);R1;N(1);N(-1);F(=);R1;C;');
        Observer.Expect('desc1_next', '');
        Observer.Expect('desc1_last', '');
        Observer.Expect('desc1_prev', '');
        Observer.Expect('desc1_first', '');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Descending_2Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(2, 'desc2_', Observer);
        Observer.Expect('desc2_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R1;F(=);R1;C;');
        Observer.Expect('desc2_next', '');
        Observer.Expect('desc2_last', '');
        Observer.Expect('desc2_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc2_first', '');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Descending_19Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(19, 'desc19_', Observer);
        Observer.Expect('desc19_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R3;N(-1);R4;N(-1);R5;N(-1);R6;N(-1);R7;N(-1);R8;N(-1);R9;N(-1);R10;N(-1);R11;N(-1);R12;N(-1);R13;N(-1);R14;N(-1);R15;N(-1);R16;N(-1);R17;N(-1);R18;N(-1);R19;N(-1);R1;F(=);R1;C;');
        Observer.Expect('desc19_next', '');
        Observer.Expect('desc19_last', '');
        Observer.Expect('desc19_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc19_first', 'R19;F(=);R19;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Descending_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(20, 'desc20_', Observer);
        Observer.Expect('desc20_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R3;N(-1);R4;N(-1);R5;N(-1);R6;N(-1);R7;N(-1);R8;N(-1);R9;N(-1);R10;N(-1);R11;N(-1);R12;N(-1);R13;N(-1);R14;N(-1);R15;N(-1);R16;N(-1);R17;N(-1);R18;N(-1);R19;N(-1);R20;N(-1);R1;F(=);R1;C;');
        Observer.Expect('desc20_next', '');
        Observer.Expect('desc20_last', '');
        Observer.Expect('desc20_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc20_first', 'R20;F(=);R20;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Descending_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesDesc(21, 'desc21_', Observer);
        Observer.Expect('desc21_open', 'F(=><);R1;N(1);N(-1);R2;N(-1);R3;N(-1);R4;N(-1);R5;N(-1);R6;N(-1);R7;N(-1);R8;N(-1);R9;N(-1);R10;N(-1);R11;N(-1);R12;N(-1);R13;N(-1);R14;N(-1);R15;N(-1);R16;N(-1);R17;N(-1);R18;N(-1);R19;N(-1);R20;N(-1);R21;R1;F(=);R1;C;');
        Observer.Expect('desc21_next', '');
        Observer.Expect('desc21_last', '');
        Observer.Expect('desc21_prev', 'R2;F(=);R2;C;');
        Observer.Expect('desc21_first', 'R21;N(-1);R21;F(=);R21;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Ascending_19Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesAsc(19, 'asce19_', Observer);
        Observer.Expect('asce19_open', 'F(=><);R1;N(1);R2;N(1);R3;N(1);R4;N(1);R5;N(1);R6;N(1);R7;N(1);R8;N(1);R9;N(1);R10;N(1);R11;N(1);R12;N(1);R13;N(1);R14;N(1);R15;N(1);R16;N(1);R17;N(1);R18;N(1);R19;N(1);R1;N(-1);F(=);R1;C;');
        Observer.Expect('asce19_next', 'R2;F(=);R2;C;');
        Observer.Expect('asce19_last', 'R19;F(=);R19;C;');
        Observer.Expect('asce19_prev', 'R18;F(=);R18;C;');
        Observer.Expect('asce19_first', 'R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Ascending_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesAsc(20, 'asce20_', Observer);
        Observer.Expect('asce20_open', 'F(=><);R1;N(1);R2;N(1);R3;N(1);R4;N(1);R5;N(1);R6;N(1);R7;N(1);R8;N(1);R9;N(1);R10;N(1);R11;N(1);R12;N(1);R13;N(1);R14;N(1);R15;N(1);R16;N(1);R17;N(1);R18;N(1);R19;N(1);R20;R1;N(-1);F(=);R1;C;');
        Observer.Expect('asce20_next', 'R2;F(=);R2;C;');
        Observer.Expect('asce20_last', 'R20;N(1);R20;F(=);R20;C;');
        Observer.Expect('asce20_prev', 'R19;F(=);R19;C;');
        Observer.Expect('asce20_first', 'R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_FindList_Ascending_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        MovesAsc(21, 'asce21_', Observer);
        Observer.Expect('asce21_open', 'F(=><);R1;N(1);R2;N(1);R3;N(1);R4;N(1);R5;N(1);R6;N(1);R7;N(1);R8;N(1);R9;N(1);R10;N(1);R11;N(1);R12;N(1);R13;N(1);R14;N(1);R15;N(1);R16;N(1);R17;N(1);R18;N(1);R19;N(1);R20;R1;N(-1);F(=);R1;C;');
        Observer.Expect('asce21_next', 'R2;F(=);R2;C;');
        Observer.Expect('asce21_last', 'R20;N(1);R21;N(1);F(=);R21;C;');
        Observer.Expect('asce21_prev', 'R20;F(=);R20;C;');
        Observer.Expect('asce21_first', 'R1;F(=);R1;C;');
        Observer.Verify();
    end;

    // Writer PW: trust-refusals probe list "rows a GoToKey past a full 20-row window reads": GoToKey on the OnFindRecord lists after the open
    // read a full window. Each step's trigger log.
    local procedure PwGoToAsc(Rows: Integer; K1: Integer; K2: Integer; K3: Integer; ObserveFirst: Boolean; ObserveRest: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT PnF FL Asc";
        Row: Record "LT PnF FL Row";
    begin
        Seed(Rows);
        Log.Take();
        P.OpenView();
        Log.Take();
        Row.Get(K1);
        if ObserveFirst then
            Observer.Observe('goto' + Format(K1), Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take())
        else
            P.GoToRecord(Row);
        Log.Take();
        if ObserveRest then begin
            Observer.Observe('goToKey' + Format(K2), Format(P.GoToKey(K2)) + '|' + P.Id.Value() + '|' + Log.Take());
            Observer.Observe('goToKey' + Format(K3), Format(P.GoToKey(K3)) + '|' + P.Id.Value() + '|' + Log.Take());
            P.Next();
            Observer.Observe('next', P.Id.Value() + '|' + Log.Take());
        end;
        P.Close();
        Log.Take();
    end;

    local procedure PwGoToDesc(Rows: Integer; K1: Integer; K2: Integer; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT PnF FL Desc";
    begin
        Seed(Rows);
        Log.Take();
        P.OpenView();
        Log.Take();
        Observer.Observe('goToKey' + Format(K1), Format(P.GoToKey(K1)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('goToKey' + Format(K2), Format(P.GoToKey(K2)) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Next();
        Observer.Observe('next', P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
    end;

    [Test]
    procedure PW_GoToKey_Ascending_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwGoToAsc(25, 23, 5, 25, true, true, Observer);
        Observer.Expect('goto23', 'Yes|23|R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;N(1);R21;N(1);R22;N(1);R23;N(1);R24;N(1);R25;N(1);R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;');
        Observer.Expect('goToKey5', 'Yes|5|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;');
        Observer.Expect('goToKey25', 'Yes|25|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;R24;F(=);R24;C;R25;F(=);R25;C;');
        Observer.Expect('next', '25|');
        Observer.Verify();
    end;

    [Test]
    procedure PW_GoToKey_Ascending_45Rows_FarJump()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwGoToAsc(45, 40, 21, 45, true, false, Observer);
        Observer.Expect('goto40', 'Yes|40|R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;N(1);R21;N(1);R22;N(1);R23;N(1);R24;N(1);R25;N(1);R26;N(1);R27;N(1);R28;N(1);R29;N(1);R30;N(1);R31;N(1);R32;N(1);R33;N(1);R34;N(1);R35;N(1);R36;N(1);R37;N(1);R38;N(1);R39;N(1);R40;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;R24;F(=);R24;C;R25;F(=);R25;C;R26;F(=);R26;C;R27;F(=);R27;C;R28;F(=);R28;C;R29;F(=);R29;C;R30;F(=);R30;C;R31;F(=);R31;C;R32;F(=);R32;C;R33;F(=);R33;C;R34;F(=);R34;C;R35;F(=);R35;C;R36;F(=);R36;C;R37;F(=);R37;C;R38;F(=);R38;C;R39;F(=);R39;C;R40;N(1);R41;N(1);R42;N(1);R43;N(1);R44;N(1);R45;N(1);R40;F(=);R40;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_GoToKey_Ascending_45Rows_AfterFarJump()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwGoToAsc(45, 40, 21, 45, false, true, Observer);
        Observer.Expect('goToKey21', 'Yes|21|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;F(=);R20;C;R21;F(=);R21;C;');
        Observer.Expect('goToKey45', 'Yes|45|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;R24;F(=);R24;C;R25;F(=);R25;C;R26;F(=);R26;C;R27;F(=);R27;C;R28;F(=);R28;C;R29;F(=);R29;C;R30;F(=);R30;C;R31;F(=);R31;C;R32;F(=);R32;C;R33;F(=);R33;C;R34;F(=);R34;C;R35;F(=);R35;C;R36;F(=);R36;C;R37;F(=);R37;C;R38;F(=);R38;C;R39;F(=);R39;C;R40;F(=);R40;C;R41;F(=);R41;C;R42;F(=);R42;C;R43;F(=);R43;C;R44;F(=);R44;C;R45;F(=);R45;C;');
        Observer.Expect('next', '45|');
        Observer.Verify();
    end;

    [Test]
    procedure PW_GoToKey_Descending_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwGoToDesc(25, 3, 20, Observer);
        Observer.Expect('goToKey3', 'Yes|3|R21;N(-1);R22;N(-1);R23;N(-1);R24;N(-1);R25;N(-1);F(=);R25;C;R24;F(=);R24;C;R23;F(=);R23;C;R22;F(=);R22;C;R21;F(=);R21;C;R20;F(=);R20;C;R19;F(=);R19;C;R18;F(=);R18;C;R17;F(=);R17;C;R16;F(=);R16;C;R15;F(=);R15;C;R14;F(=);R14;C;R13;F(=);R13;C;R12;F(=);R12;C;R11;F(=);R11;C;R10;F(=);R10;C;R9;F(=);R9;C;R8;F(=);R8;C;R7;F(=);R7;C;R6;F(=);R6;C;R5;F(=);R5;C;R4;F(=);R4;C;R3;F(=);R3;C;');
        Observer.Expect('goToKey20', 'Yes|20|R25;F(=);R25;C;R24;F(=);R24;C;R23;F(=);R23;C;R22;F(=);R22;C;R21;F(=);R21;C;R20;F(=);R20;C;');
        Observer.Expect('next', '19|R19;F(=);R19;C;');
        Observer.Verify();
    end;
    // Writer PW: docs/probes-needed.md "Page row window" item 7: a find list that opens on its LAST row with rows above it. Is the opening
    // row read (OnAfterGetRecord) before OnNextRecord(-1)? Trigger log (O = OnOpenPage) at open, then of Next and Previous; current row.
    // Pages 86151 (with OnAfterGetCurrRecord) and 86152 (without) position in OnOpenPage with FindLast; LT PnF FL Asc is opened on a handed
    // last row (SetRecord, Run, trapped).
    local procedure PwOpenLast(Rows: Integer; WithCurr: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P1: TestPage "LT PW FL Last Curr";
        P2: TestPage "LT PW FL Last Plain";
    begin
        Seed(Rows);
        Log.Take();
        if WithCurr then begin
            P1.OpenView();
            Observer.Observe('open', P1.Id.Value() + '|' + Log.Take());
            Observer.Observe('next', Format(P1.Next()) + '|' + P1.Id.Value() + '|' + Log.Take());
            Observer.Observe('previous', Format(P1.Previous()) + '|' + P1.Id.Value() + '|' + Log.Take());
            P1.Close();
        end else begin
            P2.OpenView();
            Observer.Observe('open', P2.Id.Value() + '|' + Log.Take());
            Observer.Observe('next', Format(P2.Next()) + '|' + P2.Id.Value() + '|' + Log.Take());
            Observer.Observe('previous', Format(P2.Previous()) + '|' + P2.Id.Value() + '|' + Log.Take());
            P2.Close();
        end;
        Log.Take();
    end;

    [Test]
    procedure PW_OpenOnLastRow_WithCurrRecord_3Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwOpenLast(3, true, Observer);
        Observer.Expect('open', '3|O;F(=>);R3;N(1);N(-1);R2;N(-1);R1;N(-1);R3;F(=);R3;C;');
        Observer.Expect('next', 'No|3|');
        Observer.Expect('previous', 'Yes|2|R2;F(=);R2;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_OpenOnLastRow_WithCurrRecord_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwOpenLast(25, true, Observer);
        Observer.Expect('open', '25|O;F(=>);R25;N(1);N(-1);R24;N(-1);R23;N(-1);R22;N(-1);R21;N(-1);R20;N(-1);R19;N(-1);R18;N(-1);R17;N(-1);R16;N(-1);R15;N(-1);R14;N(-1);R13;N(-1);R12;N(-1);R11;N(-1);R10;N(-1);R9;N(-1);R8;N(-1);R7;N(-1);R6;N(-1);R5;R25;F(=);R25;C;');
        Observer.Expect('next', 'No|25|');
        Observer.Expect('previous', 'Yes|24|R24;F(=);R24;C;');
        Observer.Verify();
    end;

    [Test]
    procedure PW_OpenOnLastRow_NoCurrRecord_3Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwOpenLast(3, false, Observer);
        Observer.Expect('open', '3|O;F(=>);R3;N(1);N(-1);R2;N(-1);R1;N(-1);');
        Observer.Expect('next', 'No|3|');
        Observer.Expect('previous', 'Yes|2|');
        Observer.Verify();
    end;

    [Test]
    procedure PW_OpenOnLastRow_NoCurrRecord_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PwOpenLast(25, false, Observer);
        Observer.Expect('open', '25|O;F(=>);R25;N(1);N(-1);R24;N(-1);R23;N(-1);R22;N(-1);R21;N(-1);R20;N(-1);R19;N(-1);R18;N(-1);R17;N(-1);R16;N(-1);R15;N(-1);R14;N(-1);R13;N(-1);R12;N(-1);R11;N(-1);R10;N(-1);R9;N(-1);R8;N(-1);R7;N(-1);R6;N(-1);R5;');
        Observer.Expect('next', 'No|25|');
        Observer.Expect('previous', 'Yes|24|');
        Observer.Verify();
    end;

    [Test]
    procedure PW_OpenOnHandedLastRow_3Rows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        Row: Record "LT PnF FL Row";
        Pg: Page "LT PnF FL Asc";
        P: TestPage "LT PnF FL Asc";
    begin
        Seed(3);
        Row.Get(3);
        Log.Take();
        P.Trap();
        Pg.SetRecord(Row);
        Pg.Run();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
        Observer.Expect('open', '3|F(=>);R3;N(1);N(-1);R2;N(-1);R1;N(-1);R3;F(=);R3;C;');
        Observer.Expect('next', 'Yes|0|C;');
        Observer.Expect('previous', 'Yes|3|R3;F(=);R3;C;');
        Observer.Verify();
    end;

    // Writer QD (al-runtime-rs PR "OnFindRecord on pages whose SourceTableView filters"): what First, Next, Last, Previous and GoToKey ask a
    // list with OnFindRecord (with and without OnNextRecord) whose SourceTableView is descending with a WHERE part, over 6 rows (the view keeps
    // 1, 3, 5) and 25 rows (the view keeps 2..24); and GoToKey past the rows the client holds on a list with OnFindRecord only and 25 rows.
    // Each step: result|current Id|trigger log (F = OnFindRecord, N = OnNextRecord, R = OnAfterGetRecord, C = OnAfterGetCurrRecord).
    [Test]
    procedure QD_DescView_FindOnly_6Rows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QD FL DescView Find";
    begin
        Seed(6);
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('08_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('09_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('10_gotokey2_out', Format(P.GoToKey(2)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey3', Format(P.GoToKey(3)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_gotokey1', Format(P.GoToKey(1)) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
        Observer.Expect('open', '1|F(=><);R1;R3;R5;R1;F(=);R1;C;');
        Observer.Expect('01_first', 'Yes|5|R5;F(=);R5;C;');
        Observer.Expect('02_next', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('03_next', 'Yes|1|R1;F(=);R1;C;');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_last', 'Yes|1|');
        Observer.Expect('06_previous', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('07_previous', 'Yes|5|R5;F(=);R5;C;');
        Observer.Expect('08_previous_top', 'No|5|');
        Observer.Expect('09_first', 'Yes|5|');
        Observer.Expect('10_gotokey2_out', 'No|5|R3;F(=);R3;C;R1;F(=);R1;C;R5;F(=);R5;C;');
        Observer.Expect('11_gotokey3', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('12_gotokey1', 'Yes|1|R5;F(=);R5;C;R3;F(=);R3;C;R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure QD_DescView_FindNext_6Rows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QD FL DescView FindNext";
    begin
        Seed(6);
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('08_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('09_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('10_gotokey2_out', Format(P.GoToKey(2)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey3', Format(P.GoToKey(3)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_gotokey1', Format(P.GoToKey(1)) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
        Observer.Expect('open', '1|F(=><);R1;N(1);N(-1);R3;N(-1);R5;N(-1);R1;F(=);R1;C;');
        Observer.Expect('01_first', 'Yes|5|R5;F(=);R5;C;');
        Observer.Expect('02_next', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('03_next', 'Yes|1|R1;F(=);R1;C;');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_last', 'Yes|1|');
        Observer.Expect('06_previous', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('07_previous', 'Yes|5|R5;F(=);R5;C;');
        Observer.Expect('08_previous_top', 'No|5|');
        Observer.Expect('09_first', 'Yes|5|');
        Observer.Expect('10_gotokey2_out', 'No|5|R3;F(=);R3;C;R1;F(=);R1;C;R5;F(=);R5;C;');
        Observer.Expect('11_gotokey3', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('12_gotokey1', 'Yes|1|R5;F(=);R5;C;R3;F(=);R3;C;R1;F(=);R1;C;');
        Observer.Verify();
    end;

    [Test]
    procedure QD_DescView_FindOnly_25Rows()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QD FL DescView25";
    begin
        Seed(25);
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_gotokey4', Format(P.GoToKey(4)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_gotokey1_out', Format(P.GoToKey(1)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_gotokey20', Format(P.GoToKey(20)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('08_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
        Observer.Expect('open', '2|F(=><);R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R22;R2;F(=);R2;C;');
        Observer.Expect('01_next', 'No|2|');
        Observer.Expect('02_last', 'Yes|2|');
        Observer.Expect('03_previous', 'Yes|3|R3;F(=);R3;C;');
        Observer.Expect('04_first', 'Yes|24|R22;R23;R24;F(=);R24;C;');
        Observer.Expect('05_gotokey4', 'Yes|4|R23;F(=);R23;C;R22;F(=);R22;C;R21;F(=);R21;C;R20;F(=);R20;C;R19;F(=);R19;C;R18;F(=);R18;C;R17;F(=);R17;C;R16;F(=);R16;C;R15;F(=);R15;C;R14;F(=);R14;C;R13;F(=);R13;C;R12;F(=);R12;C;R11;F(=);R11;C;R10;F(=);R10;C;R9;F(=);R9;C;R8;F(=);R8;C;R7;F(=);R7;C;R6;F(=);R6;C;R5;F(=);R5;C;R4;F(=);R4;C;');
        Observer.Expect('06_gotokey1_out', 'No|4|R24;F(=);R24;C;R23;F(=);R23;C;R22;F(=);R22;C;R21;F(=);R21;C;R20;F(=);R20;C;R19;F(=);R19;C;R18;F(=);R18;C;R17;F(=);R17;C;R16;F(=);R16;C;R15;F(=);R15;C;R14;F(=);R14;C;R13;F(=);R13;C;R12;F(=);R12;C;R11;F(=);R11;C;R10;F(=);R10;C;R9;F(=);R9;C;R8;F(=);R8;C;R7;F(=);R7;C;R6;F(=);R6;C;R5;F(=);R5;C;R4;F(=);R4;C;R3;F(=);R3;C;R2;F(=);R2;C;R4;F(=);R4;C;');
        Observer.Expect('07_gotokey20', 'Yes|20|R24;F(=);R24;C;R23;F(=);R23;C;R22;F(=);R22;C;R21;F(=);R21;C;R20;F(=);R20;C;');
        Observer.Expect('08_next', 'Yes|19|R19;F(=);R19;C;');
        Observer.Verify();
    end;

    [Test]
    procedure QD_FindOnly_25Rows_GoToKey()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QD FL FindOnly";
    begin
        Seed(25);
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_gotokey23', Format(P.GoToKey(23)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_gotokey5', Format(P.GoToKey(5)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_gotokey25', Format(P.GoToKey(25)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_gotokey26_none', Format(P.GoToKey(26)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('08_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Log.Take();
        Observer.Expect('open', '1|F(=><);R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;F(=);R1;C;');
        Observer.Expect('01_gotokey23', 'Yes|23|R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;R21;R22;R23;R24;R25;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;');
        Observer.Expect('02_gotokey5', 'Yes|5|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;');
        Observer.Expect('03_gotokey25', 'Yes|25|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;R24;F(=);R24;C;R25;F(=);R25;C;');
        Observer.Expect('04_gotokey26_none', 'No|25|R1;F(=);R1;C;R2;F(=);R2;C;R3;F(=);R3;C;R4;F(=);R4;C;R5;F(=);R5;C;R6;F(=);R6;C;R7;F(=);R7;C;R8;F(=);R8;C;R9;F(=);R9;C;R10;F(=);R10;C;R11;F(=);R11;C;R12;F(=);R12;C;R13;F(=);R13;C;R14;F(=);R14;C;R15;F(=);R15;C;R16;F(=);R16;C;R17;F(=);R17;C;R18;F(=);R18;C;R19;F(=);R19;C;R20;F(=);R20;C;R21;F(=);R21;C;R22;F(=);R22;C;R23;F(=);R23;C;R24;F(=);R24;C;R25;F(=);R25;C;');
        Observer.Expect('05_previous', 'Yes|24|R24;F(=);R24;C;');
        Observer.Expect('06_first', 'Yes|1|R1;F(=);R1;C;');
        Observer.Expect('07_last', 'Yes|25|R25;F(=);R25;C;');
        Observer.Expect('08_next_end', 'No|25|');
        Observer.Verify();
    end;

    // Writer QV (AL Runner issue 5682): the moves of a TestPage on the lists 87460, 87463, 87464 and 87465 (descending view, WHERE on the
    // non-key field Kind; rows 1..6, the view keeps 5, 3, 1). Each step: result|Id shown|trigger log since the step before
    // (F(which)=found:Id = OnFindRecord, N(steps)=moved:Id = OnNextRecord, C = OnAfterGetCurrRecord, R = OnAfterGetRecord).
    local procedure QvSeedKinds()
    var
        Row: Record "LT QV FL Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 6 do begin
            Row.Init();
            Row.Id := I;
            if I mod 2 = 0 then
                Row.Kind := Row.Kind::B
            else
                Row.Kind := Row.Kind::A;
            Row.Insert();
        end;
    end;

    [Test]
    procedure QV_DescKind_FindOnly_Moves()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        Row: Record "LT QV FL Row";
        P: TestPage "LT QV FL DescKind Find";
    begin
        QvSeedKinds();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(3);
        Observer.Observe('08_gotorecord3', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(1);
        Observer.Observe('09_gotorecord1', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(2);
        Observer.Observe('10_gotorecord2_out', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey5', Format(P.GoToKey(5)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('01_first', 'Yes|5|');
        Observer.Expect('02_next', 'Yes|3|');
        Observer.Expect('03_next', 'Yes|1|');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_previous', 'Yes|3|');
        Observer.Expect('06_last', 'Yes|1|');
        Observer.Expect('07_first', 'Yes|5|');
        Observer.Expect('08_gotorecord3', 'Yes|3|');
        Observer.Expect('09_gotorecord1', 'Yes|1|');
        Observer.Expect('10_gotorecord2_out', 'No|1|');
        Observer.Expect('11_gotokey5', 'Yes|5|');
        Observer.Expect('12_previous_top', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure QV_DescKind_FindNext_Moves()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        Row: Record "LT QV FL Row";
        P: TestPage "LT QV FL DescKind FindNext";
    begin
        QvSeedKinds();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(3);
        Observer.Observe('08_gotorecord3', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(1);
        Observer.Observe('09_gotorecord1', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(2);
        Observer.Observe('10_gotorecord2_out', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey5', Format(P.GoToKey(5)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:3;N(-1)=-1:5;N(-1)=0:5;');
        Observer.Expect('01_first', 'Yes|5|');
        Observer.Expect('02_next', 'Yes|3|');
        Observer.Expect('03_next', 'Yes|1|');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_previous', 'Yes|3|');
        Observer.Expect('06_last', 'Yes|1|');
        Observer.Expect('07_first', 'Yes|5|');
        Observer.Expect('08_gotorecord3', 'Yes|3|');
        Observer.Expect('09_gotorecord1', 'Yes|1|');
        Observer.Expect('10_gotorecord2_out', 'No|1|');
        Observer.Expect('11_gotokey5', 'Yes|5|');
        Observer.Expect('12_previous_top', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure QV_DescKind_FindCurr_Moves()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        Row: Record "LT QV FL Row";
        P: TestPage "LT QV FL DescKind FindCurr";
    begin
        QvSeedKinds();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(3);
        Observer.Observe('08_gotorecord3', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(1);
        Observer.Observe('09_gotorecord1', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(2);
        Observer.Observe('10_gotorecord2_out', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey5', Format(P.GoToKey(5)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '1|F(=><)=Yes:1;F(=)=Yes:1;C1;');
        Observer.Expect('01_first', 'Yes|5|F(=)=Yes:5;C5;');
        Observer.Expect('02_next', 'Yes|3|F(=)=Yes:3;C3;');
        Observer.Expect('03_next', 'Yes|1|F(=)=Yes:1;C1;');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_previous', 'Yes|3|F(=)=Yes:3;C3;');
        Observer.Expect('06_last', 'Yes|1|F(=)=Yes:1;C1;');
        Observer.Expect('07_first', 'Yes|5|F(=)=Yes:5;C5;');
        Observer.Expect('08_gotorecord3', 'Yes|3|F(=)=Yes:3;C3;');
        Observer.Expect('09_gotorecord1', 'Yes|1|F(=)=Yes:5;C5;F(=)=Yes:3;C3;F(=)=Yes:1;C1;');
        Observer.Expect('10_gotorecord2_out', 'No|1|F(=)=Yes:5;C5;F(=)=Yes:3;C3;F(=)=Yes:1;C1;');
        Observer.Expect('11_gotokey5', 'Yes|5|F(=)=Yes:5;C5;');
        Observer.Expect('12_previous_top', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure QV_DescKind_FindGet_Moves()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnF FL Log";
        Row: Record "LT QV FL Row";
        P: TestPage "LT QV FL DescKind FindGet";
    begin
        QvSeedKinds();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe('01_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('02_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('03_next', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('04_next_end', Format(P.Next()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('05_previous', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('06_last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('07_first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(3);
        Observer.Observe('08_gotorecord3', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(1);
        Observer.Observe('09_gotorecord1', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Row.Get(2);
        Observer.Observe('10_gotorecord2_out', Format(P.GoToRecord(Row)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('11_gotokey5', Format(P.GoToKey(5)) + '|' + P.Id.Value() + '|' + Log.Take());
        Observer.Observe('12_previous_top', Format(P.Previous()) + '|' + P.Id.Value() + '|' + Log.Take());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '1|F(=><)=Yes:1;R1;R3;R5;');
        Observer.Expect('01_first', 'Yes|5|');
        Observer.Expect('02_next', 'Yes|3|');
        Observer.Expect('03_next', 'Yes|1|');
        Observer.Expect('04_next_end', 'No|1|');
        Observer.Expect('05_previous', 'Yes|3|');
        Observer.Expect('06_last', 'Yes|1|');
        Observer.Expect('07_first', 'Yes|5|');
        Observer.Expect('08_gotorecord3', 'Yes|3|');
        Observer.Expect('09_gotorecord1', 'Yes|1|');
        Observer.Expect('10_gotorecord2_out', 'No|1|');
        Observer.Expect('11_gotokey5', 'Yes|5|');
        Observer.Expect('12_previous_top', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Writer RK (AL Runner issue 5739, reporter's page shape; extends the QV probes of issue 5682): a List with OnFindRecord (with and without
    // OnNextRecord) and no row trigger, over a SourceTableView that is descending or ascending, with or without a WHERE on the non-key field
    // Kind, holding 1 (AL Runner issue 5738), 5, 20, 21 and 25 rows (the client window holds 20). Each test opens the page with OpenView, calls First, Next until it
    // answers false, Last, then Previous until it answers false. Observed: open = Id shown|log; first and last = result|Id|log; walk and back =
    // the Id after each move that answered true, followed by [log] when the move called the page, then end:<Id shown after the move that
    // answered false>[log]; close = log of Close. Log entries: F(which)=found:Id = OnFindRecord, N(steps)=moved:Id = OnNextRecord.
    local procedure RkSeed(Rows: Integer)
    var
        Row: Record "LT QV FL Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row.Id := I;
            if I mod 2 = 0 then
                Row.Kind := Row.Kind::B
            else
                Row.Kind := Row.Kind::A;
            Row.Insert();
        end;
    end;

    local procedure RkStep(Entries: Text): Text
    begin
        if Entries = '' then
            exit('');
        exit('[' + Entries + ']');
    end;

    local procedure RkMoves_DescKind_Find(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QV FL DescKind Find";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    // The reporter's case of AL Runner issue 5738: Id 1 (Kind A) and Id 2 (Kind B), the view keeps one row.
    [Test]
    procedure RK_DescKind_Find_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(2);
        RkMoves_DescKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_Find_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(10);
        RkMoves_DescKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|9|');
        Observer.Expect('walk', '7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,end:9');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_Find_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(40);
        RkMoves_DescKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|39|');
        Observer.Expect('walk', '37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,end:39');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_Find_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(42);
        RkMoves_DescKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|41|');
        Observer.Expect('walk', '39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,end:41');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The reporter's case of AL Runner issue 5739: 50 rows, the view keeps the 25 odd Ids (on BC: open on 1 asking F(=><) once, then no call).
    [Test]
    procedure RK_DescKind_Find_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(50);
        RkMoves_DescKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|49|');
        Observer.Expect('walk', '47,45,43,41,39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,43,45,47,49,end:49');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_DescKind_FindNext(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT QV FL DescKind FindNext";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_DescKind_FindNext_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(2);
        RkMoves_DescKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_FindNext_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(10);
        RkMoves_DescKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:3;N(-1)=-1:5;N(-1)=-1:7;N(-1)=-1:9;N(-1)=0:9;');
        Observer.Expect('first', 'Yes|9|');
        Observer.Expect('walk', '7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,end:9');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_FindNext_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(40);
        RkMoves_DescKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:3;N(-1)=-1:5;N(-1)=-1:7;N(-1)=-1:9;N(-1)=-1:11;N(-1)=-1:13;N(-1)=-1:15;N(-1)=-1:17;N(-1)=-1:19;N(-1)=-1:21;N(-1)=-1:23;N(-1)=-1:25;N(-1)=-1:27;N(-1)=-1:29;N(-1)=-1:31;N(-1)=-1:33;N(-1)=-1:35;N(-1)=-1:37;N(-1)=-1:39;N(-1)=0:39;');
        Observer.Expect('first', 'Yes|39|');
        Observer.Expect('walk', '37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,end:39');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_FindNext_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(42);
        RkMoves_DescKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:3;N(-1)=-1:5;N(-1)=-1:7;N(-1)=-1:9;N(-1)=-1:11;N(-1)=-1:13;N(-1)=-1:15;N(-1)=-1:17;N(-1)=-1:19;N(-1)=-1:21;N(-1)=-1:23;N(-1)=-1:25;N(-1)=-1:27;N(-1)=-1:29;N(-1)=-1:31;N(-1)=-1:33;N(-1)=-1:35;N(-1)=-1:37;N(-1)=-1:39;N(-1)=-1:41;');
        Observer.Expect('first', 'Yes|41|N(-1)=0:41;');
        Observer.Expect('walk', '39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,end:41');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_DescKind_FindNext_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(50);
        RkMoves_DescKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:3;N(-1)=-1:5;N(-1)=-1:7;N(-1)=-1:9;N(-1)=-1:11;N(-1)=-1:13;N(-1)=-1:15;N(-1)=-1:17;N(-1)=-1:19;N(-1)=-1:21;N(-1)=-1:23;N(-1)=-1:25;N(-1)=-1:27;N(-1)=-1:29;N(-1)=-1:31;N(-1)=-1:33;N(-1)=-1:35;N(-1)=-1:37;N(-1)=-1:39;N(-1)=-1:41;');
        Observer.Expect('first', 'Yes|49|N(-1)=-1:43;N(-1)=-1:45;N(-1)=-1:47;N(-1)=-1:49;N(-1)=0:49;');
        Observer.Expect('walk', '47,45,43,41,39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,43,45,47,49,end:49');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_AscKind_Find(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL AscKind Find";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_AscKind_Find_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(2);
        RkMoves_AscKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_Find_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(10);
        RkMoves_AscKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,end:9');
        Observer.Expect('last', 'Yes|9|');
        Observer.Expect('back', '7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_Find_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(40);
        RkMoves_AscKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,end:39');
        Observer.Expect('last', 'Yes|39|');
        Observer.Expect('back', '37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_Find_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(42);
        RkMoves_AscKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,end:41');
        Observer.Expect('last', 'Yes|41|');
        Observer.Expect('back', '39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_Find_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(50);
        RkMoves_AscKind_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39,41,43,45,47,49,end:49');
        Observer.Expect('last', 'Yes|49|');
        Observer.Expect('back', '47,45,43,41,39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_AscKind_FindNext(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL AscKind FindNext";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_AscKind_FindNext_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(2);
        RkMoves_AscKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_FindNext_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(10);
        RkMoves_AscKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:3;N(1)=1:5;N(1)=1:7;N(1)=1:9;N(1)=0:9;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,end:9');
        Observer.Expect('last', 'Yes|9|');
        Observer.Expect('back', '7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_FindNext_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(40);
        RkMoves_AscKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:3;N(1)=1:5;N(1)=1:7;N(1)=1:9;N(1)=1:11;N(1)=1:13;N(1)=1:15;N(1)=1:17;N(1)=1:19;N(1)=1:21;N(1)=1:23;N(1)=1:25;N(1)=1:27;N(1)=1:29;N(1)=1:31;N(1)=1:33;N(1)=1:35;N(1)=1:37;N(1)=1:39;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39[N(1)=0:39;],end:39');
        Observer.Expect('last', 'Yes|39|');
        Observer.Expect('back', '37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_FindNext_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(42);
        RkMoves_AscKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:3;N(1)=1:5;N(1)=1:7;N(1)=1:9;N(1)=1:11;N(1)=1:13;N(1)=1:15;N(1)=1:17;N(1)=1:19;N(1)=1:21;N(1)=1:23;N(1)=1:25;N(1)=1:27;N(1)=1:29;N(1)=1:31;N(1)=1:33;N(1)=1:35;N(1)=1:37;N(1)=1:39;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39[N(1)=1:41;N(1)=0:41;],41,end:41');
        Observer.Expect('last', 'Yes|41|');
        Observer.Expect('back', '39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_AscKind_FindNext_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(50);
        RkMoves_AscKind_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:3;N(1)=1:5;N(1)=1:7;N(1)=1:9;N(1)=1:11;N(1)=1:13;N(1)=1:15;N(1)=1:17;N(1)=1:19;N(1)=1:21;N(1)=1:23;N(1)=1:25;N(1)=1:27;N(1)=1:29;N(1)=1:31;N(1)=1:33;N(1)=1:35;N(1)=1:37;N(1)=1:39;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33,35,37,39[N(1)=1:41;N(1)=1:43;N(1)=1:45;N(1)=1:47;N(1)=1:49;N(1)=0:49;],41,43,45,47,49,end:49');
        Observer.Expect('last', 'Yes|49|');
        Observer.Expect('back', '47,45,43,41,39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_Desc_Find(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL Desc Find";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_Desc_Find_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(1);
        RkMoves_Desc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_Find_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(5);
        RkMoves_Desc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|5|');
        Observer.Expect('walk', '4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,end:5');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_Find_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(20);
        RkMoves_Desc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|20|');
        Observer.Expect('walk', '19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,end:20');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_Find_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(21);
        RkMoves_Desc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|21|');
        Observer.Expect('walk', '20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,end:21');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_Find_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(25);
        RkMoves_Desc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|25|');
        Observer.Expect('walk', '24,23,22,21,20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,end:25');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_Desc_FindNext(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL Desc FindNext";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_Desc_FindNext_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(1);
        RkMoves_Desc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_FindNext_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(5);
        RkMoves_Desc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:2;N(-1)=-1:3;N(-1)=-1:4;N(-1)=-1:5;N(-1)=0:5;');
        Observer.Expect('first', 'Yes|5|');
        Observer.Expect('walk', '4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,end:5');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_FindNext_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(20);
        RkMoves_Desc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:2;N(-1)=-1:3;N(-1)=-1:4;N(-1)=-1:5;N(-1)=-1:6;N(-1)=-1:7;N(-1)=-1:8;N(-1)=-1:9;N(-1)=-1:10;N(-1)=-1:11;N(-1)=-1:12;N(-1)=-1:13;N(-1)=-1:14;N(-1)=-1:15;N(-1)=-1:16;N(-1)=-1:17;N(-1)=-1:18;N(-1)=-1:19;N(-1)=-1:20;N(-1)=0:20;');
        Observer.Expect('first', 'Yes|20|');
        Observer.Expect('walk', '19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,end:20');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_FindNext_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(21);
        RkMoves_Desc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:2;N(-1)=-1:3;N(-1)=-1:4;N(-1)=-1:5;N(-1)=-1:6;N(-1)=-1:7;N(-1)=-1:8;N(-1)=-1:9;N(-1)=-1:10;N(-1)=-1:11;N(-1)=-1:12;N(-1)=-1:13;N(-1)=-1:14;N(-1)=-1:15;N(-1)=-1:16;N(-1)=-1:17;N(-1)=-1:18;N(-1)=-1:19;N(-1)=-1:20;N(-1)=-1:21;');
        Observer.Expect('first', 'Yes|21|N(-1)=0:21;');
        Observer.Expect('walk', '20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,end:21');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Desc_FindNext_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(25);
        RkMoves_Desc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=-1:2;N(-1)=-1:3;N(-1)=-1:4;N(-1)=-1:5;N(-1)=-1:6;N(-1)=-1:7;N(-1)=-1:8;N(-1)=-1:9;N(-1)=-1:10;N(-1)=-1:11;N(-1)=-1:12;N(-1)=-1:13;N(-1)=-1:14;N(-1)=-1:15;N(-1)=-1:16;N(-1)=-1:17;N(-1)=-1:18;N(-1)=-1:19;N(-1)=-1:20;N(-1)=-1:21;');
        Observer.Expect('first', 'Yes|25|N(-1)=-1:22;N(-1)=-1:23;N(-1)=-1:24;N(-1)=-1:25;N(-1)=0:25;');
        Observer.Expect('walk', '24,23,22,21,20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,end:25');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_Asc_Find(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL Asc Find";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_Asc_Find_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(1);
        RkMoves_Asc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_Find_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(5);
        RkMoves_Asc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,end:5');
        Observer.Expect('last', 'Yes|5|');
        Observer.Expect('back', '4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_Find_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(20);
        RkMoves_Asc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,end:20');
        Observer.Expect('last', 'Yes|20|');
        Observer.Expect('back', '19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_Find_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(21);
        RkMoves_Asc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,end:21');
        Observer.Expect('last', 'Yes|21|');
        Observer.Expect('back', '20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_Find_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(25);
        RkMoves_Asc_Find('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,end:25');
        Observer.Expect('last', 'Yes|25|');
        Observer.Expect('back', '24,23,22,21,20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure RkMoves_Asc_FindNext(Prefix: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT PnF FL Log";
        P: TestPage "LT RK FL Asc FindNext";
        Walk: Text;
        Steps: Integer;
    begin
        Log.Take();
        P.OpenView();
        Observer.Observe(Prefix + 'open', P.Id.Value() + '|' + Log.Take());
        Observer.Observe(Prefix + 'first', Format(P.First()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Next() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'walk', Walk);
        Observer.Observe(Prefix + 'last', Format(P.Last()) + '|' + P.Id.Value() + '|' + Log.Take());
        Walk := '';
        Steps := 0;
        while P.Previous() and (Steps < 60) do begin
            Walk += P.Id.Value() + RkStep(Log.Take()) + ',';
            Steps += 1;
        end;
        Walk += 'end:' + P.Id.Value() + RkStep(Log.Take());
        Observer.Observe(Prefix + 'back', Walk);
        P.Close();
        Observer.Observe(Prefix + 'close', Log.Take());
    end;

    [Test]
    procedure RK_Asc_FindNext_1Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(1);
        RkMoves_Asc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=0:1;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', 'end:1');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('back', 'end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_FindNext_5Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(5);
        RkMoves_Asc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:2;N(1)=1:3;N(1)=1:4;N(1)=1:5;N(1)=0:5;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,end:5');
        Observer.Expect('last', 'Yes|5|');
        Observer.Expect('back', '4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_FindNext_20Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(20);
        RkMoves_Asc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:2;N(1)=1:3;N(1)=1:4;N(1)=1:5;N(1)=1:6;N(1)=1:7;N(1)=1:8;N(1)=1:9;N(1)=1:10;N(1)=1:11;N(1)=1:12;N(1)=1:13;N(1)=1:14;N(1)=1:15;N(1)=1:16;N(1)=1:17;N(1)=1:18;N(1)=1:19;N(1)=1:20;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20[N(1)=0:20;],end:20');
        Observer.Expect('last', 'Yes|20|');
        Observer.Expect('back', '19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_FindNext_21Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(21);
        RkMoves_Asc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:2;N(1)=1:3;N(1)=1:4;N(1)=1:5;N(1)=1:6;N(1)=1:7;N(1)=1:8;N(1)=1:9;N(1)=1:10;N(1)=1:11;N(1)=1:12;N(1)=1:13;N(1)=1:14;N(1)=1:15;N(1)=1:16;N(1)=1:17;N(1)=1:18;N(1)=1:19;N(1)=1:20;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20[N(1)=1:21;N(1)=0:21;],21,end:21');
        Observer.Expect('last', 'Yes|21|');
        Observer.Expect('back', '20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RK_Asc_FindNext_25Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RkSeed(25);
        RkMoves_Asc_FindNext('', Observer);
        Observer.Expect('open', '1|F(=><)=Yes:1;N(1)=1:2;N(1)=1:3;N(1)=1:4;N(1)=1:5;N(1)=1:6;N(1)=1:7;N(1)=1:8;N(1)=1:9;N(1)=1:10;N(1)=1:11;N(1)=1:12;N(1)=1:13;N(1)=1:14;N(1)=1:15;N(1)=1:16;N(1)=1:17;N(1)=1:18;N(1)=1:19;N(1)=1:20;N(-1)=0:1;');
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('walk', '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20[N(1)=1:21;N(1)=1:22;N(1)=1:23;N(1)=1:24;N(1)=1:25;N(1)=0:25;],21,22,23,24,25,end:25');
        Observer.Expect('last', 'Yes|25|');
        Observer.Expect('back', '24,23,22,21,20,19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,end:1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- Writer SF, al-runner issue 5887: a temporary list (and the same list as a ListPart on a ListPlus host that Page.Run opens
    // with a filter) whose OnFindRecord and OnNextRecord walk a position global (rows on every day 1 to 40, inserted on demand) and
    // whose OnAfterGetRecord sets that global from Rec; no OnAfterGetCurrRecord. It opens on day 10, so the first window (days 10 to
    // 29) is full and OnNextRecord(-1) from the first row answers a step. Objects 89310 to 89315 at the end of this file.
    // Log: F(<Which>)=<found Y/N>:<day after the call>, N(<Steps>)=<answer>:<day after the call>, R<day> = OnAfterGetRecord,
    // U(<host>):<day> = the host refills the part.

    [Test]
    procedure SF_DayList_OpensOnDayTen_Next_Previous()
    var
        Log: Codeunit "LT PnF FL Log";
        List: TestPage "LT SF Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        List.OpenView();
        Observer.Observe('open', List."Day No.".Value() + '|' + Log.Take());
        List.Next();
        Observer.Observe('next', List."Day No.".Value() + '|' + Log.Take());
        List.Previous();
        Observer.Observe('previous', List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Expect('open', '10|F(=><)=Y:10;R10;N(1)=1:11;R11;N(1)=1:12;R12;N(1)=1:13;R13;N(1)=1:14;R14;N(1)=1:15;R15;N(1)=1:16;R16;N(1)=1:17;R17;N(1)=1:18;R18;N(1)=1:19;R19;N(1)=1:20;R20;N(1)=1:21;R21;N(1)=1:22;R22;N(1)=1:23;R23;N(1)=1:24;R24;N(1)=1:25;R25;N(1)=1:26;R26;N(1)=1:27;R27;N(1)=1:28;R28;N(1)=1:29;R29;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('next', '11|');
        Observer.Expect('previous', '10|');
        Observer.Verify();
    end;

    [Test]
    procedure SF_DayHost_RunWithFilter_OpensPart()
    var
        Log: Codeunit "LT PnF FL Log";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "LT SF Day Host";
        Observer: Codeunit "Probe Observer";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        Log.Take();
        HostRow.SetRange(Code, 'A');
        Host.Trap();
        Page.Run(Page::"LT SF Day Host", HostRow);
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('filter', Host.Filter.GetFilter(Code));
        Host.Close();
        Observer.Expect('open', '10|U(A):0;F(=><)=Y:10;R10;N(1)=1:11;R11;N(1)=1:12;R12;N(1)=1:13;R13;N(1)=1:14;R14;N(1)=1:15;R15;N(1)=1:16;R16;N(1)=1:17;R17;N(1)=1:18;R18;N(1)=1:19;R19;N(1)=1:20;R20;N(1)=1:21;R21;N(1)=1:22;R22;N(1)=1:23;R23;N(1)=1:24;R24;N(1)=1:25;R25;N(1)=1:26;R26;N(1)=1:27;R27;N(1)=1:28;R28;N(1)=1:29;R29;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('filter', 'A');
        HostRow.Reset();
        HostRow.DeleteAll();
        Observer.Verify();
    end;

    // ---- Writer WD, al-runner issue 9957: the list, part and host of writer SF over more days (objects 89316 to 89319 at the end of
    // this file; the walker's SetDays sets the days, 1 to 60 with the first read on day 30 unless a test says otherwise). Opened on
    // day 30 of 60, the first window (days 30 to 49) is full and 29 rows lie above it: the open read steps back over 20 of them (days
    // 29 to 10) and asks no more. First then reads the row the list stands on, reads the top row it holds and steps up with
    // OnNextRecord(-1), reading each row, until that answers 0, however many rows lie above (9, 39 and 579 here); it stands on day 1
    // and asks nothing else. Next and Previous over the rows it then holds read nothing; Close reads the row the cursor stands on when
    // it is not the row the page read last. The part of a ListPlus host reads the same, opened by Page.RunModal under a
    // ModalPageHandler (the shape of page 99000887 "Work Center Load" and its part, page 99000888 "Work Center Load Lines") and by
    // Page.Run behind TestPage.Trap. Log as for writer SF.

    [Test]
    procedure WD_DayList_OpensOnDayThirty_StepsBackTwentyRows()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Observer.Observe('open', List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Log.Take();
        Observer.Expect('open', '30|F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDayThirty_First_StepsUpToDayOne()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('first', 'Yes|1|R30;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDayThirty_NextThenFirst_StepsUpToDayOne()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        Observer.Observe('next', Format(List.Next()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('next', 'Yes|31|');
        Observer.Expect('first', 'Yes|1|R31;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDayThirty_PreviousThenFirst_StepsUpToDayOne()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        Observer.Observe('previous', Format(List.Previous()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('previous', 'Yes|29|');
        Observer.Expect('first', 'Yes|1|R29;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_AfterFirst_NextAndPrevious_ReadNothing()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        List.First();
        Log.Take();
        Observer.Observe('next', Format(List.Next()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('previous', Format(List.Previous()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('next', 'Yes|2|');
        Observer.Expect('previous', 'Yes|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_AfterFirst_Next_CloseReadsTheRow()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        List.First();
        List.Next();
        Log.Take();
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDaySixtyOfHundred_First_StepsUpThirtyNineRows()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(100, 60);
        Log.Take();
        List.OpenView();
        Log.Take();
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('first', 'Yes|1|' + WD_StepUpLog(60, 40));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDay600OfThousand_First_StepsUp579Rows()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(1000, 600);
        Log.Take();
        List.OpenView();
        Log.Take();
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('first', 'Yes|1|' + WD_StepUpLog(600, 580));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The first line of each WD test: no rows in the tables of this codeunit, an empty log, and the walker's days back to 1 to 60
    // with the first read on day 30. The tests before writer WD seed what they read themselves (Seed, RkSeed) and do not call it.
    local procedure Initialize()
    var
        PnFRow: Record "LT PnF FL Row";
        QvRow: Record "LT QV FL Row";
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        PnFRow.DeleteAll();
        QvRow.DeleteAll();
        HostRow.DeleteAll();
        Log.Take();
        Walker.SetDays(60, 30);
    end;

    // The log of First as measured: the row the list stands on, the top row it holds, then OnNextRecord(-1) and the read of each
    // row up to day 1, and the OnNextRecord(-1) that answers 0 (WD_DayList_OpensOnDayThirty_First_StepsUpToDayOne spells it out).
    local procedure WD_StepUpLog(StandsOn: Integer; TopHeld: Integer): Text
    begin
        exit('R' + Format(StandsOn) + ';R' + Format(TopHeld) + ';' + WD_StepUpFromTopLog(TopHeld));
    end;

    // The step-up alone, from the top row held on day TopHeld: OnNextRecord(-1) and the read of each row up to day 1, and the
    // OnNextRecord(-1) that answers 0. First with the cursor on the top row held reads only this.
    local procedure WD_StepUpFromTopLog(TopHeld: Integer): Text
    var
        Day: Integer;
        Result: Text;
    begin
        for Day := TopHeld - 1 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        exit(Result + 'N(-1)=0:1;');
    end;

    [Test]
    [HandlerFunctions('WD_DayHostOpenHandler')]
    procedure WD_DayHost_RunModal_PartOpensOnDayThirty_StepsBackTwentyRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        WD_RunDayHostModal();
        Observer.Observe('open', WdPartSeen);
        Observer.Expect('open', '30|U(A):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WD_DayHostOpenHandler')]
    procedure WD_DayHost_RunModal_PartOpen_CloseReadsTheRowItStandsOn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after', WD_RunDayHostModal());
        Observer.Expect('after', 'R30;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WD_DayHostFirstHandler')]
    procedure WD_DayHost_RunModal_PartFirst_StepsUpToDayOne()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after', WD_RunDayHostModal());
        Observer.Observe('first', WdPartSeen);
        Observer.Expect('after', '');
        Observer.Expect('first', 'Yes|1|R30;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayHost_Trap_PartFirst_StepsUpToDayOne()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "TP FL Wide Day Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        Log.Take();
        HostRow.SetRange(Code, 'A');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Host", HostRow);
        Log.Take();
        Observer.Observe('first', Format(Host.Lines.First()) + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        HostRow.Reset();
        HostRow.DeleteAll();
        Observer.Expect('first', 'Yes|1|R30;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Runs the host with the row A of two by Page.RunModal; the handler stores what it saw in WdPartSeen. Returns the log after it.
    local procedure WD_RunDayHostModal() After: Text
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        HostRow: Record "LT SF Day Host";
    begin
        Walker.SetDays(60, 30);
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        WdPartSeen := '';
        Log.Take();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(Page::"TP FL Wide Day Host", HostRow);
        After := Log.Take();
        HostRow.Reset();
        HostRow.DeleteAll();
    end;

    [ModalPageHandler]
    procedure WD_DayHostOpenHandler(var Host: TestPage "TP FL Wide Day Host")
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        WdPartSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayHostFirstHandler(var Host: TestPage "TP FL Wide Day Host")
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Take();
        WdPartSeen := Format(Host.Lines.First()) + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take();
        Host.OK().Invoke();
    end;

    // ---- Writer WD, review of al-runner PR 9967: where the step-up starts and where the cursor may stand. Opened on day 21, 22 and 23
    // of 60, the open read steps back over 20 rows to day 1, 2 and 3 and asks no more, so 0, 1 and 2 rows lie above the top row held.
    // First then reads as from day 30; with no row above, Close then reads the row the cursor stands on. Opened on day 30 of 60 (days
    // 10 to 49 held): with the cursor on the row below the top row held (19 Previous) and on the last row held (19 Next), First reads
    // as from day 30; with the cursor on the top row held (20 Previous), it reads neither the cursor row nor the top row and steps up
    // at once, on the list and on the part of the host behind TestPage.Trap. Next steps one by one onto the last rows held, over 60
    // and 100 days: what each step reads, and what Close then reads.

    [Test]
    procedure WD_DayList_OpensOnDayTwentyOne_First_NoRowAboveTheTopRowHeld()
    begin
        Initialize();
        WD_OpenOnDayThenFirst(21, 'Yes|1|' + WD_StepUpLog(21, 1), 'R1;');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyTwo_First_OneRowAboveTheTopRowHeld()
    begin
        Initialize();
        WD_OpenOnDayThenFirst(22, 'Yes|1|' + WD_StepUpLog(22, 2), '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyThree_First_TwoRowsAboveTheTopRowHeld()
    begin
        Initialize();
        WD_OpenOnDayThenFirst(23, 'Yes|1|' + WD_StepUpLog(23, 3), '');
    end;

    [Test]
    procedure WD_DayList_TwentyPreviousThenFirst_FromTheTopRowHeld()
    begin
        Initialize();
        WD_MoveThenFirst(-20, '|10|', 'Yes|1|' + WD_StepUpFromTopLog(10));
    end;

    [Test]
    procedure WD_DayList_NineteenPreviousThenFirst_FromTheRowBelowTheTopRowHeld()
    begin
        Initialize();
        WD_MoveThenFirst(-19, '|11|', 'Yes|1|' + WD_StepUpLog(11, 10));
    end;

    [Test]
    procedure WD_DayList_NineteenNextThenFirst_FromTheLastRowHeld()
    begin
        Initialize();
        WD_MoveThenFirst(19, '|49|R48;R49;N(1)=1:50;R50;N(1)=1:51;R51;N(1)=1:52;R52;N(1)=1:53;R53;N(1)=1:54;R54;N(1)=1:55;R55;N(1)=1:56;R56;N(1)=1:57;R57;N(1)=1:58;R58;N(1)=1:59;R59;N(1)=1:60;R60;N(1)=0:60;', 'Yes|1|' + WD_StepUpLog(49, 10));
    end;

    [Test]
    procedure WD_DayHost_Trap_PartTwentyPreviousThenFirst_FromTheTopRowHeld()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "TP FL Wide Day Host";
        Observer: Codeunit "Probe Observer";
        Moves: Text;
        I: Integer;
    begin
        Initialize();
        Walker.SetDays(60, 30);
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.SetRange(Code, 'A');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Host", HostRow);
        Log.Take();
        for I := 1 to 20 do
            Moves += Format(Host.Lines.Previous()) + ',';
        Observer.Observe('moves', Moves + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(Host.Lines.First()) + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        HostRow.Reset();
        HostRow.DeleteAll();
        Observer.Expect('moves', WD_Answers(20) + '|10|');
        Observer.Expect('first', 'Yes|1|' + WD_StepUpFromTopLog(10));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayList_OpensOnDayThirtyOfSixty_NextStepByStep()
    begin
        Initialize();
        WD_NextStepByStep(60);
    end;

    [Test]
    procedure WD_DayList_OpensOnDayThirtyOfHundred_NextStepByStep()
    begin
        Initialize();
        WD_NextStepByStep(100);
    end;

    // ---- Writer WD, second review of al-runner PR 9967: around the read-on of Next onto the last row held (opened on day 30, days 10
    // to 49 held). Next onto the last row held reads on each time the rows held end there: over 100 days the Next onto day 69 reads
    // on again, days 70 to 89. Once a read-on reached the last day (OnNextRecord(1) answered 0), the Next steps onto it read nothing
    // and Next on it answers No and reads nothing. Previous after the read-on reads nothing. First from a row the read-on read reads
    // that row and the top row held and steps up, as from day 30. The list opened by OpenEdit, the part of the host (Page.Run behind
    // TestPage.Trap and Page.RunModal under a ModalPageHandler) and the list with a descending view (page 89325: its triggers
    // serve the rows, so the view changes nothing) read the same. Close reads the cursor row unless the page read it last. A step of
    // a walk is <move><answer>:<day>[<log>].

    [Test]
    procedure WD_DayList_NineteenNext_ThenPreviousStepByStep_ReadsNothing()
    begin
        Initialize();
        WD_WalkAfterNext(60, 19, 'PPP', '49|' + WD_ReadOnLog(49, 60), WD_Steps('PYes', 48, 46), 'R46;');
    end;

    [Test]
    procedure WD_DayList_OfHundred_NineteenNext_ThenNextOntoTheLastRowHeldAgain_ReadsOnAgain()
    begin
        Initialize();
        WD_WalkAfterNext(100, 19, 'NNNNNNNNNNNNNNNNNNNNN', '49|' + WD_ReadOnLog(49, 100),
            WD_Steps('NYes', 50, 68) + 'NYes:69[' + WD_ReadOnLog(69, 100) + '],NYes:70[],', 'R70;');
    end;

    [Test]
    procedure WD_DayList_OfSixty_NineteenNext_ThenNextToTheLastDay_ReadsNothing()
    begin
        Initialize();
        WD_WalkAfterNext(60, 19, 'NNNNNNNNNNNN', '49|' + WD_ReadOnLog(49, 60), WD_Steps('NYes', 50, 60) + 'NNo:60[],', '');
    end;

    [Test]
    procedure WD_DayList_TwentyNextThenFirst_FromARowTheReadOnRead()
    begin
        Initialize();
        WD_WalkAfterNext(60, 20, 'F', '50|' + WD_ReadOnLog(49, 60), 'FYes:1[' + WD_StepUpLog(50, 10) + '],', '');
    end;

    [Test]
    procedure WD_DayList_TwentyFiveNextThenFirst_FromARowTheReadOnRead()
    begin
        Initialize();
        WD_WalkAfterNext(60, 25, 'F', '55|' + WD_ReadOnLog(49, 60), 'FYes:1[' + WD_StepUpLog(55, 10) + '],', '');
    end;

    [Test]
    procedure WD_DayList_OpenEdit_NextStepByStep()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenEdit();
        Observer.Observe('open', List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('walk', WD_Walk(List, 'NNNNNNNNNNNNNNNNNNNNN'));
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', WD_OpenLog(30));
        Observer.Expect('walk', WD_TwentyOneNextLog());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayHost_Trap_PartNextToTheLastDay()
    begin
        Initialize();
        WD_PartWalk(60, 'NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN',
            WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 60) + '],' + WD_Steps('NYes', 50, 60) + 'NNo:60[],', '');
    end;

    [Test]
    procedure WD_DayHost_Trap_PartNineteenNext_ThenPreviousStepByStep()
    begin
        Initialize();
        WD_PartWalk(60, 'NNNNNNNNNNNNNNNNNNNPPP',
            WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 60) + '],' + WD_Steps('PYes', 48, 46), 'R46;');
    end;

    [Test]
    procedure WD_DayHost_Trap_PartOfHundred_NextOntoTheLastRowHeldTwice()
    begin
        Initialize();
        WD_PartWalk(100, 'NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN',
            WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 100) + '],' + WD_Steps('NYes', 50, 68) + 'NYes:69[' +
            WD_ReadOnLog(69, 100) + '],NYes:70[],', 'R70;');
    end;

    [Test]
    [HandlerFunctions('WD_DayHostNextHandler')]
    procedure WD_DayHost_RunModal_PartNextStepByStep()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after', WD_RunDayHostModal());
        Observer.Observe('walk', WdPartSeen);
        Observer.Expect('after', 'R51;');
        Observer.Expect('walk', WD_TwentyOneNextLog());
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayListDesc_OpensOnDayThirty_First()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List Desc";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Observer.Observe('open', List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', WD_OpenLog(30));
        Observer.Expect('first', 'Yes|1|' + WD_StepUpLog(30, 10));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayListDesc_NextStepByStep()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List Desc";
        Observer: Codeunit "Probe Observer";
        Walk: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Initialize();
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        for I := 1 to 21 do begin
            Moved := List.Next();
            Walk += 'N' + Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('walk', WD_TwentyOneNextLog());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // A read-on that reads exactly 20 rows up to the last day (days 1 to 69: days 50 to 69) asks OnNextRecord(1) no more, so the
    // Next onto day 69, again the last row held, reads on once more and reads no row: `R68;R69;N(1)=0:69;`. Next on day 69 then
    // answers No and reads nothing. The same after an open whose first window ends on the last day (days 1 to 49): the Next onto
    // day 49 reads `R48;R49;N(1)=0:49;`. Close then reads the cursor row (third review of al-runner PR 9967).
    [Test]
    procedure WD_DayList_OfSixtyNine_ReadOnOfExactlyTwentyRowsToTheLastDay()
    begin
        Initialize();
        WD_WalkAfterNext(69, 19, 'NNNNNNNNNNNNNNNNNNNNNN', '49|' + WD_ReadOnLog(49, 69),
            WD_Steps('NYes', 50, 68) + 'NYes:69[' + WD_ReadOnLog(69, 69) + '],NNo:69[],NNo:69[],', 'R69;');
    end;

    [Test]
    procedure WD_DayHost_Trap_PartOfSixtyNine_ReadOnOfExactlyTwentyRowsToTheLastDay()
    begin
        Initialize();
        WD_PartWalk(69, 'NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN',
            WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 69) + '],' + WD_Steps('NYes', 50, 68) + 'NYes:69[' +
            WD_ReadOnLog(69, 69) + '],NNo:69[],NNo:69[],', 'R69;');
    end;

    [Test]
    procedure WD_DayList_OfFortyNine_NextOntoTheLastDayHeld()
    begin
        Initialize();
        WD_WalkAfterNext(49, 19, 'N', '49|' + WD_ReadOnLog(49, 49), 'NNo:49[],', 'R49;');
    end;

    [Test]
    procedure WD_DayHost_Trap_PartOfFortyNine_NextOntoTheLastDayHeld()
    begin
        Initialize();
        WD_PartWalk(49, 'NNNNNNNNNNNNNNNNNNNN', WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 49) + '],NNo:49[],', 'R49;');
    end;

    // Opens the list on day 30 of LastDayNo, calls Next NextCount times, then walks Steps (WD_Walk); then Close.
    local procedure WD_WalkAfterNext(LastDayNo: Integer; NextCount: Integer; Steps: Text; ExpectNext: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        Walker.SetDays(LastDayNo, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        for I := 1 to NextCount do
            List.Next();
        Observer.Observe('next', List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('walk', WD_Walk(List, Steps));
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('next', ExpectNext);
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // Each step of Steps (N: Next, P: Previous, F: First) as <move><answer>:<day>[<log>],
    local procedure WD_Walk(var List: TestPage "TP FL Wide Day List"; Steps: Text) Walk: Text
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Boolean;
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            case Steps[I] of
                'N':
                    Moved := List.Next();
                'P':
                    Moved := List.Previous();
                'F':
                    Moved := List.First();
            end;
            Walk += Format(Steps[I]) + Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
    end;

    // Runs the host with row A of two behind TestPage.Trap over days 1 to LastDayNo (opened on day 30) and walks its part step by
    // step (N: Next, P: Previous); then Close.
    local procedure WD_PartWalk(LastDayNo: Integer; Steps: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "TP FL Wide Day Host";
        Observer: Codeunit "Probe Observer";
        Walk: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Walker.SetDays(LastDayNo, 30);
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.SetRange(Code, 'A');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Host", HostRow);
        Log.Take();
        for I := 1 to StrLen(Steps) do begin
            if Steps[I] = 'N' then
                Moved := Host.Lines.Next()
            else
                Moved := Host.Lines.Previous();
            Walk += Format(Steps[I]) + Format(Moved) + ':' + Host.Lines."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        Host.Close();
        Observer.Observe('close', Log.Take());
        HostRow.Reset();
        HostRow.DeleteAll();
        Walker.SetDays(0, 0);
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // The read-on of the Next onto day LastHeld, the last row held over days 1 to LastDayNo: the row above it and that row again,
    // then OnNextRecord(1) and the read of each row for 20 rows, or up to the last day and the OnNextRecord(1) that answers 0 when
    // fewer than 20 rows are left.
    local procedure WD_ReadOnLog(LastHeld: Integer; LastDayNo: Integer): Text
    var
        Day: Integer;
        LastRead: Integer;
        Result: Text;
    begin
        Result := 'R' + Format(LastHeld - 1) + ';R' + Format(LastHeld) + ';';
        LastRead := LastHeld + 20;
        if LastDayNo < LastRead then
            LastRead := LastDayNo;
        for Day := LastHeld + 1 to LastRead do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        if LastDayNo < LastHeld + 20 then
            Result += 'N(1)=0:' + Format(LastDayNo) + ';';
        exit(Result);
    end;

    // Steps that each moved one day and read nothing, from day FromDay to day ToDay: <Move>:<day>[], (Move is NYes or PYes).
    local procedure WD_Steps(Move: Text; FromDay: Integer; ToDay: Integer): Text
    var
        Day: Integer;
        Result: Text;
    begin
        if FromDay <= ToDay then begin
            for Day := FromDay to ToDay do
                Result += Move + ':' + Format(Day) + '[],';
        end else
            for Day := FromDay downto ToDay do
                Result += Move + ':' + Format(Day) + '[],';
        exit(Result);
    end;

    // 21 Next from day 30 of 60: only the Next onto day 49, the last row held, reads (the read-on to day 60).
    local procedure WD_TwentyOneNextLog(): Text
    begin
        exit(WD_Steps('NYes', 31, 48) + 'NYes:49[' + WD_ReadOnLog(49, 60) + '],NYes:50[],NYes:51[],');
    end;

    // Opens the list on day StartDayNo of 60 (the open read as WD_OpenLog spells it) and calls First, then Close.
    local procedure WD_OpenOnDayThenFirst(StartDayNo: Integer; ExpectFirst: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
    begin
        Walker.SetDays(60, StartDayNo);
        Log.Take();
        List.OpenView();
        Observer.Observe('open', List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', WD_OpenLog(StartDayNo));
        Observer.Expect('first', ExpectFirst);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // Opens the list on day 30 of 60, moves the cursor Steps rows (Previous when negative, Next when positive), then calls First and
    // Close. ExpectMoves is what follows the answers of the moves: the day the cursor stands on and the log.
    local procedure WD_MoveThenFirst(Steps: Integer; ExpectMoves: Text; ExpectFirst: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
        Moves: Text;
        I: Integer;
    begin
        Walker.SetDays(60, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        for I := 1 to Abs(Steps) do
            if Steps < 0 then
                Moves += Format(List.Previous()) + ','
            else
                Moves += Format(List.Next()) + ',';
        Observer.Observe('moves', Moves + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('first', Format(List.First()) + '|' + List."Day No.".Value() + '|' + Log.Take());
        List.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('moves', WD_Answers(Abs(Steps)) + ExpectMoves);
        Observer.Expect('first', ExpectFirst);
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Opens the list on day 30 of LastDayNo and calls Next 21 times: per step the answer, the day and the log; then Close. Only the
    // Next onto day 49, the last row held, reads: the row above it and that row again, then OnNextRecord(1) and the read of each
    // row until it answers 0 or 20 new rows are read (WD_NextWalkLog). Close then reads the row the cursor stands on.
    local procedure WD_NextStepByStep(LastDayNo: Integer)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
        Walk: Text;
        I: Integer;
    begin
        Walker.SetDays(LastDayNo, 30);
        Log.Take();
        List.OpenView();
        Log.Take();
        for I := 1 to 21 do begin
            Moved := List.Next();
            Walk += Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('walk', WD_NextWalkLog(LastDayNo));
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // The walk of WD_NextStepByStep over days 1 to LastDayNo (60 or more), opened on day 30.
    local procedure WD_NextWalkLog(LastDayNo: Integer): Text
    var
        Day: Integer;
        LastRead: Integer;
        Result: Text;
    begin
        for Day := 31 to 48 do
            Result += 'Yes:' + Format(Day) + '[],';
        Result += 'Yes:49[R48;R49;';
        LastRead := 69;
        if LastDayNo < LastRead then
            LastRead := LastDayNo;
        for Day := 50 to LastRead do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        if LastRead = LastDayNo then
            Result += 'N(1)=0:' + Format(LastDayNo) + ';';
        exit(Result + '],Yes:50[],Yes:51[],');
    end;

    // The open read on day StartDayNo of 60 or more (WD_DayList_OpensOnDayThirty_StepsBackTwentyRows spells it out for day 30): 20 rows
    // forward, the first row again, then 20 rows back, with no OnNextRecord(-1) after the 20th.
    local procedure WD_OpenLog(StartDayNo: Integer): Text
    var
        Day: Integer;
        Result: Text;
    begin
        Result := Format(StartDayNo) + '|F(=><)=Y:' + Format(StartDayNo) + ';R' + Format(StartDayNo) + ';';
        for Day := StartDayNo + 1 to StartDayNo + 19 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'R' + Format(StartDayNo) + ';';
        for Day := StartDayNo - 1 downto StartDayNo - 20 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        exit(Result);
    end;

    // The answers of Count moves that each moved: 'Yes,' Count times.
    local procedure WD_Answers(Count: Integer): Text
    var
        I: Integer;
        Result: Text;
    begin
        for I := 1 to Count do
            Result += 'Yes,';
        exit(Result);
    end;

    [ModalPageHandler]
    procedure WD_DayHostNextHandler(var Host: TestPage "TP FL Wide Day Host")
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Boolean;
        I: Integer;
    begin
        Log.Take();
        WdPartSeen := '';
        for I := 1 to 21 do begin
            Moved := Host.Lines.Next();
            WdPartSeen += 'N' + Format(Moved) + ':' + Host.Lines."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Host.OK().Invoke();
    end;

    // ---- Writer WD, al-runner issue 10338: Previous on the top row held. Opened on day 30 of 60, the list holds days 10 to 49 and
    // days 1 to 9 above them are unread; 20 Previous step to day 10, reading nothing. The next Previous answers No and the cursor
    // stays on day 10, but the client steps up as First does from that row: OnNextRecord(-1) and the read of each row until it
    // answers 0 (after a read-on, when the page last read another row, it reads day 10 first). It then holds days 1 to 49:
    // Previous, Next and First over them read nothing, and Previous on day 1 answers No and reads nothing. Close then reads the row
    // the cursor stands on (days 9, 10 and 11 here). With the cursor on day 1 after this step-up, after Previous down to day 1, or
    // after First from the top row held, it reads nothing. (First from day 21, WD_DayList_OpensOnDayTwentyOne_First_NoRowAboveTheTopRowHeld,
    // also leaves the cursor on day 1, and Close then reads `R1;`.) With 1 row above the top row held (opened on day 22) the step-up
    // reads it; with none (day 21) it asks OnNextRecord(-1) once, and Close then reads nothing. After an open whose step back
    // reached day 1 (day 15), Previous on day 1 answers No and reads nothing, and so does Close; after 19 Next (a read-on to day 54)
    // and 33 Previous back to day 1, Previous there answers No and reads nothing, twice, but Close reads `R1;`. After the step-up
    // over no row (day 21) First stays on day 1, answers Yes and reads nothing, also after one more Previous, and Close reads
    // nothing. The list opened by OpenEdit, a descending view, the part of the host behind TestPage.Trap and by
    // Page.RunModal, and a list of a table's rows (codeunit 78862) read the same. First on the top row held after a read-on reads
    // day 10 first, as Previous does. A step of a walk is <move><answer>:<day>[<log>].

    [Test]
    procedure WD_DayList_TwentyPrevious_ThenPreviousFromTheTopRowHeld()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PPNP', WD_Answers(20) + '|10|',
            'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;');
    end;

    [Test]
    procedure WD_DayList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'P', WD_Answers(20) + '|10|', 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;');
    end;

    [Test]
    procedure WD_DayHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    begin
        Initialize();
        WD_PartWalk(60, WD_Repeat('P', 20) + 'P', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;');
    end;

    [Test]
    procedure WD_DayList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_ThenPreviousToDayOne()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PPPPPPPPPPP', WD_Answers(20) + '|10|',
            'PNo:10[' + WD_StepUpFromTopLog(10) + '],' + WD_Steps('PYes', 9, 1) + 'PNo:1[],', '');
    end;

    [Test]
    procedure WD_DayList_NineteenNext_ThirtyNinePrevious_ThenFirstFromTheTopRowHeld()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('N', 19) + WD_Repeat('P', 39), 'F', WD_Answers(58) + '|10|' + WD_ReadOnLog(49, 60),
            'FYes:1[R10;' + WD_StepUpFromTopLog(10) + '],', '');
    end;

    [Test]
    procedure WD_DayList_TwentyPrevious_ThenPreviousAndFirst()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PF', WD_Answers(20) + '|10|', 'PNo:10[' + WD_StepUpFromTopLog(10) + '],FYes:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyTwo_TwentyPrevious_ThenPrevious_OneRowAbove()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 22);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PP', WD_Answers(20) + '|2|', 'PNo:2[' + WD_StepUpFromTopLog(2) + '],PYes:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyOne_TwentyPrevious_ThenPrevious_NoRowAbove()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 21);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PP', WD_Answers(20) + '|1|', 'PNo:1[N(-1)=0:1;],PNo:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayFifteen_FourteenPrevious_ThenPrevious_StepBackReachedDayOne()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 15);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 14), 'PP', WD_Answers(14) + '|1|', 'PNo:1[],PNo:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyOne_TwentyPrevious_ThenPreviousAndFirst_NoRowAbove()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 21);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PF', WD_Answers(20) + '|1|', 'PNo:1[N(-1)=0:1;],FYes:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayTwentyOne_TwentyPrevious_ThenPreviousTwiceAndFirst_NoRowAbove()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 21);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PPF', WD_Answers(20) + '|1|', 'PNo:1[N(-1)=0:1;],PNo:1[],FYes:1[],', '');
    end;

    [Test]
    procedure WD_DayList_OpensOnDayFifteen_NineteenNext_ThirtyThreePrevious_ThenPreviousTwice()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 15);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('N', 19) + WD_Repeat('P', 33), 'PP', WD_Answers(52) + '|1|' + WD_ReadOnLog(34, 60),
            'PNo:1[],PNo:1[],', 'R1;');
    end;

    [Test]
    procedure WD_DayList_NineteenNext_ThirtyNinePrevious_ThenPreviousFromTheTopRowHeld()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        WD_MovesThenWalk(List, WD_Repeat('N', 19) + WD_Repeat('P', 39), 'PN', WD_Answers(58) + '|10|' + WD_ReadOnLog(49, 60),
            'PNo:10[R10;' + WD_StepUpFromTopLog(10) + '],NYes:11[],', 'R11;');
    end;

    [Test]
    procedure WD_DayList_OpenEdit_TwentyPrevious_ThenPreviousFromTheTopRowHeld()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List";
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenEdit();
        WD_MovesThenWalk(List, WD_Repeat('P', 20), 'PN', WD_Answers(20) + '|10|', 'PNo:10[' + WD_StepUpFromTopLog(10) + '],NYes:11[],', 'R11;');
    end;

    [Test]
    procedure WD_DayListDesc_TwentyPrevious_ThenPreviousFromTheTopRowHeld()
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day List Desc";
        Observer: Codeunit "Probe Observer";
        Moves: Text;
        Walk: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Initialize();
        Walker.SetDays(60, 30);
        List.OpenView();
        Log.Take();
        for I := 1 to 20 do
            Moves += Format(List.Previous()) + ',';
        Observer.Observe('moves', Moves + '|' + List."Day No.".Value() + '|' + Log.Take());
        for I := 1 to 2 do begin
            if I = 1 then
                Moved := List.Previous()
            else
                Moved := List.Next();
            Walk += Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('moves', WD_Answers(20) + '|10|');
        Observer.Expect('walk', 'No:10[' + WD_StepUpFromTopLog(10) + '],Yes:11[],');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld()
    begin
        Initialize();
        WD_PartWalk(60, WD_Repeat('P', 20) + 'PPNP',
            WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;');
    end;

    [Test]
    [HandlerFunctions('WD_DayHostPreviousHandler')]
    procedure WD_DayHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('after', WD_RunDayHostModal());
        Observer.Observe('walk', WdPartSeen);
        Observer.Expect('after', 'R9;');
        Observer.Expect('walk', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],');
        Observer.Verify();
    end;

    // Walks the part of the host 20 Previous, then Previous twice, Next and Previous: per step the answer, the day and the log.
    [ModalPageHandler]
    procedure WD_DayHostPreviousHandler(var Host: TestPage "TP FL Wide Day Host")
    var
        Log: Codeunit "LT PnF FL Log";
        Steps: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Log.Take();
        WdPartSeen := '';
        Steps := WD_Repeat('P', 20) + 'PPNP';
        for I := 1 to StrLen(Steps) do begin
            if Steps[I] = 'N' then
                Moved := Host.Lines.Next()
            else
                Moved := Host.Lines.Previous();
            WdPartSeen += Format(Steps[I]) + Format(Moved) + ':' + Host.Lines."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Host.OK().Invoke();
    end;

    // On a list the test opened (after Walker.SetDays), makes the moves of Moves (N: Next, P: Previous) and observes their answers,
    // the day and the log after them; then walks Steps (WD_Walk) and closes the list.
    local procedure WD_MovesThenWalk(var List: TestPage "TP FL Wide Day List"; Moves: Text; Steps: Text; ExpectMoves: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        Observer: Codeunit "Probe Observer";
        Answers: Text;
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(Moves) do
            if Moves[I] = 'N' then
                Answers += Format(List.Next()) + ','
            else
                Answers += Format(List.Previous()) + ',';
        Observer.Observe('moves', Answers + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('walk', WD_Walk(List, Steps));
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Expect('moves', ExpectMoves);
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // Move Count times: the text Move repeated.
    local procedure WD_Repeat(Move: Text; Count: Integer): Text
    var
        I: Integer;
        Result: Text;
    begin
        for I := 1 to Count do
            Result += Move;
        exit(Result);
    end;


    // Writer WD, al-runner issue 10469: the pages of the tests above with code that runs when they close. Each close trigger
    // adds a mark to the log: the list Q (OnQueryClosePage) and C (OnClosePage); the host HQ and HC; a page extension of a host
    // XC; the part PQ and PC. The close log shows where the read of
    // the cursor row falls among them, after 20 Previous and Previous on the top row held (day 10), also after Previous, Next and
    // Previous over the rows then held (day 9), and with no move. The Refill cells first set a host control bound to an enum
    // variable whose OnValidate refills the part (U(<code>), then DeleteAll and CurrPage.Update(false)), as a period type control
    // refills a period part. The ReadHost cells add a page extension's OnAfterGetRecord to the part (XR after each read of a
    // row) and a page extension's OnAfterValidate of the refill control and OnClosePage to the host. The Query and OnClose pages
    // declare one close trigger only. The close list cells after them close from each state Previous on the top row held leaves,
    // and close by OK on the list and by the end of a procedure that leaves the list open. Cancel in the modal handler of the
    // host raises an error: the host run by Page.RunModal has no Cancel. The BothCloseHost cells close a host with its own
    // OnQueryClosePage and OnClosePage over the part with its own: the part's triggers run first (`R10;PQ;HQ;PC;HC;`).
    // Not measured: an OnQueryClosePage that answers false, a page extension's OnQueryClosePage, a subscriber of the close
    // events, the list page 89326 run by Page.RunModal, and the close of a page left open at the end of a test method.

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListWalk(List, WD_Repeat('P', 21), WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousNextPrevious_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListWalk(List, WD_Repeat('P', 20) + 'PPNP',
            WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_NoMove_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListWalk(List, '', '', 'R30;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        Host: TestPage "TP FL Wide Day Close Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        WD_CloseHostWalk(Host);
        Host.Close();
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostHandler')]
    procedure WD_DayCloseHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostHandler')]
    procedure WD_DayCloseHost_RunModal_PartTwentyPrevious_ThenPreviousNextPrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 20) + 'PPNP', '');
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostHandler')]
    procedure WD_DayCloseHost_RunModal_PartNoMove_Ok()
    begin
        WD_SeedHostRows('', '');
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        WD_VerifyClose('', '', 'R30;HQ;HC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        Host: TestPage "TP FL Wide Day Ext Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_ExtHostWalk(Host);
        Host.Close();
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_PartTwentyPrevious_ThenPreviousNextPrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 20) + 'PPNP', '');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_PartNoMove_Ok()
    begin
        WD_SeedHostRows('', '');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose('', '', 'R30;XC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        Host: TestPage "TP FL Wide Day Close Part Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_HostRowA());
        WD_ClosePartHostWalk(Host);
        Host.Close();
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostHandler')]
    procedure WD_DayClosePartHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_Refill_ThenTwentyOnePrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), 'R');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose(WD_RefillLog('R', 'XV;'), WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_Refill_ThenFivePrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 5), 'R');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose(WD_RefillLog('R', 'XV;'), WD_Steps('PYes', 29, 25), 'R25;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostHandler')]
    procedure WD_DayCloseHost_RunModal_Refill_ThenTwentyOnePrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), 'R');
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        WD_VerifyClose(WD_RefillLog('R', ''), WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_Refill_NoMove_Ok()
    begin
        WD_SeedHostRows('', 'R');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose(WD_RefillLog('R', 'XV;'), '', 'R30;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostHandler')]
    procedure WD_DayExtHost_RunModal_Refill_ThenNextAndPrevious_Ok()
    begin
        WD_SeedHostRows('NP', 'R');
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_VerifyClose(WD_RefillLog('R', 'XV;'), 'NYes:31[],PYes:30[],', 'R30;XC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_Refill_ThenTwentyOnePrevious_Close()
    var
        Host: TestPage "TP FL Wide Day Ext Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), 'R');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_HostRowA());
        WD_ExtHostWalk(Host);
        Host.Close();
        WD_VerifyClose(WD_RefillLog('R', 'XV;'), WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_WithExtReads(WD_StepUpFromTopLog(10)) + '],', 'R10;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenTwentyOnePrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')),
            WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_WithExtReads(WD_StepUpFromTopLog(10)) + '],', 'R10;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenFivePrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 5), 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_Steps('PYes', 29, 25), 'R25;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_ThenTwentyOnePrevious_Close()
    var
        Host: TestPage "TP FL Wide Day Read Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), 'R');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_ReadHostWalk(Host);
        Host.Close();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')),
            WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_WithExtReads(WD_StepUpFromTopLog(10)) + '],', 'R10;XR;XC;');
    end;

    [Test]
    procedure WD_DayQueryList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        List: TestPage "TP FL Wide Day Query List";
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('walk', WD_QueryListWalk(List, WD_Repeat('P', 21)));
        List.Close();
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('walk', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],');
        Observer.Expect('close', 'R10;Q;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayOnCloseList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        List: TestPage "TP FL Wide Day OnClose List";
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('walk', WD_OnCloseListWalk(List, WD_Repeat('P', 21)));
        List.Close();
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('walk', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],');
        Observer.Expect('close', 'R10;C;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WD_DayQueryHostHandler')]
    procedure WD_DayQueryHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Query Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HQ;');
    end;

    [Test]
    [HandlerFunctions('WD_DayOnCloseHostHandler')]
    procedure WD_DayOnCloseHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day OnClose Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayQueryPartHostHandler')]
    procedure WD_DayQueryPartHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Query Part Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PQ;');
    end;

    [Test]
    [HandlerFunctions('WD_DayOnClosePartHostHandler')]
    procedure WD_DayOnClosePartHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day OnClosePartHost", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PC;');
    end;

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousToDayOne_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListMovesThenWalk(List, WD_Repeat('P', 20), 'PPPPPPPPPPP', WD_Answers(20) + '|10|',
            'PNo:10[' + WD_StepUpFromTopLog(10) + '],' + WD_Steps('PYes', 9, 1) + 'PNo:1[],', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpensOnDayTwentyOne_TwentyPrevious_ThenPrevious_NoRowAbove_Close()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        Walker.SetDays(60, 21);
        List.OpenView();
        WD_CloseListMovesThenWalk(List, WD_Repeat('P', 20), 'PP', WD_Answers(20) + '|1|', 'PNo:1[N(-1)=0:1;],PNo:1[],', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousAndFirst_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListMovesThenWalk(List, WD_Repeat('P', 20), 'PF', WD_Answers(20) + '|10|',
            'PNo:10[' + WD_StepUpFromTopLog(10) + '],FYes:1[],', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpensOnDayFifteen_NineteenNext_ThirtyThreePrevious_ThenPreviousTwice_Close()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        Walker.SetDays(60, 15);
        List.OpenView();
        WD_CloseListMovesThenWalk(List, WD_Repeat('N', 19) + WD_Repeat('P', 33), 'PP', WD_Answers(52) + '|1|' + WD_ReadOnLog(34, 60),
            'PNo:1[],PNo:1[],', 'R1;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_NineteenNext_ThirtyNinePrevious_ThenPreviousFromTheTopRowHeldAndNext_Close()
    var
        List: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        List.OpenView();
        WD_CloseListMovesThenWalk(List, WD_Repeat('N', 19) + WD_Repeat('P', 39), 'PN', WD_Answers(58) + '|10|' + WD_ReadOnLog(49, 60),
            'PNo:10[R10;' + WD_StepUpFromTopLog(10) + '],NYes:11[],', 'R11;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_OkInvoke()
    var
        List: TestPage "TP FL Wide Day Close List";
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        List.OpenView();
        Log.Take();
        Observer.Observe('walk', WD_CloseListSteps(List, WD_Repeat('P', 21)));
        List.OK().Invoke();
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('walk', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayCloseList_TwentyPrevious_ThenPreviousFromTheTopRowHeld_LeftOpen()
    var
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('walk', WD_CloseListLeftOpen(WD_Repeat('P', 21)));
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('walk', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    // The host run by Page.RunModal (not in lookup mode) has no Cancel: Cancel in the handler raises an error.
    [Test]
    [HandlerFunctions('WD_DayCloseHostHandler')]
    procedure WD_DayCloseHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_CancelNotFound()
    var
        Observer: Codeunit "Probe Observer";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        WdCancel := true;
        asserterror Page.RunModal(Page::"TP FL Wide Day Close Host", WD_HostRowA());
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The built-in action = Cancel is not found on the page.');
        Observer.Verify();
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;HQ;HC;');
    end;

    // The close list opened on day 30 of 60 in a procedure of its own, walked by Steps and left open: the page closes when the
    // procedure ends. Returns the walk; the close log stays in the log.
    local procedure WD_CloseListLeftOpen(Steps: Text): Text
    var
        List: TestPage "TP FL Wide Day Close List";
        Log: Codeunit "LT PnF FL Log";
    begin
        List.OpenView();
        Log.Take();
        exit(WD_CloseListSteps(List, Steps));
    end;

    // Each step of Steps on the close list (N: Next, P: Previous, F: First): the move, its answer, the day and its log.
    local procedure WD_CloseListSteps(var List: TestPage "TP FL Wide Day Close List"; Steps: Text) Walk: Text
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Boolean;
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            case Steps[I] of
                'N':
                    Moved := List.Next();
                'P':
                    Moved := List.Previous();
                'F':
                    Moved := List.First();
            end;
            Walk += Format(Steps[I]) + Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
    end;

    // Moves (N, P) on the close list, whose answers, day and log are one observation, then Steps one by one, then Close.
    local procedure WD_CloseListMovesThenWalk(var List: TestPage "TP FL Wide Day Close List"; Moves: Text; Steps: Text; ExpectMoves: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
        Answers: Text;
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(Moves) do
            if Moves[I] = 'N' then
                Answers += Format(List.Next()) + ','
            else
                Answers += Format(List.Previous()) + ',';
        Observer.Observe('moves', Answers + '|' + List."Day No.".Value() + '|' + Log.Take());
        Observer.Observe('walk', WD_CloseListSteps(List, Steps));
        List.Close();
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('moves', ExpectMoves);
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    local procedure WD_QueryListWalk(var List: TestPage "TP FL Wide Day Query List"; Steps: Text) Walk: Text
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do
            Walk += 'P' + Format(List.Previous()) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
    end;

    local procedure WD_OnCloseListWalk(var List: TestPage "TP FL Wide Day OnClose List"; Steps: Text) Walk: Text
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do
            Walk += 'P' + Format(List.Previous()) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostHandler')]
    procedure WD_DayClosePartHost_RunModal_PartTwentyPrevious_ThenPreviousNextPrevious_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 20) + 'PPNP', '');
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],PYes:9[],NYes:10[],PYes:9[],', 'R9;PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostHandler')]
    procedure WD_DayClosePartHost_RunModal_PartNoMove_Ok()
    begin
        WD_SeedHostRows('', '');
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_HostRowA());
        WD_VerifyClose('', '', 'R30;PQ;PC;');
    end;

    [Test]
    procedure WD_DayBothCloseHost_Trap_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Close()
    var
        Host: TestPage "TP FL Wide Day Both Close Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Both Close Host", WD_HostRowA());
        WD_BothCloseHostWalk(Host);
        Host.Close();
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PQ;HQ;PC;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayBothCloseHostHandler')]
    procedure WD_DayBothCloseHost_RunModal_PartTwentyPrevious_ThenPreviousFromTheTopRowHeld_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21), '');
        Page.RunModal(Page::"TP FL Wide Day Both Close Host", WD_HostRowA());
        WD_VerifyClose('', WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_StepUpFromTopLog(10) + '],', 'R10;PQ;HQ;PC;HC;');
    end;

    local procedure WD_BothCloseHostWalk(var Host: TestPage "TP FL Wide Day Both Close Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
    end;

    [ModalPageHandler]
    procedure WD_DayBothCloseHostHandler(var Host: TestPage "TP FL Wide Day Both Close Host")
    begin
        WD_BothCloseHostWalk(Host);
        Host.OK().Invoke();
    end;

    // Log with XR after each read of a row (an entry R<day>): what the part's page extension's OnAfterGetRecord adds.
    local procedure WD_WithExtReads(Log: Text): Text
    var
        Entries: List of [Text];
        Entry: Text;
        Result: Text;
    begin
        Entries := Log.Split(';');
        foreach Entry in Entries do
            if Entry <> '' then begin
                Result += Entry + ';';
                if (StrLen(Entry) > 1) and (Entry[1] = 'R') and (Entry[2] >= '0') and (Entry[2] <= '9') then
                    Result += 'XR;';
            end;
        exit(Result);
    end;

    // On the close list opened on day 30 of 60, walks Steps (N: Next, P: Previous), then closes it.
    local procedure WD_CloseListWalk(var List: TestPage "TP FL Wide Day Close List"; Steps: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
        Walk: Text;
        Moved: Boolean;
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(Steps) do begin
            if Steps[I] = 'N' then
                Moved := List.Next()
            else
                Moved := List.Previous();
            Walk += Format(Steps[I]) + Format(Moved) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        end;
        Observer.Observe('walk', Walk);
        List.Close();
        Observer.Observe('close', Log.Take());
        WD_ResetDays();
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // The first line of the host tests: rows A and B of the host table, days 1 to 60 opened on day 30, the steps of the walk
    // (N: Next, P: Previous) and the refill code the walk sets first ('' sets none).
    local procedure WD_SeedHostRows(Steps: Text; RefillCode: Code[10])
    var
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        WdPartSeen := '';
        WdRefillSeen := '';
        WdCloseSteps := Steps;
        WdRefillCode := RefillCode;
        WdCancel := false;
        WdHostNext := false;
        WdLastDayAtSet := 0;
        WdNoRowsAtSet := false;
        WdLastDayAtHostNext := 0;
        WdNoRowsAtHostNext := false;
        WdEffect := 0;
        WdStoredSeen := '';
    end;

    // The day the part shows after the refill, then the log of the SetValue: the host control's OnValidate refills the part from
    // the day its last read left (day 10), AfterValidate is the log of a page extension's OnAfterValidate of that control, then
    // the part reads its row, finds from it (=>), reads on to day 49, reads day 30 again and steps back to day 10.
    local procedure WD_RefillLog(RefillCode: Text; AfterValidate: Text): Text
    var
        Day: Integer;
        Result: Text;
    begin
        Result := '30|U(' + RefillCode + '):10;' + AfterValidate + 'R30;F(=>)=Y:30;R30;';
        for Day := 31 to 49 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'R30;';
        for Day := 29 downto 10 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        exit(Result);
    end;

    local procedure WD_HostRowA() HostRow: Record "LT SF Day Host"
    begin
        HostRow.SetRange(Code, 'A');
    end;

    local procedure WD_ResetDays()
    var
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        Walker.SetDays(0, 0);
    end;

    // What the refill (WdRefillSeen: the day, then the log) and the walk of the part (WdPartSeen) saw, and the log of the close.
    local procedure WD_VerifyClose(ExpectRefill: Text; ExpectWalk: Text; ExpectClose: Text)
    var
        Log: Codeunit "LT PnF FL Log";
        HostRow: Record "LT SF Day Host";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('refill', CopyStr(WdRefillSeen, 1, 400));
        Observer.Observe('refill2', CopyStr(WdRefillSeen, 401, 400));
        Observer.Observe('refill3', CopyStr(WdRefillSeen, 801));
        Observer.Observe('walk', WdPartSeen);
        Observer.Observe('close', Log.Take());
        HostRow.Reset();
        HostRow.DeleteAll();
        WD_ResetDays();
        Observer.Expect('refill', CopyStr(ExpectRefill, 1, 400));
        Observer.Expect('refill2', CopyStr(ExpectRefill, 401, 400));
        Observer.Expect('refill3', CopyStr(ExpectRefill, 801));
        Observer.Expect('walk', ExpectWalk);
        Observer.Expect('close', ExpectClose);
        Observer.Verify();
    end;

    // One step of a part walk: the move, its answer, the day it stands on and the log of the step.
    local procedure WD_PartStep(Move: Text; Moved: Boolean; DayNo: Text)
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        WdPartSeen += Move + Format(Moved) + ':' + DayNo + '[' + Log.Take() + '],';
    end;

    local procedure WD_CloseHostWalk(var Host: TestPage "TP FL Wide Day Close Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        if WdRefillCode <> '' then begin
            Host.RefillCode.SetValue(WdRefillCode);
            WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        end;
        for I := 1 to StrLen(WdCloseSteps) do
            if WdCloseSteps[I] = 'N' then
                WD_PartStep('N', Host.Lines.Next(), Host.Lines."Day No.".Value())
            else
                WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
    end;

    local procedure WD_ExtHostWalk(var Host: TestPage "TP FL Wide Day Ext Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        if WdRefillCode <> '' then begin
            Host.RefillCode.SetValue(WdRefillCode);
            WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        end;
        for I := 1 to StrLen(WdCloseSteps) do
            if WdCloseSteps[I] = 'N' then
                WD_PartStep('N', Host.Lines.Next(), Host.Lines."Day No.".Value())
            else
                WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
    end;

    // WdLastDayAtSet (when not 0): the last day the walker serves from the SetValue on. WdHostNext: after the part's steps, the
    // host's own Next (H), whose OnAfterGetRecord asks the part's Update again; WdLastDayAtHostNext (when not 0) and
    // WdNoRowsAtHostNext: the last day the walker serves, or no row at all, from that Next on.
    local procedure WD_ReadHostWalk(var Host: TestPage "TP FL Wide Day Read Host")
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        I: Integer;
    begin
        Log.Take();
        if WdRefillCode <> '' then begin
            if WdLastDayAtSet <> 0 then
                Walker.SetDays(WdLastDayAtSet, 30);
            if WdNoRowsAtSet then
                Walker.SetNoRows(true);
            Host.RefillCode.SetValue(WdRefillCode);
            WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        end;
        for I := 1 to StrLen(WdCloseSteps) do
            if WdCloseSteps[I] = 'N' then
                WD_PartStep('N', Host.Lines.Next(), Host.Lines."Day No.".Value())
            else
                WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
        if WdHostNext then begin
            if WdLastDayAtHostNext <> 0 then
                Walker.SetDays(WdLastDayAtHostNext, 30);
            if WdNoRowsAtHostNext then
                Walker.SetNoRows(true);
            WD_PartStep('H', Host.Next(), Host.Lines."Day No.".Value());
        end;
    end;

    local procedure WD_ClosePartHostWalk(var Host: TestPage "TP FL Wide Day Close Part Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            if WdCloseSteps[I] = 'N' then
                WD_PartStep('N', Host.Lines.Next(), Host.Lines."Day No.".Value())
            else
                WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
    end;

    [ModalPageHandler]
    procedure WD_DayCloseHostHandler(var Host: TestPage "TP FL Wide Day Close Host")
    begin
        WD_CloseHostWalk(Host);
        if WdCancel then
            Host.Cancel().Invoke()
        else
            Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayExtHostHandler(var Host: TestPage "TP FL Wide Day Ext Host")
    begin
        WD_ExtHostWalk(Host);
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayClosePartHostHandler(var Host: TestPage "TP FL Wide Day Close Part Host")
    begin
        WD_ClosePartHostWalk(Host);
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayReadHostHandler(var Host: TestPage "TP FL Wide Day Read Host")
    begin
        WD_ReadHostWalk(Host);
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayQueryHostHandler(var Host: TestPage "TP FL Wide Day Query Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayOnCloseHostHandler(var Host: TestPage "TP FL Wide Day OnClose Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayQueryPartHostHandler(var Host: TestPage "TP FL Wide Day Query Part Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayOnClosePartHostHandler(var Host: TestPage "TP FL Wide Day OnClosePartHost")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        for I := 1 to StrLen(WdCloseSteps) do
            WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
        Host.OK().Invoke();
    end;

    // Writer WD, al-runner issue 10515: the ReadHost Refill cells again, with the moves the cells above do not make after the
    // refill: none, Next, Next and Previous, and Next after the Previous walk (a period walk steps back past its target, then
    // forward to it), by Page.RunModal, TestPage.Trap with Page.Run and OpenEdit. XR after each read of the part.

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_NoMove_Ok()
    begin
        WD_SeedHostRows('', 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), '', 'R30;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenNext_Ok()
    begin
        WD_SeedHostRows('N', 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), 'NYes:31[],', 'R31;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenNextAndPrevious_Ok()
    begin
        WD_SeedHostRows('NP', 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), 'NYes:31[],PYes:30[],', 'R30;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenFivePrevious_ThenNext_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 5) + 'N', 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_Steps('PYes', 29, 25) + 'NYes:26[],', 'R26;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenTwentyOnePrevious_ThenThreeNext_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_NoMove_Close()
    begin
        WD_SeedHostRows('', 'R');
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), '', 'R30;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_ThenNext_Close()
    begin
        WD_SeedHostRows('N', 'R');
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), 'NYes:31[],', 'R31;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_ThenFivePrevious_ThenNext_Close()
    begin
        WD_SeedHostRows(WD_Repeat('P', 5) + 'N', 'R');
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_Steps('PYes', 29, 25) + 'NYes:26[],', 'R26;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_ThenTwentyOnePrevious_ThenThreeNext_Close()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_NoMove_Close()
    begin
        WD_SeedHostRows('', 'R');
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), '', 'R30;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_ThenTwentyOnePrevious_ThenThreeNext_Close()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
    end;

    // 20 Previous from day 30 to day 10, the top row held, Previous there (the step-up to day 1, XR after each read), then three
    // Next over the rows held.
    local procedure WD_ReadHostPreviousWalkThenNext(): Text
    begin
        exit(WD_Steps('PYes', 29, 10) + 'PNo:10[' + WD_WithExtReads(WD_StepUpFromTopLog(10)) + '],' + WD_Steps('NYes', 11, 13));
    end;

    local procedure WD_TrapReadHostWalk()
    var
        Host: TestPage "TP FL Wide Day Read Host";
    begin
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_ReadHostWalk(Host);
        Host.Close();
    end;

    local procedure WD_OpenEditReadHostWalk()
    var
        Host: TestPage "TP FL Wide Day Read Host";
    begin
        Host.OpenEdit();
        WD_ReadHostWalk(Host);
        Host.Close();
    end;

    // Writer WD, al-runner issue 10515: the FieldHost cells refill a copy of the part whose page extension also adds a field
    // control (a Decimal page variable its OnAfterGetRecord fills from a codeunit), as a load page's lines part with an added
    // column. The ReadsTheExtField cell reads that control after each move and before the close.

    [Test]
    [HandlerFunctions('WD_DayFieldHostHandler')]
    procedure WD_DayFieldHost_RunModal_Refill_NoMove_Ok()
    begin
        WD_SeedHostRows('', 'R');
        Page.RunModal(Page::"TP FL Wide Day Field Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), '', 'R30;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayFieldHostHandler')]
    procedure WD_DayFieldHost_RunModal_Refill_ThenTwentyOnePrevious_ThenThreeNext_Ok()
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        Page.RunModal(Page::"TP FL Wide Day Field Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayFieldHostHandler')]
    procedure WD_DayFieldHost_RunModal_Refill_ThenTwentyOnePrevious_ThenThreeNext_ReadsTheExtField_Ok()
    var
        Observer: Codeunit "Probe Observer";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        WdReadExtField := true;
        Page.RunModal(Page::"TP FL Wide Day Field Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
        Observer.Observe('extfield', WdExtFieldSeen);
        Observer.Expect('extfield', WD_ExtFieldWalk());
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayFieldHost_Trap_Refill_ThenTwentyOnePrevious_ThenThreeNext_Close()
    var
        Host: TestPage "TP FL Wide Day Field Host";
    begin
        WD_SeedHostRows(WD_Repeat('P', 21) + 'NNN', 'R');
        Host.Trap();
        Page.Run(Page::"TP FL Wide Day Field Host", WD_HostRowA());
        WD_FieldHostWalk(Host);
        Host.Close();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_ReadHostPreviousWalkThenNext(), 'R13;XR;XC;');
    end;

    // The added control after the refill (day 30), after 20 Previous (days 29 to 10), Previous on the top row held (day 10)
    // and three Next (days 11 to 13): the value OnAfterGetRecord of the extension gave the row the cursor stands on, as the
    // control shows a Decimal (two decimals).
    local procedure WD_ExtFieldWalk() Result: Text
    var
        Day: Integer;
    begin
        Result := '30.00,';
        for Day := 29 downto 10 do
            Result += Format(Day) + '.00,';
        Result += '10.00,';
        for Day := 11 to 13 do
            Result += Format(Day) + '.00,';
    end;

    local procedure WD_FieldHostWalk(var Host: TestPage "TP FL Wide Day Field Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        Log.Take();
        WdExtFieldSeen := '';
        if WdRefillCode <> '' then begin
            Host.RefillCode.SetValue(WdRefillCode);
            WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
            if WdReadExtField then
                WdExtFieldSeen += Host.Lines.ExtDay.Value() + ',';
        end;
        for I := 1 to StrLen(WdCloseSteps) do begin
            if WdCloseSteps[I] = 'N' then
                WD_PartStep('N', Host.Lines.Next(), Host.Lines."Day No.".Value())
            else
                WD_PartStep('P', Host.Lines.Previous(), Host.Lines."Day No.".Value());
            if WdReadExtField then
                WdExtFieldSeen += Host.Lines.ExtDay.Value() + ',';
        end;
        WdReadExtField := false;
    end;

    [ModalPageHandler]
    procedure WD_DayFieldHostHandler(var Host: TestPage "TP FL Wide Day Field Host")
    begin
        WD_FieldHostWalk(Host);
        Host.OK().Invoke();
    end;

    // Writer WD, al-runner issue 10515, review round 1 of al-runner PR 10521: after the refill of the part with page extension
    // 89335, the host's own Next onto row B (its OnAfterGetRecord asks the part's Update(false) again), and a refill whose
    // OnFindRecord('=>') finds nothing (the walker serves days 1 to 29 from the SetValue on, the part on day 30). The host
    // shows rows A and B, opened on A.

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenHostNext_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowAOfTwo());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextLog(), 'R30;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_ThenHostNext_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextLog(), 'R30;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_FindForwardFindsNothing_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdLastDayAtSet := 29;
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_WithExtReads(WD_FindBackRefillLog()), '', 'R29;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_FindForwardFindsNothing_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdLastDayAtSet := 29;
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_FindBackRefillLog()), '', 'R29;XR;XC;');
    end;

    // Row A of the host without a filter: the host shows rows A and B.
    local procedure WD_HostRowAOfTwo() HostRow: Record "LT SF Day Host"
    begin
        HostRow.Get('A');
    end;

    // The host's Next onto row B: its OnAfterGetRecord refills the part from the day its last read left (day 10), and the part
    // reads again as after the SetValue.
    local procedure WD_HostNextLog(): Text
    begin
        exit('HYes:30[' + WD_WithExtReads(CopyStr(WD_RefillLog('B', ''), 4)) + '],');
    end;

    // The refill when OnFindRecord('=>') finds nothing: OnFindRecord('=><') finds day 29, the last day, OnNextRecord(1) finds
    // no row after it, and the part reads back from it to day 9.
    local procedure WD_FindBackRefillLog() Result: Text
    var
        Day: Integer;
    begin
        Result := '29|U(R):10;XV;R30;F(=>)=N:30;F(=><)=Y:29;R29;N(1)=0:29;';
        for Day := 28 downto 9 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
    end;

    // Writer WD, al-runner issue 10515, review round 2 of al-runner PR 10521: the failed forward find on the Trap route; a refill
    // whose OnFindRecord('=>') and OnFindRecord('=><') both find nothing (the walker finds no row from the SetValue on), by each
    // route; the part of page extension 89358, whose OnAfterGetRecord changes the shared Rec's Day No. or inserts a stored row,
    // then logs XE; and the host's own Next after the refill when '=>' finds nothing and when no find finds a row (the walker
    // serves days 1 to 29, or no row, from that Next on). The values of these cells are measured by the corpus CI of the pull
    // request, not on the local tier of the file's header.

    [Test]
    procedure WD_DayReadHost_Trap_Refill_FindForwardFindsNothing_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdLastDayAtSet := 29;
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_FindBackRefillLog()), '', 'R29;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_NoFindFinds_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdNoRowsAtSet := true;
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowA());
        WD_VerifyClose(WD_NoRowRefillLog(), '', 'XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_NoFindFinds_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdNoRowsAtSet := true;
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_NoRowRefillLog(), '', 'XC;');
    end;

    [Test]
    procedure WD_DayReadHost_Trap_Refill_NoFindFinds_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdNoRowsAtSet := true;
        WD_TrapReadHostWalk();
        WD_VerifyClose(WD_NoRowRefillLog(), '', 'XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayEffectHostHandler')]
    procedure WD_DayEffectHost_RunModal_Refill_RecChange_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdEffect := 1;
        Page.RunModal(Page::"TP FL Wide Day Effect Host", WD_HostRowA());
        WD_VerifyEffect('1' + WD_WithEffectReads(WD_RefillLog('R', '')), '0', 'R30;XE;', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_Refill_RecChange_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdEffect := 1;
        WD_OpenEditEffectHostWalk();
        WD_VerifyEffect('1' + WD_WithEffectReads(WD_RefillLog('R', '')), '0', 'R30;XE;', '0');
    end;

    [Test]
    [HandlerFunctions('WD_DayEffectHostHandler')]
    procedure WD_DayEffectHost_RunModal_Refill_StoredWrite_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdEffect := 2;
        Page.RunModal(Page::"TP FL Wide Day Effect Host", WD_HostRowA());
        WD_VerifyEffect(WD_WithEffectReads(WD_RefillLog('R', '')), '42', 'R30;XE;', '43');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_Refill_StoredWrite_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdEffect := 2;
        WD_OpenEditEffectHostWalk();
        WD_VerifyEffect(WD_WithEffectReads(WD_RefillLog('R', '')), '42', 'R30;XE;', '43');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenHostNext_FindForwardFindsNothing_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        WdLastDayAtHostNext := 29;
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowAOfTwo());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextFindBackLog(), 'R29;XR;XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_ThenHostNext_FindForwardFindsNothing_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        WdLastDayAtHostNext := 29;
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextFindBackLog(), 'R29;XR;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayReadHostHandler')]
    procedure WD_DayReadHost_RunModal_Refill_ThenHostNext_NoFindFinds_Ok()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        WdNoRowsAtHostNext := true;
        Page.RunModal(Page::"TP FL Wide Day Read Host", WD_HostRowAOfTwo());
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextNoRowLog(), 'XC;');
    end;

    [Test]
    procedure WD_DayReadHost_OpenEdit_Refill_ThenHostNext_NoFindFinds_Close()
    begin
        WD_SeedHostRows('', 'R');
        WdHostNext := true;
        WdNoRowsAtHostNext := true;
        WD_OpenEditReadHostWalk();
        WD_VerifyClose(WD_WithExtReads(WD_RefillLog('R', 'XV;')), WD_HostNextNoRowLog(), 'XC;');
    end;

    // The refill when every find finds nothing: the part reads the row it stands on and shows no row.
    local procedure WD_NoRowRefillLog(): Text
    begin
        exit('|U(R):10;XV;R30;XR;F(=>)=N:30;F(=><)=N:30;');
    end;

    // The host's Next onto row B when OnFindRecord('=>') finds nothing: the part reads from day 29 as after such a SetValue.
    local procedure WD_HostNextFindBackLog(): Text
    begin
        exit('HYes:29[' + WD_WithExtReads(CopyStr(WD_FindBackRefillLog(), 4).Replace('U(R):10;XV;', 'U(B):10;')) + '],');
    end;

    // The host's Next onto row B when every find finds nothing: the part shows no row.
    local procedure WD_HostNextNoRowLog(): Text
    begin
        exit('HYes:[U(B):10;R30;XR;F(=>)=N:30;F(=><)=N:30;],');
    end;

    // A log with the effect part's extension (XE) after each read of a row.
    local procedure WD_WithEffectReads(Log: Text): Text
    begin
        exit(WD_WithExtReads(Log).Replace('XR;', 'XE;'));
    end;

    // On the effect host opened on row A: the effect from the SetValue on, then the SetValue; the day the part shows, the log
    // and the number of stored rows after it.
    local procedure WD_EffectHostWalk(var Host: TestPage "TP FL Wide Day Effect Host")
    var
        Row: Record "LT PnF FL Row";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        Log.Take();
        Walker.SetEffect(WdEffect);
        Host.RefillCode.SetValue(WdRefillCode);
        WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        WdStoredSeen := Format(Row.Count());
    end;

    [ModalPageHandler]
    procedure WD_DayEffectHostHandler(var Host: TestPage "TP FL Wide Day Effect Host")
    begin
        WD_EffectHostWalk(Host);
        Host.OK().Invoke();
    end;

    local procedure WD_OpenEditEffectHostWalk()
    var
        Host: TestPage "TP FL Wide Day Effect Host";
    begin
        Host.OpenEdit();
        WD_EffectHostWalk(Host);
        Host.Close();
    end;

    // The refill (day and log), the stored rows after the SetValue, the log of the close and the stored rows after it.
    local procedure WD_VerifyEffect(ExpectRefill: Text; ExpectStored: Text; ExpectClose: Text; ExpectStoredAfterClose: Text)
    var
        Row: Record "LT PnF FL Row";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('stored', WdStoredSeen);
        Observer.Observe('storedAfterClose', Format(Row.Count()));
        Row.DeleteAll();
        Observer.Expect('stored', ExpectStored);
        Observer.Expect('storedAfterClose', ExpectStoredAfterClose);
        WD_VerifyClose(ExpectRefill, '', ExpectClose);
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 3, false);
        WD_VerifyEffectOnce(
            'error=The TestPage is not open.|U(R):10;R30;',
            'WD effect error on day 30', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 3, false);
        WD_VerifyEffectOnce(
            'error=The TestPage is not open.|U(R):10;R30;',
            'WD effect error on day 30', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 3, false);
        WD_VerifyEffectOnce(
            'error=The TestPage is not open.|U(R):10;R30;',
            'WD effect error on day 30', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 3, true);
        WdExpectAfterClose := 'The TestPage is not open.';
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;', 'One or more errors occurred while closing the page.\\WD effect error on day 30', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 3, true);
        WdExpectAfterClose := 'The TestPage is not open.';
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;', 'One or more errors occurred while closing the page.\\WD effect error on day 30', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 3, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;', 'One or more errors occurred while closing the page.\\WD effect error on day 30', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_CommitOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 4, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '1', 'R30;XE;', '', '1');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_CommitOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 4, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '1', 'R30;XE;', '', '1');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CommitOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 4, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '1', 'R30;XE;', '', '1');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_CommitOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 4, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '1');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_CommitOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 4, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '1');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CommitOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 4, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '1');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_UpdateOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 5, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_UpdateOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 5, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_UpdateOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 5, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_UpdateOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 5, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_UpdateOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 5, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_UpdateOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 5, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_CaughtErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 6, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XT;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_CaughtErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 6, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XT;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CaughtErrorOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 6, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XT;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_CaughtErrorOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 6, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XT;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_CaughtErrorOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 6, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XT;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CaughtErrorOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 6, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XT;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_OpenEdit_MessageOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 7, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('M(WD effect message on day 30);'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_Trap_MessageOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 7, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('M(WD effect message on day 30);'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler,WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_RunModal_MessageOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 7, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('M(WD effect message on day 30);'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_OpenEdit_MessageOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 7, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;M(WD effect message on day 30);XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_Trap_MessageOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 7, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;M(WD effect message on day 30);XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler,WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_RunModal_MessageOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 7, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;M(WD effect message on day 30);XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 8, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XP;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 8, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XP;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ReportOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 8, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XP;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 8, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XP;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 8, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XP;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ReportOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 8, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XP;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_EditableReadOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 9, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XG0;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_EditableReadOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 9, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XG0;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_EditableReadOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 9, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XG0;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_EditableReadOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 9, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XG0;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_EditableReadOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 9, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XG0;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_EditableReadOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 9, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XG0;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_RdlcReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 10, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPR;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_RdlcReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 10, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPR;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_RdlcReportOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 10, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPR;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_RdlcReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 10, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPR;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_RdlcReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 10, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPR;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_RdlcReportOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 10, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPR;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_WordReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(1, 11, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPW;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_WordReportOnce_AtRefill_Close()
    begin
        WD_EffectOnce(2, 11, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPW;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_WordReportOnce_AtRefill_Ok()
    begin
        WD_EffectOnce(3, 11, false);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog('XPW;'),
            '', '0', 'R30;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_WordReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(1, 11, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPW;XE;', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_WordReportOnce_AtClose_Close()
    begin
        WD_EffectOnce(2, 11, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPW;XE;', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_WordReportOnce_AtClose_Ok()
    begin
        WD_EffectOnce(3, 11, true);
        WD_VerifyEffectOnce(
            WD_EffectRefillLog(''),
            '', '0', 'R30;XPW;XE;', '', '0');
    end;

    // Review round 5 of al-runner PR 10521, HIGH 1: the error effect (3) at the close read when the host is closed otherwise than by
    // Close (OpenEdit, Trap) or OK (Page.RunModal): by OK, Cancel or the host's action that calls CurrPage.Close(), or, in the modal
    // handler, by Close, Cancel or a return that leaves the host open. HIGH 2: an error at a later read of the refill (the walker's
    // SetErrorAt: page extension 89358's OnAfterGetRecord on the row OnFindRecord('=>') found (read 2), on a middle (11) and the last (21)
    // forward row, on the first (23) and the last (42) row read back, or the part's own OnFindRecord, OnNextRecord or OnAfterGetRecord
    // at their first call). HIGH 3: a TestField (12), a Get (13) or a FieldError (14) that fails at the refill or at the close read,
    // and the error effect at the host's own Next by OpenEdit and Page.RunModal.

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtClose_ByOK()
    begin
        WD_EffectOnceBy(1, 3, true, false, 'OK', '', 0);
        WD_VerifyErrorAtClose(1, 'WD effect error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(1, 3, true, false, 'Cancel', '', 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\WD effect error on day 30';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtClose_ByCloseAction()
    begin
        WD_EffectOnceBy(1, 3, true, false, 'CloseAction', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD effect error on day 30', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorOnce_AtClose_ByOK()
    begin
        WD_EffectOnceBy(2, 3, true, false, 'OK', '', 0);
        WD_VerifyErrorAtClose(2, 'WD effect error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(2, 3, true, false, 'Cancel', '', 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\WD effect error on day 30';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorOnce_AtClose_ByCloseAction()
    begin
        WD_EffectOnceBy(2, 3, true, false, 'CloseAction', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD effect error on day 30', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_ByClose()
    begin
        WD_EffectOnceBy(3, 3, true, false, 'Close', '', 0);
        WD_VerifyErrorAtClose(3, 'WD effect error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 3, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceBy(3, 3, true, false, 'Return', '', 0);
        WD_VerifyErrorAtClose(3, 'WD effect error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_ByCloseAction()
    begin
        WD_EffectOnceBy(3, 3, true, false, 'CloseAction', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD effect error on day 30', '0');
    end;

    // Review round 5b: an error in the part's own OnAfterGetRecord at the close read.
    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 15, true, false, '', 'R', 1);
        WD_VerifyErrorAtCloseLog(1, '', 'WD R error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 15, true, false, '', 'R', 1);
        WD_VerifyErrorAtCloseLog(2, '', 'WD R error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartRead_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 15, true, false, '', 'R', 1);
        WD_VerifyErrorAtCloseLog(3, '', 'WD R error on day 30');
    end;

    // Review round 5b: Cancel in the modal handler raises its own error; the close read after it, with no effect, a message and each
    // kind of AL error.
    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_NoEffect_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 0, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler,WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_RunModal_MessageOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 7, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;M(WD effect message on day 30);XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 12, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 13, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 14, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartRead_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 15, true, false, 'Cancel', 'R', 1);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    // Review round 5b: the modal handler raises an error of its own after the refill.
    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_NoEffect_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 0, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 3, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'X', 2);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'WD X error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'X', 11);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'WD X error on day 39');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'X', 21);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'WD X error on day 49');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'X', 23);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'WD X error on day 29');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'X', 42);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'WD X error on day 10');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'F', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'WD F error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'N', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'WD N error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 15, false, false, '', 'R', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'WD R error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'X', 2);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'WD X error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'X', 11);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'WD X error on day 39');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'X', 21);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'WD X error on day 49');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'X', 23);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'WD X error on day 29');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'X', 42);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'WD X error on day 10');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'F', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'WD F error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'N', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'WD N error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_ErrorAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 15, false, false, '', 'R', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'WD R error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtFoundRow_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'X', 2);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'WD X error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtMiddleRow_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'X', 11);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'WD X error on day 39');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtLastForwardRow_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'X', 21);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'WD X error on day 49');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtFirstBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'X', 23);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'WD X error on day 29');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtLastBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'X', 42);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'WD X error on day 10');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartFind_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'F', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'WD F error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartNext_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'N', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'WD N error on day 30');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartRead_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 15, false, false, '', 'R', 1);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'WD R error on day 30');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 12, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 12, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 13, false, false, '', '', 0);
        WD_VerifyEffectOnce('|U(R):10;R30;', ': The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''', '0', '', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 13, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(1, 14, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 14, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 12, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 12, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 13, false, false, '', '', 0);
        WD_VerifyEffectOnce('|U(R):10;R30;', ': The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''', '0', '', '', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 13, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorOnce_AtRefill_Close()
    begin
        WD_EffectOnceBy(2, 14, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 14, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 12, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 12, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 13, false, false, '', '', 0);
        WD_VerifyEffectOnce('|U(R):10;R30;', ': The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''', '0', '', '', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 13, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtRefill_Ok()
    begin
        WD_EffectOnceBy(3, 14, false, false, '', '', 0);
        WD_VerifyErrorAtRefill('U(R):10;R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 14, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_ErrorOnce_AtHostNext_Close()
    begin
        WD_EffectOnceBy(1, 3, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'WD effect error on day 30', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorOnce_AtHostNext_Ok()
    begin
        WD_EffectOnceBy(3, 3, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'WD effect error on day 30', '0', '', 'The TestPage is not open.', '0');
    end;

    // Review round 6 of al-runner PR 10521: a TestField and a FieldError at each position the Error cells of round 5 measure, a row
    // not found by FindFirst, Modify, Delete and a relation check at the close read, and the effects of the extension at the close
    // read after Cancel in the modal handler and after its own error.

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 2, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 11, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 21, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 23, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'F', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'N', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 2, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 11, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 21, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 23, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'F', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'N', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtFoundRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 2, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtMiddleRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 11, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtLastForwardRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 21, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtFirstBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 23, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartFind_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'F', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartNext_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'N', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldOnce_AtHostNext_Close()
    begin
        WD_EffectOnceBy(1, 12, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtHostNext_Ok()
    begin
        WD_EffectOnceBy(3, 12, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 2, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 11, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 21, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 23, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'F', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'N', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtFoundRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 2, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtMiddleRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 11, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtLastForwardRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 21, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtFirstBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 23, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtPartFind_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'F', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtPartNext_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'N', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtFoundRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 2, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 2), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtMiddleRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 11, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 11), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtLastForwardRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 21, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 21), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtFirstBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 23, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 23), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartFind_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'F', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('F', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartNext_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'N', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('N', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorOnce_AtHostNext_Close()
    begin
        WD_EffectOnceBy(1, 14, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'Name is wrong in LT PnF FL Row Id=''7''.', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtHostNext_Ok()
    begin
        WD_EffectOnceBy(3, 14, false, true, '', '', 0);
        WdExpectWalk := 'error=The TestPage is not open.|U(B):10;R30;';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), 'Name is wrong in LT PnF FL Row Id=''7''.', '0', '', 'The TestPage is not open.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindFirstOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 16, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindFirstOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 16, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindFirstOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 16, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindFirstOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 16, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedModifyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 17, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedModifyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 17, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedModifyOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 17, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedModifyOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 17, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedDeleteOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 18, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedDeleteOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 18, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedDeleteOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 18, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedDeleteOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 18, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 19, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 19, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRelationOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 19, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRelationOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 19, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedRenameOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 20, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedRenameOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 20, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRenameOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 20, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRenameOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 20, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetBySystemIdOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 21, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The LT PnF FL Row does not exist. Identification fields and values: {x}');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetBySystemIdOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 21, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The LT PnF FL Row does not exist. Identification fields and values: {x}');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetBySystemIdOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 21, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The LT PnF FL Row does not exist. Identification fields and values: {x}');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetBySystemIdOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 21, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedChangeCompanyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 22, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The company "NoSuchCompany" does not exist.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedChangeCompanyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 22, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The company "NoSuchCompany" does not exist.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedChangeCompanyOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 22, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The company "NoSuchCompany" does not exist.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedChangeCompanyOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 22, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFieldRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 23, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The field Field No of table LT PnF FL Row contains a value (99) that cannot be found in the related table (Field).');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFieldRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 23, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The field Field No of table LT PnF FL Row contains a value (99) that cannot be found in the related table (Field).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFieldRelationOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 23, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The field Field No of table LT PnF FL Row contains a value (99) that cannot be found in the related table (Field).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFieldRelationOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 23, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedIsolatedStorageDeleteOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 24, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedIsolatedStorageDeleteOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 24, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageDeleteOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 24, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageDeleteOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 24, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedCopyCompanyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 25, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The Company does not exist. Identification fields and values: Name=''LT PnF No Such Company''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedCopyCompanyOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 25, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The Company does not exist. Identification fields and values: Name=''LT PnF No Such Company''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedCopyCompanyOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 25, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The Company does not exist. Identification fields and values: Name=''LT PnF No Such Company''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedCopyCompanyOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 25, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedKeyRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(1, 26, true, false, '', '', 0);
        WD_VerifyErrorAtClose(1, 'The field Named Row of table LT PnF FL Row contains a value (NOPE) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedKeyRelationOnce_AtClose_Close()
    begin
        WD_EffectOnceBy(2, 26, true, false, '', '', 0);
        WD_VerifyErrorAtClose(2, 'The field Named Row of table LT PnF FL Row contains a value (NOPE) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedKeyRelationOnce_AtClose_Ok()
    begin
        WD_EffectOnceBy(3, 26, true, false, '', '', 0);
        WD_VerifyErrorAtClose(3, 'The field Named Row of table LT PnF FL Row contains a value (NOPE) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedKeyRelationOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 26, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CommitOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 4, true, false, 'Cancel', '', 0);
        WdCommitDelete := true;
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'The built-in action = Cancel is not found on the page.', '1');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CommitOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 4, true, false, 'HandlerError', '', 0);
        WdCommitDelete := true;
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'WD handler error', '1');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_UpdateOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 5, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_UpdateOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 5, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CaughtErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 6, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XT;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_CaughtErrorOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 6, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XT;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ReportOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 8, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XP;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ReportOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 8, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XP;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_EditableReadOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 9, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XG0;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_EditableReadOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 9, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XG0;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_RdlcReportOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 10, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XPR;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_RdlcReportOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 10, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XPR;XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_WordReportOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceBy(3, 11, true, false, 'Cancel', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XPW;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_WordReportOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceBy(3, 11, true, false, 'HandlerError', '', 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XPW;XE;', 'WD handler error', '0');
    end;

    // Review round 7 of al-runner PR 10521: the error kinds at the positions and closes only an Error was measured at.
    // A TestField (12) and a FieldError (14) on the last row read back and in the part's own OnAfterGetRecord at the refill; those
    // two and a failed Get (13) in the part's own OnAfterGetRecord at the close read, also after Cancel in the modal handler; and the
    // extension's TestField, FieldError and failed Get once at the close read by OK, Cancel, the modal handler's Close, its return and
    // its own error. Review round 7 also asks the other exit of the modal handler where one was measured (the message and the part's
    // own errors after the handler's error, each failed call after Cancel), and a statement IsolatedStorage.Get of a missing key (27).
    // Each cell asserts the values BC showed in the observe round on commit 45b8421, the same on BC 27.5, 28.5 and 29.0.
    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 42, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'X', 42, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 42, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtLastBackRow_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'X', 42, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtLastBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 42, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtLastBackRow_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'X', 42, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('X', 42), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'R', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceByKind(1, 15, false, false, '', 'R', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'R', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtPartRead_AtRefill_Close()
    begin
        WD_EffectOnceByKind(2, 15, false, false, '', 'R', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartRead_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'R', 1, 12);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartRead_AtRefill_Ok()
    begin
        WD_EffectOnceByKind(3, 15, false, false, '', 'R', 1, 14);
        WD_VerifyErrorAtRefill(WD_RefillLogToError('R', 1), 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 15, true, false, '', 'R', 1, 12);
        WD_VerifyErrorAtCloseLog(1, '', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 15, true, false, '', 'R', 1, 14);
        WD_VerifyErrorAtCloseLog(1, '', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 15, true, false, '', 'R', 1, 13);
        WD_VerifyErrorAtCloseLog(1, '', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 15, true, false, '', 'R', 1, 12);
        WD_VerifyErrorAtCloseLog(2, '', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 15, true, false, '', 'R', 1, 14);
        WD_VerifyErrorAtCloseLog(2, '', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetAtPartRead_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 15, true, false, '', 'R', 1, 13);
        WD_VerifyErrorAtCloseLog(2, '', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartRead_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 15, true, false, '', 'R', 1, 12);
        WD_VerifyErrorAtCloseLog(3, '', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartRead_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 15, true, false, '', 'R', 1, 14);
        WD_VerifyErrorAtCloseLog(3, '', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetAtPartRead_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 15, true, false, '', 'R', 1, 13);
        WD_VerifyErrorAtCloseLog(3, '', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartRead_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'Cancel', 'R', 1, 12);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartRead_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'Cancel', 'R', 1, 14);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetAtPartRead_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'Cancel', 'R', 1, 13);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(1, 12, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(1, 14, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(1, 13, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_TestFieldOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(1, 12, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FieldErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(1, 14, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\Name is wrong in LT PnF FL Row Id=''7''.';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedGetOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(1, 13, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(2, 12, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(2, 14, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(2, 13, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_TestFieldOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(2, 12, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FieldErrorOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(2, 14, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\Name is wrong in LT PnF FL Row Id=''7''.';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedGetOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(2, 13, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtClose_ByClose()
    begin
        WD_EffectOnceByKind(3, 12, true, false, 'Close', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtClose_ByClose()
    begin
        WD_EffectOnceByKind(3, 14, true, false, 'Close', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtClose_ByClose()
    begin
        WD_EffectOnceByKind(3, 13, true, false, 'Close', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceByKind(3, 12, true, false, 'Return', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'Name must have a value in LT PnF FL Row: Id=7. It cannot be zero or empty.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceByKind(3, 14, true, false, 'Return', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'Name is wrong in LT PnF FL Row Id=''7''.');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceByKind(3, 13, true, false, 'Return', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'The LT PnF FL Row does not exist. Identification fields and values: Id=''-7''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 12, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 14, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 13, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_TestFieldAtPartRead_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'HandlerError', 'R', 1, 12);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FieldErrorAtPartRead_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'HandlerError', 'R', 1, 14);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetAtPartRead_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'HandlerError', 'R', 1, 13);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_ErrorAtPartRead_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 15, true, false, 'HandlerError', 'R', 1, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', '', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler,WD_EffectMessageHandler')]
    procedure WD_DayEffectHost_RunModal_MessageOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 7, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;M(WD effect message on day 30);XE;', 'WD handler error', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindFirstOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 16, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedModifyOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 17, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedDeleteOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 18, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRelationOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 19, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRenameOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 20, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedGetBySystemIdOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 21, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedChangeCompanyOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 22, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFieldRelationOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 23, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageDeleteOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 24, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedCopyCompanyOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 25, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedKeyRelationOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 26, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_StoredWrite_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 2, true, false, '', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', '', '1');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_StoredWrite_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 2, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_StoredWrite_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 2, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;XE;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedIsolatedStorageGetOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 27, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedIsolatedStorageGetOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 27, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageGetOnce_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 27, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'The Isolated Storage does not exist. Identification fields and values: App Id=''{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}'',Scope=''Module'',Company Name='''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''LT PnF missing key''');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageGetOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 27, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedIsolatedStorageGetOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 27, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    // Review round 8 of al-runner PR 10521: the sources and close kinds of the database errors at the close read.
    // A FindLast, a FindSet, a Find('-') and a Find('+') on a filter that holds no row (28 to 31), once at the close read by each
    // route and after each exit of the modal handler; and a FindFirst that finds nothing
    // (16) and a plain relation check (19) by OK and Cancel of OpenEdit and Trap, the modal handler's Close and its return.
    // Each cell asserts the values BC showed in the observe round on commit 460082c6, the same on BC 27.5, 28.5 and 29.0.
    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindLastOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 28, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindLastOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 28, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindLastOnce_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 28, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindLastOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 28, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindLastOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 28, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindSetOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 29, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindSetOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 29, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindSetOnce_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 29, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindSetOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 29, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindSetOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 29, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindMinusOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 30, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindMinusOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 30, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindMinusOnce_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 30, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindMinusOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 30, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindMinusOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 30, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindPlusOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(1, 31, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindPlusOnce_AtClose_Close()
    begin
        WD_EffectOnceByKind(2, 31, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindPlusOnce_AtClose_Ok()
    begin
        WD_EffectOnceByKind(3, 31, true, false, '', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindPlusOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(3, 31, true, false, 'Cancel', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindPlusOnce_AtClose_ByHandlerError()
    begin
        WD_EffectOnceByKind(3, 31, true, false, 'HandlerError', '', 0, 0);
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'WD handler error', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindFirstOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(1, 16, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedFindFirstOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(1, 16, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\There is no LT PnF FL Row within the filter.\\Filters: Id: -7';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindFirstOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(2, 16, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedFindFirstOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(2, 16, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\There is no LT PnF FL Row within the filter.\\Filters: Id: -7';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindFirstOnce_AtClose_ByClose()
    begin
        WD_EffectOnceByKind(3, 16, true, false, 'Close', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedFindFirstOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceByKind(3, 16, true, false, 'Return', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'There is no LT PnF FL Row within the filter.\\Filters: Id: -7');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedRelationOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(1, 19, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(1, 'R30;', 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    procedure WD_DayEffectHost_OpenEdit_FailedRelationOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(1, 19, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedRelationOnce_AtClose_ByOK()
    begin
        WD_EffectOnceByKind(2, 19, true, false, 'OK', '', 0, 0);
        WD_VerifyErrorAtCloseLog(2, 'R30;', 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    procedure WD_DayEffectHost_Trap_FailedRelationOnce_AtClose_ByCancel()
    begin
        WD_EffectOnceByKind(2, 19, true, false, 'Cancel', '', 0, 0);
        WdExpectAfterClose := 'One or more errors occurred while closing the page.\\The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', 'R30;', 'The built-in action = Cancel is not found on the page.', '0');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRelationOnce_AtClose_ByClose()
    begin
        WD_EffectOnceByKind(3, 19, true, false, 'Close', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    [Test]
    [HandlerFunctions('WD_EffectOnceHostHandler')]
    procedure WD_DayEffectHost_RunModal_FailedRelationOnce_AtClose_ByReturn()
    begin
        WD_EffectOnceByKind(3, 19, true, false, 'Return', '', 0, 0);
        WD_VerifyErrorAtCloseLog(3, 'R30;', 'The field Parent Id of table LT PnF FL Row contains a value (-7) that cannot be found in the related table (LT PnF FL Row).');
    end;

    // Writer WD, review round 3 of al-runner PR 10521: effect Effect of page extension 89358 (3 to 9, see the walker) runs once, at the
    // first read of the refill (AtClose false) or of the host's close (AtClose true), on the effect host opened by Route (1: OpenEdit,
    // 2: TestPage.Trap with Page.Run(Id, Rec), 3: Page.RunModal(Id, Rec)). An error of the SetValue, and one of the route (the close),
    // are caught with asserterror and observed.
    local procedure WD_EffectOnce(Route: Integer; Effect: Integer; AtClose: Boolean)
    begin
        WD_EffectOnceBy(Route, Effect, AtClose, false, '', '', 0);
    end;

    // Review round 5 of al-runner PR 10521: as WD_EffectOnce, with the effect at the host's own Next after the SetValue (AtHostNext),
    // the host closed by CloseKind ('': Close, or OK in the modal handler; OK, Cancel, Close, CloseAction: the host's action that calls
    // CurrPage.Close(), Return: the modal handler returns with the host open), and for effect 15 the walker's SetErrorAt(ErrorTrigger,
    // ErrorNth) error at the refill.
    local procedure WD_EffectOnceBy(Route: Integer; Effect: Integer; AtClose: Boolean; AtHostNext: Boolean; CloseKind: Text; ErrorTrigger: Text; ErrorNth: Integer)
    begin
        WD_EffectOnceByKind(Route, Effect, AtClose, AtHostNext, CloseKind, ErrorTrigger, ErrorNth, 0);
    end;

    // Review round 6 of al-runner PR 10521: as WD_EffectOnceBy, the error of SetErrorAt of kind ErrorKind (the walker's SetErrorKind).
    local procedure WD_EffectOnceByKind(Route: Integer; Effect: Integer; AtClose: Boolean; AtHostNext: Boolean; CloseKind: Text; ErrorTrigger: Text; ErrorNth: Integer; ErrorKind: Integer)
    begin
        WD_SeedHostRows('', 'R');
        WdErrorKind := ErrorKind;
        WdEffect := Effect;
        WdEffectAtClose := AtClose;
        WdAtHostNext := AtHostNext;
        WdCloseKind := CloseKind;
        WdErrorTrigger := ErrorTrigger;
        WdErrorNth := ErrorNth;
        WdSetError := '';
        WdRouteError := '';
        WdAfterCloseError := '';
        // Review round 5b: Cancel in the modal handler, or its own Error, raises, so RunModal raises its error whatever the effect.
        if ((WD_IsErrorEffect(Effect) and AtClose) or (CloseKind in ['Cancel', 'HandlerError'])) and (Route = 3) then begin
            asserterror WD_EffectRoute(Route);
            WdRouteError := GetLastErrorText();
        end else
            WD_EffectRoute(Route);
    end;

    // The effects that raise an error: 3 (Error), 12 (TestField), 13 (Get), 14 (FieldError), 15 (the walker's SetErrorAt), and 16 to
    // 26 (a failed FindFirst, Modify, Delete, relation check, Rename, GetBySystemId, ChangeCompany, relation to the Field table,
    // IsolatedStorage.Delete, CopyCompany and a relation whose where() names the whole key), from review round 7 27 (a statement
    // IsolatedStorage.Get of a missing key), and from review round 8 28 to 31 (a FindLast, a FindSet, a Find('-') and a Find('+') on a
    // filter that holds no row).
    local procedure WD_IsErrorEffect(Effect: Integer): Boolean
    begin
        exit(Effect in [3, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31]);
    end;

    local procedure WD_EffectAtRefill(): Boolean
    begin
        exit(not WdEffectAtClose and not WdAtHostNext);
    end;

    local procedure WD_EffectRoute(Route: Integer)
    var
        Host: TestPage "TP FL Wide Day Effect Host";
    begin
        case Route of
            1:
                begin
                    Host.OpenEdit();
                    WD_EffectOnceWalk(Host);
                    WD_EffectClose(Host, false);
                end;
            2:
                begin
                    Host.Trap();
                    Page.Run(Page::"TP FL Wide Day Effect Host", WD_HostRowA());
                    WD_EffectOnceWalk(Host);
                    WD_EffectClose(Host, false);
                end;
            3:
                if WdAtHostNext then
                    Page.RunModal(Page::"TP FL Wide Day Effect Host", WD_HostRowAOfTwo())
                else
                    Page.RunModal(Page::"TP FL Wide Day Effect Host", WD_HostRowA());
        end;
    end;

    // The SetValue with the effect on for the refill only (or off, and on from then for the close); the day the part shows, the log
    // and the number of stored rows after it.
    local procedure WD_EffectOnceWalk(var Host: TestPage "TP FL Wide Day Effect Host")
    var
        Row: Record "LT PnF FL Row";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        Log.Take();
        if WD_EffectAtRefill() then begin
            if WdEffect <> 15 then
                Walker.SetEffect(WdEffect);
            if WdErrorTrigger <> '' then begin
                Walker.SetErrorAt(WdErrorTrigger, WdErrorNth);
                Walker.SetErrorKind(WdErrorKind);
            end;
        end;
        if WD_RefillErred() then begin
            asserterror Host.RefillCode.SetValue(WdRefillCode);
            WdSetError := GetLastErrorText();
        end else
            Host.RefillCode.SetValue(WdRefillCode);
        Walker.SetEffect(0);
        Walker.SetErrorAt('', 0);
        if WD_RefillErred() then begin
            if WD_TryReadDay(Host) then
                WdRefillSeen := WdDaySeen + '|' + Log.Take()
            else
                WdRefillSeen := 'error=' + GetLastErrorText() + '|' + Log.Take();
        end else
            WdRefillSeen := Host.Lines."Day No.".Value() + '|' + Log.Take();
        WdStoredSeen := Format(Row.Count());
        // Review round 5: the effect at the host's own Next onto row B, whose OnAfterGetRecord refills the part; the Next's error, then
        // the day the part shows (or what reading it raises) and the log of the Next.
        if WdAtHostNext then begin
            Walker.SetEffect(WdEffect);
            asserterror Host.Next();
            WdSetError := GetLastErrorText();
            Walker.SetEffect(0);
            if WD_TryReadDay(Host) then
                WdPartSeen := WdDaySeen + '|' + Log.Take()
            else
                WdPartSeen := 'error=' + GetLastErrorText() + '|' + Log.Take();
        end;
        if WdEffectAtClose then begin
            if WdEffect <> 15 then
                Walker.SetEffect(WdEffect);
            // Review round 5b: an error in the part's own trigger at the close read; from review round 7 of kind WdErrorKind.
            if WdErrorTrigger <> '' then begin
                Walker.SetErrorAt(WdErrorTrigger, WdErrorNth);
                Walker.SetErrorKind(WdErrorKind);
            end;
        end;
    end;

    // An error effect at the refill: the host may be closed after it, so what reads or closes it runs in a TryFunction.
    local procedure WD_RefillErred(): Boolean
    begin
        exit(WD_IsErrorEffect(WdEffect) and WD_EffectAtRefill());
    end;

    [TryFunction]
    local procedure WD_TryReadDay(var Host: TestPage "TP FL Wide Day Effect Host")
    begin
        WdDaySeen := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure WD_TryCloseHost(var Host: TestPage "TP FL Wide Day Effect Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure WD_TryCloseBy(var Host: TestPage "TP FL Wide Day Effect Host"; Kind: Text)
    begin
        WD_CloseBy(Host, Kind);
    end;

    local procedure WD_CloseBy(var Host: TestPage "TP FL Wide Day Effect Host"; Kind: Text)
    begin
        case Kind of
            'OK':
                Host.OK().Invoke();
            'Cancel':
                Host.Cancel().Invoke();
            'CloseAction':
                Host.CloseHost.Invoke();
            'Return':
                ;
            'HandlerError':
                Error('WD handler error');
            else
                Host.Close();
        end;
    end;

    // Closes the host as the route does (OK in the modal handler) or as WdCloseKind says; after an error effect at the refill or at the
    // host's Next, its error is the close's.
    local procedure WD_EffectClose(var Host: TestPage "TP FL Wide Day Effect Host"; Ok: Boolean)
    var
        Kind: Text;
    begin
        Kind := WdCloseKind;
        if Kind = '' then
            if Ok then
                Kind := 'OK'
            else
                Kind := 'Close';
        // An error effect at the close, by OpenEdit or Trap: the close's error, then what a second Close of the host raises.
        if WD_IsErrorEffect(WdEffect) and WdEffectAtClose and not Ok then begin
            if not WD_TryCloseBy(Host, Kind) then
                WdRouteError := GetLastErrorText();
            if not WD_TryCloseHost(Host) then
                WdAfterCloseError := GetLastErrorText();
            exit;
        end;
        if not WD_RefillErred() and not (WdAtHostNext and WD_IsErrorEffect(WdEffect)) then begin
            WD_CloseBy(Host, Kind);
            exit;
        end;
        if not WD_TryCloseBy(Host, Kind) then
            WdRouteError := GetLastErrorText();
    end;

    [ModalPageHandler]
    procedure WD_EffectOnceHostHandler(var Host: TestPage "TP FL Wide Day Effect Host")
    begin
        WD_EffectOnceWalk(Host);
        WD_EffectClose(Host, true);
    end;

    [MessageHandler]
    procedure WD_EffectMessageHandler(Message: Text[1024])
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('M(' + Message + ')');
    end;

    // The refill (day and log), the SetValue's error, the stored rows after it, the log of the close, the close's error and the stored
    // rows after it.
    local procedure WD_VerifyEffectOnce(ExpectRefill: Text; ExpectSetError: Text; ExpectStored: Text; ExpectClose: Text; ExpectCloseError: Text; ExpectStoredAfterClose: Text)
    var
        Row: Record "LT PnF FL Row";
        Log: Codeunit "LT PnF FL Log";
        Observer: Codeunit "Probe Observer";
        ExpectWalk: Text;
    begin
        // Review round 5: first one line of the short values, so a cell that differs shows them all in one run.
        Observer.Observe('summary', WD_Summary(WdSetError, WdRouteError, WdAfterCloseError, WdRefillSeen, WdPartSeen, Log.Peek()));
        Observer.Expect('summary', WD_Summary(ExpectSetError, ExpectCloseError, WdExpectAfterClose, ExpectRefill, WdExpectWalk, ExpectClose));
        Observer.Observe('setError', WdSetError);
        Observer.Observe('stored', WdStoredSeen);
        Observer.Observe('closeError', WdRouteError);
        Observer.Observe('afterClose', WdAfterCloseError);
        Observer.Observe('storedAfterClose', Format(Row.Count()));
        Row.DeleteAll();
        // Review round 6: a Commit of the effect inside asserterror (the modal handler's Cancel or error) stays, so the cell commits
        // its delete before the observer can raise, and the next cell starts with no stored row.
        if WdCommitDelete then
            Commit();
        WdCommitDelete := false;
        Observer.Expect('setError', ExpectSetError);
        Observer.Expect('stored', ExpectStored);
        Observer.Expect('closeError', ExpectCloseError);
        Observer.Expect('afterClose', WdExpectAfterClose);
        WdExpectAfterClose := '';
        Observer.Expect('storedAfterClose', ExpectStoredAfterClose);
        ExpectWalk := WdExpectWalk;
        WdExpectWalk := '';
        Observer.Verify();
        WD_VerifyClose(ExpectRefill, ExpectWalk, ExpectClose);
    end;

    // The SetValue's (or the host Next's) error, the close's error, what a second Close raised, the start of the refill and of the walk,
    // and the log of the close, on one line.
    local procedure WD_Summary(SetError: Text; CloseError: Text; AfterClose: Text; Refill: Text; Walk: Text; Close: Text): Text
    begin
        exit('set=' + SetError + ' #close=' + CloseError + ' #after=' + AfterClose + ' #refill=' + CopyStr(Refill, 1, 24) + ' #walk=' +
            CopyStr(Walk, 1, 40) + ' #log=' + Close);
    end;

    // Review round 5: the refill log of the effect host (WD_EffectRefillLog('') without the day) up to an error of the walker's
    // SetErrorAt(Trigger, Nth): through the Nth read of a row for X, before the first F(, N( or read of a row for F, N and R.
    local procedure WD_RefillLogToError(Which: Text; Nth: Integer): Text
    var
        Entries: List of [Text];
        Entry: Text;
        Result: Text;
        Seen: Integer;
    begin
        Entries := CopyStr(WD_EffectRefillLog(''), 4).Split(';');
        foreach Entry in Entries do
            if Entry <> '' then begin
                if WD_EntryOf(Entry, Which) then begin
                    Seen += 1;
                    if Seen = Nth then begin
                        if Which = 'X' then
                            Result += Entry + ';';
                        exit(Result);
                    end;
                end;
                Result += Entry + ';';
            end;
        exit(Result);
    end;

    // Whether a log entry is a call of Trigger: F( or N( for F and N, the read of a row (R<day>) for R and X.
    local procedure WD_EntryOf(Entry: Text; Which: Text): Boolean
    begin
        if (Which = 'R') or (Which = 'X') then
            exit((StrLen(Entry) > 1) and (Entry[1] = 'R') and (Entry[2] >= '0') and (Entry[2] <= '9'));
        exit(Entry.StartsWith(Which + '('));
    end;

    // An error at the refill: the SetValue raises it, and the host is closed.
    local procedure WD_VerifyErrorAtRefill(ExpectLog: Text; ExpectError: Text)
    begin
        WD_VerifyEffectOnce('error=The TestPage is not open.|' + ExpectLog, ExpectError, '0', '', 'The TestPage is not open.', '0');
    end;

    // An error at the close read: the close raises it wrapped; by OpenEdit and Trap, a second Close raises that the page is not open.
    local procedure WD_VerifyErrorAtClose(Route: Integer; ExpectError: Text)
    begin
        WD_VerifyErrorAtCloseLog(Route, 'R30;', ExpectError);
    end;

    // The same, with the log of the close (ExpectClose).
    local procedure WD_VerifyErrorAtCloseLog(Route: Integer; ExpectClose: Text; ExpectError: Text)
    begin
        if Route <> 3 then
            WdExpectAfterClose := 'The TestPage is not open.';
        WD_VerifyEffectOnce(WD_EffectRefillLog(''), '', '0', ExpectClose, 'One or more errors occurred while closing the page.\\' + ExpectError, '0');
    end;

    // The refill log of the effect host (WD_RefillLog with XE after each read), First logged at the first read, before its XE.
    local procedure WD_EffectRefillLog(First: Text): Text
    begin
        exit(WD_WithEffectReads(WD_RefillLog('R', '')).Replace('U(R):10;R30;XE;', 'U(R):10;R30;' + First + 'XE;'));
    end;

    // Previous on the top row a list holds after its open read, then the close of a page tree with close code (al-runner issues 10469 and
    // 10765). The WD tests above measure each place of the close code on one route; these are the routes, close calls and moves they leave
    // out: one close trigger alone behind TestPage.Trap, OK().Invoke() on a trapped host, Close() in a ModalPageHandler (RunModal then
    // raises), OK on a list with one close trigger, and on a host, a host's page extension and a part Previous up to day 1, First, and
    // Next after the step-up. The moves are 20 times Previous to the top row held (day 10), Previous on it (the list steps up to day 1),
    // then More (P = Previous, N = Next, F = First).
    local procedure WD_CloseRoute(More: Text; ByClose: Boolean)
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.Code := 'A';
        HostRow.Insert();
        WdMoves := PadStr('', 21, 'P') + More;
        WdByClose := ByClose;
        WdDaySeen := '';
    end;

    // The same with other moves and another first day, for the states Previous leaves without a step-up.
    local procedure WD_CloseRouteFrom(FirstDay: Integer; Moves: Text; ByClose: Boolean)
    var
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        WD_CloseRoute('', ByClose);
        Walker.SetDays(60, FirstDay);
        WdMoves := Moves;
    end;

    local procedure WD_CloseRouteHost() HostRow: Record "LT SF Day Host"
    begin
        HostRow.SetRange(Code, 'A');
    end;

    local procedure WD_CloseRouteEnd(Day: Text; CloseLog: Text)
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('day', WdDaySeen);
        Observer.Observe('close', Log.Take());
        HostRow.DeleteAll();
        Walker.SetDays(0, 0);
        Observer.Expect('day', Day);
        Observer.Expect('close', CloseLog);
        Observer.Verify();
    end;

    [Test]
    procedure WD_DayQueryHost_Trap_PreviousFromTheTopRowHeld_Close()
    var
        P: TestPage "TP FL Wide Day Query Host";
    begin
        Initialize();
        WD_CloseRoute('', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Query Host", WD_CloseRouteHost());
        WD_WalkDayQueryHost(P);
        WD_CloseRouteEnd('10', 'R10;HQ;');
    end;

    [Test]
    procedure WD_DayOnCloseHost_Trap_PreviousFromTheTopRowHeld_Close()
    var
        P: TestPage "TP FL Wide Day OnClose Host";
    begin
        Initialize();
        WD_CloseRoute('', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day OnClose Host", WD_CloseRouteHost());
        WD_WalkDayOnCloseHost(P);
        WD_CloseRouteEnd('10', 'R10;HC;');
    end;

    [Test]
    procedure WD_DayQueryPartHost_Trap_PreviousFromTheTopRowHeld_Close()
    var
        P: TestPage "TP FL Wide Day Query Part Host";
    begin
        Initialize();
        WD_CloseRoute('', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Query Part Host", WD_CloseRouteHost());
        WD_WalkDayQueryPartHost(P);
        WD_CloseRouteEnd('10', 'R10;PQ;');
    end;

    [Test]
    procedure WD_DayOnClosePartHost_Trap_PreviousFromTheTopRowHeld_Close()
    var
        P: TestPage "TP FL Wide Day OnClosePartHost";
    begin
        Initialize();
        WD_CloseRoute('', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day OnClosePartHost", WD_CloseRouteHost());
        WD_WalkDayOnClosePartHost(P);
        WD_CloseRouteEnd('10', 'R10;PC;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Close Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_WalkDayCloseHost(P);
        WD_CloseRouteEnd('10', 'R10;HQ;HC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Ext Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_WalkDayExtHost(P);
        WD_CloseRouteEnd('10', 'R10;XC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Close Part Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_WalkDayClosePartHost(P);
        WD_CloseRouteEnd('10', 'R10;PQ;PC;');
    end;

    [Test]
    procedure WD_DayQueryHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Query Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Query Host", WD_CloseRouteHost());
        WD_WalkDayQueryHost(P);
        WD_CloseRouteEnd('10', 'R10;HQ;');
    end;

    [Test]
    procedure WD_DayOnCloseHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day OnClose Host", WD_CloseRouteHost());
        WD_WalkDayOnCloseHost(P);
        WD_CloseRouteEnd('10', 'R10;HC;');
    end;

    [Test]
    procedure WD_DayQueryPartHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Query Part Host";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Query Part Host", WD_CloseRouteHost());
        WD_WalkDayQueryPartHost(P);
        WD_CloseRouteEnd('10', 'R10;PQ;');
    end;

    [Test]
    procedure WD_DayOnClosePartHost_Trap_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day OnClosePartHost";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day OnClosePartHost", WD_CloseRouteHost());
        WD_WalkDayOnClosePartHost(P);
        WD_CloseRouteEnd('10', 'R10;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day Close Host"));
        WD_CloseRouteEnd('10', 'R10;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day Ext Host"));
        WD_CloseRouteEnd('10', 'R10;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day Close Part Host"));
        WD_CloseRouteEnd('10', 'R10;PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayQueryHostRouteHandler')]
    procedure WD_DayQueryHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day Query Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day Query Host"));
        WD_CloseRouteEnd('10', 'R10;HQ;');
    end;

    [Test]
    [HandlerFunctions('WD_DayOnCloseHostRouteHandler')]
    procedure WD_DayOnCloseHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day OnClose Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day OnClose Host"));
        WD_CloseRouteEnd('10', 'R10;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayQueryPartHostRouteHandler')]
    procedure WD_DayQueryPartHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day Query Part Host", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day Query Part Host"));
        WD_CloseRouteEnd('10', 'R10;PQ;');
    end;

    [Test]
    [HandlerFunctions('WD_DayOnClosePartHostRouteHandler')]
    procedure WD_DayOnClosePartHost_RunModal_PreviousFromTheTopRowHeld_Close()
    var
        Assert: Codeunit Assert;
    begin
        Initialize();
        WD_CloseRoute('', true);
        asserterror Page.RunModal(Page::"TP FL Wide Day OnClosePartHost", WD_CloseRouteHost());
        Assert.ExpectedError(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"TP FL Wide Day OnClosePartHost"));
        WD_CloseRouteEnd('10', 'R10;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_ThenPreviousToDayOne_Ok()
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_ThenFirst_Ok()
    begin
        Initialize();
        WD_CloseRoute('F', false);
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_ThenNext_Ok()
    begin
        Initialize();
        WD_CloseRoute('N', false);
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('11', 'R11;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_FromTheFirstDay_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayCloseHostRouteHandler')]
    procedure WD_DayCloseHost_RunModal_AfterReadOn_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'R1;HQ;HC;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_ThenPreviousToDayOne_Close()
    var
        P: TestPage "TP FL Wide Day Close Host";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_WalkDayCloseHost(P);
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_ThenFirst_Close()
    var
        P: TestPage "TP FL Wide Day Close Host";
    begin
        Initialize();
        WD_CloseRoute('F', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_WalkDayCloseHost(P);
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_FromTheFirstDay_Close()
    var
        P: TestPage "TP FL Wide Day Close Host";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_WalkDayCloseHost(P);
        WD_CloseRouteEnd('1', 'HQ;HC;');
    end;

    [Test]
    procedure WD_DayCloseHost_Trap_AfterReadOn_Close()
    var
        P: TestPage "TP FL Wide Day Close Host";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Host", WD_CloseRouteHost());
        WD_WalkDayCloseHost(P);
        WD_CloseRouteEnd('1', 'R1;HQ;HC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_ThenPreviousToDayOne_Ok()
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_ThenFirst_Ok()
    begin
        Initialize();
        WD_CloseRoute('F', false);
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_ThenNext_Ok()
    begin
        Initialize();
        WD_CloseRoute('N', false);
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('11', 'R11;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_FromTheFirstDay_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayExtHostRouteHandler')]
    procedure WD_DayExtHost_RunModal_AfterReadOn_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'R1;XC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_ThenPreviousToDayOne_Close()
    var
        P: TestPage "TP FL Wide Day Ext Host";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_WalkDayExtHost(P);
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_ThenFirst_Close()
    var
        P: TestPage "TP FL Wide Day Ext Host";
    begin
        Initialize();
        WD_CloseRoute('F', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_WalkDayExtHost(P);
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_FromTheFirstDay_Close()
    var
        P: TestPage "TP FL Wide Day Ext Host";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_WalkDayExtHost(P);
        WD_CloseRouteEnd('1', 'XC;');
    end;

    [Test]
    procedure WD_DayExtHost_Trap_AfterReadOn_Close()
    var
        P: TestPage "TP FL Wide Day Ext Host";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Ext Host", WD_CloseRouteHost());
        WD_WalkDayExtHost(P);
        WD_CloseRouteEnd('1', 'R1;XC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_ThenPreviousToDayOne_Ok()
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_ThenFirst_Ok()
    begin
        Initialize();
        WD_CloseRoute('F', false);
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_ThenNext_Ok()
    begin
        Initialize();
        WD_CloseRoute('N', false);
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('11', 'R11;PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_FromTheFirstDay_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    [HandlerFunctions('WD_DayClosePartHostRouteHandler')]
    procedure WD_DayClosePartHost_RunModal_AfterReadOn_Ok()
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        Page.RunModal(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_CloseRouteEnd('1', 'R1;PQ;PC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_ThenPreviousToDayOne_Close()
    var
        P: TestPage "TP FL Wide Day Close Part Host";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_WalkDayClosePartHost(P);
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_ThenFirst_Close()
    var
        P: TestPage "TP FL Wide Day Close Part Host";
    begin
        Initialize();
        WD_CloseRoute('F', true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_WalkDayClosePartHost(P);
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_FromTheFirstDay_Close()
    var
        P: TestPage "TP FL Wide Day Close Part Host";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_WalkDayClosePartHost(P);
        WD_CloseRouteEnd('1', 'PQ;PC;');
    end;

    [Test]
    procedure WD_DayClosePartHost_Trap_AfterReadOn_Close()
    var
        P: TestPage "TP FL Wide Day Close Part Host";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), true);
        P.Trap();
        Page.Run(Page::"TP FL Wide Day Close Part Host", WD_CloseRouteHost());
        WD_WalkDayClosePartHost(P);
        WD_CloseRouteEnd('1', 'R1;PQ;PC;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('10', 'R10;Q;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_PreviousFromTheTopRowHeld_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('', false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('10', 'R10;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpenView_ThenPreviousToDayOne_Ok()
    var
        P: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        P.OpenView();
        WD_WalkDayCloseList(P);
        WD_CloseRouteEnd('1', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpenView_ThenFirst_Ok()
    var
        P: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        WD_CloseRoute('F', false);
        P.OpenView();
        WD_WalkDayCloseList(P);
        WD_CloseRouteEnd('1', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpenView_ThenNext_Ok()
    var
        P: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        WD_CloseRoute('N', false);
        P.OpenView();
        WD_WalkDayCloseList(P);
        WD_CloseRouteEnd('11', 'R11;Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpenView_FromTheFirstDay_Ok()
    var
        P: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        P.OpenView();
        WD_WalkDayCloseList(P);
        WD_CloseRouteEnd('1', 'Q;C;');
    end;

    [Test]
    procedure WD_DayCloseList_OpenView_AfterReadOn_Ok()
    var
        P: TestPage "TP FL Wide Day Close List";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        P.OpenView();
        WD_WalkDayCloseList(P);
        WD_CloseRouteEnd('1', 'R1;Q;C;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenPreviousToDayOne_Close()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', true);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenFirst_Close()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('F', true);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenNext_Close()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('N', true);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('11', 'R11;Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_FromTheFirstDay_Close()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), true);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_AfterReadOn_Close()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), true);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'R1;Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenPreviousToDayOne_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenFirst_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('F', false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_ThenNext_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRoute('N', false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('11', 'R11;Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_FromTheFirstDay_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'Q;');
    end;

    [Test]
    procedure WD_DayQueryList_OpenView_AfterReadOn_Ok()
    var
        P: TestPage "TP FL Wide Day Query List";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        P.OpenView();
        WD_WalkDayQueryList(P);
        WD_CloseRouteEnd('1', 'R1;Q;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenPreviousToDayOne_Close()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', true);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenFirst_Close()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('F', true);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenNext_Close()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('N', true);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('11', 'R11;C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_FromTheFirstDay_Close()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), true);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_AfterReadOn_Close()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), true);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'R1;C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenPreviousToDayOne_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('PPPPPPPPPP', false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenFirst_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('F', false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_ThenNext_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRoute('N', false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('11', 'R11;C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_FromTheFirstDay_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRouteFrom(21, PadStr('', 21, 'P'), false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'C;');
    end;

    [Test]
    procedure WD_DayOnCloseList_OpenView_AfterReadOn_Ok()
    var
        P: TestPage "TP FL Wide Day OnClose List";
    begin
        Initialize();
        WD_CloseRouteFrom(15, PadStr('', 19, 'N') + PadStr('', 35, 'P'), false);
        P.OpenView();
        WD_WalkDayOnCloseList(P);
        WD_CloseRouteEnd('1', 'R1;C;');
    end;

    local procedure WD_WalkDayCloseHost(var P: TestPage "TP FL Wide Day Close Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayCloseHostRouteHandler(var P: TestPage "TP FL Wide Day Close Host")
    begin
        WD_WalkDayCloseHost(P);
    end;

    local procedure WD_WalkDayExtHost(var P: TestPage "TP FL Wide Day Ext Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayExtHostRouteHandler(var P: TestPage "TP FL Wide Day Ext Host")
    begin
        WD_WalkDayExtHost(P);
    end;

    local procedure WD_WalkDayClosePartHost(var P: TestPage "TP FL Wide Day Close Part Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayClosePartHostRouteHandler(var P: TestPage "TP FL Wide Day Close Part Host")
    begin
        WD_WalkDayClosePartHost(P);
    end;

    local procedure WD_WalkDayQueryHost(var P: TestPage "TP FL Wide Day Query Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayQueryHostRouteHandler(var P: TestPage "TP FL Wide Day Query Host")
    begin
        WD_WalkDayQueryHost(P);
    end;

    local procedure WD_WalkDayOnCloseHost(var P: TestPage "TP FL Wide Day OnClose Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayOnCloseHostRouteHandler(var P: TestPage "TP FL Wide Day OnClose Host")
    begin
        WD_WalkDayOnCloseHost(P);
    end;

    local procedure WD_WalkDayQueryPartHost(var P: TestPage "TP FL Wide Day Query Part Host")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayQueryPartHostRouteHandler(var P: TestPage "TP FL Wide Day Query Part Host")
    begin
        WD_WalkDayQueryPartHost(P);
    end;

    local procedure WD_WalkDayOnClosePartHost(var P: TestPage "TP FL Wide Day OnClosePartHost")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
                'F':
                    P.Lines.First();
            end;
        WdDaySeen := P.Lines."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WD_DayOnClosePartHostRouteHandler(var P: TestPage "TP FL Wide Day OnClosePartHost")
    begin
        WD_WalkDayOnClosePartHost(P);
    end;

    local procedure WD_WalkDayCloseList(var P: TestPage "TP FL Wide Day Close List")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
            end;
        WdDaySeen := P."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    local procedure WD_WalkDayQueryList(var P: TestPage "TP FL Wide Day Query List")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
            end;
        WdDaySeen := P."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    local procedure WD_WalkDayOnCloseList(var P: TestPage "TP FL Wide Day OnClose List")
    var
        Log: Codeunit "LT PnF FL Log";
        I: Integer;
    begin
        for I := 1 to StrLen(WdMoves) do
            case WdMoves[I] of
                'N':
                    P.Next();
                'P':
                    P.Previous();
                'F':
                    P.First();
            end;
        WdDaySeen := P."Day No.".Value();
        Log.Take();
        if WdByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    var
        WdPartSeen: Text;
        WdRefillSeen: Text;
        WdCloseSteps: Text;
        WdRefillCode: Code[10];
        WdCancel: Boolean;
        WdExtFieldSeen: Text;
        WdReadExtField: Boolean;
        WdHostNext: Boolean;
        WdLastDayAtSet: Integer;
        WdNoRowsAtSet: Boolean;
        WdLastDayAtHostNext: Integer;
        WdNoRowsAtHostNext: Boolean;
        WdEffect: Integer;
        WdStoredSeen: Text;
        WdEffectAtClose: Boolean;
        WdSetError: Text;
        WdRouteError: Text;
        WdDaySeen: Text;
        WdAfterCloseError: Text;
        WdExpectAfterClose: Text;
        WdAtHostNext: Boolean;
        WdCloseKind: Text;
        WdErrorTrigger: Text;
        WdErrorNth: Integer;
        WdErrorKind: Integer;
        WdCommitDelete: Boolean;
        WdExpectWalk: Text;
        WdMoves: Text;
        WdByClose: Boolean;
}

// Writer PW: an OnFindRecord / OnNextRecord / OnAfterGetRecord list that positions itself on the last row in OnOpenPage (with OnAfterGetCurrRecord).
page 86151 "LT PW FL Last Curr"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('O');
        if Rec.FindLast() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

// Writer PW: an OnFindRecord / OnNextRecord / OnAfterGetRecord list that positions itself on the last row in OnOpenPage (no OnAfterGetCurrRecord).
page 86152 "LT PW FL Last Plain"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('O');
        if Rec.FindLast() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;
}

// Writer QD: lists with OnFindRecord over a descending SourceTableView with a WHERE part, and a list with OnFindRecord only.
page 86530 "LT QD FL DescView Find"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";
    SourceTableView = sorting(Id) order(descending) where(Id = filter(1 | 3 | 5));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

page 86531 "LT QD FL DescView FindNext"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";
    SourceTableView = sorting(Id) order(descending) where(Id = filter(1 | 3 | 5));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('N(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

page 86532 "LT QD FL DescView25"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";
    SourceTableView = sorting(Id) order(descending) where(Id = filter(2 .. 24));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

page 86533 "LT QD FL FindOnly"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PnF FL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('F(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C');
    end;
}

// Writer QV (AL Runner issue 5682): lists over a descending SourceTableView whose WHERE part filters a non-key enum field (Kind = A keeps
// the odd Ids of 1..6), with OnFindRecord only (the reporter's page) and with OnFindRecord plus one more trigger each, to see which trigger
// makes BC ask the page on a move.
enum 87462 "LT QV FL Kind"
{
    Extensible = false;
    value(0; A) { }
    value(1; B) { }
}

table 87461 "LT QV FL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum "LT QV FL Kind") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 87460 "LT QV FL DescKind Find"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;
}

page 87463 "LT QV FL DescKind FindNext"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved) + ':' + Format(Rec.Id));
        exit(Moved);
    end;
}

page 87464 "LT QV FL DescKind FindCurr"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 87465 "LT QV FL DescKind FindGet"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('R' + Format(Rec.Id));
    end;
}

// Writer RK (AL Runner issue 5739): the QV lists above with the other SourceTableView shapes: ascending with the WHERE on Kind, and
// descending and ascending without a WHERE; with OnFindRecord only and with OnFindRecord plus OnNextRecord, no row trigger.

page 88068 "LT RK FL AscKind Find"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(ascending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;
}

page 88069 "LT RK FL AscKind FindNext"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(ascending) where(Kind = filter(A));
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved) + ':' + Format(Rec.Id));
        exit(Moved);
    end;
}

page 88070 "LT RK FL Desc Find"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;
}

page 88071 "LT RK FL Desc FindNext"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved) + ':' + Format(Rec.Id));
        exit(Moved);
    end;
}

page 88072 "LT RK FL Asc Find"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(ascending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;
}

page 88073 "LT RK FL Asc FindNext"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT QV FL Row";
    SourceTableView = sorting(Id) order(ascending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT PnF FL Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found) + ':' + Format(Rec.Id));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT PnF FL Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved) + ':' + Format(Rec.Id));
        exit(Moved);
    end;
}

page 89314 "LT SF Day List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "LT SF Day Walker";
        Pos: Date;
}

// Writer WD (al-runner issue 9957): the day walker of writer SF over days 1 to LastDayNo (day 1 = 2030-01-01) with the first read
// on StartDayNo, and its list, part and ListPlus host, for the WD_Day* tests in codeunit 73874. They use table 89310, table 89311
// and the log 73869.
// local object: the trigger shape of the list and the part (OnFindRecord, OnNextRecord, OnAfterGetRecord, no OnAfterGetCurrRecord) is
// what the tests measure.

codeunit 89316 "TP FL Wide Day Walker"
{
    // SingleInstance: the list, the part and the test share the range a test sets with SetDays (rows on every day 1 to LastDayNo,
    // the first read on StartDayNo); 60 and 30 until a test sets it. The position stays in each page's own Pos.
    SingleInstance = true;

    var
        Log: Codeunit "LT PnF FL Log";
        LastDayNo: Integer;
        StartDayNo: Integer;
        NoRows: Boolean;
        EffectKind: Integer;
        ErrorTrigger: Text;
        ErrorNth: Integer;
        ErrorCalls: Integer;
        ErrorKind: Integer;

    // Also ends SetNoRows, SetEffect and SetErrorAt.
    procedure SetDays(NewLastDayNo: Integer; NewStartDayNo: Integer)
    begin
        LastDayNo := NewLastDayNo;
        StartDayNo := NewStartDayNo;
        NoRows := false;
        EffectKind := 0;
        ErrorTrigger := '';
    end;

    // Review round 5 of al-runner PR 10521: the Nth call from now of Trigger (F: the part's OnFindRecord, N: its OnNextRecord, R: its
    // OnAfterGetRecord, X: page extension 89358's OnAfterGetRecord) raises 'WD <Trigger> error on day <day>' once ('' ends it).
    // Also sets the kind of that error back to Error.
    procedure SetErrorAt(NewErrorTrigger: Text; NewErrorNth: Integer)
    begin
        ErrorTrigger := NewErrorTrigger;
        ErrorNth := NewErrorNth;
        ErrorCalls := 0;
        ErrorKind := 0;
    end;

    // Review round 6 of al-runner PR 10521: the error of SetErrorAt is a TestField (12) or a FieldError (14) of the effects of page
    // extension 89358 in place of the Error (0); from review round 7 also a Get (13) of a row that does not exist.
    procedure SetErrorKind(NewErrorKind: Integer)
    begin
        ErrorKind := NewErrorKind;
    end;

    procedure ErrorIfAt(Which: Text; Day: Integer)
    var
        Row: Record "LT PnF FL Row";
    begin
        if Which <> ErrorTrigger then
            exit;
        ErrorCalls += 1;
        if ErrorCalls <> ErrorNth then
            exit;
        ErrorTrigger := '';
        Row.Init();
        Row.Id := 7;
        case ErrorKind of
            12:
                Row.TestField(Name);
            13:
                Row.Get(-7);
            14:
                Row.FieldError(Name, 'is wrong');
        end;
        Error('WD %1 error on day %2', Which, Day);
    end;

    // Every Find finds nothing until the next SetDays.
    procedure SetNoRows(NewNoRows: Boolean)
    begin
        NoRows := NewNoRows;
    end;

    // What OnAfterGetRecord of page extension 89358 does (0: logs only, 1: changes Rec, 2: inserts a stored row), until the next
    // SetDays; kinds 3 to 9 (an error, a stored row and a Commit, CurrPage.Update(false), an error a TryFunction catches, a Message, a
    // report run, a read of CurrPage.Editable) run once, at the next read, which sets the kind back to 0, as do 10 to 19 (see the
    // extension: report layouts, TestField, Get, FieldError, and from review round 6 a failed FindFirst, Modify, Delete, relation check,
    // Rename, GetBySystemId, ChangeCompany, relation to the Field table, IsolatedStorage.Delete, CopyCompany and a relation whose
    // where() names the whole key).
    procedure SetEffect(NewEffectKind: Integer)
    begin
        EffectKind := NewEffectKind;
    end;

    procedure Effect(): Integer
    begin
        exit(EffectKind);
    end;

    procedure DayNo(Day: Date): Integer
    begin
        if Day = 0D then
            exit(0);
        exit(Day - 20291231D);
    end;

    local procedure FirstDay(): Date
    begin
        exit(20300101D);
    end;

    local procedure LastDay(): Date
    begin
        if LastDayNo = 0 then
            exit(20300301D);
        exit(20291231D + LastDayNo);
    end;

    local procedure StartDay(): Date
    begin
        if StartDayNo = 0 then
            exit(20300130D);
        exit(20291231D + StartDayNo);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := StartDay();
        ErrorIfAt('F', DayNo(Pos));
        if NoRows then begin
            Log.Add('F(' + Which + ')=N:' + Format(DayNo(Pos)));
            exit(false);
        end;
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (Pos >= FirstDay()) and (Pos <= LastDay());
                    '>':
                        if Pos < LastDay() then begin
                            Pos := Pos + 1;
                            Found := true;
                        end;
                    '<':
                        if Pos > FirstDay() then begin
                            Pos := Pos - 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            Pos := FirstDay();
                            Found := true;
                        end;
                    '+':
                        begin
                            Pos := LastDay();
                            Found := true;
                        end;
                end;
        if Found then
            Fill(Row, Pos);
        Log.Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        Target: Date;
        Result: Integer;
    begin
        if Row.Day <> Pos then
            Pos := Row.Day;
        ErrorIfAt('N', DayNo(Pos));
        Target := Pos + Steps;
        if Target < FirstDay() then
            Target := FirstDay();
        if Target > LastDay() then
            Target := LastDay();
        Result := Target - Pos;
        if Result <> 0 then begin
            Pos := Target;
            Fill(Row, Pos);
        end;
        Log.Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        ErrorIfAt('R', DayNo(Row.Day));
        Pos := Row.Day;
        Log.Add('R' + Format(DayNo(Row.Day)));
    end;

    procedure LogRefill(HostCode: Code[10]; Pos: Date)
    begin
        Log.Add('U(' + HostCode + '):' + Format(DayNo(Pos)));
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if not Row.Get(Day) then begin
            Row.Init();
            Row.Day := Day;
            Row."Day No." := DayNo(Day);
            Row.Insert();
        end;
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}

page 89317 "TP FL Wide Day List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;
}

// The day list of writer WD with a descending view (second review of al-runner PR 9967).
page 89325 "TP FL Wide Day List Desc"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Day) order(descending);
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;
}

page 89318 "TP FL Wide Day Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 89319 "TP FL Wide Day Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;
}

// Writer WD, al-runner issue 10469: the day list with close triggers.
// local object: its OnQueryClosePage and OnClosePage are what the tests check.
page 89326 "TP FL Wide Day Close List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;
}

// Writer WD, al-runner issue 10469: the day host with close triggers and a control whose OnValidate refills the part.
// local object: its OnQueryClosePage and OnClosePage are what the tests check.
page 89327 "TP FL Wide Day Close Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "TP FL Wide Day Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('HQ');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('HC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

// Writer WD, al-runner issue 10469: the day host with no close trigger of its own; page extension 89328 adds OnClosePage.
// local object: page extension 89328 extends it, and its close is what the tests check.
page 89329 "TP FL Wide Day Ext Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "TP FL Wide Day Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    protected var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

// Writer WD, al-runner issue 10469: OnClosePage of a page extension logs XC; its OnAfterValidate of the refill control logs XV.
// local object: its OnClosePage is what the tests check.
pageextension 89328 "TP FL Wide Day Ext Host Close" extends "TP FL Wide Day Ext Host"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('XC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10469: the day part with close triggers.
// local object: its OnQueryClosePage and OnClosePage are what the tests check.
page 89331 "TP FL Wide Day Close Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('PQ');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('PC');
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10469: a host of the day part with close triggers; no close trigger of its own.
// local object: the host of part 89331, whose close triggers the tests check.
page 89332 "TP FL Wide Day Close Part Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Close Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;
}

// Writer WD, al-runner issue 10469: the value the refill control of the hosts sets; R refills the part.
// local object: the enum page variable behind the refill control, as a period type control is.
enum 89333 "TP FL Wide Day Refill Code"
{
    Extensible = false;

    value(0; " ") { }
    value(1; R) { }
}

// Writer WD, al-runner issue 10469: the day part again, for page extension 89335.
// local object: page extension 89335 extends it.
page 89334 "TP FL Wide Day Read Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10469: OnAfterGetRecord of a page extension of the part logs XR after each read of a row.
// local object: its OnAfterGetRecord is what the tests check.
pageextension 89335 "TP FL Wide Day Read Part Ext" extends "TP FL Wide Day Read Part"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('XR');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10469: a host of the part of page extension 89335 with a control whose OnValidate refills the
// part; no close trigger of its own. Page extension 89337 adds OnAfterValidate of that control and OnClosePage.
// local object: page extension 89337 extends it.
page 89336 "TP FL Wide Day Read Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "TP FL Wide Day Read Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

// Writer WD, al-runner issue 10469: OnAfterValidate of the refill control logs XV; OnClosePage logs XC.
// local object: its triggers are what the tests check.
pageextension 89337 "TP FL Wide Day Read Host Ext" extends "TP FL Wide Day Read Host"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('XC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10469: the day list with OnQueryClosePage only.
// local object: its OnQueryClosePage is what the tests check.
page 89338 "TP FL Wide Day Query List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
        exit(true);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;
}

// Writer WD, al-runner issue 10469: the day list with OnClosePage only.
// local object: its OnClosePage is what the tests check.
page 89339 "TP FL Wide Day OnClose List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;
}

// Writer WD, al-runner issue 10469: a host of the day part with OnQueryClosePage only.
// local object: its OnQueryClosePage is what the tests check.
page 89340 "TP FL Wide Day Query Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('HQ');
        exit(true);
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10469: a host of the day part with OnClosePage only.
// local object: its OnClosePage is what the tests check.
page 89341 "TP FL Wide Day OnClose Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnClosePage()
    begin
        Log.Add('HC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10469: the day part with OnQueryClosePage only.
// local object: its OnQueryClosePage is what the tests check.
page 89342 "TP FL Wide Day Query Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('PQ');
        exit(true);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10469: a host of part 89342; no close trigger of its own.
// local object: the host of part 89342, whose close trigger the tests check.
page 89343 "TP FL Wide Day Query Part Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Query Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;
}

// Writer WD, al-runner issue 10469: the day part with OnClosePage only.
// local object: its OnClosePage is what the tests check.
page 89344 "TP FL Wide Day OnClose Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    trigger OnClosePage()
    begin
        Log.Add('PC');
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Log: Codeunit "LT PnF FL Log";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10469: a host of part 89344; no close trigger of its own.
// local object: the host of part 89344, whose close trigger the tests check.
page 89345 "TP FL Wide Day OnClosePartHost"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day OnClose Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;
}

// Writer WD, al-runner issue 10469: a host with its own close triggers over the part with its own (page 89331).
// local object: its OnQueryClosePage and OnClosePage, with those of its part, are what the tests check.
page 89346 "TP FL Wide Day Both Close Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TP FL Wide Day Close Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('HQ');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('HC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10515: the day part of page extension 89335 again, for page extension 89348.
// local object: page extension 89348 extends it.
page 89347 "TP FL Wide Day Field Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10515: OnAfterGetRecord of a page extension of the part fills a Decimal page variable shown in a
// control the extension adds, from a codeunit, and logs XR after each read of a row.
// local object: its control and OnAfterGetRecord are what the tests check.
pageextension 89348 "TP FL Wide Day Field Part Ext" extends "TP FL Wide Day Field Part"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtDay; ExtDay) { ApplicationArea = All; Caption = 'Ext Day'; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtDay := Walker.DayNo(Rec.Day);
        Log.Add('XR');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        ExtDay: Decimal;
}

// Writer WD, al-runner issue 10515: page 89336 again, over the part of page extension 89348. Page extension 89354 adds
// OnAfterValidate of the refill control and OnClosePage, as page extension 89337 does.
// local object: page extension 89354 extends it.
page 89349 "TP FL Wide Day Field Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "TP FL Wide Day Field Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

// Writer WD, al-runner issue 10515: OnAfterValidate of the refill control logs XV; OnClosePage logs XC.
// local object: its triggers are what the tests check.
pageextension 89354 "TP FL Wide Day Field Host Ext" extends "TP FL Wide Day Field Host"
{
    layout
    {
        modify(RefillCode)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('XV');
            end;
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('XC');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
}

// Writer WD, al-runner issue 10515, review round 2 of al-runner PR 10521: the day part again, for page extension 89358.
// local object: page extension 89358 extends it.
page 89357 "TP FL Wide Day Effect Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP FL Wide Day Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// Writer WD, al-runner issue 10515, review round 2 of al-runner PR 10521: OnAfterGetRecord of a page extension of the part that,
// as the walker says, only logs XE (0), also changes the shared Rec's Day No. (1), or also inserts a stored row (2). Review round 3:
// once, at the next read, raises an error (3), inserts a stored row and commits (4), asks CurrPage.Update(false) (5), raises an
// error a TryFunction catches and logs XT (6), shows a Message (7), runs report 89361 (8), or logs CurrPage.Editable as XG0/XG1 (9).
// Review round 4: runs report 89362 (10) or 89363 (11). Review round 5: a TestField (12), a Get (13) or a FieldError (14) that fails,
// and the walker's SetErrorAt('X', N) error at its Nth read.
// local object: what its OnAfterGetRecord does is what the tests check.
pageextension 89358 "TP FL Wide Day Effect Part Ext" extends "TP FL Wide Day Effect Part"
{
    trigger OnAfterGetRecord()
    var
        Row: Record "LT PnF FL Row";
        StorageValue: Text;
        Kind: Integer;
    begin
        Walker.ErrorIfAt('X', Rec."Day No.");
        Kind := Walker.Effect();
        case Kind of
            1:
                Rec."Day No." := Rec."Day No." + 100;
            2:
                begin
                    Row.Init();
                    Row.Id := Row.Count() + 1;
                    Row.Name := Format(Rec."Day No.");
                    Row.Insert();
                end;
        end;
        if Kind >= 3 then begin
            Walker.SetEffect(0);
            case Kind of
                3:
                    Error('WD effect error on day %1', Rec."Day No.");
                4:
                    begin
                        Row.Init();
                        Row.Id := Row.Count() + 1;
                        Row.Name := 'C';
                        Row.Insert();
                        Commit();
                    end;
                5:
                    CurrPage.Update(false);
                6:
                    if not TryEffectError() then
                        Log.Add('XT');
                7:
                    Message('WD effect message on day %1', Rec."Day No.");
                8:
                    Report.Run(Report::"TP FL Wide Day Effect Report", false);
                9:
                    if CurrPage.Editable() then
                        Log.Add('XG1')
                    else
                        Log.Add('XG0');
                10:
                    Report.Run(Report::"TP FL Wide Day Rdlc Report", false);
                11:
                    Report.Run(Report::"TP FL Wide Day Word Report", false);
                12:
                    begin
                        Row.Init();
                        Row.Id := 7;
                        Row.TestField(Name);
                    end;
                13:
                    Row.Get(-7);
                14:
                    begin
                        Row.Init();
                        Row.Id := 7;
                        Row.FieldError(Name, 'is wrong');
                    end;
                // Review round 6 of al-runner PR 10521: other ways a row is not found.
                16:
                    begin
                        Row.SetRange(Id, -7);
                        Row.FindFirst();
                    end;
                17:
                    begin
                        Row.Init();
                        Row.Id := -7;
                        Row.Modify();
                    end;
                18:
                    begin
                        Row.Init();
                        Row.Id := -7;
                        Row.Delete();
                    end;
                19:
                    begin
                        Row.Init();
                        Row.Id := 7;
                        Row.Validate("Parent Id", -7);
                    end;
                20:
                    begin
                        Row.Init();
                        Row.Id := -7;
                        Row.Rename(-8);
                    end;
                21:
                    Row.GetBySystemId('{00000000-0000-0000-0000-000000000007}');
                22:
                    Row.ChangeCompany('NoSuchCompany');
                23:
                    begin
                        Row.Init();
                        Row.Id := 7;
                        Row.Validate("Field No", 99);
                    end;
                24:
                    IsolatedStorage.Delete('LT PnF missing key');
                27:
                    IsolatedStorage.Get('LT PnF missing key', StorageValue);
                28:
                    begin
                        Row.SetRange(Id, -7);
                        Row.FindLast();
                    end;
                29:
                    begin
                        Row.SetRange(Id, -7);
                        Row.FindSet();
                    end;
                30:
                    begin
                        Row.SetRange(Id, -7);
                        Row.Find('-');
                    end;
                31:
                    begin
                        Row.SetRange(Id, -7);
                        Row.Find('+');
                    end;
                25:
                    Database.CopyCompany('LT PnF No Such Company', 'LT PnF Copy Target');
                26:
                    begin
                        Row.Init();
                        Row.Id := 7;
                        Row.Validate("Named Row", 'NOPE');
                    end;
            end;
        end;
        Log.Add('XE');
    end;

    [TryFunction]
    local procedure TryEffectError()
    begin
        Error('WD caught effect error');
    end;

    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
}

// Writer WD, al-runner issue 10515, review round 2 of al-runner PR 10521: a host of the part of page extension 89358, as
// host 89336 without a page extension.
// local object: it holds part 89357.
page 89359 "TP FL Wide Day Effect Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RefillCode; RefillCode)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Format(RefillCode));
                    end;
                }
            }
            part(Lines; "TP FL Wide Day Effect Part")
            {
                ApplicationArea = All;
            }
        }
    }

    // Review round 5 of al-runner PR 10521: the host closed by CurrPage.Close() from its own action.
    actions
    {
        area(Processing)
        {
            action(CloseHost)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    var
        RefillCode: Enum "TP FL Wide Day Refill Code";
}

// Writer WD, al-runner issue 10515, review round 3 of al-runner PR 10521: the report page extension 89358 runs once (effect 8), without
// a request page; it logs XP.
// local object: the log is what the tests check.
report 89361 "TP FL Wide Day Effect Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('XP');
    end;
}

// Writer WD, review round 4 of al-runner PR 10521: a report that renders, by an RDLC layout, run by page extension 89358 (kind 10).
report 89362 "TP FL Wide Day Rdlc Report"
{
    UseRequestPage = false;
    DefaultRenderingLayout = WdRdlc;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 1));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }
        }
    }

    rendering
    {
        layout(WdRdlc)
        {
            Type = RDLC;
            LayoutFile = './testpage/PnF06WideDayRdlc.rdlc';
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('XPR');
    end;

    var
        ReqText: Text[50];
}

// Writer WD, review round 4 of al-runner PR 10521: a report that renders, by a Word layout, run by page extension 89358 (kind 11).
report 89363 "TP FL Wide Day Word Report"
{
    UseRequestPage = false;
    DefaultRenderingLayout = WdWord;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 1));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }
        }
    }

    rendering
    {
        layout(WdWord)
        {
            Type = Word;
            LayoutFile = './testpage/PnF06WideDayWord.docx';
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT PnF FL Log";
    begin
        Log.Add('XPW');
    end;

    var
        ReqText: Text[50];
}
