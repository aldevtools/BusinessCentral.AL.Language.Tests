// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own enum 81550, table 81551, log codeunit 81570 (SingleInstance, used by test codeunit 81565
//   only), pages 81553 and 81554, test codeunit 81565
// Corpus issue 1767. The same list-page shapes as tests/al-language/pages/triggers/NewLineFilterRefreshWithoutGetRecord.al (codeunit
//   91328, which has TestPermissions = Disabled), but here the test codeunit has the default TestPermissions (Restrictive) and Tests-TestLibraries is installed, as in a Windows
//   container made with BcContainerHelper (the permission mechanism of corpus issue 658). Before each test method that is not Disabled, Microsoft's test runner runs codeunit 130302
//   "Set State Test Run" of Tests-TestLibraries, which lowers the session to the permission set 'D365 Full Access'. Table 81551 of this app
//   is granted by no permission set, so the session cannot write it. The Disabled variants (method attribute) run with full permissions.
// Facts: a List page with DelayedInsert over an empty table, opened with OpenEdit. A filter control's OnValidate (or TestPage.Filter.SetFilter)
//   changes a filter on Rec, then CurrPage.Update(false). What the new-row line shows afterwards, which page triggers run (OnNewRecord,
//   OnAfterGetRecord, OnAfterGetCurrRecord) and how often, on open and after the refresh.
// Result (Restrictive, Tests-TestLibraries installed): the session can neither read nor write table 81551 ('perm' No/No). The page opens with
//   OnNewRecord (where declared) and OnAfterGetCurrRecord once each, not twice. After the filter change and CurrPage.Update(false) they run once
//   again, the new line stays empty (the filtered field too: 'kind' is empty) and OnAfterGetRecord never runs. With the method attribute
//   TestPermissions = Disabled the same pages give the full-permission values of codeunit 91328 (both triggers twice on open and twice after the
//   refresh, the new line shows the filter value C, no row stored).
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

    [MessageHandler]
    procedure NlrMsg(Msg: Text[1024])
    begin
    end;
}
