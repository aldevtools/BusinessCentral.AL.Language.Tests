// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), the objects of this file
// BC versions: 27.5+
// local object: the page actions, the page triggers and the table trigger are what the tests check.
//
// A page action turns MarkedOnly off, then saves (SaveRecord or Update(true)); AL Runner issue 10550.
// The log holds the trigger order, the values read and the stored texts.

table 76403 "REC SaveOff Row"
{
    fields
    {
        field(1; No; Integer) { DataClassification = SystemMetadata; }
        field(2; Txt; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; No) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "REC SaveOff Log";
    begin
        Log.Add('tmod' + Format(No) + '.' + Txt + '/x' + Format(xRec.No) + '.' + xRec.Txt);
    end;
}

codeunit 76424 "REC SaveOff Log"
{
    SingleInstance = true;

    var
        L: Text;

    procedure Reset()
    begin
        L := '';
    end;

    procedure Add(T: Text)
    begin
        L += T + ' ';
    end;

    procedure Get(): Text
    begin
        exit(L);
    end;
}

page 76416 "REC SaveOff List"
{
    PageType = List;
    UsageCategory = None;
    SourceTable = "REC SaveOff Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec.No) { Editable = false; }
                field(Txt; Rec.Txt) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Turn)
            {
                trigger OnAction()
                begin
                    Rec.MarkedOnly(true);
                end;
            }
            action(A_Off_S_C_Save)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_S_C_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_S_U_Save)
            {
                trigger OnAction()
                begin
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_S_U_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_L_C_Save)
            {
                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_L_C_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_L_U_Save)
            {
                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_L_U_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_G_C_Save)
            {
                trigger OnAction()
                begin
                    Rec.Get(6);
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_G_C_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.Get(6);
                    Rec.Txt := 'new';
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_G_U_Save)
            {
                trigger OnAction()
                begin
                    Rec.Get(6);
                    Rec.MarkedOnly(false);
                    CurrPage.SaveRecord();
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(A_Off_G_U_UpdT)
            {
                trigger OnAction()
                begin
                    Rec.Get(6);
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('after' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        R: Record "REC SaveOff Row";
    begin
        if R.FindSet() then
            repeat
                if R.No in [2, 4, 6] then begin
                    Rec.Get(R.No);
                    Rec.Mark(true);
                end;
            until R.Next() = 0;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pmod' + Format(Rec.No) + '.' + Rec.Txt + '/x' + Format(xRec.No) + '.' + xRec.Txt);
        exit(true);
    end;

    var
        Log: Codeunit "REC SaveOff Log";
}

codeunit 76423 "REC SaveOff Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REC SaveOff Log";
        Seen: Text;

    local procedure Init()
    var
        R: Record "REC SaveOff Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 7 do begin
            R.No := i;
            R.Txt := 't' + Format(i);
            R.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Finish(Expected: Text)
    var
        R: Record "REC SaveOff Row";
        T: Text;
    begin
        if R.FindSet() then
            repeat
                T += R.Txt + ',';
            until R.Next() = 0;
        Assert.AreEqual(Expected, Log.Get() + ' db=' + T, 'Trace, values read and stored texts');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "REC SaveOff List")
    begin
        Seen := P.No.Value() + '.' + P.Txt.Value();
    end;

    local procedure Read(var P: TestPage "REC SaveOff List"; Tag: Text)
    begin
        if TryRead(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryMove(var P: TestPage "REC SaveOff List"; Op: Text)
    begin
        case Op of
            'first':
                Log.Add('F' + Format(P.First(), 0, 2));
            'next':
                Log.Add('N' + Format(P.Next(), 0, 2));
            'close':
                P.Close();
        end;
    end;

    local procedure Move(var P: TestPage "REC SaveOff List"; Op: Text)
    begin
        if not TryMove(P, Op) then
            Log.Add(Op + '!' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure After(var P: TestPage "REC SaveOff List")
    begin
        Log.Add('|');
        Read(P, 'r');
        Move(P, 'next');
        Read(P, 'n');
        Move(P, 'first');
        Read(P, 'f');
        Move(P, 'next');
        Read(P, 'n2');
        Move(P, 'close');
    end;

    [Test]
    procedure T_Off_S_C_Save()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec stays on its row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_S_C_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 pmod2.new/x2.t2 '
            + 'tmod2.new/x2.t2 after2.new agr2 | r=2.new N1 n=4.t4 F1 f=2.new N1 n2=4.t4 agr4  '
            + 'db=t1,new,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_S_C_UpdT()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.Update(true) while Rec stays on its row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_S_C_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 pmod2.new/x2.t2 '
            + 'tmod2.new/x2.t2 after2.new agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.new N1 n=3.t3 F1 '
            + 'f=1.t1 N1 n2=2.new agr2  db=t1,new,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_S_U_Save()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec stays on its row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_S_U_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t2 agr2 | '
            + 'r=2.t2 N1 n=4.t4 F1 f=2.t2 N1 n2=4.t4 agr4  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_S_U_UpdT()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.Update(true) while Rec stays on its row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_S_U_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t2 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_L_C_Save()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec is on the last row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_L_C_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.new agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_L_C_UpdT()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.Update(true) while Rec is on the last row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_L_C_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.new agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_L_U_Save()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec is on the last row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_L_U_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t6 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_L_U_UpdT()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.Update(true) while Rec is on the last row; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_L_U_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t6 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_G_C_Save()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec is on row 6; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_G_C_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.new agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_G_C_UpdT()
    // CLAIM: an action changes Txt, turns MarkedOnly off and calls CurrPage.Update(true) while Rec is on row 6; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_G_C_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.new agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_G_U_Save()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.SaveRecord while Rec is on row 6; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_G_U_Save.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t6 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure T_Off_G_U_UpdT()
    // CLAIM: an action changes no field, turns MarkedOnly off and calls CurrPage.Update(true) while Rec is on row 6; the trace and stored texts are these.
    var
        P: TestPage "REC SaveOff List";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Next();
        P.Turn.Invoke();
        Log.Add('go');
        P.A_Off_G_U_UpdT.Invoke();
        After(P);
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr2 agr2 agr2 agr2 agr4 agr6 agr2 go agr2 after2.t6 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 | r=2.t2 N1 n=3.t3 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;
}
