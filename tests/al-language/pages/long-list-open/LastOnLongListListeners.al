// singleinstance-shared-on-purpose: the test codeunit of this file opens its pages, which write LAH Log; each test empties the log
//   with Take() after it seeds its rows and reads only what its own calls added.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: the calls of a list page by who hears OnAfterGetCurrRecord: nobody, the page itself, a page extension, a static
//   subscriber or a manual one, bound or not; the log of the open, of the moves, of Last() and of Previous()
// Fixtures used: Probe Observer (codeunit 69160); own table, pages and codeunits LAH
// Probe (al-runtime-rs issue 6924): a number = OnAfterGetRecord on that row, C = the page's OnAfterGetCurrRecord, XC = the page
//   extension's, SC = the static subscriber's, MC = the manual subscriber's.
//   1. A page extension and a static subscriber that hear the current row cost the same reads as the page's own trigger.
//   2. With nobody to hear it, Last() on a list of more rows than the window reads the row the cursor stands on first, unless that
//      is row 1.
// BC versions: 27, 28, 29

table 54600 "LAH Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 54600 "LAH Log"
{
    SingleInstance = true;
    var
        T: Text;
    procedure Add(S: Text) begin T += S + ' '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
}

page 54600 "LAH Plain"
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

page 54601 "LAH Curr"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C' + Format(Rec.Id)); end;
    var Log: Codeunit "LAH Log";
}

page 54602 "LAH Find"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAH Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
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

page 54603 "LAH Ext"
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

page 54604 "LAH Sub"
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

page 54605 "LAH Man"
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

pageextension 54600 "LAH Ext X" extends "LAH Ext"
{
    trigger OnAfterGetCurrRecord() var Log: Codeunit "LAH Log"; begin Log.Add('XC' + Format(Rec.Id)); end;
}

codeunit 54601 "LAH Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LAH Sub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure S(var Rec: Record "LAH Row") var Log: Codeunit "LAH Log"; begin Log.Add('SC' + Format(Rec.Id)); end;
}

codeunit 54602 "LAH Manual"
{
    EventSubscriberInstance = Manual;
    [EventSubscriber(ObjectType::Page, Page::"LAH Man", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure S(var Rec: Record "LAH Row") var Log: Codeunit "LAH Log"; begin Log.Add('MC' + Format(Rec.Id)); end;
}

codeunit 54603 "LAH Listener Tests"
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

    [Test] procedure Ext_1R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(1);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 1 XC1 ] last=Yes on 1 [] previous=No on 1 []');
        Observer.Verify();
    end;

    [Test] procedure Ext_2R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(2);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 1 1 XC1 ] last=Yes on 2 [2 2 XC2 ] previous=Yes on 1 [1 1 XC1 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_5R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 1 1 XC1 ] last=Yes on 5 [5 5 XC5 ] previous=Yes on 4 [4 4 XC4 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_20R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(20);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] last=Yes on 20 [20 20 XC20 ] previous=Yes on 19 [19 19 XC19 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_21R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(21);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] last=Yes on 21 [20 21 21 XC21 ] previous=Yes on 20 [20 20 XC20 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_25R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(25);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] last=Yes on 25 [20 21 22 23 24 25 25 XC25 ] previous=Yes on 24 [24 24 XC24 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_View()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_5R_Edit()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 1 1 XC1 ] last=Yes on 5 [XC0 5 5 XC5 ] previous=Yes on 4 [4 4 XC4 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_Edit()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 XC0 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_1R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(1);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 1 SC1 ] last=Yes on 1 [] previous=No on 1 []');
        Observer.Verify();
    end;

    [Test] procedure Sub_2R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(2);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 1 1 SC1 ] last=Yes on 2 [2 2 SC2 ] previous=Yes on 1 [1 1 SC1 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_5R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 1 1 SC1 ] last=Yes on 5 [5 5 SC5 ] previous=Yes on 4 [4 4 SC4 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_20R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(20);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] last=Yes on 20 [20 20 SC20 ] previous=Yes on 19 [19 19 SC19 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_21R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(21);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] last=Yes on 21 [20 21 21 SC21 ] previous=Yes on 20 [20 20 SC20 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_25R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(25);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] last=Yes on 25 [20 21 22 23 24 25 25 SC25 ] previous=Yes on 24 [24 24 SC24 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_View()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_5R_Edit()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(5);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 1 1 SC1 ] last=Yes on 5 [SC0 5 5 SC5 ] previous=Yes on 4 [4 4 SC4 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_Edit()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 SC0 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_N()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] last=Yes on 45 [2 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_NN()
    var P: TestPage "LAH Plain"; S: Text;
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
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Next=Yes [] last=Yes on 45 [3 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_NP()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Previous=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_NNP()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Next=Yes [] Previous=Yes [] last=Yes on 45 [2 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_F()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] First=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_G5()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(5)=' + Format(P.GoToKey(5)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] GoToKey(5)=Yes [] last=Yes on 45 [5 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_G1()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(1)=' + Format(P.GoToKey(1)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] GoToKey(1)=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_N()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] Next=Yes [2 2 C2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_NN()
    var P: TestPage "LAH Curr"; S: Text;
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
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] Next=Yes [2 2 C2 ] Next=Yes [3 3 C3 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_NP()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] Next=Yes [2 2 C2 ] Previous=Yes [1 1 C1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_NNP()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] Next=Yes [2 2 C2 ] Next=Yes [3 3 C3 ] Previous=Yes [2 2 C2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_F()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] First=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_G5()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(5)=' + Format(P.GoToKey(5)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] GoToKey(5)=Yes [2 2 C2 3 3 C3 4 4 C4 5 5 C5 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Curr_45R_G1()
    var P: TestPage "LAH Curr"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(1)=' + Format(P.GoToKey(1)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 C1 ] GoToKey(1)=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 C45 ] previous=Yes on 44 [44 44 C44 ]');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_N()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] Next=Yes [] last=Yes on 45 [2 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_NN()
    var P: TestPage "LAH Find"; S: Text;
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
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] Next=Yes [] Next=Yes [] last=Yes on 45 [3 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_NP()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] Next=Yes [] Previous=Yes [] last=Yes on 45 [20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_NNP()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] Next=Yes [] Next=Yes [] Previous=Yes [] last=Yes on 45 [2 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_F()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] First=Yes [] last=Yes on 45 [20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_G5()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(5)=' + Format(P.GoToKey(5)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] GoToKey(5)=Yes [] last=Yes on 45 [5 20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Find_45R_G1()
    var P: TestPage "LAH Find"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(1)=' + Format(P.GoToKey(1)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[F(=><) 1 N(1)=1 2 N(1)=1 3 N(1)=1 4 N(1)=1 5 N(1)=1 6 N(1)=1 7 N(1)=1 8 N(1)=1 9 N(1)=1 10 N(1)=1 11 N(1)=1 12 N(1)=1 13 N(1)=1 14 N(1)=1 15 N(1)=1 16 N(1)=1 17 N(1)=1 18 N(1)=1 19 N(1)=1 20 1 N(-1)=0 ] GoToKey(1)=Yes [] last=Yes on 45 [20 N(1)=1 21 N(1)=1 22 N(1)=1 23 N(1)=1 24 N(1)=1 25 N(1)=1 26 N(1)=1 27 N(1)=1 28 N(1)=1 29 N(1)=1 30 N(1)=1 31 N(1)=1 32 N(1)=1 33 N(1)=1 34 N(1)=1 35 N(1)=1 36 N(1)=1 37 N(1)=1 38 N(1)=1 39 N(1)=1 40 N(1)=1 41 N(1)=1 42 N(1)=1 43 N(1)=1 44 N(1)=1 45 N(1)=0 ] previous=Yes on 44 []');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_N()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] Next=Yes [2 2 XC2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_NN()
    var P: TestPage "LAH Ext"; S: Text;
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
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] Next=Yes [2 2 XC2 ] Next=Yes [3 3 XC3 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_NP()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] Next=Yes [2 2 XC2 ] Previous=Yes [1 1 XC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_NNP()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] Next=Yes [2 2 XC2 ] Next=Yes [3 3 XC3 ] Previous=Yes [2 2 XC2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_F()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] First=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_G5()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(5)=' + Format(P.GoToKey(5)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] GoToKey(5)=Yes [2 2 XC2 3 3 XC3 4 4 XC4 5 5 XC5 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Ext_45R_G1()
    var P: TestPage "LAH Ext"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(1)=' + Format(P.GoToKey(1)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC1 ] GoToKey(1)=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC45 ] previous=Yes on 44 [44 44 XC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_N()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] Next=Yes [2 2 SC2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_NN()
    var P: TestPage "LAH Sub"; S: Text;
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
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] Next=Yes [2 2 SC2 ] Next=Yes [3 3 SC3 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_NP()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] Next=Yes [2 2 SC2 ] Previous=Yes [1 1 SC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_NNP()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Previous=' + Format(P.Previous()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] Next=Yes [2 2 SC2 ] Next=Yes [3 3 SC3 ] Previous=Yes [2 2 SC2 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_F()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' First=' + Format(P.First()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] First=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_G5()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(5)=' + Format(P.GoToKey(5)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] GoToKey(5)=Yes [2 2 SC2 3 3 SC3 4 4 SC4 5 5 SC5 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Sub_45R_G1()
    var P: TestPage "LAH Sub"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' GoToKey(1)=' + Format(P.GoToKey(1)) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC1 ] GoToKey(1)=Yes [] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC45 ] previous=Yes on 44 [44 44 SC44 ]');
        Observer.Verify();
    end;

    [Test] procedure Plain_20R_NN()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(20);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Next=Yes [] last=Yes on 20 [] previous=Yes on 19 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_25R_NN()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(25);
        P.OpenView();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Next=Yes [] last=Yes on 25 [3 20 21 22 23 24 25 ] previous=Yes on 24 []');
        Observer.Verify();
    end;

    [Test] procedure Plain_45R_Edit_NN()
    var P: TestPage "LAH Plain"; S: Text;
    begin
        Observer.Discard();
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' Next=' + Format(P.Next()) + ' [' + Log.Take() + ']';
        S += ' last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' previous=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] Next=Yes [] Next=Yes [] last=Yes on 45 [3 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] previous=Yes on 44 []');
        Observer.Verify();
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
        Seed(45);
        BindSubscription(M);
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
}
