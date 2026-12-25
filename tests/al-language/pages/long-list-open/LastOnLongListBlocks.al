// singleinstance-shared-on-purpose: the test codeunit of this file opens its pages, which write LAH Log; each test empties the log
//   when it seeds its rows and reads only what its own calls added.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: a long list page after GoToKey past the rows the open read, and a find list page without a row trigger
// Fixtures used: Probe Observer (codeunit 69160); table, log and pages LAH (LastOnLongListListeners.al), page LAB
// Probe (al-runtime-rs issue 6924): a number = OnAfterGetRecord on that row, C, XC, SC, MC = the current row heard by the page, the
//   page extension, the static subscriber, the manual subscriber; F( ) = OnFindRecord, N( )=m = OnNextRecord and its result.
//   1. Cells Plain, Curr, Ext, Sub, Man, Find: the reads of GoToKey onto and past the last row of a load, then of Last(), Next() and
//      Previous().
//   2. Cells NoRow: a find list with OnFindRecord and OnNextRecord and no row trigger.
// BC versions: 27, 28, 29

page 54690 "LAB Find No Row"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('F(' + Which + ')'); exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    var M: Integer;
    begin
        M := Rec.Next(Steps); Log.Add('N(' + Format(Steps) + ')=' + Format(M)); exit(M);
    end;
    var Log: Codeunit "LAH Log";
}

codeunit 54691 "LAB Block Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAH Log";

    local procedure Seed(N: Integer)
    var R: Record "LAH Row"; i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to N do begin R.Init(); R.Id := i; R.Name := 'r' + Format(i); R.Insert(); end;
        Log.Take();
    end;

    [Test] procedure Plain_45R_G19()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(19)=' + Format(P.GoToKey(19)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] GoToKey(19)=Yes [] last=Yes on 45 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_G20()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(20)=' + Format(P.GoToKey(20)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] GoToKey(20)=Yes [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] last=Yes on 45 [20 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_G20()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(20)=' + Format(P.GoToKey(20)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] GoToKey(20)=Yes [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] last=Yes on 45 [40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Man_45R_Unbound()
    var P: TestPage "LAH Man"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 ] Next=Yes [2 2 ] Next=Yes [3 3 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 ] previous=Yes on 44 [44 44 ]');
        Observer.Verify();
    end;

    [Test] procedure Man_45R_Bound()
    var P: TestPage "LAH Man"; S: Text; M: Codeunit "LAH Manual";
    begin
        Observer.Discard();
        BindSubscription(M);
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 MC1 ] Next=Yes [2 2 MC2 ] Next=Yes [3 3 MC3 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 MC45 ] previous=Yes on 44 [44 44 MC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_65V_G45_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(65);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G45=' + Format(P.GoToKey(45)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G45=Yes on 45 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ] Last=Yes on 65 [45 60 61 62 63 64 65 ] Previous=Yes on 64 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45V_G25_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G25=' + Format(P.GoToKey(25)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G25=Yes on 25 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Last=Yes on 45 [25 40 41 42 43 44 45 ] Previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_65V_G40_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(65);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G40=' + Format(P.GoToKey(40)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G40=Yes on 40 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ] Last=Yes on 65 [40 60 61 62 63 64 65 ] Previous=Yes on 64 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45V_G20_N_L()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Next=Yes on 21 [] Last=Yes on 45 [21 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_45V_G20_P_L()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Previous=Yes on 19 [] Last=Yes on 45 [19 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_40V_G20_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(40);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Last=Yes on 40 [20 40 ] Previous=Yes on 39 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_21V_G20_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(21);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 ] Last=Yes on 21 [] Previous=Yes on 20 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_20V_G20_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(20);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [] Last=Yes on 20 [] Previous=Yes on 19 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_30V_G20_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(30);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 ] Last=Yes on 30 [] Previous=Yes on 29 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_30V_G20_N_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(30);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 ] Next=Yes on 21 [] Previous=Yes on 20 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45V_N19_L_P()
    var P: TestPage "LAH Plain"; S: Text; i: Integer;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        for i := 1 to 19 do P.Next();
        S += ' N19 on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] N19 on 20 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Last=Yes on 45 [20 40 41 42 43 44 45 ] Previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Curr_65V_G40_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(65);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G40=' + Format(P.GoToKey(40)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G40=Yes on 40 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 ] Last=Yes on 65 [60 61 62 63 64 65 65 C65 ] Previous=Yes on 64 [64 64 C64 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45V_G20_P_L()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G20=Yes on 20 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] Previous=Yes on 19 [19 19 C19 ] Last=Yes on 45 [40 41 42 43 44 45 45 C45 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_40V_G20_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(40);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G20=Yes on 20 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] Last=Yes on 40 [40 40 40 C40 ] Previous=Yes on 39 [39 39 C39 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_30V_G20_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(30);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G20=Yes on 20 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 20 20 C20 ] Last=Yes on 30 [30 30 C30 ] Previous=Yes on 29 [29 29 C29 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45V_G30_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G30=' + Format(P.GoToKey(30)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G30=Yes on 30 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 ] Last=Yes on 45 [40 41 42 43 44 45 45 C45 ] Previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45V_N19_L_P()
    var P: TestPage "LAH Curr"; S: Text; i: Integer;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        for i := 1 to 19 do P.Next();
        S += ' N19 on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] N19 on 20 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] Last=Yes on 45 [40 41 42 43 44 45 45 C45 ] Previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_65V_G45_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(65);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G45=' + Format(P.GoToKey(45)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G45=Yes on 45 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 21 21 C21 22 22 C22 23 23 C23 24 24 C24 25 25 C25 26 26 C26 27 27 C27 28 28 C28 29 29 C29 30 30 C30 31 31 C31 32 32 C32 33 33 C33 34 34 C34 35 35 C35 36 36 C36 37 37 C37 38 38 C38 39 39 C39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 40 40 C40 41 41 C41 42 42 C42 43 43 C43 44 44 C44 45 45 C45 ] Last=Yes on 65 [60 61 62 63 64 65 65 C65 ] Previous=Yes on 64 [64 64 C64 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45V_G20_L_P()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] G20=Yes on 20 [2 2 SC2 3 3 SC3 4 4 SC4 5 5 SC5 6 6 SC6 7 7 SC7 8 8 SC8 9 9 SC9 10 10 SC10 11 11 SC11 12 12 SC12 13 13 SC13 14 14 SC14 15 15 SC15 16 16 SC16 17 17 SC17 18 18 SC18 19 19 SC19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 SC20 ] Last=Yes on 45 [40 41 42 43 44 45 45 SC45 ] Previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45V_G20_L_P()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] G20=Yes on 20 [2 2 XC2 3 3 XC3 4 4 XC4 5 5 XC5 6 6 XC6 7 7 XC7 8 8 XC8 9 9 XC9 10 10 XC10 11 11 XC11 12 12 XC12 13 13 XC13 14 14 XC14 15 15 XC15 16 16 XC16 17 17 XC17 18 18 XC18 19 19 XC19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 XC20 ] Last=Yes on 45 [40 41 42 43 44 45 45 XC45 ] Previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Man_45V_G20_L_P()
    var P: TestPage "LAH Man"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 ] G20=Yes on 20 [2 2 3 3 4 4 5 5 6 6 7 7 8 8 9 9 10 10 11 11 12 12 13 13 14 14 15 15 16 16 17 17 18 18 19 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 ] Last=Yes on 45 [40 41 42 43 44 45 45 ] Previous=Yes on 44 [44 44 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_45E_G20_L_P()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] G20=Yes on 20 [19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] Last=Yes on 45 [20 40 41 42 43 44 45 ] Previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Curr_45E_G20_L_P()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] G20=Yes on 20 [2 2 C2 3 3 C3 4 4 C4 5 5 C5 6 6 C6 7 7 C7 8 8 C8 9 9 C9 10 10 C10 11 11 C11 12 12 C12 13 13 C13 14 14 C14 15 15 C15 16 16 C16 17 17 C17 18 18 C18 19 19 C19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 20 20 C20 ] Last=Yes on 45 [40 41 42 43 44 45 C0 45 45 C45 ] Previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Find_45V_G20_L_P()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G20=' + Format(P.GoToKey(20)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] G20=Yes on 20 [19 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 ] Last=Yes on 45 [20 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] Previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45V_G5_L_P()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G5=' + Format(P.GoToKey(5)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] G5=Yes on 5 [] Last=Yes on 45 [5 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] Previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_3View_F_N_N_N()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(3);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] First=Yes on 1 [] Next=Yes on 2 [] Next=Yes on 3 [] Next=No on 3 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5View_N_N_F_L_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] Next=Yes on 2 [] Next=Yes on 3 [] First=Yes on 1 [] Last=Yes on 5 [] Previous=Yes on 4 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5View_L_N_P_F_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] Last=Yes on 5 [] Next=No on 5 [] Previous=Yes on 4 [] First=Yes on 1 [] Previous=No on 1 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5View_G3_F_N_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G3=' + Format(P.GoToKey(3)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] G3=Yes on 3 [] First=Yes on 1 [] Next=Yes on 2 [] Previous=Yes on 1 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5View_G3_L_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' G3=' + Format(P.GoToKey(3)) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] G3=Yes on 3 [] Last=Yes on 5 [] Previous=Yes on 4 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_1View_F_N_L_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(1);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=0 N(-1)=0 ] First=Yes on 1 [] Next=No on 1 [] Last=Yes on 1 [] Previous=No on 1 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5Edit_N_N_F_L_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] Next=Yes on 2 [] Next=Yes on 3 [] First=Yes on 1 [] Last=Yes on 5 [] Previous=Yes on 4 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_25View_N_N_F_L_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(25);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(-1)=0 ] Next=Yes on 2 [] Next=Yes on 3 [] First=Yes on 1 [] Last=Yes on 25 [N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 ] Previous=Yes on 24 []');
        Observer.Verify();
    end;

    [Test] procedure NoRow_5View_S_N_P()
    var P: TestPage "LAB Find No Row"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' FindFirstField(r3)=' + Format(P.FindFirstField(Name, 'r3')) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) N(1)=1 N(1)=1 N(1)=1 N(1)=1 N(1)=0 N(-1)=0 ] FindFirstField(r3)=Yes on 3 [] Next=Yes on 4 [] Previous=Yes on 3 []');
        Observer.Verify();
    end;
}
