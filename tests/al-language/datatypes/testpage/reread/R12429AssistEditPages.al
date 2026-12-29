// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/pagefield/devenv-onassistedit-pagefield-trigger
// Scope: in-scope
// Fixtures used: Assert (60021); tables and the row-writing helper of R12427RereadTables.al; own pages below (RR Assist *)
// Probe: al-runner issue 12429. After TestPage AssistEdit(), what do the controls show: fields, a FlowField, a page variable
//   set in OnAfterGetRecord, expressions over Rec? Each test asserts the values, the trigger log (A = the assist procedure,
//   G OnAfterGetRecord, C OnAfterGetCurrRecord) and the stored row.
// Result: every control over an expression shows the value for the page's current Rec. If Rec is as it was after the
//   trigger, the page reads the row again (triggers, FlowFields, page variable). If Rec changed (with or without Modify, a
//   table procedure, or an unsaved typed value) the row is not read: FlowField and page variable stay old. Update(true)
//   then saves and reads.
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: a conflicting stored row together with a trigger that changes Rec; the Sales Invoice page of the Base
//   Application (same shape, needs rows in Microsoft tables).
// BC versions: 27, 28, 29

codeunit 93926 "RR Assist Do"
{
    procedure Act2(var Row: Record "RR Row")
    var
        Change: Codeunit "RR Change";
        Log: Codeunit "RR Assist Log";
    begin
        if Log.AssistMode() in [7, 8] then
            Page.RunModal(Page::"RR Assist Modal");
        case Log.AssistMode() of
            1:
                Row.Txt := 'ass';
            2, 7:
                begin
                    Row.Txt := 'ass';
                    Row.Done := true;
                    Row.Modify();
                    Change.AddMember(Row."No.");
                end;
            3:
                Row.SetAss();
            4, 8:
                Change.AddMember(Row."No.");
            5:
                Change.Change(Row."No.", 'oth');
        end;
        Log.Add('A');
    end;
}

page 87782 "RR Assist Modal"
{
    PageType = StandardDialog;

    layout
    {
        area(Content) { }
    }
}

page 87783 "RR Assist Card"
{
    PageType = Card;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt)
            {
                ApplicationArea = All;
                trigger OnAssistEdit()
                begin
                    Act();
                end;
            }
            field(Other; Rec.Other) { ApplicationArea = All; }
            field(Done; Rec.Done) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            field(VarC; PageVar) { ApplicationArea = All; }
            field(FnRecC; Rec.UpTxt())
            {
                ApplicationArea = All;
                trigger OnAssistEdit()
                begin
                    Act();
                end;
            }
            field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
        }
    }

    var
        PageVar: Text;
        Log: Codeunit "RR Assist Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G');
        PageVar := Rec.Txt;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C');
    end;

    local procedure Act()
    var
        AssistDo: Codeunit "RR Assist Do";
    begin
        AssistDo.Act2(Rec);
        if Log.AssistUpd() = 1 then
            CurrPage.Update(false);
        if Log.AssistUpd() = 2 then
            CurrPage.Update(true);
    end;
}

page 87784 "RR Assist List"
{
    PageType = List;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(Other; Rec.Other) { ApplicationArea = All; }
                field(Done; Rec.Done) { ApplicationArea = All; }
                field(Members; Rec.Members) { ApplicationArea = All; }
                field(VarC; PageVar) { ApplicationArea = All; }
                field(FnRecC; Rec.UpTxt())
                {
                    ApplicationArea = All;
                    trigger OnAssistEdit()
                    var
                        AssistDo: Codeunit "RR Assist Do";
                    begin
                        AssistDo.Act2(Rec);
                    end;
                }
                field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
            }
        }
    }

    var
        PageVar: Text;
        Log: Codeunit "RR Assist Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
        PageVar := Rec.Txt;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87785 "RR Assist Doc"
{
    PageType = Document;
    SourceTable = "RR Row";

    layout
    {
        area(Content)
        {
            field(Txt; Rec.Txt) { ApplicationArea = All; }
            field(Members; Rec.Members) { ApplicationArea = All; }
            field(FnRecC; Rec.UpTxt())
            {
                ApplicationArea = All;
                trigger OnAssistEdit()
                var
                    AssistDo: Codeunit "RR Assist Do";
                begin
                    AssistDo.Act2(Rec);
                end;
            }
            field(FnDbC; Rec.MemCount()) { ApplicationArea = All; }
        }
    }
}

codeunit 93927 "RR Assist Log"
{
    SingleInstance = true;

    var
        Buf: Text;
        Mode: Integer;
        Upd: Integer;

    procedure Reset()
    begin
        Buf := '';
        Mode := 0;
        Upd := 0;
    end;

    procedure Add(T: Text)
    begin
        if StrLen(Buf) < 500 then
            Buf += T + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;

    procedure SetAssist(NewMode: Integer; NewUpd: Integer)
    begin
        Mode := NewMode;
        Upd := NewUpd;
    end;

    procedure AssistMode(): Integer
    begin
        exit(Mode);
    end;

    procedure AssistUpd(): Integer
    begin
        exit(Upd);
    end;
}

codeunit 93928 "RR Assist Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RR Assist Log";

    local procedure Init(Mode: Integer; Upd: Integer)
    var
        Row: Record "RR Row";
        Member: Record "RR Member";
    begin
        Row.DeleteAll();
        Member.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Other := 'o';
        Row.Insert();
        Commit();
        Log.Reset();
        Log.SetAssist(Mode, Upd);
    end;

    local procedure Stored(): Text
    var
        Row: Record "RR Row";
    begin
        Row.Get('X');
        exit(StrSubstNo('%1,%2,%3', Row.Txt, Row.Other, Row.Done));
    end;

    local procedure Read(var P: TestPage "RR Assist Card"): Text
    begin
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7', P.Txt.Value(), P.Other.Value(), P.Done.Value(), P.Members.Value(), P.VarC.Value(), P.FnRecC.Value(), P.FnDbC.Value()));
    end;

    local procedure Card(Mode: Integer; Upd: Integer; OnTxt: Boolean; Typed: Boolean; Expected: Text)
    var
        Row: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Assist Card";
        Out: Text;
        EvLog: Text;
    begin
        Init(Mode, Upd);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        if Typed then
            P.Other.SetValue('typed');
        if Mode = 6 then begin
            Change.Change('X', 'code');
            Commit();
        end;
        Log.Take();
        if OnTxt then
            P.Txt.AssistEdit()
        else
            P.FnRecC.AssistEdit();
        EvLog := Log.Take();
        Out := 'v=' + Read(P) + ' e=' + EvLog + ' r=' + Log.Take() + ' s=' + Stored();
        if Typed or (Mode = 1) then begin
            asserterror
            begin
                P.Close();
                Error('closed;%1;log=%2', Stored(), Log.Take());
            end;
            Out += ' close=' + GetLastErrorText();
        end;
        Check(Expected, Out);
    end;

    local procedure ListCell(Mode: Integer; Expected: Text)
    var
        Row: Record "RR Row";
        Change: Codeunit "RR Change";
        P: TestPage "RR Assist List";
        Out: Text;
        EvLog: Text;
    begin
        Init(Mode, 0);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        if Mode = 6 then begin
            Change.Change('X', 'code');
            Commit();
        end;
        Log.Take();
        P.FnRecC.AssistEdit();
        EvLog := Log.Take();
        Out := StrSubstNo('v=%1,%2,%3,%4,%5,%6', P.Txt.Value(), P.Done.Value(), P.Members.Value(), P.VarC.Value(), P.FnRecC.Value(), P.FnDbC.Value());
        Check(Expected, StrSubstNo('%1 e=%2 r=%3 s=%4', Out, EvLog, Log.Take(), Stored()));
    end;

    local procedure DocCell(Mode: Integer; Expected: Text)
    var
        Row: Record "RR Row";
        P: TestPage "RR Assist Doc";
    begin
        Init(Mode, 0);
        Row.Get('X');
        P.OpenEdit();
        P.GoToRecord(Row);
        P.FnRecC.AssistEdit();
        Check(Expected, StrSubstNo('v=%1,%2,%3,%4 s=%5', P.Txt.Value(), P.Members.Value(), P.FnRecC.Value(), P.FnDbC.Value(), Stored()));
    end;

    [ModalPageHandler]
    procedure ModalOk(var M: TestPage "RR Assist Modal")
    begin
        M.OK().Invoke();
    end;

    local procedure Check(Expected: Text; Actual: Text)
    var
        LineFeed: Char;
    begin
        LineFeed := 10;
        Assert.AreEqual(Expected, Actual.Replace(Format(LineFeed), '~'), 'observed on real BC');
    end;

    [Test]
    procedure RecChangedNotModified_NoReread()
    begin
        Card(1, 0, false, false, 'v=ass,o,No,0,old,f:ass,0 e=A  r= s=old,o,No close=closed;ass,o,No;log=');
    end;

    [Test]
    procedure RecModified_NoReread()
    begin
        Card(2, 0, false, false, 'v=ass,o,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    procedure RecModifiedByTableProc_NoReread()
    begin
        Card(3, 0, false, false, 'v=ass,o,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    procedure OtherTableInsert_Rereads()
    begin
        Card(4, 0, false, false, 'v=old,o,No,1,old,f:old,1 e=A G C  r= s=old,o,No');
    end;

    [Test]
    procedure RowWrittenViaOtherVar_Rereads()
    begin
        Card(5, 0, false, false, 'v=oth,o,Yes,1,oth,f:oth,1 e=A G C  r= s=oth,o,Yes');
    end;

    [Test]
    procedure NothingAfterTestCodeWrite_Rereads()
    begin
        Card(6, 0, false, false, 'v=code,o,Yes,1,code,f:code,1 e=A G C  r= s=code,o,Yes');
    end;

    [Test]
    [HandlerFunctions('ModalOk')]
    procedure ModalThenRecModified_NoReread()
    begin
        Card(7, 0, false, false, 'v=ass,o,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    [HandlerFunctions('ModalOk')]
    procedure ModalThenOtherTableInsert_Rereads()
    begin
        Card(8, 0, false, false, 'v=old,o,No,1,old,f:old,1 e=A G C  r= s=old,o,No');
    end;

    [Test]
    procedure RecChanged_UpdateFalse_NoReread()
    begin
        Card(1, 1, false, false, 'v=ass,o,No,0,old,f:ass,0 e=A  r= s=old,o,No close=closed;ass,o,No;log=');
    end;

    [Test]
    procedure RecChanged_UpdateTrue_SavesAndReads()
    begin
        Card(1, 2, false, false, 'v=ass,o,No,0,ass,f:ass,0 e=A G C  r= s=ass,o,No close=closed;ass,o,No;log=');
    end;

    [Test]
    procedure RecModified_UpdateFalse_NoReread()
    begin
        Card(2, 1, false, false, 'v=ass,o,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    procedure RecModified_UpdateTrue_Reads()
    begin
        Card(2, 2, false, false, 'v=ass,o,Yes,1,ass,f:ass,1 e=A G C  r= s=ass,o,Yes');
    end;

    [Test]
    procedure OtherTableInsert_UpdateFalse_Rereads()
    begin
        Card(4, 1, false, false, 'v=old,o,No,1,old,f:old,1 e=A G C  r= s=old,o,No');
    end;

    [Test]
    procedure OtherTableInsert_UpdateTrue_Rereads()
    begin
        Card(4, 2, false, false, 'v=old,o,No,1,old,f:old,1 e=A G C  r= s=old,o,No');
    end;

    [Test]
    procedure TableField_RecModified_NoReread()
    begin
        Card(2, 0, true, false, 'v=ass,o,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    procedure TableField_RecChanged_NoReread()
    begin
        Card(1, 0, true, false, 'v=ass,o,No,0,old,f:ass,0 e=A  r= s=old,o,No close=closed;ass,o,No;log=');
    end;

    [Test]
    procedure TableField_OtherTableInsert_Rereads()
    begin
        Card(4, 0, true, false, 'v=old,o,No,1,old,f:old,1 e=A G C  r= s=old,o,No');
    end;

    [Test]
    procedure TypedValue_RecModified_NoReread()
    begin
        Card(2, 0, false, true, 'v=ass,typed,Yes,0,old,f:ass,1 e=A  r= s=ass,typed,Yes close=closed;ass,typed,Yes;log=');
    end;

    [Test]
    procedure TypedValue_OtherTableInsert_NoReread()
    begin
        Card(4, 0, false, true, 'v=old,typed,No,0,old,f:old,1 e=A  r= s=old,o,No close=closed;old,typed,No;log=');
    end;

    [Test]
    procedure TypedValue_RowChanged_NoReread()
    begin
        Card(6, 0, false, true, 'v=old,typed,No,0,old,f:old,1 e=A  r= s=code,o,Yes close=The changes to the RR Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.~~Identification fields and values:~~No.=''X''');
    end;

    [Test]
    procedure List_RecChanged_NoReread()
    begin
        ListCell(1, 'v=ass,No,0,old,f:ass,0 e=A  r= s=old,o,No');
    end;

    [Test]
    procedure List_RecModified_NoReread()
    begin
        ListCell(2, 'v=ass,Yes,0,old,f:ass,1 e=A  r= s=ass,o,Yes');
    end;

    [Test]
    procedure List_OtherTableInsert_Rereads()
    begin
        ListCell(4, 'v=old,No,1,old,f:old,1 e=A GX CX  r= s=old,o,No');
    end;

    [Test]
    procedure List_NothingAfterCodeWrite_Rereads()
    begin
        ListCell(6, 'v=code,Yes,1,code,f:code,1 e=A GX CX  r= s=code,o,Yes');
    end;

    [Test]
    procedure Document_RecModified_NoReread()
    begin
        DocCell(2, 'v=ass,0,f:ass,1 s=ass,o,Yes');
    end;

    [Test]
    procedure Document_OtherTableInsert_Rereads()
    begin
        DocCell(4, 'v=old,1,f:old,1 s=old,o,No');
    end;
}
