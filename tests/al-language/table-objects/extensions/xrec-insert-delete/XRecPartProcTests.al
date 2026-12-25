// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects of XRecPartProcObjects.al.
// Probe (al-runner issue 6924): what xRec a procedure sees that the insert and modify triggers of a table extension call on a row a list part writes, once
// called as QxpXRec() and once as Rec.QxpXRec(), with the part in a Card page and in a Document page.
// Area (one test per cell):
//   call form: unqualified (ProcCall), on Rec (RecProcCall);
//   host page: Card, Document;
//   part: no property (Plain); AutoSplitKey (Split); DelayedInsert with CurrPage.Update(true) in the OnValidate of the Comment control (Update); DelayedInsert
//   with a page variable control, CurrPage.Update(true), and an OnInsertRecord that sets the line number (Var). Each part has OnInsertRecord and OnModifyRecord.
//   rows in the part: 0; 2, with New() called on the first one or on the last one.
//   Without a page: Insert(true) and Modify(true) in the test, both call forms.
//   InsertXRec_DocumentHost_*: the cells of the plain and DelayedInsert parts of XRecPartKeyLinkTests.al (corpus pull request 2769, Card host) with a Document
//   host, on the table of this file; those call the procedure unqualified.
// Observed: the log lines (l1, l2, ...) with a line #new, #line, #comment, #again, #close or #code after a step. IB, I, IA, MB, M, MA are the triggers
//   OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeModify, OnModify, OnAfterModify; IR and MR are OnInsertRecord and OnModifyRecord of the page; r= is Rec,
//   x= is xRec in the trigger, p= is xRec in the called procedure (No.|Line No.|Comment). stored: the rows in the table.
// Results (BC 28.5):
//   - In every insert and modify trigger both call forms read the xRec that the trigger reads.
//   - A Card host and a Document host give the same log in every cell that has both.
// BC versions: 27, 28, 29

codeunit 82726 "TBL QXP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        QxpLog: Codeunit "TBL QXP Log";

    local procedure Initialize(TwoRows: Boolean; OtherHostRow: Boolean; Qualified: Boolean)
    var
        QxpLine: Record "TBL QXP Line";
    begin
        QxpLine.DeleteAll(false);
        SeedHead('XPJ');
        SeedHead('XPK');
        if TwoRows then begin
            Seed('XPK', 10000, 'ONE');
            Seed('XPK', 20000, 'TWO');
        end;
        if OtherHostRow then
            Seed('XPJ', 10000, 'OTHER');
        QxpLog.SetQualified(Qualified);
        QxpLog.Reset();
    end;

    local procedure SeedHead(CodeValue: Code[10])
    var
        Head: Record "TBL QXP Head";
    begin
        if Head.Get(CodeValue) then
            exit;
        Head.Init();
        Head.Code := CodeValue;
        Head.Insert(false);
    end;

    local procedure Seed(HeadCode: Code[10]; LineNo: Integer; CommentText: Text[80])
    var
        QxpLine: Record "TBL QXP Line";
    begin
        QxpLine.Init();
        QxpLine.Kind := QxpLine.Kind::Shown;
        QxpLine."No." := HeadCode;
        QxpLine."Line No." := LineNo;
        QxpLine.Comment := CommentText;
        QxpLine.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        QxpLine: Record "TBL QXP Line";
        Stored: Text;
        i: Integer;
    begin
        for i := 1 to QxpLog.Count() do
            Observer.Observe('l' + Format(i), QxpLog.Line(i));
        if QxpLine.FindSet() then
            repeat
                Stored += QxpLog.Row(QxpLine) + ' ';
            until QxpLine.Next() = 0;
        Observer.Observe('stored', Stored.TrimEnd());
    end;

    local procedure RunPlainCard(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Plain Card";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(30000);
        QxpLog.Step('line');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunPlainDocument(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Plain Document";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(30000);
        QxpLog.Step('line');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunSplitCard(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Split Card";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunSplitDocument(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Split Document";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunUpdateCard(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Update Card";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(30000);
        QxpLog.Step('line');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunUpdateDocument(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Update Document";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(30000);
        QxpLog.Step('line');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunVarCard(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Var Card";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    local procedure RunVarDocument(var Observer: Codeunit "Probe Observer"; Rows: Text; Qualified: Boolean)
    var
        Host: TestPage "TBL QXP Var Document";
    begin
        Initialize(Rows <> '0', false, Qualified);
        Host.OpenEdit();
        Host.GoToKey('XPK');
        case Rows of
            'First':
                Host.Lines.First();
            'Last':
                Host.Lines.Last();
        end;
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        QxpLog.Step('comment');
        Host.Lines.CommentF.SetValue('AGAIN');
        QxpLog.Step('again');
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CodeWithoutPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(true, false, false);
        RunCode();
        ObserveAll(Observer);
        Observer.Expect('l1', 'IB,I,IA r=XPK|30000|CODE x=XPK|30000|CODE p=XPK|30000|CODE');
        Observer.Expect('l2', 'MB,M,MA r=XPK|30000|CODE2 x=XPK|30000|CODE2 p=XPK|30000|CODE2');
        Observer.Expect('l3', '#code');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|CODE2');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Plain_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|0|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Plain_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|10000|ONE');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Plain_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|20000|TWO');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Plain_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|0|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Plain_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|10000|ONE');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Plain_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|20000|TWO');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Split_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|20000|AGAIN x=XPK|0|');
        Observer.Expect('l5', 'IB,I,IA r=XPK|20000|AGAIN x=XPK|0| p=XPK|0|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|20000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Split_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|15000|AGAIN x=XPK|10000|ONE');
        Observer.Expect('l5', 'IB,I,IA r=XPK|15000|AGAIN x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|15000|AGAIN XPK|20000|TWO');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Split_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|30000|AGAIN x=XPK|20000|TWO');
        Observer.Expect('l5', 'IB,I,IA r=XPK|30000|AGAIN x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Split_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|20000|AGAIN x=XPK|0|');
        Observer.Expect('l5', 'IB,I,IA r=XPK|20000|AGAIN x=XPK|0| p=XPK|0|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|20000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Split_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|15000|AGAIN x=XPK|10000|ONE');
        Observer.Expect('l5', 'IB,I,IA r=XPK|15000|AGAIN x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|15000|AGAIN XPK|20000|TWO');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Split_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|30000|AGAIN x=XPK|20000|TWO');
        Observer.Expect('l5', 'IB,I,IA r=XPK|30000|AGAIN x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Update_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Update_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Update_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Update_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Update_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Update_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Var_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|10000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|10000|AGAIN x=XPK|10000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|10000|AGAIN x=XPK|10000|PAGE p=XPK|10000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Var_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_CardHost_Var_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Var_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, '0', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|10000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|10000|AGAIN x=XPK|10000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|10000|AGAIN x=XPK|10000|PAGE p=XPK|10000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Var_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, 'First', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_ProcCall_DocumentHost_Var_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, 'Last', false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CodeWithoutPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(true, false, true);
        RunCode();
        ObserveAll(Observer);
        Observer.Expect('l1', 'IB,I,IA r=XPK|30000|CODE x=XPK|30000|CODE p=XPK|30000|CODE');
        Observer.Expect('l2', 'MB,M,MA r=XPK|30000|CODE2 x=XPK|30000|CODE2 p=XPK|30000|CODE2');
        Observer.Expect('l3', '#code');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|CODE2');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Plain_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|0|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Plain_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|10000|ONE');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Plain_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainCard(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|20000|TWO');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Plain_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|0|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Plain_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|10000|ONE');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Plain_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPlainDocument(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000| x=XPK|20000|TWO');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', '#again');
        Observer.Expect('l7', 'MR r=XPK|30000|AGAIN x=XPK|30000|');
        Observer.Expect('l8', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Split_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|20000|AGAIN x=XPK|0|');
        Observer.Expect('l5', 'IB,I,IA r=XPK|20000|AGAIN x=XPK|0| p=XPK|0|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|20000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Split_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|15000|AGAIN x=XPK|10000|ONE');
        Observer.Expect('l5', 'IB,I,IA r=XPK|15000|AGAIN x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|15000|AGAIN XPK|20000|TWO');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Split_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitCard(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|30000|AGAIN x=XPK|20000|TWO');
        Observer.Expect('l5', 'IB,I,IA r=XPK|30000|AGAIN x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Split_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|20000|AGAIN x=XPK|0|');
        Observer.Expect('l5', 'IB,I,IA r=XPK|20000|AGAIN x=XPK|0| p=XPK|0|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|20000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Split_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|15000|AGAIN x=XPK|10000|ONE');
        Observer.Expect('l5', 'IB,I,IA r=XPK|15000|AGAIN x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|15000|AGAIN XPK|20000|TWO');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Split_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunSplitDocument(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#comment');
        Observer.Expect('l3', '#again');
        Observer.Expect('l4', 'IR r=XPK|30000|AGAIN x=XPK|20000|TWO');
        Observer.Expect('l5', 'IB,I,IA r=XPK|30000|AGAIN x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Update_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Update_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Update_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateCard(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Update_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Update_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Update_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunUpdateDocument(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IR r=XPK|30000|PAGE x=XPK|30000|');
        Observer.Expect('l4', 'IB,I,IA r=XPK|30000|PAGE x=XPK|30000| p=XPK|30000|');
        Observer.Expect('l5', '#comment');
        Observer.Expect('l6', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l7', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l8', '#again');
        Observer.Expect('l9', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Var_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|10000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|10000|AGAIN x=XPK|10000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|10000|AGAIN x=XPK|10000|PAGE p=XPK|10000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Var_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_CardHost_Var_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarCard(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Var_0Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, '0', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|10000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|10000|AGAIN x=XPK|10000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|10000|AGAIN x=XPK|10000|PAGE p=XPK|10000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Var_First()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, 'First', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    [Test]
    procedure InsertModifyXRec_RecProcCall_DocumentHost_Var_Last()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVarDocument(Observer, 'Last', true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', 'IR r=XPK|0|PAGE x=XPK|0|');
        Observer.Expect('l3', 'IB,I,IA r=XPK|30000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MR r=XPK|30000|AGAIN x=XPK|30000|PAGE');
        Observer.Expect('l6', 'MB,M,MA r=XPK|30000|AGAIN x=XPK|30000|PAGE p=XPK|30000|PAGE');
        Observer.Expect('l7', '#again');
        Observer.Expect('l8', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|30000|AGAIN');
        Observer.Verify();
    end;

    local procedure RunCode()
    var
        QxpLine: Record "TBL QXP Line";
    begin
        QxpLine.Get(QxpLine.Kind::Shown, 'XPK', 10000);
        QxpLine."Line No." := 30000;
        QxpLine.Comment := 'CODE';
        QxpLine.Insert(true);
        QxpLine.Comment := 'CODE2';
        QxpLine.Modify(true);
        QxpLog.Step('code');
    end;

    local procedure StepsTwinPlain(var Host: TestPage "TBL QXP Twin Plain Document"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        QxpLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            QxpLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            QxpLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            QxpLog.Step('line');
        end;
    end;

    local procedure RunTwinPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL QXP Twin Plain Document";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsTwinPlain(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleTwinPlain(var Host: TestPage "TBL QXP Twin Plain Document")
    var
        QxpLine: Record "TBL QXP Line";
    begin
        StepsTwinPlain(Host, QxpLine.Get(QxpLine.Kind::Shown, 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalTwinPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Head: Record "TBL QXP Head";
    begin
        Initialize(TwoRows, false, false);
        Head.Get('XPK');
        Page.RunModal(Page::"TBL QXP Twin Plain Document", Head);
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_0Rows_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, false, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_0Rows_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, false, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_First_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, true, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_First_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, true, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_Last_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, true, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_Last_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, true, true, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_0Rows_TwoNewRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, false, false, false, false, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#new');
        Observer.Expect('l5', '#line');
        Observer.Expect('l6', 'IB,I,IA r=XPK|60000| x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l7', '#close');
        Observer.Expect('stored', 'XPK|50000| XPK|60000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Plain_OtherHostRow_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinPlain(Observer, false, false, true, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPJ|10000|OTHER p=XPJ|10000|OTHER');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPJ|10000|OTHER XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleTwinPlain')]
    procedure InsertXRec_DocumentHost_Plain_0Rows_LineAndComment_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalTwinPlain(Observer, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleTwinPlain')]
    procedure InsertXRec_DocumentHost_Plain_First_LineAndComment_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalTwinPlain(Observer, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l4', '#comment');
        Observer.Expect('l5', 'MB,M,MA r=XPK|50000|PAGE x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l6', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;

    local procedure StepsTwinDelayed(var Host: TestPage "TBL QXP Twin Delayed Document"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        QxpLog.Reset();
        Host.Lines.New();
        QxpLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        QxpLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            QxpLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            QxpLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            QxpLog.Step('line');
        end;
    end;

    local procedure RunTwinDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL QXP Twin Delayed Document";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsTwinDelayed(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleTwinDelayed(var Host: TestPage "TBL QXP Twin Delayed Document")
    var
        QxpLine: Record "TBL QXP Line";
    begin
        StepsTwinDelayed(Host, QxpLine.Get(QxpLine.Kind::Shown, 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalTwinDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Head: Record "TBL QXP Head";
    begin
        Initialize(TwoRows, false, false);
        Head.Get('XPK');
        Page.RunModal(Page::"TBL QXP Twin Delayed Document", Head);
        QxpLog.Step('close');
        ObserveAll(Observer);
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_0Rows_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, false, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_0Rows_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, false, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_First_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, true, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_First_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, true, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_Last_LineOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, true, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l4', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_Last_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, true, true, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPK|20000|TWO p=XPK|20000|TWO');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_0Rows_TwoNewRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, false, false, false, false, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', 'IB,I,IA r=XPK|50000| x=XPK|0| p=XPK|0|');
        Observer.Expect('l4', '#new');
        Observer.Expect('l5', '#line');
        Observer.Expect('l6', 'IB,I,IA r=XPK|60000| x=XPK|50000| p=XPK|50000|');
        Observer.Expect('l7', '#close');
        Observer.Expect('stored', 'XPK|50000| XPK|60000|');
        Observer.Verify();
    end;

    [Test]
    procedure InsertXRec_DocumentHost_Delayed_OtherHostRow_LineAndComment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwinDelayed(Observer, false, false, true, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPJ|10000|OTHER p=XPJ|10000|OTHER');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPJ|10000|OTHER XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleTwinDelayed')]
    procedure InsertXRec_DocumentHost_Delayed_0Rows_LineAndComment_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalTwinDelayed(Observer, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPK|0| p=XPK|0|');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPK|50000|PAGE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleTwinDelayed')]
    procedure InsertXRec_DocumentHost_Delayed_First_LineAndComment_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalTwinDelayed(Observer, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#line');
        Observer.Expect('l3', '#comment');
        Observer.Expect('l4', 'IB,I,IA r=XPK|50000|PAGE x=XPK|10000|ONE p=XPK|10000|ONE');
        Observer.Expect('l5', '#close');
        Observer.Expect('stored', 'XPK|10000|ONE XPK|20000|TWO XPK|50000|PAGE');
        Observer.Verify();
    end;
}
