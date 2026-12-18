// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 64210 to 64215 and 64267 to 64272, codeunits 64216 to 64219, table extension 64220, part page 64221, pages 64223 to 64266 and 64273 to 64284, page extensions, test codeunit 64222 (writer Y67)
// Probe (al-runner NP lane probe R1, round 6): the trigger bodies around a failed save at TestPage.Close(). datatypes/testpage/close/LTY67CSLog.Codeunit.al measures the List
//   and Card with one set of trigger bodies (each trigger only logs; the table's OnModify raises Error). The cells here use the same flow (OpenEdit,
//   GoToRecord, SetValue of Name to a value that makes the table's OnModify raise, Close(), a field read, a second Close()) and change one fact at a
//   time, on a List and on a Card: G0 the baseline; G1 the page's OnModifyRecord (absent, exit(true) only, a codeunit procedure that logs, a write to
//   a global Integer, an assignment to a Rec field); G2 OnQueryClosePage (absent, exit(true) only, a codeunit that logs, exit(false), Error); G3
//   OnClosePage (absent, a codeunit that logs, a write to a global); the veto and the Error of G2 also with a save that succeeds; G4 the failing routine (a codeunit that raises, a write to another table, a
//   write and Commit before the raise); G5 where the error comes from (an OnBeforeModifyEvent subscriber, a table extension OnModify, a page
//   extension OnAfterValidate on Name that writes Note, with a failing and a clean save); G6 a part with Visible = false and with Visible = true that
//   logs in its OnClosePage; G7 the triggers delegate to a configuration codeunit (the shape of the CEM pages in pages/close-errors/CemFixtures.al;
//   the first Close() of a List and a Card with that shape is pinned by CemTestPageCloseTests.al, codeunit 99520: Card_Close_AfterEditTableRefuses,
//   List_Close_AfterEditTableRefuses, List_Close_AfterEdit_PageModifyRecordError, Card_Close_AfterEdit_PageModifyRecordError, List_Close_AfterEdit_QueryCloseError,
//   Card_Close_AfterEdit_QueryCloseError, List_Close_AfterEdit_ClosePageError, Card_Close_AfterEdit_ClosePageError; the second Close() is new here).
//   Each test asserts the code and, for an error of this file, the text of the first Close(), the trigger log, the stored row, a field read and the
//   second Close(). The error text of BC itself (such as TestPageNotOpened) is not asserted, only its code (Group E asserts the text too). Group E (GE_*, tables 64267 to 64272 and their pages): the same flow as G0 on a List and a Card (the log of each test is filtered to the lines of its own cell, tagged E1 to E6), with the table OnModify TestField(Note), FieldError(Name), Error(ErrorInfo), a Get of a missing row of another table, Error(''); and a New() with the key set to the existing key R1.
// Results: see the Expect lines of each test. Claim: the name of each test and its Expect lines are its claim; the tests of G0 to G7 carry no separate CLAIM line; the tests of Group E (GE_, at the end of the codeunit) carry one.
// BC versions: values measured on BC 29.0 (local container); 27.5 and 28.5 come from the CI run of the pull request that added these tests

// local object: the baseline table, its OnModify raises Error directly
table 64210 "LT Y67 CB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('CB table modify refused for %1.', Rec."Code");
    end;
}

// local object: OnModify calls a codeunit that raises
table 64211 "LT Y67 CB Row Helper"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CB Log";
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Helper.Fail(Rec."Code");
    end;
}

// local object: OnModify writes another table and then raises
table 64212 "LT Y67 CB Row Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CB Log";
        Other: Record "LT Y67 CB Other";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then begin
            Other."Code" := Rec."Code";
            Other.Insert();
            Error('CB table modify refused for %1.', Rec."Code");
        end;
    end;
}

// local object: OnModify writes another table, calls Commit and then raises
table 64213 "LT Y67 CB Row Commit"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CB Log";
        Other: Record "LT Y67 CB Other";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then begin
            Other."Code" := Rec."Code";
            Other.Insert();
            Commit();
            Error('CB table modify refused for %1.', Rec."Code");
        end;
    end;
}

// local object: the table that the OnModify of two row tables writes
table 64214 "LT Y67 CB Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: the shape of the corpus CEM pages: every trigger delegates to a configuration codeunit (pinned first Close(): CEM TestPage Close Tests 99520)
table 64215 "LT Y67 CB Row Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        Cfg.TableModify(Rec);
    end;
}

// local object: the log of the objects below (a SingleInstance codeunit is used by one test codeunit only)
codeunit 64216 "LT Y67 CB Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;
}

// local object: a codeunit that the triggers call, once to log and once to raise
codeunit 64217 "LT Y67 CB Helper"
{
    procedure Note(What: Text)
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('helper ' + What);
    end;

    procedure Fail(RowCode: Code[10])
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('helper fail ' + RowCode);
        Error('CB helper refused for %1.', RowCode);
    end;
}

// local object: the configuration codeunit of the delegating shape (the triggers of the Cfg pages and table call it)
codeunit 64218 "LT Y67 CB Cfg"
{
    procedure TableModify(var Rec: Record "LT Y67 CB Row Cfg")
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('T-mod ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('CB cfg table modify refused for %1.', Rec."Code");
    end;

    procedure PageModify(var Rec: Record "LT Y67 CB Row Cfg"): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('M-page ' + Rec.Name);
        exit(true);
    end;

    procedure QueryClose(CloseAction: Action; var Rec: Record "LT Y67 CB Row Cfg"): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('Q-page ' + Format(CloseAction));
        exit(true);
    end;

    procedure PageClosed(var Rec: Record "LT Y67 CB Row Cfg")
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('C-page ' + Rec."Code");
    end;
}

// local object: a subscriber to OnBeforeModifyEvent of the baseline table that raises for one name, while the table's own OnModify is clean for it
codeunit 64219 "LT Y67 CB Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT Y67 CB Row", OnBeforeModifyEvent, '', false, false)]
    local procedure OnBeforeModifyRow(var Rec: Record "LT Y67 CB Row"; var xRec: Record "LT Y67 CB Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        if Rec.Name = 'FAILSUB' then begin
            Log.Add('subscriber ' + Rec."Code");
            Error('CB subscriber refused for %1.', Rec."Code");
        end;
    end;
}

// local object: a table extension whose OnModify raises for one name that the base table's OnModify accepts
tableextension 64220 "LT Y67 CB Row Ext" extends "LT Y67 CB Row"
{
    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        if Rec.Name = 'FAILEXT' then begin
            Log.Add('ext modify ' + Rec."Code");
            Error('CB extension refused for %1.', Rec."Code");
        end;
    end;
}

// local object: a part page that logs when it opens and closes, hosted by pages with the part hidden or shown
page 64221 "LT Y67 CB Part"
{
    PageType = ListPart;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('part open');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('part close');
    end;
}

// local object: the baseline page: the probe bodies of OnOpenPage, OnModifyRecord, OnQueryClosePage and OnClosePage
page 64223 "LT Y67 CB P01 G0BaselineList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the baseline page: the probe bodies of OnOpenPage, OnModifyRecord, OnQueryClosePage and OnClosePage
page 64224 "LT Y67 CB P02 G0BaselineCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64225 "LT Y67 CB P03 G1MrAbsentList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64226 "LT Y67 CB P04 G1MrAbsentCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64227 "LT Y67 CB P05 G1MrExitOnlyLis"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64228 "LT Y67 CB P06 G1MrExitOnlyCar"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64229 "LT Y67 CB P07 G1MrHelperLogsL"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('page modify ' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64230 "LT Y67 CB P08 G1MrHelperLogsC"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('page modify ' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64231 "LT Y67 CB P09 G1MrWritesGloba"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Counter += 1;
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;

    var
        Counter: Integer;
}

// local object: the page with one changed fact is the cell under test
page 64232 "LT Y67 CB P10 G1MrWritesGloba"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Counter += 1;
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;

    var
        Counter: Integer;
}

// local object: the page with one changed fact is the cell under test
page 64233 "LT Y67 CB P11 G1MrAssignsRecF"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Rec.Note := 'PMR';
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64234 "LT Y67 CB P12 G1MrAssignsRecF"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Rec.Note := 'PMR';
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64235 "LT Y67 CB P13 G2QcAbsentList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64236 "LT Y67 CB P14 G2QcAbsentCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64237 "LT Y67 CB P15 G2QcExitOnlyLis"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64238 "LT Y67 CB P16 G2QcExitOnlyCar"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64239 "LT Y67 CB P17 G2QcHelperLogsL"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64240 "LT Y67 CB P18 G2QcHelperLogsC"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('queryclose ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64241 "LT Y67 CB P19 G2QcVetoList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose veto ' + Format(CloseAction));
        exit(false);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64242 "LT Y67 CB P20 G2QcVetoCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose veto ' + Format(CloseAction));
        exit(false);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64243 "LT Y67 CB P21 G2QcErrorList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose error ' + Format(CloseAction));
        Error('CB query close refused.');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64244 "LT Y67 CB P22 G2QcErrorCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose error ' + Format(CloseAction));
        Error('CB query close refused.');
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64245 "LT Y67 CB P23 G3CpAbsentList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;
}

// local object: the page with one changed fact is the cell under test
page 64246 "LT Y67 CB P24 G3CpAbsentCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;
}

// local object: the page with one changed fact is the cell under test
page 64247 "LT Y67 CB P25 G3CpHelperLogsL"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64248 "LT Y67 CB P26 G3CpHelperLogsC"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Helper: Codeunit "LT Y67 CB Helper";
    begin
        Helper.Note('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64249 "LT Y67 CB P27 G3CpWritesGloba"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Counter += 1;
    end;

    var
        Counter: Integer;
}

// local object: the page with one changed fact is the cell under test
page 64250 "LT Y67 CB P28 G3CpWritesGloba"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Counter += 1;
    end;

    var
        Counter: Integer;
}

// local object: the page with one changed fact is the cell under test
page 64251 "LT Y67 CB P29 G4TableCallsFai"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row Helper";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64252 "LT Y67 CB P30 G4TableCallsFai"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row Helper";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64253 "LT Y67 CB P31 G4TableWritesOt"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row Other";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64254 "LT Y67 CB P32 G4TableWritesOt"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row Other";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64255 "LT Y67 CB P33 G4TableCommitsT"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row Commit";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64256 "LT Y67 CB P34 G4TableCommitsT"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row Commit";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page of the page extension that adds an OnAfterValidate on Name
page 64257 "LT Y67 CB P35 G5ExtList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: a page extension whose OnAfterValidate on Name writes Note
pageextension 64258 "LT Y67 CB Ext List" extends "LT Y67 CB P35 G5ExtList"
{
    layout
    {
        modify(Name)
        {
            trigger OnAfterValidate()
            begin
                Rec.Note := 'EXTNOTE';
            end;
        }
    }
}

// local object: the page of the page extension that adds an OnAfterValidate on Name
page 64259 "LT Y67 CB P36 G5ExtCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: a page extension whose OnAfterValidate on Name writes Note
pageextension 64260 "LT Y67 CB Ext Card" extends "LT Y67 CB P36 G5ExtCard"
{
    layout
    {
        modify(Name)
        {
            trigger OnAfterValidate()
            begin
                Rec.Note := 'EXTNOTE';
            end;
        }
    }
}

// local object: the page with one changed fact is the cell under test
page 64261 "LT Y67 CB P37 G6PartHiddenLis"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Hosted; "LT Y67 CB Part")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64262 "LT Y67 CB P38 G6PartHiddenCar"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Hosted; "LT Y67 CB Part")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64263 "LT Y67 CB P39 G6PartShownList"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Hosted; "LT Y67 CB Part")
            {
                ApplicationArea = All;
                Visible = true;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page with one changed fact is the cell under test
page 64264 "LT Y67 CB P40 G6PartShownCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Hosted; "LT Y67 CB Part")
            {
                ApplicationArea = All;
                Visible = true;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: every trigger delegates to a configuration codeunit (the shape of the CEM pages)
page 64265 "LT Y67 CB P41 G7CfgDelegating"
{
    PageType = List;
    SourceTable = "LT Y67 CB Row Cfg";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        exit(Cfg.PageModify(Rec));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        exit(Cfg.QueryClose(CloseAction, Rec));
    end;

    trigger OnClosePage()
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        Cfg.PageClosed(Rec);
    end;
}

// local object: every trigger delegates to a configuration codeunit (the shape of the CEM pages)
page 64266 "LT Y67 CB P42 G7CfgDelegating"
{
    PageType = Card;
    SourceTable = "LT Y67 CB Row Cfg";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        exit(Cfg.PageModify(Rec));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        exit(Cfg.QueryClose(CloseAction, Rec));
    end;

    trigger OnClosePage()
    var
        Cfg: Codeunit "LT Y67 CB Cfg";
    begin
        Cfg.PageClosed(Rec);
    end;
}


codeunit 64222 "LT Y67 CB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(TableNo: Integer)
    var
        Ref: RecordRef;
        Other: Record "LT Y67 CB Other";
        Log: Codeunit "LT Y67 CB Log";
    begin
        Ref.Open(TableNo);
        Ref.DeleteAll();
        Other.DeleteAll();
        Commit();
        Ref.Init();
        Ref.Field(1).Value := 'R1';
        Ref.Field(2).Value := 'start';
        Ref.Field(3).Value := '';
        Ref.Insert(false);
        Commit();
        Log.Take();
    end;

    // The text of an error is shown only when this file raised it (code TestWrapped or a text starting with CB); BC's own texts are language dependent.
    local procedure Err(): Text
    var
        Result: Text;
    begin
        if (GetLastErrorCode() = 'TestWrapped') or GetLastErrorText().StartsWith('CB ') then
            Result := GetLastErrorText() + '|' + GetLastErrorCode()
        else
            Result := '|' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure Names(TableNo: Integer): Text
    var
        Ref: RecordRef;
        Result: Text;
    begin
        Ref.Open(TableNo);
        if Ref.FindSet() then
            repeat
                Result += Format(Ref.Field(1).Value) + '=' + Format(Ref.Field(2).Value) + '/' + Format(Ref.Field(3).Value) + ' ';
            until Ref.Next() = 0;
        exit(Result);
    end;

    local procedure OtherRows(): Integer
    var
        Other: Record "LT Y67 CB Other";
    begin
        exit(Other.Count());
    end;

    [TryFunction]
    local procedure TryRead_G0_Baseline_List(var P: TestPage "LT Y67 CB P01 G0BaselineList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G0_Baseline_List(var P: TestPage "LT Y67 CB P01 G0BaselineList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G0_Baseline_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G0_Baseline_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrAbsent_List(var P: TestPage "LT Y67 CB P03 G1MrAbsentList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrAbsent_List(var P: TestPage "LT Y67 CB P03 G1MrAbsentList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrAbsent_Card(var P: TestPage "LT Y67 CB P04 G1MrAbsentCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrAbsent_Card(var P: TestPage "LT Y67 CB P04 G1MrAbsentCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrExitOnly_List(var P: TestPage "LT Y67 CB P05 G1MrExitOnlyLis"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrExitOnly_List(var P: TestPage "LT Y67 CB P05 G1MrExitOnlyLis")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrExitOnly_Card(var P: TestPage "LT Y67 CB P06 G1MrExitOnlyCar"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrExitOnly_Card(var P: TestPage "LT Y67 CB P06 G1MrExitOnlyCar")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrHelperLogs_List(var P: TestPage "LT Y67 CB P07 G1MrHelperLogsL"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrHelperLogs_List(var P: TestPage "LT Y67 CB P07 G1MrHelperLogsL")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrHelperLogs_Card(var P: TestPage "LT Y67 CB P08 G1MrHelperLogsC"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrHelperLogs_Card(var P: TestPage "LT Y67 CB P08 G1MrHelperLogsC")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrWritesGlobal_List(var P: TestPage "LT Y67 CB P09 G1MrWritesGloba"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrWritesGlobal_List(var P: TestPage "LT Y67 CB P09 G1MrWritesGloba")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrWritesGlobal_Card(var P: TestPage "LT Y67 CB P10 G1MrWritesGloba"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrWritesGlobal_Card(var P: TestPage "LT Y67 CB P10 G1MrWritesGloba")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrAssignsRecField_List(var P: TestPage "LT Y67 CB P11 G1MrAssignsRecF"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrAssignsRecField_List(var P: TestPage "LT Y67 CB P11 G1MrAssignsRecF")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G1_MrAssignsRecField_Card(var P: TestPage "LT Y67 CB P12 G1MrAssignsRecF"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G1_MrAssignsRecField_Card(var P: TestPage "LT Y67 CB P12 G1MrAssignsRecF")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcAbsent_List(var P: TestPage "LT Y67 CB P13 G2QcAbsentList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcAbsent_List(var P: TestPage "LT Y67 CB P13 G2QcAbsentList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcAbsent_Card(var P: TestPage "LT Y67 CB P14 G2QcAbsentCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcAbsent_Card(var P: TestPage "LT Y67 CB P14 G2QcAbsentCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcExitOnly_List(var P: TestPage "LT Y67 CB P15 G2QcExitOnlyLis"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcExitOnly_List(var P: TestPage "LT Y67 CB P15 G2QcExitOnlyLis")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcExitOnly_Card(var P: TestPage "LT Y67 CB P16 G2QcExitOnlyCar"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcExitOnly_Card(var P: TestPage "LT Y67 CB P16 G2QcExitOnlyCar")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcHelperLogs_List(var P: TestPage "LT Y67 CB P17 G2QcHelperLogsL"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcHelperLogs_List(var P: TestPage "LT Y67 CB P17 G2QcHelperLogsL")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcHelperLogs_Card(var P: TestPage "LT Y67 CB P18 G2QcHelperLogsC"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcHelperLogs_Card(var P: TestPage "LT Y67 CB P18 G2QcHelperLogsC")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcVeto_List(var P: TestPage "LT Y67 CB P19 G2QcVetoList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcVeto_List(var P: TestPage "LT Y67 CB P19 G2QcVetoList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcVeto_Card(var P: TestPage "LT Y67 CB P20 G2QcVetoCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcVeto_Card(var P: TestPage "LT Y67 CB P20 G2QcVetoCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcError_List(var P: TestPage "LT Y67 CB P21 G2QcErrorList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcError_List(var P: TestPage "LT Y67 CB P21 G2QcErrorList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcError_Card(var P: TestPage "LT Y67 CB P22 G2QcErrorCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcError_Card(var P: TestPage "LT Y67 CB P22 G2QcErrorCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcVeto_CleanSave_List(var P: TestPage "LT Y67 CB P19 G2QcVetoList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcVeto_CleanSave_List(var P: TestPage "LT Y67 CB P19 G2QcVetoList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcVeto_CleanSave_Card(var P: TestPage "LT Y67 CB P20 G2QcVetoCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcVeto_CleanSave_Card(var P: TestPage "LT Y67 CB P20 G2QcVetoCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcError_CleanSave_List(var P: TestPage "LT Y67 CB P21 G2QcErrorList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcError_CleanSave_List(var P: TestPage "LT Y67 CB P21 G2QcErrorList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G2_QcError_CleanSave_Card(var P: TestPage "LT Y67 CB P22 G2QcErrorCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G2_QcError_CleanSave_Card(var P: TestPage "LT Y67 CB P22 G2QcErrorCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpAbsent_List(var P: TestPage "LT Y67 CB P23 G3CpAbsentList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpAbsent_List(var P: TestPage "LT Y67 CB P23 G3CpAbsentList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpAbsent_Card(var P: TestPage "LT Y67 CB P24 G3CpAbsentCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpAbsent_Card(var P: TestPage "LT Y67 CB P24 G3CpAbsentCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpHelperLogs_List(var P: TestPage "LT Y67 CB P25 G3CpHelperLogsL"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpHelperLogs_List(var P: TestPage "LT Y67 CB P25 G3CpHelperLogsL")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpHelperLogs_Card(var P: TestPage "LT Y67 CB P26 G3CpHelperLogsC"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpHelperLogs_Card(var P: TestPage "LT Y67 CB P26 G3CpHelperLogsC")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpWritesGlobal_List(var P: TestPage "LT Y67 CB P27 G3CpWritesGloba"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpWritesGlobal_List(var P: TestPage "LT Y67 CB P27 G3CpWritesGloba")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G3_CpWritesGlobal_Card(var P: TestPage "LT Y67 CB P28 G3CpWritesGloba"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G3_CpWritesGlobal_Card(var P: TestPage "LT Y67 CB P28 G3CpWritesGloba")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableCallsFailingCodeunit_List(var P: TestPage "LT Y67 CB P29 G4TableCallsFai"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableCallsFailingCodeunit_List(var P: TestPage "LT Y67 CB P29 G4TableCallsFai")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableCallsFailingCodeunit_Card(var P: TestPage "LT Y67 CB P30 G4TableCallsFai"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableCallsFailingCodeunit_Card(var P: TestPage "LT Y67 CB P30 G4TableCallsFai")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableWritesOtherThenRaises_List(var P: TestPage "LT Y67 CB P31 G4TableWritesOt"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableWritesOtherThenRaises_List(var P: TestPage "LT Y67 CB P31 G4TableWritesOt")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableWritesOtherThenRaises_Card(var P: TestPage "LT Y67 CB P32 G4TableWritesOt"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableWritesOtherThenRaises_Card(var P: TestPage "LT Y67 CB P32 G4TableWritesOt")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableCommitsThenRaises_List(var P: TestPage "LT Y67 CB P33 G4TableCommitsT"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableCommitsThenRaises_List(var P: TestPage "LT Y67 CB P33 G4TableCommitsT")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G4_TableCommitsThenRaises_Card(var P: TestPage "LT Y67 CB P34 G4TableCommitsT"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G4_TableCommitsThenRaises_Card(var P: TestPage "LT Y67 CB P34 G4TableCommitsT")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_SubscriberRaises_List(var P: TestPage "LT Y67 CB P01 G0BaselineList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_SubscriberRaises_List(var P: TestPage "LT Y67 CB P01 G0BaselineList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_SubscriberRaises_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_SubscriberRaises_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_TableExtensionRaises_List(var P: TestPage "LT Y67 CB P01 G0BaselineList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_TableExtensionRaises_List(var P: TestPage "LT Y67 CB P01 G0BaselineList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_TableExtensionRaises_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_TableExtensionRaises_Card(var P: TestPage "LT Y67 CB P02 G0BaselineCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_PageExtensionAfterValidateWritesNote_FailingSave_List(var P: TestPage "LT Y67 CB P35 G5ExtList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_List(var P: TestPage "LT Y67 CB P35 G5ExtList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_PageExtensionAfterValidateWritesNote_CleanSave_List(var P: TestPage "LT Y67 CB P35 G5ExtList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_List(var P: TestPage "LT Y67 CB P35 G5ExtList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_PageExtensionAfterValidateWritesNote_FailingSave_Card(var P: TestPage "LT Y67 CB P36 G5ExtCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_Card(var P: TestPage "LT Y67 CB P36 G5ExtCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G5_PageExtensionAfterValidateWritesNote_CleanSave_Card(var P: TestPage "LT Y67 CB P36 G5ExtCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_Card(var P: TestPage "LT Y67 CB P36 G5ExtCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G6_PartHidden_List(var P: TestPage "LT Y67 CB P37 G6PartHiddenLis"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G6_PartHidden_List(var P: TestPage "LT Y67 CB P37 G6PartHiddenLis")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G6_PartHidden_Card(var P: TestPage "LT Y67 CB P38 G6PartHiddenCar"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G6_PartHidden_Card(var P: TestPage "LT Y67 CB P38 G6PartHiddenCar")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G6_PartShown_List(var P: TestPage "LT Y67 CB P39 G6PartShownList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G6_PartShown_List(var P: TestPage "LT Y67 CB P39 G6PartShownList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G6_PartShown_Card(var P: TestPage "LT Y67 CB P40 G6PartShownCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G6_PartShown_Card(var P: TestPage "LT Y67 CB P40 G6PartShownCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G7_CfgDelegating_List(var P: TestPage "LT Y67 CB P41 G7CfgDelegating"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G7_CfgDelegating_List(var P: TestPage "LT Y67 CB P41 G7CfgDelegating")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRead_G7_CfgDelegating_Card(var P: TestPage "LT Y67 CB P42 G7CfgDelegating"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_G7_CfgDelegating_Card(var P: TestPage "LT Y67 CB P42 G7CfgDelegating")
    begin
        P.Close();
    end;

    [Test]
    procedure G0_Baseline_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P01 G0BaselineList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G0_Baseline_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G0_Baseline_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G0_Baseline_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G0_Baseline_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P02 G0BaselineCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G0_Baseline_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G0_Baseline_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G0_Baseline_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrAbsent_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P03 G1MrAbsentList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrAbsent_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrAbsent_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrAbsent_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrAbsent_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P04 G1MrAbsentCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrAbsent_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrAbsent_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrAbsent_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrExitOnly_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P05 G1MrExitOnlyLis";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrExitOnly_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrExitOnly_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrExitOnly_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrExitOnly_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P06 G1MrExitOnlyCar";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrExitOnly_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrExitOnly_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrExitOnly_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrHelperLogs_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P07 G1MrHelperLogsL";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrHelperLogs_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrHelperLogs_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrHelperLogs_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;helper page modify FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrHelperLogs_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P08 G1MrHelperLogsC";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrHelperLogs_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrHelperLogs_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrHelperLogs_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;helper page modify FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrWritesGlobal_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P09 G1MrWritesGloba";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrWritesGlobal_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrWritesGlobal_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrWritesGlobal_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrWritesGlobal_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P10 G1MrWritesGloba";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrWritesGlobal_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrWritesGlobal_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrWritesGlobal_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrAssignsRecField_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P11 G1MrAssignsRecF";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrAssignsRecField_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrAssignsRecField_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrAssignsRecField_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G1_MrAssignsRecField_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P12 G1MrAssignsRecF";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G1_MrAssignsRecField_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G1_MrAssignsRecField_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G1_MrAssignsRecField_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcAbsent_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P13 G2QcAbsentList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcAbsent_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcAbsent_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcAbsent_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcAbsent_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P14 G2QcAbsentCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcAbsent_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcAbsent_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcAbsent_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcExitOnly_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P15 G2QcExitOnlyLis";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcExitOnly_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcExitOnly_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcExitOnly_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcExitOnly_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P16 G2QcExitOnlyCar";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcExitOnly_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcExitOnly_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcExitOnly_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcHelperLogs_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P17 G2QcHelperLogsL";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcHelperLogs_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcHelperLogs_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcHelperLogs_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcHelperLogs_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P18 G2QcHelperLogsC";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcHelperLogs_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcHelperLogs_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcHelperLogs_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcVeto_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P19 G2QcVetoList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcVeto_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcVeto_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcVeto_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcVeto_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P20 G2QcVetoCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcVeto_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcVeto_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcVeto_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcError_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P21 G2QcErrorList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcError_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcError_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcError_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcError_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P22 G2QcErrorCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcError_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcError_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcError_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcVeto_CleanSave_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P19 G2QcVetoList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcVeto_CleanSave_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcVeto_CleanSave_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcVeto_CleanSave_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose veto OK;');
        Observer.Expect('db after first close', 'R1=CLEANED/ ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcVeto_CleanSave_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P20 G2QcVetoCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcVeto_CleanSave_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcVeto_CleanSave_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcVeto_CleanSave_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose veto OK;');
        Observer.Expect('db after first close', 'R1=CLEANED/ ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcError_CleanSave_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P21 G2QcErrorList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcError_CleanSave_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcError_CleanSave_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcError_CleanSave_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', '|MissingUIHandler');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose error OK;');
        Observer.Expect('db after first close', 'R1=CLEANED/ ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G2_QcError_CleanSave_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P22 G2QcErrorCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G2_QcError_CleanSave_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G2_QcError_CleanSave_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G2_QcError_CleanSave_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', '|MissingUIHandler');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose error OK;');
        Observer.Expect('db after first close', 'R1=CLEANED/ ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpAbsent_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P23 G3CpAbsentList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpAbsent_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpAbsent_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpAbsent_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpAbsent_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P24 G3CpAbsentCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpAbsent_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpAbsent_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpAbsent_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpHelperLogs_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P25 G3CpHelperLogsL";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpHelperLogs_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpHelperLogs_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpHelperLogs_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpHelperLogs_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P26 G3CpHelperLogsC";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpHelperLogs_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpHelperLogs_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpHelperLogs_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpWritesGlobal_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P27 G3CpWritesGloba";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpWritesGlobal_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpWritesGlobal_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpWritesGlobal_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G3_CpWritesGlobal_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P28 G3CpWritesGloba";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G3_CpWritesGlobal_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G3_CpWritesGlobal_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G3_CpWritesGlobal_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableCallsFailingCodeunit_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Helper";
        P: TestPage "LT Y67 CB P29 G4TableCallsFai";
        Value: Text;
    begin
        Seed(64211);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableCallsFailingCodeunit_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64211));
        if TryRead_G4_TableCallsFailingCodeunit_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableCallsFailingCodeunit_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64211));
        Observer.Expect('first close', 'CB helper refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;helper fail R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableCallsFailingCodeunit_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Helper";
        P: TestPage "LT Y67 CB P30 G4TableCallsFai";
        Value: Text;
    begin
        Seed(64211);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableCallsFailingCodeunit_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64211));
        if TryRead_G4_TableCallsFailingCodeunit_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableCallsFailingCodeunit_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64211));
        Observer.Expect('first close', 'CB helper refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;helper fail R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableWritesOtherThenRaises_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Other";
        P: TestPage "LT Y67 CB P31 G4TableWritesOt";
        Value: Text;
    begin
        Seed(64212);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableWritesOtherThenRaises_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64212));
        Observer.Observe('other rows after first close', Format(OtherRows()));
        if TryRead_G4_TableWritesOtherThenRaises_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableWritesOtherThenRaises_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64212));
        Observer.Observe('other rows after second close', Format(OtherRows()));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('other rows after first close', '1');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Expect('other rows after second close', '1');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableWritesOtherThenRaises_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Other";
        P: TestPage "LT Y67 CB P32 G4TableWritesOt";
        Value: Text;
    begin
        Seed(64212);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableWritesOtherThenRaises_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64212));
        Observer.Observe('other rows after first close', Format(OtherRows()));
        if TryRead_G4_TableWritesOtherThenRaises_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableWritesOtherThenRaises_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64212));
        Observer.Observe('other rows after second close', Format(OtherRows()));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('other rows after first close', '1');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Expect('other rows after second close', '1');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableCommitsThenRaises_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Commit";
        P: TestPage "LT Y67 CB P33 G4TableCommitsT";
        Value: Text;
    begin
        Seed(64213);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableCommitsThenRaises_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64213));
        Observer.Observe('other rows after first close', Format(OtherRows()));
        if TryRead_G4_TableCommitsThenRaises_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableCommitsThenRaises_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64213));
        Observer.Observe('other rows after second close', Format(OtherRows()));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('other rows after first close', '1');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Expect('other rows after second close', '1');
        Observer.Verify();
    end;

    [Test]
    procedure G4_TableCommitsThenRaises_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Commit";
        P: TestPage "LT Y67 CB P34 G4TableCommitsT";
        Value: Text;
    begin
        Seed(64213);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G4_TableCommitsThenRaises_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64213));
        Observer.Observe('other rows after first close', Format(OtherRows()));
        if TryRead_G4_TableCommitsThenRaises_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G4_TableCommitsThenRaises_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64213));
        Observer.Observe('other rows after second close', Format(OtherRows()));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('other rows after first close', '1');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Expect('other rows after second close', '1');
        Observer.Verify();
    end;

    [Test]
    procedure G5_SubscriberRaises_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P01 G0BaselineList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILSUB');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_SubscriberRaises_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_SubscriberRaises_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_SubscriberRaises_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB subscriber refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILSUB;subscriber R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILSUB');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_SubscriberRaises_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P02 G0BaselineCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILSUB');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_SubscriberRaises_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_SubscriberRaises_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_SubscriberRaises_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB subscriber refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILSUB;subscriber R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILSUB');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_TableExtensionRaises_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P01 G0BaselineList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILEXT');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_TableExtensionRaises_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_TableExtensionRaises_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_TableExtensionRaises_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB extension refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILEXT;table modify R1 name=FAILEXT;ext modify R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILEXT');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_TableExtensionRaises_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P02 G0BaselineCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILEXT');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_TableExtensionRaises_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_TableExtensionRaises_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_TableExtensionRaises_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB extension refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILEXT;table modify R1 name=FAILEXT;ext modify R1;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILEXT');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_PageExtensionAfterValidateWritesNote_FailingSave_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P35 G5ExtList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Observer.Observe('note on page', P.Note.Value());
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_PageExtensionAfterValidateWritesNote_FailingSave_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('note on page', 'EXTNOTE');
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_PageExtensionAfterValidateWritesNote_CleanSave_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P35 G5ExtList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Observer.Observe('note on page', P.Note.Value());
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_PageExtensionAfterValidateWritesNote_CleanSave_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('note on page', 'EXTNOTE');
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose OK R1;close R1;');
        Observer.Expect('db after first close', 'R1=CLEANED/EXTNOTE ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/EXTNOTE ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_PageExtensionAfterValidateWritesNote_FailingSave_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P36 G5ExtCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Observer.Observe('note on page', P.Note.Value());
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_PageExtensionAfterValidateWritesNote_FailingSave_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_PageExtensionAfterValidateWritesNote_FailingSave_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('note on page', 'EXTNOTE');
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G5_PageExtensionAfterValidateWritesNote_CleanSave_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P36 G5ExtCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('CLEANED');
        Observer.Observe('note on page', P.Note.Value());
        Log.Add('before close');
        ClearLastError();
        if TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G5_PageExtensionAfterValidateWritesNote_CleanSave_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G5_PageExtensionAfterValidateWritesNote_CleanSave_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('note on page', 'EXTNOTE');
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=CLEANED;table modify R1 name=CLEANED;queryclose OK R1;close R1;');
        Observer.Expect('db after first close', 'R1=CLEANED/EXTNOTE ');
        Observer.Expect('field read', '|TestPageNotOpened');
        Observer.Expect('second close', '|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=CLEANED/EXTNOTE ');
        Observer.Verify();
    end;

    [Test]
    procedure G6_PartHidden_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P37 G6PartHiddenLis";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G6_PartHidden_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G6_PartHidden_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G6_PartHidden_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G6_PartHidden_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P38 G6PartHiddenCar";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G6_PartHidden_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G6_PartHidden_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G6_PartHidden_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G6_PartShown_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P39 G6PartShownList";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G6_PartShown_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G6_PartShown_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G6_PartShown_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;part open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G6_PartShown_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row";
        P: TestPage "LT Y67 CB P40 G6PartShownCard";
        Value: Text;
    begin
        Seed(64210);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G6_PartShown_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64210));
        if TryRead_G6_PartShown_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G6_PartShown_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64210));
        Observer.Expect('first close', 'CB table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;part open;before close;page modify R1 name=FAILMOD;table modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G7_CfgDelegating_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Cfg";
        P: TestPage "LT Y67 CB P41 G7CfgDelegating";
        Value: Text;
    begin
        Seed(64215);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G7_CfgDelegating_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64215));
        if TryRead_G7_CfgDelegating_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G7_CfgDelegating_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64215));
        Observer.Expect('first close', 'CB cfg table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;M-page FAILMOD;T-mod R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    [Test]
    procedure G7_CfgDelegating_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB Row Cfg";
        P: TestPage "LT Y67 CB P42 G7CfgDelegating";
        Value: Text;
    begin
        Seed(64215);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('before close');
        ClearLastError();
        if TryClose_G7_CfgDelegating_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', Err());
        Observer.Observe('log after first close', Log.Take());
        Observer.Observe('db after first close', Names(64215));
        if TryRead_G7_CfgDelegating_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', Err());
        if TryClose_G7_CfgDelegating_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', Err());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names(64215));
        Observer.Expect('first close', 'CB cfg table modify refused for R1.|TestWrapped');
        Observer.Expect('log after first close', 'open;before close;M-page FAILMOD;T-mod R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;

    // Group E: the error codes of the save. The log of each test is filtered to the lines of its own cell (see Own). Same flow as G0_Baseline (the List at G0_Baseline_List_SecondClose, the Card at G0_Baseline_Card_SecondClose); only the table's OnModify differs.
    // Unlike the tests above, the text and the code of every error are asserted, also the text of BC itself (BC 29.0, English).
    // The lines of the log that carry the tag of this cell (the triggers of the Group E tables and pages write the cell code, E1 to E6, in front of every line).
    local procedure Own(Lines: Text; Tag: Text): Text
    var
        Part: Text;
        Result: Text;
    begin
        foreach Part in Lines.Split(';') do
            if Part.StartsWith(Tag) then
                Result += Part + ';';
        exit(Result);
    end;

    local procedure ErrFull(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;


    [TryFunction]
    local procedure TryRead_GE_TestField_List(var P: TestPage "LT Y67 CB P43 E1TestFieldList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_TestField_List(var P: TestPage "LT Y67 CB P43 E1TestFieldList")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_TestField_Card(var P: TestPage "LT Y67 CB P44 E1TestFieldCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_TestField_Card(var P: TestPage "LT Y67 CB P44 E1TestFieldCard")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_FieldError_List(var P: TestPage "LT Y67 CB P45 E2FieldErrorList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_FieldError_List(var P: TestPage "LT Y67 CB P45 E2FieldErrorList")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_FieldError_Card(var P: TestPage "LT Y67 CB P46 E2FieldErrorCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_FieldError_Card(var P: TestPage "LT Y67 CB P46 E2FieldErrorCard")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_ErrorInfo_List(var P: TestPage "LT Y67 CB P47 E3ErrorInfoList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_ErrorInfo_List(var P: TestPage "LT Y67 CB P47 E3ErrorInfoList")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_ErrorInfo_Card(var P: TestPage "LT Y67 CB P48 E3ErrorInfoCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_ErrorInfo_Card(var P: TestPage "LT Y67 CB P48 E3ErrorInfoCard")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_GetMissing_List(var P: TestPage "LT Y67 CB P49 E4GetMissingList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_GetMissing_List(var P: TestPage "LT Y67 CB P49 E4GetMissingList")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_GetMissing_Card(var P: TestPage "LT Y67 CB P50 E4GetMissingCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_GetMissing_Card(var P: TestPage "LT Y67 CB P50 E4GetMissingCard")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_EmptyError_List(var P: TestPage "LT Y67 CB P51 E5EmptyErrorList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_EmptyError_List(var P: TestPage "LT Y67 CB P51 E5EmptyErrorList")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_EmptyError_Card(var P: TestPage "LT Y67 CB P52 E5EmptyErrorCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_EmptyError_Card(var P: TestPage "LT Y67 CB P52 E5EmptyErrorCard")
    begin
        P.Close();
    end;


    [TryFunction]
    local procedure TryRead_GE_InsertDup_List(var P: TestPage "LT Y67 CB P53 E6InsertDupList"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_InsertDup_List(var P: TestPage "LT Y67 CB P53 E6InsertDupList")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TrySetKey_GE_InsertDup_List(var P: TestPage "LT Y67 CB P53 E6InsertDupList")
    begin
        P."Code".SetValue('R1');
    end;


    [TryFunction]
    local procedure TryRead_GE_InsertDup_Card(var P: TestPage "LT Y67 CB P54 E6InsertDupCard"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryClose_GE_InsertDup_Card(var P: TestPage "LT Y67 CB P54 E6InsertDupCard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TrySetKey_GE_InsertDup_Card(var P: TestPage "LT Y67 CB P54 E6InsertDupCard")
    begin
        P."Code".SetValue('R1');
    end;


    // CLAIM: List page, a TestField on the empty Note field in the table's OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_TestField_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E1 TestField";
        P: TestPage "LT Y67 CB P43 E1TestFieldList";
        Value: Text;
    begin
        Seed(64267);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E1 before close');
        ClearLastError();
        if TryClose_GE_TestField_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E1 '));
        Observer.Observe('db after first close', Names(64267));
        if TryRead_GE_TestField_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_TestField_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E1 '));
        Observer.Observe('db after second close', Names(64267));
        Observer.Expect('first close', 'Note must have a value in LT Y67 CB E1 TestField: Code=R1. It cannot be zero or empty.|TestWrapped');
        Observer.Expect('log after first close', 'E1 open;E1 before close;E1 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'E1 page modify R1 name=FAILMOD;');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // Observed, not asserted: in the run of the whole codeunit the log of this test also holds the line 'E1 page modify R1 name=FAILMOD;' of the TestField test before it, between 'open' and 'before close': the save of that page, left in the failed-close state, runs again at the next SetValue of the session, here the SetValue of Name. Run alone, or with only the Group E tests, the line is absent. Only the lines tagged E2 are asserted.
    // CLAIM: List page, a FieldError on Name in the table's OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_FieldError_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E2 FieldError";
        P: TestPage "LT Y67 CB P45 E2FieldErrorList";
        Value: Text;
    begin
        Seed(64268);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E2 before close');
        ClearLastError();
        if TryClose_GE_FieldError_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E2 '));
        Observer.Observe('db after first close', Names(64268));
        if TryRead_GE_FieldError_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_FieldError_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E2 '));
        Observer.Observe('db after second close', Names(64268));
        Observer.Expect('first close', 'Name is not allowed in LT Y67 CB E2 FieldError Code=''R1''.|TestWrapped');
        Observer.Expect('log after first close', 'E2 open;E2 before close;E2 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: List page, an Error(ErrorInfo) in the table's OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_ErrorInfo_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E3 ErrorInfo";
        P: TestPage "LT Y67 CB P47 E3ErrorInfoList";
        Value: Text;
    begin
        Seed(64269);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E3 before close');
        ClearLastError();
        if TryClose_GE_ErrorInfo_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E3 '));
        Observer.Observe('db after first close', Names(64269));
        if TryRead_GE_ErrorInfo_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_ErrorInfo_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E3 '));
        Observer.Observe('db after second close', Names(64269));
        Observer.Expect('first close', 'CB errorinfo refused.|TestWrapped');
        Observer.Expect('log after first close', 'E3 open;E3 before close;E3 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: List page, a Get of a missing row of another table in the table's OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_GetMissing_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E4 GetMissing";
        P: TestPage "LT Y67 CB P49 E4GetMissingList";
        Value: Text;
    begin
        Seed(64270);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E4 before close');
        ClearLastError();
        if TryClose_GE_GetMissing_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E4 '));
        Observer.Observe('db after first close', Names(64270));
        if TryRead_GE_GetMissing_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_GetMissing_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E4 '));
        Observer.Observe('db after second close', Names(64270));
        Observer.Expect('first close', 'The LT Y67 CB Other does not exist. Identification fields and values: Code=''MISSING''|TestWrapped');
        Observer.Expect('log after first close', 'E4 open;E4 before close;E4 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: List page, Error('') in the table's OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_EmptyError_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E5 EmptyError";
        P: TestPage "LT Y67 CB P51 E5EmptyErrorList";
        Value: Text;
    begin
        Seed(64271);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E5 before close');
        ClearLastError();
        if TryClose_GE_EmptyError_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E5 '));
        Observer.Observe('db after first close', Names(64271));
        if TryRead_GE_EmptyError_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_EmptyError_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E5 '));
        Observer.Observe('db after second close', Names(64271));
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'E5 open;E5 before close;E5 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'The TestPage is not open.|TestPageNotOpened');
        Observer.Expect('second close', 'The TestPage is not open.|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // Observed, not asserted: in the run of the whole codeunit the log of this test also holds the line 'E5 page modify R1 name=FAILMOD;' of the EmptyError test before it, after 'page new': the save of that page runs again at the next SetValue of the session, here the SetValue of the key. Run alone, or with only the Group E tests, the line is absent. Only the lines tagged E6 are asserted.
    // CLAIM: List page, a New() whose key is set to the existing key R1 (duplicate key), no failing OnModify: the same flow as G0_Baseline_List_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_InsertDup_List_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E6 InsertDup";
        P: TestPage "LT Y67 CB P53 E6InsertDupList";
        Value: Text;
    begin
        Seed(64272);
        P.OpenEdit();
        P.New();
        ClearLastError();
        if TrySetKey_GE_InsertDup_List(P) then
            Observer.Observe('set key', 'ok')
        else
            Observer.Observe('set key', ErrFull());
        Log.Add('E6 before close');
        ClearLastError();
        if TryClose_GE_InsertDup_List(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E6 '));
        Observer.Observe('db after first close', Names(64272));
        if TryRead_GE_InsertDup_List(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_InsertDup_List(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E6 '));
        Observer.Observe('db after second close', Names(64272));
        Observer.Expect('set key', 'ok');
        Observer.Expect('first close', 'The record in table LT Y67 CB E6 InsertDup already exists. Identification fields and values: Code=''R1''|TestWrapped');
        Observer.Expect('log after first close', 'E6 open;E6 page new;E6 before close;E6 page insert R1 name=;E6 table insert R1 name=;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: Card page, a TestField on the empty Note field in the table's OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_TestField_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E1 TestField";
        P: TestPage "LT Y67 CB P44 E1TestFieldCard";
        Value: Text;
    begin
        Seed(64267);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E1 before close');
        ClearLastError();
        if TryClose_GE_TestField_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E1 '));
        Observer.Observe('db after first close', Names(64267));
        if TryRead_GE_TestField_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_TestField_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E1 '));
        Observer.Observe('db after second close', Names(64267));
        Observer.Expect('first close', 'Note must have a value in LT Y67 CB E1 TestField: Code=R1. It cannot be zero or empty.|TestWrapped');
        Observer.Expect('log after first close', 'E1 open;E1 before close;E1 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', 'E1 page modify R1 name=FAILMOD;');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // Observed, not asserted: in the run of the whole codeunit the log of this test also holds the line 'E1 page modify R1 name=FAILMOD;' of the TestField test before it, between 'open' and 'before close': the save of that page, left in the failed-close state, runs again at the next SetValue of the session, here the SetValue of Name. Run alone, or with only the Group E tests, the line is absent. Only the lines tagged E2 are asserted.
    // CLAIM: Card page, a FieldError on Name in the table's OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_FieldError_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E2 FieldError";
        P: TestPage "LT Y67 CB P46 E2FieldErrorCard";
        Value: Text;
    begin
        Seed(64268);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E2 before close');
        ClearLastError();
        if TryClose_GE_FieldError_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E2 '));
        Observer.Observe('db after first close', Names(64268));
        if TryRead_GE_FieldError_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_FieldError_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E2 '));
        Observer.Observe('db after second close', Names(64268));
        Observer.Expect('first close', 'Name is not allowed in LT Y67 CB E2 FieldError Code=''R1''.|TestWrapped');
        Observer.Expect('log after first close', 'E2 open;E2 before close;E2 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: Card page, an Error(ErrorInfo) in the table's OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_ErrorInfo_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E3 ErrorInfo";
        P: TestPage "LT Y67 CB P48 E3ErrorInfoCard";
        Value: Text;
    begin
        Seed(64269);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E3 before close');
        ClearLastError();
        if TryClose_GE_ErrorInfo_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E3 '));
        Observer.Observe('db after first close', Names(64269));
        if TryRead_GE_ErrorInfo_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_ErrorInfo_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E3 '));
        Observer.Observe('db after second close', Names(64269));
        Observer.Expect('first close', 'CB errorinfo refused.|TestWrapped');
        Observer.Expect('log after first close', 'E3 open;E3 before close;E3 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: Card page, a Get of a missing row of another table in the table's OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_GetMissing_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E4 GetMissing";
        P: TestPage "LT Y67 CB P50 E4GetMissingCard";
        Value: Text;
    begin
        Seed(64270);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E4 before close');
        ClearLastError();
        if TryClose_GE_GetMissing_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E4 '));
        Observer.Observe('db after first close', Names(64270));
        if TryRead_GE_GetMissing_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_GetMissing_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E4 '));
        Observer.Observe('db after second close', Names(64270));
        Observer.Expect('first close', 'The LT Y67 CB Other does not exist. Identification fields and values: Code=''MISSING''|TestWrapped');
        Observer.Expect('log after first close', 'E4 open;E4 before close;E4 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok FAILMOD');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // CLAIM: Card page, Error('') in the table's OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_EmptyError_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E5 EmptyError";
        P: TestPage "LT Y67 CB P52 E5EmptyErrorCard";
        Value: Text;
    begin
        Seed(64271);
        Row.Get('R1');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Name.SetValue('FAILMOD');
        Log.Add('E5 before close');
        ClearLastError();
        if TryClose_GE_EmptyError_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E5 '));
        Observer.Observe('db after first close', Names(64271));
        if TryRead_GE_EmptyError_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_EmptyError_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E5 '));
        Observer.Observe('db after second close', Names(64271));
        Observer.Expect('first close', 'ok');
        Observer.Expect('log after first close', 'E5 open;E5 before close;E5 page modify R1 name=FAILMOD;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'The TestPage is not open.|TestPageNotOpened');
        Observer.Expect('second close', 'The TestPage is not open.|TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;


    // Observed, not asserted: in the run of the whole codeunit the log of this test also holds the line 'E5 page modify R1 name=FAILMOD;' of the EmptyError test before it, after 'page new': the save of that page runs again at the next SetValue of the session, here the SetValue of the key. Run alone, or with only the Group E tests, the line is absent. Only the lines tagged E6 are asserted.
    // CLAIM: Card page, a New() whose key is set to the existing key R1 (duplicate key), no failing OnModify: the same flow as G0_Baseline_Card_SecondClose; the first Close() gives the code and text below, the second Close() and the row are compared with G0. The log is the lines with this cell's tag.
    [Test]
    procedure GE_InsertDup_Card_SecondClose()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CB Log";
        Row: Record "LT Y67 CB E6 InsertDup";
        P: TestPage "LT Y67 CB P54 E6InsertDupCard";
        Value: Text;
    begin
        Seed(64272);
        P.OpenEdit();
        P.New();
        ClearLastError();
        if TrySetKey_GE_InsertDup_Card(P) then
            Observer.Observe('set key', 'ok')
        else
            Observer.Observe('set key', ErrFull());
        Log.Add('E6 before close');
        ClearLastError();
        if TryClose_GE_InsertDup_Card(P) then
            Observer.Observe('first close', 'ok')
        else
            Observer.Observe('first close', ErrFull());
        Observer.Observe('log after first close', Own(Log.Take(), 'E6 '));
        Observer.Observe('db after first close', Names(64272));
        if TryRead_GE_InsertDup_Card(P, Value) then
            Observer.Observe('field read', 'ok ' + Value)
        else
            Observer.Observe('field read', ErrFull());
        if TryClose_GE_InsertDup_Card(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', ErrFull());
        Observer.Observe('log after second close', Own(Log.Take(), 'E6 '));
        Observer.Observe('db after second close', Names(64272));
        Observer.Expect('set key', 'ok');
        Observer.Expect('first close', 'The record in table LT Y67 CB E6 InsertDup already exists. Identification fields and values: Code=''R1''|TestWrapped');
        Observer.Expect('log after first close', 'E6 open;E6 page new;E6 before close;E6 page insert R1 name=;E6 table insert R1 name=;');
        Observer.Expect('db after first close', 'R1=start/ ');
        Observer.Expect('field read', 'ok ');
        Observer.Expect('second close', 'ok');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start/ ');
        Observer.Verify();
    end;
}

// local object: Group E, the table's OnModify is exactly a TestField on the empty Note field in the table's OnModify
table 64267 "LT Y67 CB E1 TestField"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    begin
        Rec.TestField(Note);
    end;
}

// local object: Group E, the table's OnModify is exactly a FieldError on Name in the table's OnModify
table 64268 "LT Y67 CB E2 FieldError"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    begin
        Rec.FieldError(Name, 'is not allowed');
    end;
}

// local object: Group E, the table's OnModify is exactly an Error(ErrorInfo) in the table's OnModify
table 64269 "LT Y67 CB E3 ErrorInfo"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        E: ErrorInfo;
    begin
        E.Message('CB errorinfo refused.');
        Error(E);
    end;
}

// local object: Group E, the table's OnModify is exactly a Get of a missing row of another table in the table's OnModify
table 64270 "LT Y67 CB E4 GetMissing"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        O: Record "LT Y67 CB Other";
    begin
        O.Get('MISSING');
    end;
}

// local object: Group E, the table's OnModify is exactly Error('') in the table's OnModify
table 64271 "LT Y67 CB E5 EmptyError"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    begin
        Error('');
    end;
}

// local object: Group E, the insert cell: the table logs its OnInsert
table 64272 "LT Y67 CB E6 InsertDup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 table insert ' + Rec."Code" + ' name=' + Rec.Name);
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64273 "LT Y67 CB P43 E1TestFieldList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E1 TestField";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64274 "LT Y67 CB P44 E1TestFieldCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E1 TestField";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E1 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64275 "LT Y67 CB P45 E2FieldErrorList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E2 FieldError";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64276 "LT Y67 CB P46 E2FieldErrorCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E2 FieldError";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E2 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64277 "LT Y67 CB P47 E3ErrorInfoList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E3 ErrorInfo";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64278 "LT Y67 CB P48 E3ErrorInfoCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E3 ErrorInfo";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E3 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64279 "LT Y67 CB P49 E4GetMissingList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E4 GetMissing";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64280 "LT Y67 CB P50 E4GetMissingCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E4 GetMissing";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E4 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64281 "LT Y67 CB P51 E5EmptyErrorList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E5 EmptyError";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64282 "LT Y67 CB P52 E5EmptyErrorCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E5 EmptyError";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 open');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E5 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64283 "LT Y67 CB P53 E6InsertDupList"
{
    PageType = List;
    SourceTable = "LT Y67 CB E6 InsertDup";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page insert ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 close ' + Rec."Code");
    end;
}

// local object: Group E, the page of the cell: the probe bodies of the baseline page G0
page 64284 "LT Y67 CB P54 E6InsertDupCard"
{
    PageType = Card;
    SourceTable = "LT Y67 CB E6 InsertDup";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page insert ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 page modify ' + Rec."Code" + ' name=' + Rec.Name);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CB Log";
    begin
        Log.Add('E6 close ' + Rec."Code");
    end;
}
