// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), the objects of this file
// BC versions: 27.5+
// local object: the page actions, the page triggers and the table trigger are what the tests check.
//
// A page action saves (SaveRecord, Update(true), Update(false)), then changes the row (nothing, assignment,
// Modify, ModifyAll, Delete), then the test uses the list (AL Runner issue 10550). Names are
// kind_save_change_later: kind V = marks with MarkedOnly(true), M = marks only, P = no marks.
// The log holds the trigger order, the values read and the stored texts.

table 76401 "REC SaveThen Row"
{
    fields
    {
        field(1; No; Integer) { DataClassification = SystemMetadata; }
        field(2; Txt; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; No) { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "REC SaveThen Log";
    begin
        Log.Add('tmod' + Format(No) + '.' + Txt + '/x' + Format(xRec.No) + '.' + xRec.Txt);
    end;
}

codeunit 76420 "REC SaveThen Log"
{
    SingleInstance = true;

    var
        L: Text;
        Kind: Text;

    procedure Reset(NewKind: Text)
    begin
        L := '';
        Kind := NewKind;
    end;

    procedure Marks(): Boolean
    begin
        exit(Kind <> 'P');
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

page 76415 "REC SaveThen List"
{
    PageType = List;
    UsageCategory = None;
    SourceTable = "REC SaveThen Row";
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
            action(Look)
            {
                trigger OnAction()
                begin
                    Log.Add('look' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(SR_None)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.SaveRecord();
                    
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(SR_Asg)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.SaveRecord();
                    Rec.Txt := 'asg';
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(SR_Mod)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.SaveRecord();
                    Other.Get(Rec.No);
                    Other.Txt := 'mod';
                    Other.Modify();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(SR_All)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.SaveRecord();
                    Other.ModifyAll(Txt, 'all');
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(SR_Del)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.SaveRecord();
                    Other.Get(Rec.No);
                    Other.Delete();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UT_None)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(true);
                    
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UT_Asg)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(true);
                    Rec.Txt := 'asg';
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UT_Mod)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(true);
                    Other.Get(Rec.No);
                    Other.Txt := 'mod';
                    Other.Modify();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UT_All)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(true);
                    Other.ModifyAll(Txt, 'all');
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UT_Del)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(true);
                    Other.Get(Rec.No);
                    Other.Delete();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UF_None)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(false);
                    
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UF_Asg)
            {
                trigger OnAction()
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(false);
                    Rec.Txt := 'asg';
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UF_Mod)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(false);
                    Other.Get(Rec.No);
                    Other.Txt := 'mod';
                    Other.Modify();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UF_All)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(false);
                    Other.ModifyAll(Txt, 'all');
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
            action(UF_Del)
            {
                trigger OnAction()
                var
                    Other: Record "REC SaveThen Row";
                begin
                    Rec.Txt := 'new';
                    CurrPage.Update(false);
                    Other.Get(Rec.No);
                    Other.Delete();
                    Log.Add('end' + Format(Rec.No) + '.' + Rec.Txt);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        R: Record "REC SaveThen Row";
    begin
        if Log.Marks() then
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
        Log: Codeunit "REC SaveThen Log";
}

codeunit 76421 "REC SaveThen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REC SaveThen Log";
        Seen: Text;

    local procedure Init(Kind: Text)
    var
        R: Record "REC SaveThen Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 7 do begin
            R.No := i;
            R.Txt := 't' + Format(i);
            R.Insert();
        end;
        Commit();
        Log.Reset(Kind);
    end;

    local procedure Finish(Expected: Text)
    var
        R: Record "REC SaveThen Row";
        T: Text;
    begin
        if R.FindSet() then
            repeat
                T += R.Txt + ',';
            until R.Next() = 0;
        Assert.AreEqual(Expected, Log.Get() + ' db=' + T, 'Trace, values read and stored texts');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "REC SaveThen List")
    begin
        Seen := P.No.Value() + '.' + P.Txt.Value();
    end;

    local procedure Read(var P: TestPage "REC SaveThen List"; Tag: Text)
    begin
        if TryRead(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryMove(var P: TestPage "REC SaveThen List"; Op: Text)
    var
        R: Record "REC SaveThen Row";
    begin
        case Op of
            'first':
                Log.Add('F' + Format(P.First(), 0, 2));
            'next':
                Log.Add('N' + Format(P.Next(), 0, 2));
            'goto':
                begin
                    R.Get(6);
                    Log.Add('G' + Format(P.GoToRecord(R), 0, 2));
                end;
            'filter':
                P.Filter.SetFilter(No, '1..5');
            'look':
                P.Look.Invoke();
            'close':
                P.Close();
        end;
    end;

    local procedure Move(var P: TestPage "REC SaveThen List"; Op: Text)
    begin
        if not TryMove(P, Op) then
            Log.Add(Op + '!' + GetLastErrorText());
    end;

    local procedure Start(var P: TestPage "REC SaveThen List"; Kind: Text)
    begin
        Init(Kind);
        P.OpenEdit();
        if Kind = 'V' then begin
            P.Turn.Invoke();
            P.First();
            P.Next();
        end else begin
            P.First();
            P.Next();
            P.Next();
            P.Next();
        end;
        Read(P, 's');
        Log.Add('go');
    end;

    local procedure After(var P: TestPage "REC SaveThen List"; Later: Text)
    begin
        Log.Add('|');
        case Later of
            'Nx':
                begin
                    Read(P, 'r');
                    Move(P, 'next');
                    Read(P, 'n');
                    Move(P, 'first');
                    Read(P, 'f');
                    Move(P, 'next');
                    Read(P, 'n2');
                end;
            'Go':
                begin
                    Move(P, 'goto');
                    Read(P, 'g');
                    Move(P, 'next');
                    Read(P, 'n');
                end;
            'Fl':
                begin
                    Move(P, 'filter');
                    Read(P, 'r');
                    Move(P, 'first');
                    Read(P, 'f');
                    Move(P, 'next');
                    Read(P, 'n');
                end;
            'Ac':
                begin
                    Move(P, 'look');
                    Read(P, 'r');
                    Move(P, 'next');
                    Read(P, 'n');
                end;
        end;
        Move(P, 'close');
    end;

    [Test]
    procedure V_SR_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | r=4.new N1 n=6.t6 F1 f=2.t2 N1 n2=4.new  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.new  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr4 look4.new agr4 agr4 agr6 agr4 agr2 r=4.new N1 '
            + 'n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 | r=4.asg N1 n=6.t6 F1 f=2.t2 N1 n2=4.asg  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.new  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 | agr4 look4.asg agr4 agr4 agr6 agr4 agr2 r=4.new N1 '
            + 'n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | r=4.mod N1 n=6.t6 F1 f=2.t2 N1 n2=4.mod  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.mod  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr4 look4.mod agr4 agr4 agr6 agr4 agr2 r=4.mod N1 '
            + 'n=6.t6 agr6  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | r=4.all N1 n=6.t6 F1 f=2.t2 N1 n2=4.all  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_SR_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | G1 g=6.t6 N0 n=6.t6 agr6  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_SR_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr2 agr4 r=2.all F1 f=2.all N1 n=4.all  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_SR_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 | agr4 look4.all agr4 agr4 agr6 agr4 agr2 r=4.all N1 '
            + 'n=6.all agr6  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_SR_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 | r=2.t2 N1 n=6.t6 F1 f=2.t2 N1 n2=6.t6  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 | G1 g=6.t6 N0 n=6.t6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 | agr2 r=2.t2 F1 f=2.t2 N0 n=2.t2  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_SR_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.SR_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 | agr2 agr2 look2.t2 agr2 agr2 agr6 agr2 r=2.t2 N1 '
            + 'n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | r=4.new N1 n=6.t6 F1 f=2.t2 N1 '
            + 'n2=4.new agr4  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 '
            + 'n=4.new  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.new agr4 agr4 '
            + 'agr6 agr4 agr2 r=4.new N1 n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 agr4 agr6 agr4 agr2 | r=4.new N1 n=6.t6 F1 f=2.t2 N1 '
            + 'n2=4.new agr4  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 '
            + 'n=4.new  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.asg agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.new agr4 agr4 '
            + 'agr6 agr4 agr2 r=4.new N1 n=6.t6 agr6  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | r=4.mod N1 n=6.t6 F1 f=2.t2 N1 '
            + 'n2=4.mod agr4  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 '
            + 'n=4.mod  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.mod agr4 agr4 '
            + 'agr6 agr4 agr2 r=4.mod N1 n=6.t6 agr6  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | r=4.all N1 n=6.all F1 f=2.all '
            + 'N1 n2=4.all agr4  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UT_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | G1 g=6.all N0 n=6.all agr6  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UT_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.all F1 f=2.all N1 '
            + 'n=4.all  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UT_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.all agr4 agr4 '
            + 'agr6 agr4 agr2 r=4.all N1 n=6.all agr6  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UT_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 agr6 agr2 | r=6.t6 N0 n=6.t6 F1 f=2.t2 N1 n2=6.t6 '
            + 'agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 agr6 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 agr6 agr2 | agr2 r=2.t2 F1 f=2.t2 N0 n=2.t2  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UT_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(true) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UT_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 '
            + 'pmod4.new/x4.t4 tmod4.new/x4.t4 end4.new agr6 agr6 agr2 | agr6 agr6 look6.t6 agr6 agr6 agr2 r=6.t6 '
            + 'N0 n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | r=4.t4 N1 n=6.t6 F1 f=2.t2 N1 n2=4.t4 agr4  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.t4  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.t4 agr4 agr4 agr6 agr4 agr2 r=4.t4 N1 n=6.t6 agr6  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.asg '
            + 'agr4 agr4 agr6 agr4 agr2 | r=4.t4 N1 n=6.t6 F1 f=2.t2 N1 n2=4.t4 agr4  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.asg '
            + 'agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.asg '
            + 'agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.t4  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.asg '
            + 'agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.t4 agr4 agr4 agr6 agr4 agr2 r=4.t4 N1 n=6.t6 agr6  '
            + 'db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | r=4.mod N1 n=6.t6 F1 f=2.t2 N1 n2=4.mod agr4  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.t2 F1 f=2.t2 N1 n=4.mod  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.mod agr4 agr4 agr6 agr4 agr2 r=4.mod N1 n=6.t6 agr6  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | r=4.all N1 n=6.all F1 f=2.all N1 n2=4.all agr4  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UF_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | G1 g=6.all N0 n=6.all agr6  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UF_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr2 agr4 r=2.all F1 f=2.all N1 n=4.all  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UF_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr4 agr4 agr6 agr4 agr2 | agr4 agr4 look4.all agr4 agr4 agr6 agr4 agr2 r=4.all N1 n=6.all agr6  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure V_UF_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr6 agr6 agr2 | r=6.t6 N0 n=6.t6 F1 f=2.t2 N1 n2=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr6 agr6 agr2 | G1 g=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr6 agr6 agr2 | agr2 r=2.t2 F1 f=2.t2 N0 n=2.t2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure V_UF_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly on, an action does CurrPage.Update(false) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'V');
        P.UF_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agr2 agr2 agr4 agr6 agr2 s=4.t4 go agr4 agr4 end4.new '
            + 'agr6 agr6 agr2 | agr6 agr6 look6.t6 agr6 agr6 agr2 r=6.t6 N0 n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | r=4.asg N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | agr4 look4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.mod agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.all N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_SR_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_SR_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all N1 n=2.all agr2  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_SR_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.all agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.all N1 n=5.all agr5 '
            + ' db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_SR_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | r=3.t3 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_SR_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.SR_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | agr3 agr3 look3.t3 agr3 agr3 agr5 agr6 agr7 agr3 agr2 agr1 r=3.t3 N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.new agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.new agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.mod agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 agr5  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.all N1 n=5.all F1 f=1.all N1 n2=2.all '
            + 'agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UT_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.all N1 n=7.all agr7  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UT_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all '
            + 'N1 n=2.all agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UT_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.all agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.all N1 n=5.all agr5  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UT_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | r=5.t5 N1 n=6.t6 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 '
            + 'agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UT_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(true) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UT_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | agr5 agr5 look5.t5 agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 r=5.t5 N1 n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_None_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.t4 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_None_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_None_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_None_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.t4 agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.t4 N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Asg_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.t4 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Asg_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Asg_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Asg_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.t4 agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.t4 N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Mod_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Mod_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Mod_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Mod_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.mod agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_All_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.all N1 n=5.all F1 f=1.all N1 n2=2.all agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UF_All_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.all N1 n=7.all agr7  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UF_All_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all N1 n=2.all agr2  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UF_All_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.all agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.all N1 '
            + 'n=5.all agr5  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure M_UF_Del_Nx()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | r=5.t5 N1 n=6.t6 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Del_Go()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Del_Fl()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure M_UF_Del_Ac()
    // CLAIM: on a list with marked rows and MarkedOnly off, an action does CurrPage.Update(false) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'M');
        P.UF_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | agr5 agr5 look5.t5 agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 r=5.t5 N1 n=6.t6 agr6  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_None_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_None_Go()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_None_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_None_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Asg_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | r=4.asg N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Asg_Go()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Asg_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Asg_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 | agr4 look4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Mod_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Mod_Go()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Mod_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Mod_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.mod agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_All_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | r=4.all N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_SR_All_Go()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | G1 g=6.t6 N1 n=7.t7 agr7  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_SR_All_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all N1 n=2.all agr2  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_SR_All_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 | agr4 look4.all agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.all N1 n=5.all agr5 '
            + ' db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_SR_Del_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | r=3.t3 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Del_Go()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Del_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_SR_Del_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.SaveRecord and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.SR_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 | agr3 agr3 look3.t3 agr3 agr3 agr5 agr6 agr7 agr3 agr2 agr1 r=3.t3 N1 n=5.t5 agr5  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_None_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_None_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_None_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_None_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.new agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Asg_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.new N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Asg_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Asg_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Asg_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.asg agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.new agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.new N1 n=5.t5 agr5  db=t1,t2,t3,new,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Mod_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2 '
            + ' db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Mod_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  '
            + 'db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Mod_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 '
            + 'N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Mod_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.mod agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 agr5  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_All_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | r=4.all N1 n=5.all F1 f=1.all N1 n2=2.all '
            + 'agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UT_All_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | G1 g=6.all N1 n=7.all agr7  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UT_All_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all '
            + 'N1 n=2.all agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UT_All_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 | agr4 agr4 look4.all agr4 agr4 agr5 agr6 '
            + 'agr7 agr4 agr3 agr2 agr1 r=4.all N1 n=5.all agr5  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UT_Del_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | r=5.t5 N1 n=6.t6 F1 f=1.t1 N1 n2=2.t2 agr2  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Del_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Del_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 '
            + 'agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UT_Del_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(true) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UT_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 pmod4.new/x4.t4 tmod4.new/x4.t4 '
            + 'end4.new agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 | agr5 agr5 look5.t5 agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 r=5.t5 N1 n=6.t6 agr6  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_None_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then no change of the row; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_None.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.t4 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_None_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then no change of the row; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_None.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_None_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then no change of the row; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_None.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_None_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then no change of the row; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_None.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.t4 agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.t4 N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Asg_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a second assignment on Rec; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Asg.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.t4 N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Asg_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a second assignment on Rec; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Asg.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Asg_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a second assignment on Rec; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Asg.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Asg_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a second assignment on Rec; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Asg.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.asg agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.t4 agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.t4 N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,t4,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Mod_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a Modify of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Mod.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.mod N1 n=5.t5 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Mod_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a Modify of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Mod.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Mod_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Mod.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Mod_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a Modify of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Mod.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.mod agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.mod N1 n=5.t5 '
            + 'agr5  db=t1,t2,t3,mod,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_All_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a ModifyAll; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_All.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | r=4.all N1 n=5.all F1 f=1.all N1 n2=2.all agr2  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UF_All_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a ModifyAll; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_All.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | G1 g=6.all N1 n=7.all agr7  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UF_All_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a ModifyAll; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_All.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr1 agr2 agr3 agr4 agr5 r=1.all F1 f=1.all N1 n=2.all agr2  '
            + 'db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UF_All_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a ModifyAll; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_All.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr4 agr4 agr5 agr6 agr7 agr4 '
            + 'agr3 agr2 agr1 | agr4 agr4 look4.all agr4 agr4 agr5 agr6 agr7 agr4 agr3 agr2 agr1 r=4.all N1 '
            + 'n=5.all agr5  db=all,all,all,all,all,all,all,');
    end;

    [Test]
    procedure P_UF_Del_Nx()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a delete of the row through another variable; Next, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Del.Invoke();
        After(P, 'Nx');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | r=5.t5 N1 n=6.t6 F1 f=1.t1 N1 n2=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Del_Go()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a delete of the row through another variable; GoToRecord and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Del.Invoke();
        After(P, 'Go');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | G1 g=6.t6 N1 n=7.t7 agr7  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Del_Fl()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a delete of the row through another variable; a filter, First and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Del.Invoke();
        After(P, 'Fl');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | agr1 agr2 agr3 agr5 r=1.t1 F1 f=1.t1 N1 n=2.t2 agr2  db=t1,t2,t3,t5,t6,t7,');
    end;

    [Test]
    procedure P_UF_Del_Ac()
    // CLAIM: on a list without marks, an action does CurrPage.Update(false) and then a delete of the row through another variable; a second action and Next then give this trace and these stored texts.
    var
        P: TestPage "REC SaveThen List";
    begin
        Start(P, 'P');
        P.UF_Del.Invoke();
        After(P, 'Ac');
        Finish(
            'agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 s=4.t4 go agr4 agr4 end4.new agr5 agr5 agr6 agr7 agr5 agr3 '
            + 'agr2 agr1 | agr5 agr5 look5.t5 agr5 agr5 agr6 agr7 agr5 agr3 agr2 agr1 r=5.t5 N1 n=6.t6 agr6  '
            + 'db=t1,t2,t3,t5,t6,t7,');
    end;
}
