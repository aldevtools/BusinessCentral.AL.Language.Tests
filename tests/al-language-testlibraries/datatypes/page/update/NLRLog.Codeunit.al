// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own enum 81550, tables 81551 to 81554, permission set extension 81550, log codeunit 81570
//   (SingleInstance, used by test codeunit 81565 only), pages 81553 to 81557, test codeunit 81565
// Corpus issue 1767 (this probe refers to it; the issue stays open until a Windows BC run shows the 54 tests of codeunit 91328 green).
//   The same list-page shapes as tests/al-language/pages/triggers/NewLineFilterRefreshWithoutGetRecord.al (codeunit 91328, which has
//   TestPermissions = Disabled), but here the test codeunit has the default TestPermissions (Restrictive) and Tests-TestLibraries is
//   installed, as in a Windows container made with BcContainerHelper (the permission mechanism of corpus issue 658). Before each test
//   method that is not Disabled, Microsoft's test runner runs codeunit 130302 "Set State Test Run" of Tests-TestLibraries, which lowers
//   the session to the permission set 'D365 Full Access'. This app extends that set (permissionsetextension 81550): table 81552 read
//   only, table 81553 read and write, table 81554 insert, modify and delete without read. Table 81551 is granted by no set.
// Facts: a List page with DelayedInsert over an empty table, opened with OpenEdit. A filter control's OnValidate (or TestPage.Filter.SetFilter)
//   changes a filter on Rec, then CurrPage.Update(false). What the new-row line shows afterwards, which page triggers run (OnNewRecord,
//   OnAfterGetRecord, OnAfterGetCurrRecord) and how often, on open and after the refresh.
// Result (identical on 27.5, 28.5 and 29.0, measured on a local copy of the TestLibraries job setup):
//   - Table without any grant (perm No/No) and read only (perm Yes/No): the page opens with OnNewRecord (where declared) and
//     OnAfterGetCurrRecord once each. After the filter change and CurrPage.Update(false) they run once again, the new line stays empty
//     (the filtered field too: 'kind' is empty) and OnAfterGetRecord never runs.
//   - Table with read and write (Yes/Yes) and table with write but no read (No/Yes): both triggers run twice on open and twice after the
//     refresh, the new line shows the filter value C. Same as full permissions. So the missing WRITE permission is what changes the
//     behaviour; the missing read permission alone does not.
//   - TestPermissions::NonRestrictive and TestPermissions::InheritFromTestCodeunit (method attribute; the codeunit is Restrictive) on the
//     table without grant: same as Restrictive (perm No/No, once). With the method attribute TestPermissions = Disabled the full-permission
//     values of codeunit 91328 appear (twice, twice, kind C, no row stored).
// Test routes: the Message('NLR') with a handler in every test keeps these tests off the service tier hub route. Codeunit 91328 now has
//   TestPermissions = Disabled and no handler; it runs through the hub on 28.5 and 29.0 and through the websocket on 27.5 (CI log). The
//   values are the same on both routes.
// Not pinned: TestPermissions = InheritFromTestRunner (the third TestPermissions value; not measured); a table granted only through a
//   permission set other than 'D365 Full Access'; table permissions on the page's other tables (only the source table is varied); page
//   extensions and event subscribers on OnAfterGetCurrRecordEvent or other TestPage actions; the Curr page (no OnNewRecord) with the RO,
//   RW and WO tables; other TestPage actions than OpenEdit, SetValue and Filter.SetFilter.
// Probe: every literal asserted below is what BC produced in the test-testlibraries job setup, measured on a local copy of that setup before
//   the pull request run.
// al-runtime-rs: corpus issue 1767, MsDyn365Bc.On.Linux issue 246.
// BC versions: 27, 28, 29
enum 81550 "NLR Kind"
{
    Extensible = false;
    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
}

table 81551 "NLR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; Kind; Enum "NLR Kind") { }
        field(3; "Entry No."; Integer) { }
        field(4; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; "Item No.", Kind, "Entry No.") { Clustered = true; }
    }
}

table 81552 "NLR RO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; Kind; Enum "NLR Kind") { }
        field(3; "Entry No."; Integer) { }
        field(4; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; "Item No.", Kind, "Entry No.") { Clustered = true; }
    }
}

table 81553 "NLR RW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; Kind; Enum "NLR Kind") { }
        field(3; "Entry No."; Integer) { }
        field(4; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; "Item No.", Kind, "Entry No.") { Clustered = true; }
    }
}

table 81554 "NLR WO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; Kind; Enum "NLR Kind") { }
        field(3; "Entry No."; Integer) { }
        field(4; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; "Item No.", Kind, "Entry No.") { Clustered = true; }
    }
}

// The permission set 'D365 Full Access', to which Microsoft's "Set State Test Run" lowers the session, extended by this app: table 81552
// read only, table 81553 all, table 81554 without read (insert, modify, delete).
permissionsetextension 81550 "NLR Full Access" extends "D365 FULL ACCESS"
{
    Permissions =
        tabledata "NLR RO Row" = R,
        tabledata "NLR RW Row" = RIMD,
        tabledata "NLR WO Row" = IMD;
}

codeunit 81570 "NLR Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(What: Text)
    begin
        Entries += What + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

page 81553 "NLR Curr"
{
    PageType = List;
    SourceTable = "NLR Row";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(KindFilter; KindFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetRange(Kind, KindFilter);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('Curr %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    var
        Log: Codeunit "NLR Log";
        KindFilter: Enum "NLR Kind";
}

page 81554 "NLR All"
{
    PageType = List;
    SourceTable = "NLR Row";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(KindFilter; KindFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetRange(Kind, KindFilter);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add(StrSubstNo('New %1/%2/%3/%4', Rec.Kind, Rec."Item No.", Rec.Descr, BelowxRec));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('Get %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('Curr %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    var
        Log: Codeunit "NLR Log";
        KindFilter: Enum "NLR Kind";
}

page 81555 "NLR RO All"
{
    PageType = List;
    SourceTable = "NLR RO Row";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(KindFilter; KindFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetRange(Kind, KindFilter);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add(StrSubstNo('New %1/%2/%3/%4', Rec.Kind, Rec."Item No.", Rec.Descr, BelowxRec));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('Get %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('Curr %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    var
        Log: Codeunit "NLR Log";
        KindFilter: Enum "NLR Kind";
}

page 81556 "NLR RW All"
{
    PageType = List;
    SourceTable = "NLR RW Row";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(KindFilter; KindFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetRange(Kind, KindFilter);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add(StrSubstNo('New %1/%2/%3/%4', Rec.Kind, Rec."Item No.", Rec.Descr, BelowxRec));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('Get %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('Curr %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    var
        Log: Codeunit "NLR Log";
        KindFilter: Enum "NLR Kind";
}

page 81557 "NLR WO All"
{
    PageType = List;
    SourceTable = "NLR WO Row";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(KindFilter; KindFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Rec.SetRange(Kind, KindFilter);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add(StrSubstNo('New %1/%2/%3/%4', Rec.Kind, Rec."Item No.", Rec.Descr, BelowxRec));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('Get %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(StrSubstNo('Curr %1/%2/%3', Rec.Kind, Rec."Item No.", Rec.Descr));
    end;

    var
        Log: Codeunit "NLR Log";
        KindFilter: Enum "NLR Kind";
}

codeunit 81565 "NLR Restrictive"
{
    Subtype = Test;

    var
        Log: Codeunit "NLR Log";

    local procedure Perm(): Text
    var
        Row: Record "NLR Row";
    begin
        exit(StrSubstNo('%1/%2', Row.ReadPermission(), Row.WritePermission()));
    end;

    local procedure PermOf(TableId: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        exit(StrSubstNo('%1/%2', RecRef.ReadPermission(), RecRef.WritePermission()));
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_Curr_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR Curr";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Disabled_Curr_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "NLR Row";
        P: TestPage "NLR Curr";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', 'Open;Curr A//;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'Curr C//;Curr C//;');
        Observer.Expect('perm', 'Yes/Yes');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Disabled_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "NLR Row";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/Yes');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Disabled_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "NLR Row";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/Yes');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_RO_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR RO All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81552));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_RO_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR RO All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81552));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_RW_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR RW All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81553));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_RW_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR RW All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81553));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'Yes/Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_WO_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR WO All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81554));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    procedure Restrictive_WO_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR WO All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', PermOf(81554));
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', 'C');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure NonRestrictive_Curr_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR Curr";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure NonRestrictive_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::NonRestrictive)]
    procedure NonRestrictive_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure InheritFromTestCodeunit_Curr_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR Curr";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure InheritFromTestCodeunit_All_KindFilterWithSave()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.KindFilter.SetValue('C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NlrMsg')]
    [TestPermissions(TestPermissions::InheritFromTestCodeunit)]
    procedure InheritFromTestCodeunit_All_TestPageFilterSetFilter()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "NLR All";
    begin
        Message('NLR');
        Log.Clear();
        P.OpenEdit();
        Observer.Observe('open', Log.Get());
        Log.Clear();
        P.Filter.SetFilter(Kind, 'C');
        Observer.Observe('item', P."Item No.".Value);
        Observer.Observe('kind', P.Kind.Value);
        Observer.Observe('descr', P.Descr.Value);
        Observer.Observe('log', Log.Get());
        Observer.Observe('perm', Perm());
        Observer.Expect('open', 'Open;New A///Yes;Curr A//;');
        Observer.Expect('item', '');
        Observer.Expect('kind', '');
        Observer.Expect('descr', '');
        Observer.Expect('log', 'New C///Yes;Curr C//;');
        Observer.Expect('perm', 'No/No');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure NlrMsg(Msg: Text[1024])
    begin
    end;
}
