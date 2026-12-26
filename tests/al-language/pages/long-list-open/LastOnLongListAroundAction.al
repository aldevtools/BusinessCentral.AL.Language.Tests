// singleinstance-shared-on-purpose: the test codeunits of this file open their pages, which write LAH Log; each test empties the log
//   when it seeds its rows and reads only what its own calls added.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope (Cloud). TestPage.
// local object: list pages with their own triggers, moved on by their own actions
// Fixtures used: Probe Observer (codeunit 69160); table "LAH Row" and codeunit "LAH Log" (LastOnLongListListeners.al)
// Probe (al-runtime-rs issue 6924): a number = OnAfterGetRecord on that row, C = OnAfterGetCurrRecord, A = the action.
//   Rows held around the row of an action: list lengths 40 to 100, a filter, a descending order, two actions.
// BC versions: 27, 28, 29

page 54870 "LAN Curr"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(Rows) {
        field(NoF; Rec.Name) { Editable = false; }
        field(CellF; CellText) { Editable = false; }
    } } }
    actions { area(Processing) {
        action(Get2) { trigger OnAction() begin Rec.Get(2); Log.Add('A'); end; }
        action(Get3) { trigger OnAction() begin Rec.Get(3); Log.Add('A'); end; }
        action(Get5) { trigger OnAction() begin Rec.Get(5); Log.Add('A'); end; }
        action(Get10) { trigger OnAction() begin Rec.Get(10); Log.Add('A'); end; }
        action(Get15) { trigger OnAction() begin Rec.Get(15); Log.Add('A'); end; }
        action(Get21) { trigger OnAction() begin Rec.Get(21); Log.Add('A'); end; }
        action(Get25) { trigger OnAction() begin Rec.Get(25); Log.Add('A'); end; }
        action(Get30) { trigger OnAction() begin Rec.Get(30); Log.Add('A'); end; }
        action(Get35) { trigger OnAction() begin Rec.Get(35); Log.Add('A'); end; }
        action(Get40) { trigger OnAction() begin Rec.Get(40); Log.Add('A'); end; }
        action(Ping) { trigger OnAction() begin Log.Add('A'); end; }
        action(Upd) { trigger OnAction() begin Log.Add('A'); CurrPage.Update(false); end; }
    } }
    trigger OnAfterGetRecord() begin CellText := 'cell of ' + Rec.Name; Log.Add(Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Format(Rec.Id)); end;
    var Log: Codeunit "LAH Log"; CellText: Text;
}

codeunit 54870 "LAN Curr Tests"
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

    [Test]
    procedure Curr_Len40_N20_Get40()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(40); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 n[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ]R20 a[20 A 40 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 40 40 C40 ]R40 n=No[]R40 p=Yes[39 39 C39 ]R39 p=Yes[38 38 C38 ]R38 l=Yes[40 40 C40 ]R40 f=Yes[20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Len41_N20_Get21()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(41); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get21.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 n[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ]R20 a[20 A 21 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 21 21 C21 ]R21 n=Yes[22 22 C22 ]R22 p=Yes[21 21 C21 ]R21 p=Yes[20 20 C20 ]R20 l=Yes[40 41 41 C41 ]R41 f=Yes[1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Len60_G40_Ping()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(40); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 g[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 ]R40 a[40 A 40 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 40 40 C40 ]R40 n=Yes[41 41 C41 ]R41 p=Yes[40 40 C40 ]R40 p=Yes[39 39 C39 ]R39 l=Yes[59 60 60 C60 ]R60 f=Yes[20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Len60_L_Get30()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Last(); T += ' l[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get30.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 l[20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 60 C60 ]R60 a[60 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 30 30 C30 ]R30 n=Yes[31 31 C31 ]R31 p=Yes[30 30 C30 ]R30 p=Yes[29 29 C29 ]R29 l=Yes[49 50 51 52 53 54 55 56 57 58 59 60 60 C60 ]R60 f=Yes[10 9 8 7 6 5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Len100_G50_Get25()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(100); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(50); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 g[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 41 41 C41 42 42 C42 43 43 C43 44 44 C44 45 45 C45 46 46 C46 47 47 C47 48 48 C48 49 49 C49 50 50 C50 ]R50 a[50 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 25 25 C25 ]R25 n=Yes[26 26 C26 ]R26 p=Yes[25 25 C25 ]R25 p=Yes[24 24 C24 ]R24 l=Yes[44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 100 C100 ]R100 f=Yes[5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Flt40_N20_Get35()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 11 11 C11 ]R11 n[12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 30 30 C30 ]R30 a[30 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 35 35 C35 ]R35 n=Yes[36 36 C36 ]R36 p=Yes[35 35 C35 ]R35 p=Yes[34 34 C34 ]R34 l=Yes[50 50 C50 ]R50 f=Yes[15 14 13 12 11 11 C11 ]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Flt40_N5_Ping()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 11 11 C11 ]R11 n[12 12 C12 13 13 C13 14 14 C14 15 15 C15 ]R15 a[15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 15 15 C15 ]R15 n=Yes[16 16 C16 ]R16 p=Yes[15 15 C15 ]R15 p=Yes[14 14 C14 ]R14 l=Yes[34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 50 C50 ]R50 f=Yes[11 11 C11 ]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Desc45_N20_Get10()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get10.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 45 45 C45 ]R45 n[44 44 C44 43 43 C43 42 42 C42 41 41 C41 40 40 C40 39 39 C39 38 38 C38 37 37 C37 36 36 C36 35 35 C35 34 34 C34 33 33 C33 32 32 C32 31 31 C31 30 30 C30 29 29 C29 28 28 C28 27 27 C27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 26 26 C26 ]R26 a[26 A 10 10 9 8 7 6 5 4 3 2 1 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 10 10 C10 ]R10 n=Yes[9 9 C9 ]R9 p=Yes[10 10 C10 ]R10 p=Yes[11 11 C11 ]R11 l=Yes[1 1 C1 ]R1 f=Yes[30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Desc45_N5_Ping()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 45 45 C45 ]R45 n[44 44 C44 43 43 C43 42 42 C42 41 41 C41 ]R41 a[41 A 41 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 41 42 43 44 45 41 41 C41 ]R41 n=Yes[40 40 C40 ]R40 p=Yes[41 41 C41 ]R41 p=Yes[42 42 C42 ]R42 l=Yes[22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 1 C1 ]R1 f=Yes[45 45 C45 ]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Two_N20_Get25_Get3()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get3.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 n[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ]R20 a[20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 25 25 C25 ]R25 a[25 A 3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 3 C3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 2 1 3 3 C3 ]R3 n=Yes[4 4 C4 ]R4 p=Yes[3 3 C3 ]R3 p=Yes[2 2 C2 ]R2 l=Yes[22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ]R45 f=Yes[1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Two_Get25_N5_Ping()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 5 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 a[1 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 25 C25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 25 25 C25 ]R25 n[26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 ]R30 a[30 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 30 30 C30 ]R30 n=Yes[31 31 C31 ]R31 p=Yes[30 30 C30 ]R30 p=Yes[29 29 C29 ]R29 l=Yes[45 45 C45 ]R45 f=Yes[10 9 8 7 6 5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Two_Get35_P20_Ping()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 20 do P.Previous(); T += ' p[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 a[1 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 35 C35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 35 35 C35 ]R35 p[34 34 C34 33 33 C33 32 32 C32 31 31 C31 30 30 C30 29 29 C29 28 28 C28 27 27 C27 26 26 C26 25 25 C25 24 24 C24 23 23 C23 22 22 C22 21 21 C21 20 20 C20 19 19 C19 18 18 C18 17 17 C17 16 16 C16 15 15 C15 ]R15 a[15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 15 15 C15 ]R15 n=Yes[16 16 C16 ]R16 p=Yes[15 15 C15 ]R15 p=Yes[14 14 C14 ]R14 l=Yes[34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 60 C60 ]R60 f=Yes[1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_Two_Get2_Get40()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get2.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 a[1 A 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 2 2 C2 ]R2 a[2 A 40 40 41 42 43 44 45 40 40 C40 40 41 42 43 44 45 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 40 40 C40 ]R40 n=Yes[41 41 C41 ]R41 p=Yes[40 40 C40 ]R40 p=Yes[39 39 C39 ]R39 l=Yes[45 45 C45 ]R45 f=Yes[20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_GetThenUpdate25()
    var P: TestPage "LAN Curr"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Upd.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ]R1 n[2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ]R20 a[20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 25 25 C25 ]R25 a[25 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 25 25 C25 ]R25 n=Yes[26 26 C26 ]R26 p=Yes[25 25 C25 ]R25 p=Yes[24 24 C24 ]R24 l=Yes[44 45 45 C45 ]R45 f=Yes[5 4 3 2 1 1 C1 ]R1');
        Observer.Verify();
    end;
}

page 54871 "LAN Plain"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(Rows) {
        field(NoF; Rec.Name) { Editable = false; }
        field(CellF; CellText) { Editable = false; }
    } } }
    actions { area(Processing) {
        action(Get2) { trigger OnAction() begin Rec.Get(2); Log.Add('A'); end; }
        action(Get3) { trigger OnAction() begin Rec.Get(3); Log.Add('A'); end; }
        action(Get5) { trigger OnAction() begin Rec.Get(5); Log.Add('A'); end; }
        action(Get10) { trigger OnAction() begin Rec.Get(10); Log.Add('A'); end; }
        action(Get15) { trigger OnAction() begin Rec.Get(15); Log.Add('A'); end; }
        action(Get21) { trigger OnAction() begin Rec.Get(21); Log.Add('A'); end; }
        action(Get25) { trigger OnAction() begin Rec.Get(25); Log.Add('A'); end; }
        action(Get30) { trigger OnAction() begin Rec.Get(30); Log.Add('A'); end; }
        action(Get35) { trigger OnAction() begin Rec.Get(35); Log.Add('A'); end; }
        action(Get40) { trigger OnAction() begin Rec.Get(40); Log.Add('A'); end; }
        action(Ping) { trigger OnAction() begin Log.Add('A'); end; }
        action(Upd) { trigger OnAction() begin Log.Add('A'); CurrPage.Update(false); end; }
    } }
    trigger OnAfterGetRecord() begin CellText := 'cell of ' + Rec.Name; Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAH Log"; CellText: Text;
}

codeunit 54871 "LAN Plain Tests"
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

    [Test]
    procedure Plain_Len40_N20_Get40()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(40); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 40 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=No[]R40 p=Yes[]R39 p=Yes[]R38 l=Yes[]R40 f=Yes[40 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Len41_N20_Get21()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(41); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get21.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 21 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R21 n=Yes[]R22 p=Yes[]R21 p=Yes[]R20 l=Yes[20 40 41 ]R41 f=Yes[]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Len60_G40_Ping()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(40); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 g[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R40 a[40 40 A 40 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=Yes[]R41 p=Yes[]R40 p=Yes[]R39 l=Yes[39 59 60 ]R60 f=Yes[20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Len60_L_Get30()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Last(); T += ' l[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get30.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 l[20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 a[60 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 ]R30 n=Yes[]R31 p=Yes[]R30 p=Yes[]R29 l=Yes[29 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 f=Yes[10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Len100_G50_Get25()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(100); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(50); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 g[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R50 a[50 50 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n=Yes[]R26 p=Yes[]R25 p=Yes[]R24 l=Yes[24 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 ]R100 f=Yes[5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt40_N20_Get35()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R11 n[29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 ]R30 a[30 30 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 ]R35 n=Yes[]R36 p=Yes[]R35 p=Yes[]R34 l=Yes[]R50 f=Yes[50 15 14 13 12 11 ]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Flt40_N5_Ping()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R11 n[]R15 a[15 15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 ]R15 n=Yes[]R16 p=Yes[]R15 p=Yes[]R14 l=Yes[14 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 ]R50 f=Yes[]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Desc45_N20_Get10()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get10.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 ]R45 n[27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 ]R26 a[26 26 A 10 10 9 8 7 6 5 4 3 2 1 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R10 n=Yes[]R9 p=Yes[]R10 p=Yes[]R11 l=Yes[]R1 f=Yes[1 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Desc45_N5_Ping()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 ]R45 n[]R41 a[41 41 A 41 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 41 42 43 44 45 ]R41 n=Yes[]R40 p=Yes[]R41 p=Yes[]R42 l=Yes[42 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1 f=Yes[]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Two_N20_Get25_Get3()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get3.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 a[25 25 A 3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 2 1 ]R3 n=Yes[]R4 p=Yes[]R3 p=Yes[]R2 l=Yes[2 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]R45 f=Yes[]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Two_Get25_N5_Ping()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 5 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n[]R30 a[30 30 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 ]R30 n=Yes[]R31 p=Yes[]R30 p=Yes[]R29 l=Yes[]R45 f=Yes[45 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Two_Get35_P20_Ping()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 20 do P.Previous(); T += ' p[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 ]R35 p[]R15 a[15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R15 n=Yes[]R16 p=Yes[]R15 p=Yes[]R14 l=Yes[14 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 f=Yes[]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Two_Get2_Get40()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get2.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 ]R2 a[2 2 A 40 40 41 42 43 44 45 40 40 41 42 43 44 45 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=Yes[]R41 p=Yes[]R40 p=Yes[]R39 l=Yes[]R45 f=Yes[45 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GetThenUpdate25()
    var P: TestPage "LAN Plain"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Upd.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 a[25 25 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n=Yes[]R26 p=Yes[]R25 p=Yes[]R24 l=Yes[24 44 45 ]R45 f=Yes[5 4 3 2 1 ]R1');
        Observer.Verify();
    end;
}

page 54872 "LAN Find"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(Rows) {
        field(NoF; Rec.Name) { Editable = false; }
        field(CellF; CellText) { Editable = false; }
    } } }
    actions { area(Processing) {
        action(Get2) { trigger OnAction() begin Rec.Get(2); Log.Add('A'); end; }
        action(Get3) { trigger OnAction() begin Rec.Get(3); Log.Add('A'); end; }
        action(Get5) { trigger OnAction() begin Rec.Get(5); Log.Add('A'); end; }
        action(Get10) { trigger OnAction() begin Rec.Get(10); Log.Add('A'); end; }
        action(Get15) { trigger OnAction() begin Rec.Get(15); Log.Add('A'); end; }
        action(Get21) { trigger OnAction() begin Rec.Get(21); Log.Add('A'); end; }
        action(Get25) { trigger OnAction() begin Rec.Get(25); Log.Add('A'); end; }
        action(Get30) { trigger OnAction() begin Rec.Get(30); Log.Add('A'); end; }
        action(Get35) { trigger OnAction() begin Rec.Get(35); Log.Add('A'); end; }
        action(Get40) { trigger OnAction() begin Rec.Get(40); Log.Add('A'); end; }
        action(Ping) { trigger OnAction() begin Log.Add('A'); end; }
        action(Upd) { trigger OnAction() begin Log.Add('A'); CurrPage.Update(false); end; }
    } }
    trigger OnAfterGetRecord() begin CellText := 'cell of ' + Rec.Name; Log.Add(Format(Rec.Id)); end;
    trigger OnFindRecord(Which: Text): Boolean begin exit(Rec.Find(Which)); end;
    trigger OnNextRecord(Steps: Integer): Integer begin exit(Rec.Next(Steps)); end;
    var Log: Codeunit "LAH Log"; CellText: Text;
}

codeunit 54872 "LAN Find Tests"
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

    [Test]
    procedure Find_Len40_N20_Get40()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(40); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 40 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=No[]R40 p=Yes[]R39 p=Yes[]R38 l=Yes[]R40 f=Yes[40 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Len41_N20_Get21()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(41); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get21.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 21 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R21 n=Yes[]R22 p=Yes[]R21 p=Yes[]R20 l=Yes[20 40 41 ]R41 f=Yes[1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Len60_G40_Ping()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(40); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 g[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R40 a[40 40 A 40 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=Yes[]R41 p=Yes[]R40 p=Yes[]R39 l=Yes[39 59 60 ]R60 f=Yes[20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Len60_L_Get30()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Last(); T += ' l[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get30.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 l[20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 a[60 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 ]R30 n=Yes[]R31 p=Yes[]R30 p=Yes[]R29 l=Yes[29 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 f=Yes[10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Len100_G50_Get25()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(100); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.GoToKey(50); T += ' g[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 g[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R50 a[50 50 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n=Yes[]R26 p=Yes[]R25 p=Yes[]R24 l=Yes[24 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 ]R100 f=Yes[5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Flt40_N20_Get35()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R11 n[29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 ]R30 a[30 30 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 ]R35 n=Yes[]R36 p=Yes[]R35 p=Yes[]R34 l=Yes[]R50 f=Yes[50 15 14 13 12 11 ]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Flt40_N5_Ping()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.Filter.SetFilter(Id, '11..50'); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R11 n[]R15 a[15 15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 ]R15 n=Yes[]R16 p=Yes[]R15 p=Yes[]R14 l=Yes[14 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 ]R50 f=Yes[]R11');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Desc45_N20_Get10()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get10.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 ]R45 n[27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 ]R26 a[26 26 A 10 10 9 8 7 6 5 4 3 2 1 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 ]R10 n=Yes[]R9 p=Yes[]R10 p=Yes[]R11 l=Yes[]R1 f=Yes[1 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Desc45_N5_Ping()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.Filter.Ascending(false); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 4 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 45 44 43 42 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 ]R45 n[]R41 a[41 41 A 41 41 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 41 42 43 44 45 ]R41 n=Yes[]R40 p=Yes[]R41 p=Yes[]R42 l=Yes[42 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1 f=Yes[]R45');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Two_N20_Get25_Get3()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get3.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 a[25 25 A 3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 3 2 1 ]R3 n=Yes[]R4 p=Yes[]R3 p=Yes[]R2 l=Yes[2 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]R45 f=Yes[]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Two_Get25_N5_Ping()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 5 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n[]R30 a[30 30 A 30 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 ]R30 n=Yes[]R31 p=Yes[]R30 p=Yes[]R29 l=Yes[]R45 f=Yes[45 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Two_Get35_P20_Ping()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(60); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get35.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 20 do P.Previous(); T += ' p[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Ping.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 19 18 17 16 15 ]R35 p[]R15 a[15 A 15 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R15 n=Yes[]R16 p=Yes[]R15 p=Yes[]R14 l=Yes[14 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]R60 f=Yes[]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Two_Get2_Get40()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get2.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get40.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 a[1 A 2 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 2 1 ]R2 a[2 2 A 40 40 41 42 43 44 45 40 40 41 42 43 44 45 40 39 38 37 36 35 34 33 32 31 30 29 28 27 26 25 24 23 22 21 20 ]R40 n=Yes[]R41 p=Yes[]R40 p=Yes[]R39 l=Yes[]R45 f=Yes[45 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 4 3 2 1 ]R1');
        Observer.Verify();
    end;

    [Test]
    procedure Find_GetThenUpdate25()
    var P: TestPage "LAN Find"; T: Text; I: Integer;
    begin
        Observer.Discard();
        Seed(45); P.OpenEdit(); P.First(); T += ' w[' + Log.Take() + ']' + P.NoF.Value(); 
        for I := 1 to 19 do P.Next(); T += ' n[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Get25.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        P.Upd.Invoke(); T += ' a[' + Log.Take() + ']' + P.NoF.Value(); 
        T += ' n=' + Format(P.Next()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' p=' + Format(P.Previous()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' l=' + Format(P.Last()) + '[' + Log.Take() + ']' + P.NoF.Value();
        T += ' f=' + Format(P.First()) + '[' + Log.Take() + ']' + P.NoF.Value();
        P.Close();
        Observer.Observe('cell', T);
        Observer.Expect('cell', ' w[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ]R1 n[19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ]R20 a[20 20 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 a[25 25 A 25 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 25 24 23 22 21 20 19 18 17 16 15 14 13 12 11 10 9 8 7 6 5 ]R25 n=Yes[]R26 p=Yes[]R25 p=Yes[]R24 l=Yes[24 44 45 ]R45 f=Yes[5 4 3 2 1 ]R1');
        Observer.Verify();
    end;
}
