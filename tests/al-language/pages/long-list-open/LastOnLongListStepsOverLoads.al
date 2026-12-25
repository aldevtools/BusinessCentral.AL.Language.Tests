// singleinstance-shared-on-purpose: the test codeunit of this file opens its pages, which write LAH Log; each test empties the log
//   when it seeds its rows and reads only what its own calls added.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope (Cloud). TestPage.
// local object: list pages with their own triggers, walked row by row past one and two loads, and moved on by their own actions
// Fixtures used: Probe Observer (codeunit 69160); table "LAH Row" and codeunit "LAH Log" (LastOnLongListListeners.al)
// Probe (al-runtime-rs issue 6924): a number = OnAfterGetRecord on that row, C = OnAfterGetCurrRecord, A = the action.
// BC versions: 27, 28, 29

table 54692 "LAS Bin"
{
    fields { field(1; "Code"; Code[20]) { } field(2; Room; Integer) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}
table 54693 "LAS Grp"
{
    fields { field(1; Grp; Integer) { } field(2; No; Integer) { } }
    keys { key(PK; Grp, No) { Clustered = true; } }
}
page 54694 "LAS List"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAH Log";
}
page 54695 "LAS Both"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(Rows) {
        field(NoF; Rec.Name) { Editable = false; }
        field(CellF; CellText) { Editable = false; }
    } } }
    actions { area(Processing) { action(GetRow2) {
        trigger OnAction() begin Rec.Get(2); Log.Add('A' + Format(Rec.Id)); end;
    } } }
    trigger OnAfterGetRecord() begin CellText := 'cell of ' + Rec.Name; Log.Add(Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Format(Rec.Id)); end;
    var Log: Codeunit "LAH Log"; CellText: Text;
}
page 54696 "LAS Bins"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAS Bin";
    Editable = false;
    layout { area(Content) { repeater(Rows) {
        field("Code"; Rec."Code") { }
        field(RoomShown; RoomShown) { }
    } } }
    actions { area(Processing) { action(ShowAll) {
        trigger OnAction() begin Rec.SetRange(Room); CurrPage.Update(false); end;
    } } }
    trigger OnOpenPage() begin Rec.SetFilter(Room, '>0'); end;
    trigger OnAfterGetRecord() begin RoomShown := Format(Rec.Room); Log.Add(DelChr(Rec."Code", '=', 'A')); end;
    var Log: Codeunit "LAH Log"; RoomShown: Text;
}
page 54697 "LAS Rec"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAS Grp";
    Editable = false;
    layout { area(Content) { repeater(Rows) {
        field(Grp; Rec.Grp) { }
        field(No; Rec.No) { }
    } } }
    actions { area(Processing) { action(NextGroup) {
        trigger OnAction() begin Rec.SetRange(Grp, 2); if Rec.FindFirst() then; CurrPage.Update(false); end;
    } } }
    trigger OnOpenPage() begin Rec.SetRange(Grp, 1); end;
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.No)); end;
    var Log: Codeunit "LAH Log";
}
page 54698 "LAS Curr"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAS Grp";
    Editable = false;
    layout { area(Content) { repeater(Rows) {
        field(Grp; Rec.Grp) { }
        field(No; Rec.No) { }
    } } }
    actions { area(Processing) { action(NextGroup) {
        trigger OnAction() begin Rec.SetRange(Grp, 2); if Rec.FindFirst() then; CurrPage.Update(false); end;
    } } }
    trigger OnOpenPage() begin Rec.SetRange(Grp, 1); end;
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.No)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Format(Rec.No)); end;
    var Log: Codeunit "LAH Log";
}
codeunit 54699 "LAS Over Load Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAH Log";

    local procedure Seed(N: Integer)
    var R: Record "LAH Row"; I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to N do begin R.Init(); R.Id := I; R.Name := 'R' + Format(I); R.Insert(); end;
        Log.Take();
    end;

    local procedure SeedGrp()
    var R: Record "LAS Grp"; G: Integer; I: Integer;
    begin
        R.DeleteAll();
        for G := 1 to 2 do for I := 1 to 60 do begin R.Grp := G; R.No := I; R.Insert(); end;
        Log.Take();
    end;

    [Test] procedure NGoToKey45_T()
    var P: TestPage "LAS List"; S: Text;
    begin
        Observer.Discard();
        Seed(45); P.OpenView();
        S := 'open[' + Log.Take() + '] goto=' + Format(P.GoToKey(30)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S + ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] goto=Yes on 30 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] last=Yes on 45 [30 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    local procedure WalkBoth(N: Integer; ToRow: Integer; View: Boolean): Text
    var P: TestPage "LAS Both"; S: Text; I: Integer;
    begin
        Seed(N);
        if View then P.OpenView() else P.OpenEdit();
        S := 'open[' + Log.Take() + '] first[';
        P.First();
        S += Log.Take() + ']';
        for I := 2 to ToRow do begin
            P.Next();
            S += ' ' + P.NoF.Value + '[' + Log.Take() + ']';
        end;
        P.GetRow2.Invoke();
        S += ' act=' + P.NoF.Value + '[' + Log.Take() + ']';
        P.Next();
        S += ' next=' + P.NoF.Value + '[' + Log.Take() + ']';
        P.Previous();
        exit(S + ' prev=' + P.NoF.Value + '[' + Log.Take() + ']');
    end;

    [Test] procedure Both30E_Walk20_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(30, 20, false));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 20 20 C20 ] act=R2[20 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;
    [Test] procedure Both30E_Walk21_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(30, 21, false));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 20 20 C20 ] R21[21 21 C21 ] act=R2[21 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;
    [Test] procedure Both30E_Walk25_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(30, 25, false));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 20 20 C20 ] R21[21 21 C21 ] R22[22 22 C22 ] R23[23 23 C23 ] R24[24 24 C24 ] R25[25 25 C25 ] act=R2[25 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;
    [Test] procedure Both30E_Walk30_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(30, 30, false));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 20 20 C20 ] R21[21 21 C21 ] R22[22 22 C22 ] R23[23 23 C23 ] R24[24 24 C24 ] R25[25 25 C25 ] R26[26 26 C26 ] R27[27 27 C27 ] R28[28 28 C28 ] R29[29 29 C29 ] R30[30 30 C30 ] act=R2[30 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;
    [Test] procedure Both45E_Walk42_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(45, 42, false));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] R21[21 21 C21 ] R22[22 22 C22 ] R23[23 23 C23 ] R24[24 24 C24 ] R25[25 25 C25 ] R26[26 26 C26 ] R27[27 27 C27 ] R28[28 28 C28 ] R29[29 29 C29 ] R30[30 30 C30 ] R31[31 31 C31 ] R32[32 32 C32 ] R33[33 33 C33 ] R34[34 34 C34 ] R35[35 35 C35 ] R36[36 36 C36 ] R37[37 37 C37 ] R38[38 38 C38 ] R39[39 39 C39 ] R40[40 41 42 43 44 45 40 40 C40 ] R41[41 41 C41 ] R42[42 42 C42 ] act=R2[42 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;
    [Test] procedure Both45V_Walk42_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkBoth(45, 42, true));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] first[] R2[2 2 C2 ] R3[3 3 C3 ] R4[4 4 C4 ] R5[5 5 C5 ] R6[6 6 C6 ] R7[7 7 C7 ] R8[8 8 C8 ] R9[9 9 C9 ] R10[10 10 C10 ] R11[11 11 C11 ] R12[12 12 C12 ] R13[13 13 C13 ] R14[14 14 C14 ] R15[15 15 C15 ] R16[16 16 C16 ] R17[17 17 C17 ] R18[18 18 C18 ] R19[19 19 C19 ] R20[20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] R21[21 21 C21 ] R22[22 22 C22 ] R23[23 23 C23 ] R24[24 24 C24 ] R25[25 25 C25 ] R26[26 26 C26 ] R27[27 27 C27 ] R28[28 28 C28 ] R29[29 29 C29 ] R30[30 30 C30 ] R31[31 31 C31 ] R32[32 32 C32 ] R33[33 33 C33 ] R34[34 34 C34 ] R35[35 35 C35 ] R36[36 36 C36 ] R37[37 37 C37 ] R38[38 38 C38 ] R39[39 39 C39 ] R40[40 41 42 43 44 45 40 40 C40 ] R41[41 41 C41 ] R42[42 42 C42 ] act=R2[42 A2 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ] next=R3[3 3 C3 ] prev=R2[2 2 C2 ]');
        Observer.Verify();
    end;

    [Test] procedure Bins25_Count_T()
    var P: TestPage "LAS Bins"; B: Record "LAS Bin"; S: Text; I: Integer; More: Boolean;
    begin
        Observer.Discard();
        B.DeleteAll();
        for I := 1 to 25 do begin
            B."Code" := 'A' + Format(I, 2, '<Integer,2><Filler Character,0>');
            B.Room := 0; if I in [1, 3] then B.Room := 6;
            B.Insert();
        end;
        Log.Take();
        P.OpenView(); S := 'open[' + Log.Take() + ']';
        P.Next(); S += ' n=' + P."Code".Value + '[' + Log.Take() + ']';
        P.First(); S += ' f=' + P."Code".Value + '[' + Log.Take() + ']';
        P.ShowAll.Invoke(); S += ' act=' + P."Code".Value + '[' + Log.Take() + ']';
        P.Next(); S += ' n=' + P."Code".Value + '[' + Log.Take() + ']';
        P.First(); S += ' f=' + P."Code".Value + '[' + Log.Take() + ']';
        repeat
            More := P.Next();
            S += ' ' + Format(More) + '=' + P."Code".Value + '[' + Log.Take() + ']';
        until not More;
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[01 03 01 ] n=A03[] f=A01[] act=A01[01 01 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 01 ] n=A02[] f=A01[] Yes=A02[] Yes=A03[] Yes=A04[] Yes=A05[] Yes=A06[] Yes=A07[] Yes=A08[] Yes=A09[] Yes=A10[] Yes=A11[] Yes=A12[] Yes=A13[] Yes=A14[] Yes=A15[] Yes=A16[] Yes=A17[] Yes=A18[] Yes=A19[] Yes=A20[19 20 21 22 23 24 25 ] Yes=A21[] Yes=A22[] Yes=A23[] Yes=A24[] Yes=A25[] No=A25[]');
        Observer.Verify();
    end;

    local procedure WalkPlain(ToRow: Integer; N: Integer): Text
    var P: TestPage "LAS List"; S: Text; I: Integer;
    begin
        Seed(N); P.OpenView(); S := 'open[' + Log.Take() + ']';
        for I := 2 to ToRow do begin P.Next(); S += ' ' + P.Id.Value + '[' + Log.Take() + ']'; end;
        exit(S);
    end;

    [Test] procedure Plain45V_Walk42_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkPlain(42, 45));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] 2[] 3[] 4[] 5[] 6[] 7[] 8[] 9[] 10[] 11[] 12[] 13[] 14[] 15[] 16[] 17[] 18[] 19[] 20[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] 21[] 22[] 23[] 24[] 25[] 26[] 27[] 28[] 29[] 30[] 31[] 32[] 33[] 34[] 35[] 36[] 37[] 38[] 39[] 40[39 40 41 42 43 44 45 ] 41[] 42[]');
        Observer.Verify();
    end;
    [Test] procedure Plain25V_Walk25_T()
    begin
        Observer.Discard();
        Observer.Observe('cell', WalkPlain(25, 25));
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] 2[] 3[] 4[] 5[] 6[] 7[] 8[] 9[] 10[] 11[] 12[] 13[] 14[] 15[] 16[] 17[] 18[] 19[] 20[19 20 21 22 23 24 25 ] 21[] 22[] 23[] 24[] 25[]');
        Observer.Verify();
    end;

    [Test] procedure GrpRec_T()
    var P: TestPage "LAS Rec"; S: Text;
    begin
        Observer.Discard();
        SeedGrp(); P.OpenView(); S := 'open[' + Log.Take() + ']';
        S += ' g=' + Format(P.GoToKey(1, 50)) + P.No.Value + '[' + Log.Take() + ']';
        P.NextGroup.Invoke(); S += ' act=' + P.No.Value + '[' + Log.Take() + ']';
        S += ' g=' + Format(P.GoToKey(2, 50)) + P.No.Value + '[' + Log.Take() + ']';
        S += ' n=' + Format(P.Next()) + P.No.Value + '[' + Log.Take() + ']';
        S += ' p=' + Format(P.Previous()) + P.No.Value + '[' + Log.Take() + ']';
        S += ' g=' + Format(P.GoToKey(1, 50)) + P.No.Value + '[' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] g=Yes50[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ] act=1[50 50 1 60 1 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] g=Yes50[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ] n=Yes51[] p=Yes50[] g=No50[59 60 ]');
        Observer.Verify();
    end;

    [Test] procedure GrpCurr_T()
    var P: TestPage "LAS Curr"; S: Text;
    begin
        Observer.Discard();
        SeedGrp(); P.OpenView(); S := 'open[' + Log.Take() + ']';
        S += ' g=' + Format(P.GoToKey(1, 50)) + P.No.Value + '[' + Log.Take() + ']';
        P.NextGroup.Invoke(); S += ' act=' + P.No.Value + '[' + Log.Take() + ']';
        S += ' g=' + Format(P.GoToKey(2, 50)) + P.No.Value + '[' + Log.Take() + ']';
        S += ' n=' + Format(P.Next()) + P.No.Value + '[' + Log.Take() + ']';
        Observer.Observe('cell', S + ' p=' + Format(P.Previous()) + P.No.Value + '[' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] g=Yes50[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 41 41 C41 42 42 C42 43 43 C43 44 44 C44 45 45 C45 46 46 C46 47 47 C47 48 48 C48 49 49 C49 50 50 C50 ] act=1[50 1 60 60 C60 1 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] g=Yes50[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 41 41 C41 42 42 C42 43 43 C43 44 44 C44 45 45 C45 46 46 C46 47 47 C47 48 48 C48 49 49 C49 50 50 C50 ] n=Yes51[51 51 C51 ] p=Yes50[50 50 C50 ]');
        Observer.Verify();
    end;
}
