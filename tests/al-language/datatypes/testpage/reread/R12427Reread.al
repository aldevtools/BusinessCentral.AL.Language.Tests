// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427RereadTables.al, R12427RereadPages.al and the writer page below (RR *)
// Probe: al-runner issues 12427 and 12428. When does an open TestPage read its row from the database again, and what do its
//   controls (table fields, a FlowField, a page variable set in OnAfterGetRecord, two expressions over Rec) show then?
//   Each test asserts one string: the control values, the page trigger log (O OnOpenPage, F(Which) OnFindRecord, G
//   OnAfterGetRecord, C OnAfterGetCurrRecord, prefixed by the page instance number; p = the part), and the stored row.
//   "code" = the test writes the row (Txt, Done) and adds a member after the page is open.
// Result:
//   The row is read again after View()/Edit() that change the mode (Edit() on an edit page and View() on a view page do
//   nothing), after one of the page's own actions, after GoToRecord on the same row and First(), and after AL code in
//   another page's action or OnValidate changed a row the page shows. It is not read after a write by test code alone,
//   after opening or closing a page, after another page's action that writes nothing or a Modify that changes nothing,
//   after a write to a row or table the page does not show, or after the other page's own save of a typed value.
//   An unsaved typed value is saved before the row is read. When that save conflicts, View() does nothing.
//   A list reads only the current row; other rows are read when the cursor reaches them.
//   A control over an expression is computed when the row is read, not when the test reads the control.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: another page's write that inserts, deletes or renames a row; a write followed by an error; a page opened
//   with Trap; writes from another page's OnOpenPage or other triggers; a ListPart as the writing page; UpdatePropagation;
//   the same through a codeunit or report run by test code.
// BC versions: 27, 28, 29

page 93928 "RR Writer"
{
    PageType = Card;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Other; Rec.Other)
            {
                ApplicationArea = All;
                trigger OnValidate()
                var
                    Change: Codeunit "RR Change";
                begin
                    Change.Change('X', 'val');
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Touch)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Modify();
                end;
            }
            action(RecOnly)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Txt := 'mem';
                end;
            }
            action(VarX)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RR Change";
                begin
                    Change.Change('X', 'var');
                end;
            }
            action(ModAllX)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "RR Row";
                begin
                    Row.SetRange("No.", 'X');
                    Row.ModifyAll(Txt, 'all');
                end;
            }
            action(SameX)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "RR Row";
                begin
                    Row.Get('X');
                    Row.Modify();
                end;
            }
            action(WriteLine)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Line: Record "RR Line";
                begin
                    Line.Get('X', 10000);
                    Line.Txt := 'lact';
                    Line.Modify();
                end;
            }
        }
    }
}

codeunit 93922 "RR Reread Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RR Log";

    local procedure Init(TwoLines: Boolean)
    var
        Row: Record "RR Row";
        Member: Record "RR Member";
        Line: Record "RR Line";
    begin
        Row.DeleteAll();
        Member.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Other := 'o';
        Row.Insert();
        Row."No." := 'Y';
        Row.Txt := 'yold';
        Row.Insert();
        Line.Owner := 'X';
        Line."Line No." := 10000;
        Line.Txt := 'l1';
        Line.Insert();
        if TwoLines then begin
            Line."Line No." := 20000;
            Line.Txt := 'l2';
            Line.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    // Line feeds of an error text become '~', so the expected text fits one literal.
    local procedure Check(Expected: Text; Actual: Text)
    var
        LineFeed: Char;
    begin
        LineFeed := 10;
        Assert.AreEqual(Expected, Actual.Replace(Format(LineFeed), '~'), 'observed on real BC');
    end;

    local procedure ReadCard(var P: TestPage "RR Card"): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7', P.Txt.Value(), P.Other.Value(), P.Done.Value(), P.Members.Value(), P.VarC.Value(), P.FnRecC.Value(), P.FnDbC.Value()));
    end;

    local procedure Stored(): Text
    var
        Row: Record "RR Row";
    begin
        Row.Get('X');
        exit(StrSubstNo('%1,%2,%3', Row.Txt, Row.Other, Row.Done));
    end;

    local procedure Run(ViewMode: Boolean; Pre: Text; Ev: Text; Typed: Boolean; ReadBefore: Boolean; Expected: Text)
    var
        Row: Record "RR Row";
        RowY: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Card";
        Q: TestPage "RR Card";
        T: TestPage "RR Card Two";
        L: TestPage "RR List";
        LL: TestPage "RR Line List";
        Out: Text;
        EvLog: Text;
    begin
        Init(true);
        Row.Get('X');
        RowY.Get('Y');
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        P.GoToRecord(Row);
        if Typed then
            P.Other.SetValue('typed');
        if ReadBefore then
            Out := 'before=' + ReadCard(P) + ' ';
        case Pre of
            'code':
                begin
                    Change.Change('X', 'code');
                    Commit();
                end;
            'nocommit':
                Change.Change('X', 'code');
            'member':
                begin
                    Change.AddMember('X');
                    Commit();
                end;
        end;
        Log.Take();
        case Ev of
            'view':
                P.View().Invoke();
            'edit':
                P.Edit().Invoke();
            'viewedit':
                begin
                    P.View().Invoke();
                    Log.Add('|');
                    P.Edit().Invoke();
                end;
            'ownNop':
                P.Nop.Invoke();
            'ownUpdT':
                P.UpdTrue.Invoke();
            'ownUpdF':
                P.UpdFalse.Invoke();
            'ownSetNew':
                P.SetNew.Invoke();
            'ownMember':
                P.MemberOnly.Invoke();
            'goto':
                P.GoToRecord(Row);
            'first':
                P.First();
            '2open':
                Q.OpenEdit();
            '2goto':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                end;
            '2close':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Q.Close();
                end;
            '2nop', '2nopclose', '2updT', '2updF', '2setv', '2setvclose', '2setvtxt', '2act', '2actclose', '2member':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Log.Add('|');
                    case Ev of
                        '2nop', '2nopclose':
                            Q.Nop.Invoke();
                        '2updT':
                            Q.UpdTrue.Invoke();
                        '2updF':
                            Q.UpdFalse.Invoke();
                        '2setv', '2setvclose':
                            Q.Other.SetValue('sec');
                        '2setvtxt':
                            Q.Txt.SetValue('sec');
                        '2act', '2actclose':
                            Q.SetNew.Invoke();
                        '2member':
                            Q.MemberOnly.Invoke();
                    end;
                    if Ev in ['2nopclose', '2setvclose', '2setvtxt', '2actclose', '2member'] then
                        Q.Close();
                end;
            '2two':
                begin
                    T.OpenEdit();
                    T.GoToRecord(Row);
                    T.SetNew.Invoke();
                    T.Close();
                end;
            '2list':
                begin
                    L.OpenEdit();
                    L.GoToRecord(Row);
                    L.SetNew.Invoke();
                    L.Close();
                end;
            '2otherrow':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(RowY);
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2viewact':
                begin
                    Q.OpenView();
                    Q.GoToRecord(Row);
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2lines':
                begin
                    LL.OpenEdit();
                    LL.Nop.Invoke();
                    LL.Close();
                end;
        end;
        EvLog := Log.Take();
        Out += 'v=' + ReadCard(P) + ' e=' + EvLog;
        Out += ' r=' + Log.Take();
        Out += ' s=' + Stored();
        if Typed then begin
            asserterror
            begin
                P.Close();
                Error('closed;%1;log=%2', Stored(), Log.Take());
            end;
            Out += ' close=' + GetLastErrorText();
        end;
        Check(Expected, Out);
    end;

    local procedure ReadBare(var P: TestPage "RR Card Bare"): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6', P.Txt.Value(), P.Other.Value(), P.Done.Value(), P.Members.Value(), P.FnRecC.Value(), P.FnDbC.Value()));
    end;

    local procedure Bare(ViewMode: Boolean; Pre: Text; Ev: Text; Expected: Text)
    var
        Row: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Card Bare";
        Q: TestPage "RR Card Bare";
    begin
        Init(true);
        Row.Get('X');
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        P.GoToRecord(Row);
        case Pre of
            'code':
                begin
                    Change.Change('X', 'code');
                    Commit();
                end;
            'member':
                Change.AddMember('X');
        end;
        case Ev of
            'view':
                P.View().Invoke();
            'edit':
                P.Edit().Invoke();
            '2act':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2setv':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Q.Done.SetValue(true);
                    Q.Close();
                end;
            '2nop':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Q.Nop.Invoke();
                end;
        end;
        Check(Expected, 'v=' + ReadBare(P));
    end;

    local procedure ReadList(var P: TestPage "RR List"): Text
    begin
        exit(StrSubstNo('%1:%2,%3,%4,%5,%6,%7,%8', P."No.".Value(), P.Txt.Value(), P.Other.Value(), P.Done.Value(), P.Members.Value(), P.VarC.Value(), P.FnRecC.Value(), P.FnDbC.Value()));
    end;

    local procedure ListRun(ViewMode: Boolean; Pre: Text; Ev: Text; Typed: Boolean; Expected: Text)
    var
        Row: Record "RR Row";
        RowY: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR List";
        Q: TestPage "RR List";
        Out: Text;
        EvLog: Text;
        Has: Boolean;
    begin
        Init(true);
        Row.Get('X');
        RowY.Get('Y');
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        P.GoToRecord(Row);
        if Typed then
            P.Other.SetValue('typed');
        case Pre of
            'code':
                Change.Change('X', 'code');
            'codeY':
                Change.Change('Y', 'code');
        end;
        Commit();
        Log.Take();
        case Ev of
            'view':
                P.View().Invoke();
            'edit':
                P.Edit().Invoke();
            'ownNop':
                P.Nop.Invoke();
            '2act':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Log.Add('|');
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2actY':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(RowY);
                    Log.Add('|');
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2nop':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Log.Add('|');
                    Q.Nop.Invoke();
                    Q.Close();
                end;
        end;
        EvLog := Log.Take();
        Out := 'v=' + ReadList(P) + ' e=' + EvLog + ' r=' + Log.Take();
        Has := P.Next();
        Out += ' next=' + Format(Has) + ':' + ReadList(P) + ' n=' + Log.Take();
        Has := P.Previous();
        Out += ' prev=' + ReadList(P) + ' p=' + Log.Take();
        if Typed then begin
            Row.Get('X');
            Out += ' s=' + Row.Txt + ',' + Row.Other;
        end;
        Check(Expected, Out);
    end;

    local procedure ReadTemp(var P: TestPage "RR Card Temp"): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7', P.Txt.Value(), P.Other.Value(), P.Done.Value(), P.Members.Value(), P.VarC.Value(), P.FnRecC.Value(), P.FnDbC.Value()));
    end;

    local procedure TempRun(Ev: Text; Typed: Boolean; Expected: Text)
    var
        Row: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Card Temp";
        Q: TestPage "RR Card";
        Out: Text;
        EvLog: Text;
    begin
        Init(true);
        Row.Get('X');
        P.OpenEdit();
        if Typed then
            P.Other.SetValue('typed');
        Change.Change('X', 'code');
        Commit();
        Log.Take();
        case Ev of
            'view':
                P.View().Invoke();
            '2act':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Log.Add('|');
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
        end;
        EvLog := Log.Take();
        Out := 'v=' + ReadTemp(P) + ' e=' + EvLog + ' r=' + Log.Take();
        Check(Expected, Out);
    end;

    local procedure ReadDoc(var P: TestPage "RR Doc") Out: Text
    begin
        Out := StrSubstNo('%1,%2,line=%3', P.Txt.Value(), P.Members.Value(), P.Lines.LineTxt.Value());
    end;

    local procedure DocRun(ViewMode: Boolean; Pre: Text; Ev: Text; SecondLine: Boolean; Expected: Text)
    var
        Row: Record "RR Row";
        Line: Record "RR Line";
        Change: Codeunit "RR Change";
        P: TestPage "RR Doc";
        Q: TestPage "RR Card";
        LL: TestPage "RR Line List";
        Out: Text;
        EvLog: Text;
    begin
        Init(true);
        Row.Get('X');
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
        P.GoToRecord(Row);
        P.Lines.First();
        if SecondLine then
            P.Lines.Next();
        if Pre = 'code' then begin
            Change.Change('X', 'code');
            Line.ModifyAll(Txt, 'lcode');
            Commit();
        end;
        Log.Take();
        case Ev of
            'view':
                P.View().Invoke();
            'edit':
                P.Edit().Invoke();
            'ownNop':
                P.Nop.Invoke();
            '2hdr':
                begin
                    Q.OpenEdit();
                    Q.GoToRecord(Row);
                    Log.Add('|');
                    Q.SetNew.Invoke();
                    Q.Close();
                end;
            '2line':
                begin
                    LL.OpenEdit();
                    LL.First();
                    if SecondLine then
                        LL.Next();
                    LL.SetLine.Invoke();
                    LL.Close();
                end;
            '2linenop':
                begin
                    LL.OpenEdit();
                    LL.Nop.Invoke();
                    LL.Close();
                end;
        end;
        EvLog := Log.Take();
        Out := 'v=' + ReadDoc(P) + ' e=' + EvLog + ' r=' + Log.Take();
        P.Lines.First();
        Out += ' first=' + P.Lines.LineTxt.Value() + ' n=' + Log.Take();
        Check(Expected, Out);
    end;

    local procedure WriterRun(CodeFirst: Boolean; OnRow: Code[10]; Ev: Text; Expected: Text)
    var
        Row: Record "RR Row";
        QRow: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Card";
        Q: TestPage "RR Writer";
        LL: TestPage "RR Line List";
        EvLog: Text;
    begin
        Init(false);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        if CodeFirst then begin
            Change.Change('X', 'code');
            Commit();
        end;
        if Ev <> 'linelist' then begin
            Q.OpenEdit();
            QRow.Get(OnRow);
            Q.GoToRecord(QRow);
        end;
        Log.Take();
        case Ev of
            'touch':
                Q.Touch.Invoke();
            'reconly':
                Q.RecOnly.Invoke();
            'varx':
                Q.VarX.Invoke();
            'modall':
                Q.ModAllX.Invoke();
            'samex':
                Q.SameX.Invoke();
            'line':
                Q.WriteLine.Invoke();
            'validate':
                Q.Other.SetValue('v');
            'linelist':
                begin
                    LL.OpenEdit();
                    LL.SetLine.Invoke();
                end;
        end;
        EvLog := Log.Take();
        Row.Get('X');
        Check(Expected, StrSubstNo('v=%1,%2,%3 e=%4 s=%5', P.Txt.Value(), P.Done.Value(), P.Members.Value(), EvLog, Row.Txt));
    end;

    // View() and Edit()

    [Test]
    procedure TestCodeWrite_AloneDoesNotReread()
    begin
        Run(false, 'code', 'none', false, false, 'v=old,o,No,0,old,f:old,0 e= r= s=code,o,Yes');
    end;

    [Test]
    procedure View_OnEditCard_Rereads()
    begin
        Run(false, 'code', 'view', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure ViewThenEdit_RereadsTwice()
    begin
        Run(false, 'code', 'viewedit', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(=) 1G 1C | 1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure Edit_OnViewCard_Rereads()
    begin
        Run(true, 'code', 'edit', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure TestCodeWrite_ViewCardDoesNotReread()
    begin
        Run(true, 'code', 'none', false, false, 'v=old,o,No,0,old,f:old,0 e= r= s=code,o,Yes');
    end;

    [Test]
    procedure Edit_OnEditCard_DoesNotReread()
    begin
        Run(false, 'code', 'edit', false, false, 'v=old,o,No,0,old,f:old,0 e= r= s=code,o,Yes');
    end;

    [Test]
    procedure View_OnViewCard_DoesNotReread()
    begin
        Run(true, 'code', 'view', false, false, 'v=old,o,No,0,old,f:old,0 e= r= s=code,o,Yes');
    end;

    // The page's own actions and navigation

    [Test]
    procedure OwnEmptyAction_Rereads()
    begin
        Run(false, 'code', 'ownNop', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1G 1G 1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure OwnActionUpdateFalse_Rereads()
    begin
        Run(false, 'code', 'ownUpdF', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1G 1G 1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure OwnActionUpdateTrue_Rereads()
    begin
        Run(false, 'code', 'ownUpdT', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1G 1G 1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure GoToSameRecord_Rereads()
    begin
        Run(false, 'code', 'goto', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(-) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure First_Rereads()
    begin
        Run(false, 'code', 'first', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(-) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure View_AfterUncommittedWrite_Rereads()
    begin
        Run(false, 'nocommit', 'view', false, false, 'v=code,o,Yes,1,code,f:code,1 e=1F(=) 1G 1C  r= s=code,o,Yes');
    end;

    [Test]
    procedure OwnActionModify_ShowsNewRow()
    begin
        Run(false, 'none', 'ownSetNew', false, false, 'v=act,o,Yes,1,act,f:act,1 e=1G 1G 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure View_AfterOtherTableInsert_RecountsFlowField()
    begin
        Run(false, 'member', 'view', false, false, 'v=old,o,No,1,old,f:old,1 e=1F(=) 1G 1C  r= s=old,o,No');
    end;

    [Test]
    procedure OwnActionOtherTableInsert_RecountsFlowField()
    begin
        Run(false, 'none', 'ownMember', false, false, 'v=old,o,No,1,old,f:old,1 e=1G 1G 1F(=) 1G 1C  r= s=old,o,No');
    end;

    // A second page

    [Test]
    procedure SecondPageOpen_DoesNotReread()
    begin
        Run(false, 'code', '2open', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageGoToSameRow_DoesNotReread()
    begin
        Run(false, 'code', '2goto', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageClose_DoesNotReread()
    begin
        Run(false, 'code', '2close', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageEmptyAction_StaysOpen_DoesNotReread()
    begin
        Run(false, 'code', '2nop', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageEmptyAction_Closed_DoesNotReread()
    begin
        Run(false, 'code', '2nopclose', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageActionUpdateTrue_NoWrite_DoesNotReread()
    begin
        Run(false, 'code', '2updT', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageActionUpdateFalse_NoWrite_DoesNotReread()
    begin
        Run(false, 'code', '2updF', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageSetValue_StaysOpen_DoesNotReread()
    begin
        Run(false, 'code', '2setv', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C |  r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageSetValue_SavedAtClose_DoesNotReread()
    begin
        Run(false, 'code', '2setvclose', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C |  r= s=code,sec,Yes');
    end;

    [Test]
    procedure SecondPageActionWrite_StaysOpen_Rereads()
    begin
        Run(false, 'none', '2act', false, false, 'v=act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure SecondPageActionWrite_Closed_Rereads()
    begin
        Run(false, 'none', '2actclose', false, false, 'v=act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure OtherPageObjectActionWrite_Rereads()
    begin
        Run(false, 'none', '2two', false, false, 'v=act,o,Yes,1,act,f:act,1 e=1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure ListPageActionWrite_Rereads()
    begin
        Run(false, 'none', '2list', false, false, 'v=act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX 2GX 2GX 2F(=>) 2GX 2GY 2GX 2F(=) 2GX 2CX 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure SecondPageWritesOtherRow_DoesNotReread()
    begin
        Run(false, 'code', '2otherrow', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C 2G 2C 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    [Test]
    procedure ViewModeSecondPageActionWrite_Rereads()
    begin
        Run(false, 'none', '2viewact', false, false, 'v=act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C 2G 2G 2F(=) 2G 2C 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure SecondPageSetValueSameField_DoesNotReread()
    begin
        Run(false, 'none', '2setvtxt', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C |  r= s=sec,o,No');
    end;

    [Test]
    procedure OtherTablePageEmptyAction_DoesNotReread()
    begin
        Run(false, 'code', '2lines', false, false, 'v=old,o,No,0,old,f:old,0 e= r= s=code,o,Yes');
    end;

    [Test]
    procedure SecondPageWritesOtherTableOnly_DoesNotReread()
    begin
        Run(false, 'none', '2member', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=old,o,No');
    end;

    [Test]
    procedure SecondPageActionWrite_AfterControlsWereRead_Rereads()
    begin
        Run(false, 'none', '2actclose', false, true, 'before=old,o,No,0,old,f:old,0 v=act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C 1F(=) 1G 1C  r= s=act,o,Yes');
    end;

    [Test]
    procedure ViewCard_SecondPageEmptyAction_DoesNotReread()
    begin
        Run(true, 'code', '2nopclose', false, false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes');
    end;

    // An unsaved typed value on the page that is read again

    [Test]
    procedure Typed_NoEvent_StaysUnsaved()
    begin
        Run(false, 'none', 'none', true, false, 'v=old,typed,No,0,old,f:old,0 e= r= s=old,o,No close=closed;old,typed,No;log=');
    end;

    [Test]
    procedure Typed_RowChanged_CloseReportsConflict()
    begin
        Run(false, 'code', 'none', true, false, 'v=old,typed,No,0,old,f:old,0 e= r= s=code,o,Yes close=The changes to the RR Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.~~Identification fields and values:~~No.=''X''');
    end;

    [Test]
    procedure Typed_View_SavesThenRereads()
    begin
        Run(false, 'none', 'view', true, false, 'v=old,typed,No,0,old,f:old,0 e=1F(=) 1G 1C  r= s=old,typed,No close=closed;old,typed,No;log=');
    end;

    [Test]
    procedure Typed_RowChanged_ViewDoesNothing()
    begin
        Run(false, 'code', 'view', true, false, 'v=old,typed,No,0,old,f:old,0 e= r= s=code,o,Yes close=closed;code,o,Yes;log=');
    end;

    [Test]
    procedure Typed_SecondPageActionWrite_SavesTypedFirst()
    begin
        Run(false, 'none', '2actclose', true, false, 'v=act,typed,Yes,1,act,f:act,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2F(=) 2G 2C 2G 2G 2F(=) 2G 2C 1F(=) 1G 1C  r= s=act,typed,Yes close=closed;act,typed,Yes;log=');
    end;

    [Test]
    procedure Typed_SecondPageEmptyAction_SavesTyped()
    begin
        Run(false, 'none', '2nopclose', true, false, 'v=old,typed,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2F(=) 2G 2C 2G 2G 2F(=) 2G 2C  r= s=old,typed,No close=closed;old,typed,No;log=');
    end;

    [Test]
    procedure Typed_RowChanged_SecondPageEmptyAction_Keeps()
    begin
        Run(false, 'code', '2nopclose', true, false, 'v=old,typed,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r= s=code,o,Yes close=closed;code,o,Yes;log=');
    end;

    [Test]
    procedure Typed_OwnEmptyAction_SavesThenRereads()
    begin
        Run(false, 'none', 'ownNop', true, false, 'v=old,typed,No,0,old,f:old,0 e=1G 1G 1F(=) 1G 1C  r= s=old,typed,No close=closed;old,typed,No;log=');
    end;

    [Test]
    procedure Typed_RowChanged_OwnEmptyAction_DoesNothing()
    begin
        Run(false, 'code', 'ownNop', true, false, 'v=old,typed,No,0,old,f:old,0 e= r= s=code,o,Yes close=closed;code,o,Yes;log=');
    end;

    // A card without page variable and triggers

    [Test]
    procedure BareCard_TestCodeWrite_DoesNotReread()
    begin
        Bare(false, 'code', 'none', 'v=old,o,No,0,f:old,0');
    end;

    [Test]
    procedure BareCard_View_Rereads()
    begin
        Bare(false, 'code', 'view', 'v=code,o,Yes,1,f:code,1');
    end;

    [Test]
    procedure BareCard_SecondPageActionModify_Rereads()
    begin
        Bare(false, 'none', '2act', 'v=old,o,Yes,0,f:old,0');
    end;

    [Test]
    procedure BareCard_SecondPageSetValue_DoesNotReread()
    begin
        Bare(false, 'none', '2setv', 'v=old,o,No,0,f:old,0');
    end;

    [Test]
    procedure BareCard_SecondPageEmptyAction_DoesNotReread()
    begin
        Bare(false, 'code', '2nop', 'v=old,o,No,0,f:old,0');
    end;

    [Test]
    procedure BareCard_EditOnViewCard_Rereads()
    begin
        Bare(true, 'code', 'edit', 'v=code,o,Yes,1,f:code,1');
    end;

    [Test]
    procedure BareCard_ViewAfterUncommittedInsert_Recounts()
    begin
        Bare(false, 'member', 'view', 'v=old,o,No,1,f:old,1');
    end;

    [Test]
    procedure BareCard_TestCodeInsert_KeepsOldCount()
    begin
        Bare(false, 'member', 'none', 'v=old,o,No,0,f:old,0');
    end;

    [Test]
    procedure BareCard_SecondPageModifyUnchanged_DoesNotReread()
    begin
        Bare(false, 'code', '2act', 'v=old,o,No,0,f:old,0');
    end;

    // A list: current row and other rows

    [Test]
    procedure List_NoEvent_OtherRowsReadOnMove()
    begin
        ListRun(false, 'code', 'none', false, 'v=X:old,o,No,0,old,f:old,0 e= r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:code,o,Yes,1,code,f:code,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_View_RereadsCurrentRow()
    begin
        ListRun(false, 'code', 'view', false, 'v=X:code,o,Yes,1,code,f:code,1 e=1F(=) 1GX 1CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:code,o,Yes,1,code,f:code,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_EditOnViewList_RereadsCurrentRow()
    begin
        ListRun(true, 'code', 'edit', false, 'v=X:code,o,Yes,1,code,f:code,1 e=1F(=) 1GX 1CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:code,o,Yes,1,code,f:code,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_SecondListActionWrite_Rereads()
    begin
        ListRun(false, 'none', '2act', false, 'v=X:act,o,Yes,1,act,f:act,1 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX | 2GX 2GX 2F(=>) 2GX 2GY 2GX 2F(=) 2GX 2CX 1F(=) 1GX 1CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:act,o,Yes,1,act,f:act,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_SecondListEmptyAction_DoesNotReread()
    begin
        ListRun(false, 'code', '2nop', false, 'v=X:old,o,No,0,old,f:old,0 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX | 2GX 2GX 2F(=>) 2GX 2GY 2GX 2F(=) 2GX 2CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:code,o,Yes,1,code,f:code,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_OwnEmptyAction_Rereads()
    begin
        ListRun(false, 'code', 'ownNop', false, 'v=X:code,o,Yes,1,code,f:code,1 e=1GX 1GX 1F(=>) 1GX 1GY 1GX 1F(=) 1GX 1CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:code,o,Yes,1,code,f:code,1 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_Typed_View_SavesThenRereads()
    begin
        ListRun(false, 'none', 'view', true, 'v=X:old,typed,No,0,old,f:old,0 e=1F(=) 1GX 1CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:old,typed,No,0,old,f:old,0 p=1GX 1F(=) 1GX 1CX  s=old,typed');
    end;

    [Test]
    procedure List_View_OtherRowReadOnMove()
    begin
        ListRun(false, 'codeY', 'view', false, 'v=X:old,o,No,0,old,f:old,0 e=1F(=) 1GX 1CX  r= next=Yes:Y:code,o,Yes,1,code,f:code,1 n=1GY 1F(=) 1GY 1CY  prev=X:old,o,No,0,old,f:old,0 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_SecondListWritesOtherRow()
    begin
        ListRun(false, 'none', '2actY', false, 'v=X:old,o,No,0,old,f:old,0 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX 2GY 2F(=) 2GY 2CY | 2GY 2GY 2F(=>) 2GY 2GX 2GY 2F(=) 2GY 2CY 1GY 1F(=) 1GY 1CY  r= next=Yes:Y:act,o,Yes,1,act,f:act,1 n=1F(=) 1GY 1CY  prev=X:old,o,No,0,old,f:old,0 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_OtherRowChanged_SecondListEmptyAction()
    begin
        ListRun(false, 'codeY', '2nop', false, 'v=X:old,o,No,0,old,f:old,0 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX | 2GX 2GX 2F(=>) 2GX 2GY 2GX 2F(=) 2GX 2CX  r= next=Yes:Y:code,o,Yes,1,code,f:code,1 n=1GY 1F(=) 1GY 1CY  prev=X:old,o,No,0,old,f:old,0 p=1GX 1F(=) 1GX 1CX ');
    end;

    [Test]
    procedure List_Typed_SecondListEmptyAction_SavesTyped()
    begin
        ListRun(false, 'none', '2nop', true, 'v=X:old,typed,No,0,old,f:old,0 e=2O 2F(=><) 2GX 2GY 2GX 2F(=) 2GX 2CX | 2F(=) 2GX 2CX 2GX 2GX 2F(=>) 2GX 2GY 2GX 2F(=) 2GX 2CX  r= next=Yes:Y:yold,o,No,0,yold,f:yold,0 n=1GY 1F(=) 1GY 1CY  prev=X:old,typed,No,0,old,f:old,0 p=1GX 1F(=) 1GX 1CX  s=old,typed');
    end;

    // A page over a temporary source

    [Test]
    procedure TempCard_RealTableWrite_DoesNotReread()
    begin
        TempRun('none', false, 'v=old,o,No,0,old,f:old,0 e= r=');
    end;

    [Test]
    procedure TempCard_View_Rereads()
    begin
        TempRun('view', false, 'v=old,o,No,1,old,f:old,1 e=1G 1C  r=');
    end;

    [Test]
    procedure TempCard_SecondPageWritesRealTable_DoesNotReread()
    begin
        TempRun('2act', false, 'v=old,o,No,0,old,f:old,0 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r=');
    end;

    [Test]
    procedure TempCard_Typed_SecondPageWrite_SavesTyped()
    begin
        TempRun('2act', true, 'v=old,typed,No,1,old,f:old,1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C  r=');
    end;

    // A document page with a lines part

    [Test]
    procedure Document_TestCodeWrite_DoesNotReread()
    begin
        DocRun(false, 'code', 'none', false, 'v=old,0,line=l1 e= r= first=l1 n=');
    end;

    [Test]
    procedure Document_View_RereadsHeaderAndPart()
    begin
        DocRun(false, 'code', 'view', false, 'v=code,1,line=lcode e=1G 1C pG10000 pC10000  r= first=lcode n=');
    end;

    [Test]
    procedure Document_View_OnSecondLine_Rereads()
    begin
        DocRun(false, 'code', 'view', true, 'v=code,1,line=lcode e=1G 1C pG20000 pC20000  r= first=lcode n=pG10000 pG10000 pC10000 ');
    end;

    [Test]
    procedure Document_EditOnViewPage_Rereads()
    begin
        DocRun(true, 'code', 'edit', false, 'v=code,1,line=lcode e=1G 1C pG10000 pC10000  r= first=lcode n=');
    end;

    [Test]
    procedure Document_SecondPageWritesHeader_Rereads()
    begin
        DocRun(false, 'none', '2hdr', false, 'v=act,1,line=l1 e=2O 2F(=><) 2G 2C 2F(-) 2G 2C | 2G 2G 2F(=) 2G 2C 1G 1C  r= first=l1 n=');
    end;

    [Test]
    procedure Document_SecondPageWritesPartLine_RereadsPart()
    begin
        DocRun(false, 'none', '2line', false, 'v=old,0,line=act e=pG10000 pC10000  r= first=act n=');
    end;

    [Test]
    procedure Document_SecondPageWritesSecondPartLine()
    begin
        DocRun(false, 'none', '2line', true, 'v=old,0,line=act e=pG20000 pC20000  r= first=l1 n=pG10000 pG10000 pC10000 ');
    end;

    [Test]
    procedure Document_OtherListEmptyAction_DoesNotReread()
    begin
        DocRun(false, 'code', '2linenop', false, 'v=old,0,line=l1 e= r= first=l1 n=');
    end;

    [Test]
    procedure Document_OwnEmptyAction_Rereads()
    begin
        DocRun(false, 'code', 'ownNop', false, 'v=code,1,line=lcode e=1G 1G 1G 1C pG10000 pG20000 pG10000 pG10000 pC10000  r= first=lcode n=');
    end;

    // What the other page's code writes

    [Test]
    procedure Writer_ModifyUnchanged_DoesNotReread()
    begin
        WriterRun(false, 'X', 'touch', 'v=old,No,0 e= s=old');
    end;

    [Test]
    procedure Writer_ModifyStaleUnchanged_DoesNotReread()
    begin
        WriterRun(true, 'X', 'touch', 'v=old,No,0 e= s=code');
    end;

    [Test]
    procedure Writer_ChangesRecInMemory_Rereads()
    begin
        WriterRun(true, 'X', 'reconly', 'v=mem,Yes,1 e=1F(=) 1G 1C  s=mem');
    end;

    [Test]
    procedure Writer_OnOtherRowWritesViaVariable_Rereads()
    begin
        WriterRun(false, 'Y', 'varx', 'v=var,Yes,1 e=1F(=) 1G 1C  s=var');
    end;

    [Test]
    procedure Writer_OnSameRowWritesViaVariable_Rereads()
    begin
        WriterRun(false, 'X', 'varx', 'v=var,Yes,1 e=1F(=) 1G 1C  s=var');
    end;

    [Test]
    procedure Writer_StaleRowWritesViaVariable_Rereads()
    begin
        WriterRun(true, 'X', 'varx', 'v=var,Yes,2 e=1F(=) 1G 1C  s=var');
    end;

    [Test]
    procedure Writer_ModifyAll_Rereads()
    begin
        WriterRun(false, 'Y', 'modall', 'v=all,No,0 e=1F(=) 1G 1C  s=all');
    end;

    [Test]
    procedure Writer_SameValueModifyAfterCodeWrite_NoReread()
    begin
        WriterRun(true, 'Y', 'samex', 'v=old,No,0 e= s=code');
    end;

    [Test]
    procedure Writer_SameValueModify_DoesNotReread()
    begin
        WriterRun(false, 'Y', 'samex', 'v=old,No,0 e= s=old');
    end;

    [Test]
    procedure Writer_WritesOtherTable_DoesNotReread()
    begin
        WriterRun(true, 'X', 'line', 'v=old,No,0 e= s=code');
    end;

    [Test]
    procedure Writer_OnValidateWrites_Rereads()
    begin
        WriterRun(false, 'Y', 'validate', 'v=val,Yes,1 e=1F(=) 1G 1C  s=val');
    end;

    [Test]
    procedure LineListActionWrite_DoesNotRereadCard()
    begin
        WriterRun(true, 'X', 'linelist', 'v=old,No,0 e= s=code');
    end;

    [Test]
    procedure List_WriterWritesCurrentRow_Rereads()
    var
        Row: Record "RR Row";
        P: TestPage "RR List";
        Q: TestPage "RR Writer";
        EvLog: Text;
    begin
        Init(false);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        Q.OpenEdit();
        Row.Get('Y');
        Q.GoToRecord(Row);
        Log.Take();
        Q.VarX.Invoke();
        EvLog := Log.Take();
        Check('v=X,var e=1F(=) 1GX 1CX ', StrSubstNo('v=%1,%2 e=%3', P."No.".Value(), P.Txt.Value(), EvLog));
    end;

    [Test]
    procedure Document_WriterWritesPartLine_RereadsPart()
    var
        Row: Record "RR Row";
        P: TestPage "RR Doc";
        Q: TestPage "RR Writer";
    begin
        Init(false);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.Lines.First();
        Q.OpenEdit();
        Q.GoToRecord(Row);
        Log.Take();
        Q.WriteLine.Invoke();
        Check('v=old,line=lact e=pG10000 pC10000 ', StrSubstNo('v=%1,line=%2 e=%3', P.Txt.Value(), P.Lines.LineTxt.Value(), Log.Take()));
    end;

    [Test]
    procedure TwoOpenPages_WriterWrite_BothShowNewValue()
    var
        Row: Record "RR Row";
        P: TestPage "RR Card";
        P2: TestPage "RR Card Bare";
        Q: TestPage "RR Writer";
    begin
        Init(false);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        P2.OpenView();
        P2.GoToRecord(Row);
        Q.OpenEdit();
        Q.GoToRecord(Row);
        Log.Take();
        Q.VarX.Invoke();
        Check('v=var,var e=1F(=) 1G 1C ', StrSubstNo('v=%1,%2 e=%3', P.Txt.Value(), P2.Txt.Value(), Log.Take()));
    end;
}
