// What a No from OnInsertRecord and OnModifyRecord does on the page shapes: Document (Integer and Code key), Worksheet,
// ListPlus, StandardDialog and ListPart (with and without AutoSplitKey) on a Document.
//
// A test names the page and the trigger, then runs one case per line. A case is: who answers No ('page No',
// 'extension No', or 'Yes' for nobody), the calls on the TestPage, and the result. Each call runs in its own
// Codeunit.Run after a Commit, so an error does not stop the calls after it.
//
// Calls: o OpenNew, e OpenEdit, w New on a new row, k Id := 1, n Name := 'b', S Other := 'c', X Next, P Previous,
// A the action, C Close, K OK, Q Cancel, v read Id/Name/Other.
//
// Result: the calls that failed (call!error) or returned No (X=No), then {what ran}, the stored rows as
// <Id><Name>+<Other>, ~<the row read by v>, and s=<the same read after the last call> or s=c when that read fails.
// What ran: I, M the page's triggers, XI, XM the extension's, Ti, Tm the table's, A the action, Cl OnClosePage.
// Errors: E1 'The view is filtered, and the entry is outside the filter.', E2 an unhandled Message 'The record that you
// tried to open is not available.', E9 'The TestPage is not open.', E10 'The <table> does not exist', E12
// NotSupportedPageViewMode.
//
// Before a case the table has rows 2 and 3 with Name 'a' (rows 1 to 3 for OnModifyRecord), and the line table has
// lines 10000 and 20000.
//
// Measured with a standalone app on a local BC before this file was written. There, the answer forms exit(false), a
// named return value set to false, and a No from an extension gave the same result in every case, and every page also
// had an empty-effect OnNewRecord trigger and an action. Not measured: OnDeleteRecord, extensions of other apps, a part
// inside a part (does not compile).
// Fixtures used: Assert (60021), and the objects in PageTriggerAnswerShapesFixtures.al.

codeunit 95546 "PTV Step"
{
    var
        Doc: TestPage "PTV Document";
        DocDelayed: TestPage "PTV Document Delayed";
        Work: TestPage "PTV Worksheet";
        WorkDelayed: TestPage "PTV Worksheet Delayed";
        Plus: TestPage "PTV List Plus";
        PlusDelayed: TestPage "PTV List Plus Delayed";
        Dlg: TestPage "PTV Dialog";
        DlgDelayed: TestPage "PTV Dialog Delayed";
        Split: TestPage "PTV Split Host";
        SplitDelayed: TestPage "PTV Split Host Delayed";
        Plain: TestPage "PTV Plain Host";
        CodeDoc: TestPage "PTV Code Document";
        PageName: Text;
        Op: Text;
        Out: Text;

    procedure SetUp(NewPageName: Text; NewOp: Text)
    begin
        PageName := NewPageName;
        Op := NewOp;
        Out := '';
    end;

    procedure Result(): Text
    begin
        exit(Out);
    end;

    trigger OnRun()
    begin
        case PageName of
            'Document':
                Document();
            'DocumentDelayed':
                DocumentDelayed();
            'Worksheet':
                Worksheet();
            'WorksheetDelayed':
                WorksheetDelayed();
            'ListPlus':
                ListPlus();
            'ListPlusDelayed':
                ListPlusDelayed();
            'Dialog':
                Dialog();
            'DialogDelayed':
                DialogDelayed();
            'Split':
                SplitLines();
            'SplitDelayed':
                SplitLinesDelayed();
            'Plain':
                PlainPart();
            'CodeDocument':
                CodeDocument();
            else
                Error('unknown page %1', PageName);
        end;
    end;

    local procedure Moved(Ok: Boolean)
    begin
        if not Ok then
            Out := 'No';
    end;

    local procedure Document()
    begin
        case Op of
            'o':
                Doc.OpenNew();
            'e':
                Doc.OpenEdit();
            'k':
                Doc.Id.SetValue(1);
            'n':
                Doc.Name.SetValue('b');
            'S':
                Doc.Other.SetValue('c');
            'X':
                Moved(Doc.Next());
            'P':
                Moved(Doc.Previous());
            'C':
                Doc.Close();
            'K':
                Doc.OK().Invoke();
            'v':
                Out := Doc.Id.Value + '/' + Doc.Name.Value + '/' + Doc.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure DocumentDelayed()
    begin
        case Op of
            'o':
                DocDelayed.OpenNew();
            'k':
                DocDelayed.Id.SetValue(1);
            'n':
                DocDelayed.Name.SetValue('b');
            'X':
                Moved(DocDelayed.Next());
            'A':
                DocDelayed.Act.Invoke();
            'C':
                DocDelayed.Close();
            'v':
                Out := DocDelayed.Id.Value + '/' + DocDelayed.Name.Value + '/' + DocDelayed.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure Worksheet()
    begin
        case Op of
            'o':
                Work.OpenNew();
            'e':
                Work.OpenEdit();
            'w':
                Work.New();
            'k':
                Work.Id.SetValue(1);
            'n':
                Work.Name.SetValue('b');
            'S':
                Work.Other.SetValue('c');
            'X':
                Moved(Work.Next());
            'P':
                Moved(Work.Previous());
            'C':
                Work.Close();
            'v':
                Out := Work.Id.Value + '/' + Work.Name.Value + '/' + Work.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure WorksheetDelayed()
    begin
        case Op of
            'e':
                WorkDelayed.OpenEdit();
            'w':
                WorkDelayed.New();
            'k':
                WorkDelayed.Id.SetValue(1);
            'n':
                WorkDelayed.Name.SetValue('b');
            'X':
                Moved(WorkDelayed.Next());
            'C':
                WorkDelayed.Close();
            'v':
                Out := WorkDelayed.Id.Value + '/' + WorkDelayed.Name.Value + '/' + WorkDelayed.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure ListPlus()
    begin
        case Op of
            'o':
                Plus.OpenNew();
            'e':
                Plus.OpenEdit();
            'k':
                Plus.Id.SetValue(1);
            'n':
                Plus.Name.SetValue('b');
            'S':
                Plus.Other.SetValue('c');
            'X':
                Moved(Plus.Next());
            'P':
                Moved(Plus.Previous());
            'C':
                Plus.Close();
            'v':
                Out := Plus.Id.Value + '/' + Plus.Name.Value + '/' + Plus.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure ListPlusDelayed()
    begin
        case Op of
            'o':
                PlusDelayed.OpenNew();
            'k':
                PlusDelayed.Id.SetValue(1);
            'n':
                PlusDelayed.Name.SetValue('b');
            'X':
                Moved(PlusDelayed.Next());
            'C':
                PlusDelayed.Close();
            'v':
                Out := PlusDelayed.Id.Value + '/' + PlusDelayed.Name.Value + '/' + PlusDelayed.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure Dialog()
    begin
        case Op of
            'o':
                Dlg.OpenNew();
            'e':
                Dlg.OpenEdit();
            'w':
                Dlg.New();
            'k':
                Dlg.Id.SetValue(1);
            'n':
                Dlg.Name.SetValue('b');
            'S':
                Dlg.Other.SetValue('c');
            'X':
                Moved(Dlg.Next());
            'P':
                Moved(Dlg.Previous());
            'C':
                Dlg.Close();
            'K':
                Dlg.OK().Invoke();
            'Q':
                Dlg.Cancel().Invoke();
            'v':
                Out := Dlg.Id.Value + '/' + Dlg.Name.Value + '/' + Dlg.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure DialogDelayed()
    begin
        case Op of
            'e':
                DlgDelayed.OpenEdit();
            'w':
                DlgDelayed.New();
            'k':
                DlgDelayed.Id.SetValue(1);
            'n':
                DlgDelayed.Name.SetValue('b');
            'X':
                Moved(DlgDelayed.Next());
            'C':
                DlgDelayed.Close();
            'v':
                Out := DlgDelayed.Id.Value + '/' + DlgDelayed.Name.Value + '/' + DlgDelayed.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure SplitLines()
    begin
        case Op of
            'e':
                Split.OpenEdit();
            'w':
                Split.Lines.New();
            'k':
                Split.Lines.Id.SetValue(1);
            'n':
                Split.Lines.Name.SetValue('b');
            'S':
                Split.Lines.Other.SetValue('c');
            'X':
                Moved(Split.Lines.Next());
            'P':
                Moved(Split.Lines.Previous());
            'C':
                Split.Close();
            'v':
                Out := Split.Lines.Id.Value + '/' + Split.Lines.Name.Value + '/' + Split.Lines.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure SplitLinesDelayed()
    begin
        case Op of
            'e':
                SplitDelayed.OpenEdit();
            'w':
                SplitDelayed.Lines.New();
            'k':
                SplitDelayed.Lines.Id.SetValue(1);
            'n':
                SplitDelayed.Lines.Name.SetValue('b');
            'X':
                Moved(SplitDelayed.Lines.Next());
            'C':
                SplitDelayed.Close();
            'v':
                Out := SplitDelayed.Lines.Id.Value + '/' + SplitDelayed.Lines.Name.Value + '/' + SplitDelayed.Lines.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure PlainPart()
    begin
        case Op of
            'e':
                Plain.OpenEdit();
            'w':
                Plain.Lines.New();
            'k':
                Plain.Lines.Id.SetValue(1);
            'n':
                Plain.Lines.Name.SetValue('b');
            'S':
                Plain.Lines.Other.SetValue('c');
            'X':
                Moved(Plain.Lines.Next());
            'P':
                Moved(Plain.Lines.Previous());
            'C':
                Plain.Close();
            'v':
                Out := Plain.Lines.Id.Value + '/' + Plain.Lines.Name.Value + '/' + Plain.Lines.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;

    local procedure CodeDocument()
    begin
        case Op of
            'o':
                CodeDoc.OpenNew();
            'n':
                CodeDoc.Name.SetValue('b');
            'S':
                CodeDoc.Other.SetValue('c');
            'C':
                CodeDoc.Close();
            'v':
                Out := CodeDoc.Id.Value + '/' + CodeDoc.Name.Value + '/' + CodeDoc.Other.Value;
            else
                Error('unknown call %1', Op);
        end;
    end;
}

codeunit 95547 "PTV Shape Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PTV State";
        PageName: Text;
        TriggerName: Text;

    [Test]
    procedure DocumentInsert()
    begin
        Start('Document', 'I');
        Cell('page No', 'o,k,n,S,v,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, ~1/b/c s=c');
        Cell('page No', 'o,k,n,X,v,C', 'n!E1 X!E2 C!E2 {I XI M XM Tm M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'o,k,n,P,v,C', 'n!E1 P!E2 C!E2 {I XI M XM Tm M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'o,k,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('page No', 'o,k,n,K', 'n!E1 K!E2 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'o,n,S,v,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, ~0/b/c s=c');
        Cell('page No', 'o,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('extension No', 'o,k,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('Yes', 'o,k,n,C', '{I XI Ti M XM Tm Cl}1b,2a,3a, s=c');
    end;

    [Test]
    procedure DocumentInsertDelayedInsert()
    begin
        Start('DocumentDelayed', 'I');
        Cell('page No', 'o,k,n,X,v,C', '{I XI Cl}2a,3a, ~2/a/ s=c');
        Cell('page No', 'o,k,n,C', '{I XI Cl}2a,3a, s=c');
        Cell('page No', 'o,k,n,A,v,C', 'C!E9 {I XI A Cl}2a,3a, ~E9 s=c');
    end;

    [Test]
    procedure DocumentModify()
    begin
        Start('Document', 'M');
        Cell('page No', 'e,n,S,v,C', '{M XM Cl}1a,2a,3a, ~1/b/c s=c');
        Cell('page No', 'e,n,P,v,C', 'P=No {M XM Cl}1a,2a,3a, ~1/b/ s=c');
        Cell('extension No', 'e,n,C', '{M XM Cl}1a,2a,3a, s=c');
    end;

    [Test]
    procedure CodeKeyDocumentInsert()
    begin
        Start('CodeDocument', 'I');
        Cell('page No', 'o,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('page No', 'o,n,S,v,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, ~/b/c s=c');
    end;

    [Test]
    procedure WorksheetInsert()
    begin
        Start('Worksheet', 'I');
        Cell('page No', 'e,w,k,n,S,v,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, ~1/b/c s=1/b/c');
        Cell('page No', 'e,w,k,n,X,v,C', 'n!E1 X=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,P,v,C', 'n!E1 P=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'e,w,n,S,v,C', 'S!E1 C!E10 {I XI M XM Tm}2a,3a, ~0/b/c s=0/b/c');
        Cell('page No', 'e,w,n,C', '{I XI Cl}2a,3a, s=c');
        Cell('extension No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('Yes', 'e,w,k,n,C', '{I XI Ti M XM Tm Cl}1b,2a,3a, s=c');
    end;

    [Test]
    procedure WorksheetInsertDelayedInsert()
    begin
        Start('WorksheetDelayed', 'I');
        Cell('page No', 'e,w,k,n,X,v,C', '{I XI Cl}2a,3a, ~3/a/ s=c');
        Cell('page No', 'e,w,k,n,C', '{I XI Cl}2a,3a, s=c');
    end;

    [Test]
    procedure WorksheetModify()
    begin
        Start('Worksheet', 'M');
        Cell('page No', 'e,n,S,v,C', '{M XM Cl}1a,2a,3a, ~1/b/c s=c');
        Cell('page No', 'e,n,P,v,C', 'P=No {M XM Cl}1a,2a,3a, ~1/b/ s=c');
        Cell('extension No', 'e,n,C', '{M XM Cl}1a,2a,3a, s=c');
    end;

    [Test]
    procedure WorksheetOpenNewIsNotSupported()
    begin
        Start('Worksheet', 'I');
        Cell('Yes', 'o,k,n,C', 'o!E12 k!E9 n!E9 C!E9 {}2a,3a, s=c');
    end;

    [Test]
    procedure ListPlusInsert()
    begin
        Start('ListPlus', 'I');
        Cell('page No', 'o,k,n,S,v,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, ~1/b/c s=c');
        Cell('page No', 'o,k,n,X,v,C', 'n!E1 X!E2 C!E2 {I XI M XM Tm M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'o,k,n,P,v,C', 'n!E1 P=No C!E2 {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'o,k,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('page No', 'o,n,S,v,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, ~0/b/c s=c');
        Cell('page No', 'o,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('extension No', 'o,k,n,C', 'n!E1 C!E2 {I XI M XM Tm}2a,3a, s=c');
        Cell('Yes', 'o,k,n,C', '{I XI Ti M XM Tm Cl}1b,2a,3a, s=c');
    end;

    [Test]
    procedure ListPlusInsertDelayedInsert()
    begin
        Start('ListPlusDelayed', 'I');
        Cell('page No', 'o,k,n,X,v,C', '{I XI Cl}2a,3a, ~0// s=c');
        Cell('page No', 'o,k,n,C', '{I XI Cl}2a,3a, s=c');
    end;

    [Test]
    procedure ListPlusModify()
    begin
        Start('ListPlus', 'M');
        Cell('page No', 'e,n,S,v,C', '{M XM Cl}1a,2a,3a, ~1/b/c s=c');
        Cell('page No', 'e,n,P,v,C', 'P=No {M XM Cl}1a,2a,3a, ~1/b/ s=c');
        Cell('extension No', 'e,n,C', '{M XM Cl}1a,2a,3a, s=c');
    end;

    [Test]
    procedure StandardDialogInsert()
    begin
        Start('Dialog', 'I');
        Cell('page No', 'e,w,k,n,S,v,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, ~1/b/c s=1/b/c');
        Cell('page No', 'e,w,k,n,X,v,C', 'n!E1 X=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,P,v,C', 'n!E1 P=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'e,w,k,n,K', 'n!E1 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'e,w,k,n,Q', 'n!E1 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'e,w,n,S,v,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, ~0/b/c s=0/b/c');
        Cell('page No', 'e,w,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=0/b/');
        Cell('extension No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('Yes', 'e,w,k,n,C', '{I XI Ti M XM Tm Cl}1b,2a,3a, s=c');
    end;

    [Test]
    procedure StandardDialogOpenNewDoesNotInsert()
    begin
        Start('Dialog', 'I');
        Cell('Yes', 'o,k,n,C', '{M XM Tm Cl}2b,3a, s=c');
    end;

    [Test]
    procedure StandardDialogInsertDelayedInsert()
    begin
        Start('DialogDelayed', 'I');
        Cell('page No', 'e,w,k,n,X,v,C', '{I XI Cl}2a,3a, ~2/a/ s=c');
        Cell('page No', 'e,w,k,n,C', '{I XI Cl}2a,3a, s=c');
    end;

    [Test]
    procedure AutoSplitKeyPartInsert()
    begin
        Start('Split', 'I');
        Cell('page No', 'e,w,k,n,S,v,C', 'n!E1 C!E10 {I XI M XM Tm}10000a,20000a, ~1/b/c s=1/b/c');
        Cell('page No', 'e,w,k,n,X,v,C', 'n!E1 X=No {I XI M XM Tm}10000a,20000a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,P,v,C', 'n!E1 P=No {I XI M XM Tm}10000a,20000a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}10000a,20000a, s=1/b/');
        Cell('page No', 'e,w,n,S,v,C', 'S!E1 C!E10 {I XI M XM Tm}10000a,20000a, ~15000/b/c s=15000/b/c');
        Cell('page No', 'e,w,n,C', '{I XI Cl}10000a,20000a, s=c');
        Cell('extension No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}10000a,20000a, s=1/b/');
        Cell('Yes', 'e,w,k,n,C', '{I XI Ti M XM Tm Cl}1b,10000a,20000a, s=c');
    end;

    [Test]
    procedure AutoSplitKeyPartInsertDelayedInsert()
    begin
        Start('SplitDelayed', 'I');
        Cell('page No', 'e,w,k,n,X,v,C', '{I XI Cl}10000a,20000a, ~20000/a/ s=c');
        Cell('page No', 'e,w,k,n,C', '{I XI Cl}10000a,20000a, s=c');
    end;

    [Test]
    procedure AutoSplitKeyPartModify()
    begin
        Start('Split', 'M');
        Cell('page No', 'e,n,S,v,C', '{M XM Cl}10000a,20000a, ~10000/b/c s=c');
        Cell('page No', 'e,n,P,v,C', 'P=No {M XM Cl}10000a,20000a, ~10000/b/ s=c');
        Cell('extension No', 'e,n,C', '{M XM Cl}10000a,20000a, s=c');
    end;

    [Test]
    procedure PartInsert()
    begin
        Start('Plain', 'I');
        Cell('page No', 'e,w,k,n,S,v,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, ~1/b/c s=1/b/c');
        Cell('page No', 'e,w,k,n,X,v,C', 'n!E1 X=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,P,v,C', 'n!E1 P=No {I XI M XM Tm}2a,3a, ~1/b/ s=c');
        Cell('page No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('page No', 'e,w,n,S,v,C', 'S!E1 C!E10 {I XI M XM Tm}2a,3a, ~0/b/c s=0/b/c');
        Cell('page No', 'e,w,n,C', '{I XI Cl}2a,3a, s=c');
        Cell('extension No', 'e,w,k,n,C', 'n!E1 C!E10 {I XI M XM Tm}2a,3a, s=1/b/');
        Cell('Yes', 'e,w,k,n,C', '{I XI Ti M XM Tm Cl}1b,2a,3a, s=c');
    end;

    [Test]
    procedure PartModify()
    begin
        Start('Plain', 'M');
        Cell('page No', 'e,n,S,v,C', '{M XM Cl}1a,2a,3a, ~1/b/c s=c');
        Cell('page No', 'e,n,P,v,C', 'P=No {M XM Cl}1a,2a,3a, ~1/b/ s=c');
        Cell('extension No', 'e,n,C', '{M XM Cl}1a,2a,3a, s=c');
    end;

    local procedure Start(NewPageName: Text; NewTriggerName: Text)
    begin
        PageName := NewPageName;
        TriggerName := NewTriggerName;
    end;

    local procedure Cell(Answer: Text; Calls: Text; Expected: Text)
    var
        Step: Codeunit "PTV Step";
        Call: Text;
        Result: Text;
        Shown: Text;
    begin
        ResetData();
        State.Init(TriggerName, Answer);
        foreach Call in Calls.Split(',') do begin
            Commit();
            Step.SetUp(PageName, Call);
            if Step.Run() then begin
                if Call = 'v' then
                    Shown := ' ~' + Step.Result()
                else
                    if Step.Result() <> '' then
                        Result += Call + '=' + Step.Result() + ' ';
            end else
                if Call = 'v' then
                    Shown := ' ~' + Tag()
                else
                    Result += Call + '!' + Tag() + ' ';
            ClearLastError();
        end;
        Result += '{' + State.Trace() + '}' + Rows() + Shown + ' s=';
        Commit();
        Step.SetUp(PageName, 'v');
        if Step.Run() then
            Result += Step.Result()
        else
            Result += 'c';
        ClearLastError();
        Assert.AreEqual(Expected, Result, PageName + ', ' + TriggerName + ', ' + Answer + ', ' + Calls);
    end;

    local procedure ResetData()
    var
        Row: Record "PTV Row";
        CodeRow: Record "PTV Code Row";
        Line: Record "PTV Line";
        Head: Record "PTV Head";
        I: Integer;
    begin
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        for I := 1 to 3 do
            if (I > 1) or (TriggerName = 'M') then begin
                Row.Init();
                Row.Id := I;
                Row.Name := 'a';
                Row.Insert();
                CodeRow.Init();
                CodeRow.Id := Format(I);
                CodeRow.Name := 'a';
                CodeRow.Insert();
            end;
        for I := 1 to 2 do begin
            Line.Init();
            Line.Doc := 1;
            Line.Id := I * 10000;
            Line.Name := 'a';
            Line.Insert();
        end;
        Head.Init();
        Head.Id := 1;
        Head.Insert();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "PTV Row";
        CodeRow: Record "PTV Code Row";
        Line: Record "PTV Line";
    begin
        case PageName of
            'CodeDocument':
                if CodeRow.FindSet() then
                    repeat
                        Result += CodeRow.Id + CodeRow.Name + Added(CodeRow.Other) + ',';
                    until CodeRow.Next() = 0;
            'Split', 'SplitDelayed':
                if Line.FindSet() then
                    repeat
                        Result += Format(Line.Id, 0, 9) + Line.Name + Added(Line.Other) + ',';
                    until Line.Next() = 0;
            else
                if Row.FindSet() then
                    repeat
                        Result += Format(Row.Id) + Row.Name + Added(Row.Other) + ',';
                    until Row.Next() = 0;
        end;
    end;

    local procedure Added(Value: Text): Text
    begin
        if Value = '' then
            exit('');
        exit('+' + Value);
    end;

    // A short name for the last error. Any other error stays as code:text, so that a different one shows in full.
    local procedure Tag(): Text
    var
        E: Text;
    begin
        E := GetLastErrorCode() + ':' + GetLastErrorText();
        while E.Contains('  ') do
            E := E.Replace('  ', ' ');
        E := E.Replace('PTV Code Row', 'T').Replace('PTV Line', 'T').Replace('PTV Row', 'T').Replace('\', ' ');
        if E.StartsWith('TestValidation:Validation error for Field: , Message = ''The view is filtered, and the entry is outside the filter.') then
            exit('E1');
        if E.StartsWith('MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available.') then
            exit('E2');
        if E.StartsWith('TestPageNotOpened:The TestPage is not open.') then
            exit('E9');
        if E.StartsWith('TestWrapped:The T does not exist') then
            exit('E10');
        if E.StartsWith('TestActionNotFound') then
            exit('E11');
        if E.StartsWith('NotSupportedPageViewMode') then
            exit('E12');
        exit(E);
    end;
}
