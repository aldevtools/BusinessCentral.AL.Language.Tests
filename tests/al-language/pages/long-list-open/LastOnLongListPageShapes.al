// singleinstance-shared-on-purpose: the four LAR P4 Tests codeunits of this file open its pages, which write LAR Log; each of their
//   tests empties the log with Take() after it seeds its rows and reads only what its own calls added.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: the calls of TestPage.Last() on long lists of further page shapes (function column, filtered view, list part,
//   page extension, action, caption, subscribers, lookup, modal and CurrPage.Run pages, pages opened for editing)
// Fixtures used: Probe Observer (codeunit 69160); own tables, pages and codeunits LAR
// Probe (al-runtime-rs issue 6924): the observation is the row Last() ends on and the log of every trigger call, as one text.
// BC versions: 27, 28, 29

table 54500 "LAR Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Indent; Integer) { }
        field(4; "Code"; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } key(K2; Name) { } }
}

codeunit 54503 "LAR Log"
{
    SingleInstance = true;
    var
        T: Text;
        TreeRows: Integer;
    procedure Add(S: Text) begin T += S + ' '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
    procedure SetTreeRows(N: Integer) begin TreeRows := N; end;
    procedure GetTreeRows(): Integer begin exit(TreeRows); end;
}

page 54500 "LAR List"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54501 "LAR List Ext"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

pageextension 54500 "LAR List Ext X" extends "LAR List Ext"
{
    trigger OnAfterGetCurrRecord() var Log: Codeunit "LAR Log"; begin Log.Add('XC'); end;
}

page 54502 "LAR List Sub"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

codeunit 54504 "LAR Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"LAR List Sub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurr(var Rec: Record "LAR Row")
    var Log: Codeunit "LAR Log";
    begin
        Log.Add('SC');
    end;
}

codeunit 54505 "LAR Sub3"
{
    [EventSubscriber(ObjectType::Page, Page::"LAR List Sub3", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure S(var Rec: Record "LAR Row") var Log: Codeunit "LAR Log"; begin Log.Add('SC'); end;
}

codeunit 54517 "LAR Man"
{
    EventSubscriberInstance = Manual;
    [EventSubscriber(ObjectType::Page, Page::"LAR List Man", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure S(var Rec: Record "LAR Row") var Log: Codeunit "LAR Log"; begin Log.Add('MR'); end;
}

page 54503 "LAR List Sub3"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54504 "LAR List Man"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54506 "LAR List Part"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } }
    area(FactBoxes) { part(Fact; "LAR Fact") { SubPageLink = Id = field(Id); } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54507 "LAR List Fn"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
        field(Calc; CalcText()) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    local procedure CalcText(): Text begin Log.Add('F'); exit('c'); end;
    var Log: Codeunit "LAR Log";
}

page 54508 "LAR List Flt"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    SourceTableView = where(Id = filter(>= 10));
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54509 "LAR List Act"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    actions { area(Processing) { action(Ping) { trigger OnAction() begin end; } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54510 "LAR List Delayed"
{
    PageType = List; ApplicationArea = All;
    SourceTable = "LAR Row";
    DelayedInsert = true;
    layout { area(Content) { repeater(Rows) {
        field(Id; Rec.Id) { }
        field(Name; Rec.Name) { }
    } } }
    trigger OnAfterGetRecord() begin Log.Add(Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

page 54511 "LAR Fact"
{
    PageType = CardPart; ApplicationArea = All;
    SourceTable = "LAR Row";
    layout { area(Content) { field(Name; Rec.Name) { } } }
    trigger OnAfterGetRecord() begin Log.Add('PR' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('PC' + Format(Rec.Id)); end;
    var Log: Codeunit "LAR Log";
}

codeunit 54518 "LAR P4 Tests A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAR Log"; Out: Text; PickMode: Integer; WsMode: Integer;

    local procedure Seed(N: Integer)
    var R: Record "LAR Row"; i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to N do begin R.Init(); R.Id := i; R.Name := 'r' + Format(i); R.Insert(); end;
        Log.Take();
    end;

    local procedure LastOn(N: Integer; Edit: Boolean)
    var P: TestPage "LAR List"; S: Text;
    begin
        Seed(N);
        if Edit then P.OpenEdit() else P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' prev=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' first=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        P.Close();
        Observer.Observe('cell', S);
    end;

    [Test] procedure Edit20_T() 
    begin
        Observer.Discard();
        LastOn(20, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 20 [] prev=Yes on 19 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Edit21_T() 
    begin
        Observer.Discard();
        LastOn(21, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 21 [20 21 ] prev=Yes on 20 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Edit25_T() 
    begin
        Observer.Discard();
        LastOn(25, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 25 [20 21 22 23 24 25 ] prev=Yes on 24 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Edit39_T() 
    begin
        Observer.Discard();
        LastOn(39, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 39 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 ] prev=Yes on 38 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Edit40_T() 
    begin
        Observer.Discard();
        LastOn(40, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 40 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] prev=Yes on 39 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Edit41_T() 
    begin
        Observer.Discard();
        LastOn(41, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 41 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 ] prev=Yes on 40 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure View40_T() 
    begin
        Observer.Discard();
        LastOn(40, false);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 40 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ] prev=Yes on 39 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure View45NextThenLast_T()
    var P: TestPage "LAR List"; S: Text;
    begin
        Observer.Discard();
       
        Seed(45);
        P.OpenView();
        P.Next(); P.Next();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [3 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    [Test] procedure Edit45LastNew_T()
    var P: TestPage "LAR List"; S: Text;
    begin
        Observer.Discard();
       
        Seed(45);
        P.OpenEdit();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        P.New();
        S += ' new on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] next=Yes on 0 [] new on 0 []');
        Observer.Verify();
    end;

    [Test] procedure ExtPage45View_T()
    var P: TestPage "LAR List Ext"; S: Text;
    begin
        Observer.Discard();
       
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 XC ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 XC ]');
        Observer.Verify();
    end;
}

codeunit 54520 "LAR P4 Tests B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAR Log"; Out: Text; PickMode: Integer; WsMode: Integer;

    local procedure Seed(N: Integer)
    var R: Record "LAR Row"; i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to N do begin R.Init(); R.Id := i; R.Name := 'r' + Format(i); R.Insert(); end;
        Log.Take();
    end;

    [Test] procedure SubPage45View_T()
    var P: TestPage "LAR List Sub"; S: Text;
    begin
        Observer.Discard();
       
        Seed(45);
        P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC ]');
        Observer.Verify();
    end;

    [Test] procedure View101_T()
    var P: TestPage "LAR List"; S: Text;
    begin
        Observer.Discard();
       
        Seed(101);
        P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 101 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 ]');
        Observer.Verify();
    end;

    [Test] procedure Edit60_T()
    var P: TestPage "LAR List"; S: Text;
    begin
        Observer.Discard();
       
        Seed(60);
        P.OpenEdit();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        Observer.Observe('cell', S);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 60 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 ]');
        Observer.Verify();
    end;
}

codeunit 54521 "LAR P4 Tests C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAR Log"; Out: Text; PickMode: Integer; WsMode: Integer;

    local procedure Seed(N: Integer)
    var R: Record "LAR Row"; i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to N do begin R.Init(); R.Id := i; R.Name := 'r' + Format(i); R.Insert(); end;
        Log.Take();
    end;

    local procedure LastOn(N: Integer; Edit: Boolean)
    var P: TestPage "LAR List"; S: Text;
    begin
        Seed(N);
        if Edit then P.OpenEdit() else P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' prev=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' first=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        P.Close();
        Observer.Observe('cell', S);
    end;

    [Test] procedure NSub45_T()
    var P: TestPage "LAR List Sub3";
    begin
        Observer.Discard();
       
        Seed(45); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 1 SC ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 45 SC ]');
        Observer.Verify();
    end;

    [Test] procedure NMan45_T()
    var P: TestPage "LAR List Man"; M: Codeunit "LAR Man";
    begin
        Observer.Discard();
       
        Seed(45); BindSubscription(M); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 MR 2 MR 3 MR 4 MR 5 MR 6 MR 7 MR 8 MR 9 MR 10 MR 11 MR 12 MR 13 MR 14 MR 15 MR 16 MR 17 MR 18 MR 19 MR 20 MR 1 MR ] last=Yes on 45 [20 MR 21 MR 22 MR 23 MR 24 MR 25 MR 26 MR 27 MR 28 MR 29 MR 30 MR 31 MR 32 MR 33 MR 34 MR 35 MR 36 MR 37 MR 38 MR 39 MR 40 MR 41 MR 42 MR 43 MR 44 MR 45 MR ]');
        Observer.Verify();
    end;

    [Test] procedure NPart45_T()
    var P: TestPage "LAR List Part";
    begin
        Observer.Discard();
       
        Seed(45); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 PR1 PC1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 PR45 PC45 ]');
        Observer.Verify();
    end;

    [Test] procedure NFn45_T()
    var P: TestPage "LAR List Fn";
    begin
        Observer.Discard();
       
        Seed(45); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 F 2 F 3 F 4 F 5 F 6 F 7 F 8 F 9 F 10 F 11 F 12 F 13 F 14 F 15 F 16 F 17 F 18 F 19 F 20 F 1 ] last=Yes on 45 [20 21 F 22 F 23 F 24 F 25 F 26 F 27 F 28 F 29 F 30 F 31 F 32 F 33 F 34 F 35 F 36 F 37 F 38 F 39 F 40 F 41 F 42 F 43 F 44 F 45 F ]');
        Observer.Verify();
    end;

    [Test] procedure NFlt55_T()
    var P: TestPage "LAR List Flt";
    begin
        Observer.Discard();
       
        Seed(55); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 10 ] last=Yes on 55 [29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 ]');
        Observer.Verify();
    end;

    [Test] procedure NView101_T() 
    begin
        Observer.Discard();
        LastOn(101, false);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 101 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 ] prev=Yes on 100 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] [HandlerFunctions('ListRunHandler')] procedure NPageRun45_T()
    begin
        Observer.Discard();
       
        Seed(45); Out := '';
        Page.Run(Page::"LAR List");
        Observer.Observe('cell', Out);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    [PageHandler] procedure ListRunHandler(var P: TestPage "LAR List")
    begin
        Out := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
    end;

    [Test] procedure NFn25_T()
    var P: TestPage "LAR List Fn";
    begin
        Observer.Discard();
       
        Seed(25); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 F 2 F 3 F 4 F 5 F 6 F 7 F 8 F 9 F 10 F 11 F 12 F 13 F 14 F 15 F 16 F 17 F 18 F 19 F 20 F 1 ] last=Yes on 25 [20 21 F 22 F 23 F 24 F 25 F ]');
        Observer.Verify();
    end;
}

codeunit 54524 "LAR P4 Tests D"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAR Log"; Out: Text; PickMode: Integer; WsMode: Integer;

    local procedure Seed(N: Integer)
    var R: Record "LAR Row"; i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to N do begin R.Init(); R.Id := i; R.Name := 'r' + Format(i); R.Insert(); end;
        Log.Take();
    end;

    local procedure LastOn(N: Integer; Edit: Boolean)
    var P: TestPage "LAR List"; S: Text;
    begin
        Seed(N);
        if Edit then P.OpenEdit() else P.OpenView();
        S := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' prev=' + Format(P.Previous()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' first=' + Format(P.First()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        S += ' next=' + Format(P.Next()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        P.Close();
        Observer.Observe('cell', S);
    end;

    [Test] procedure Edit99_T() 
    begin
        Observer.Discard();
        LastOn(99, true);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 99 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 ] prev=Yes on 98 [] first=Yes on 1 [] next=Yes on 2 []');
        Observer.Verify();
    end;

    [Test] procedure Act45View_T()
    var P: TestPage "LAR List Act";
    begin
        Observer.Discard();
       
        Seed(45); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    [Test] procedure Cap45View_T()
    var P: TestPage "LAR List Delayed";
    begin
        Observer.Discard();
       
        Seed(45); P.OpenView();
        Observer.Observe('cell', 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']');
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ]');
        Observer.Verify();
    end;

    local procedure Lookup(N: Integer; How: Integer)
    var L: Page "LAR List"; R: Record "LAR Row"; A: Action;
    begin
        Seed(N); Out := '';
        case How of
            0: begin L.Editable(false); L.LookupMode(true); A := L.RunModal(); L.GetRecord(R); end;
            1: A := Page.RunModal(Page::"LAR List", R);
            2: begin L.LookupMode(true); A := L.RunModal(); L.GetRecord(R); end;
        end;
        Observer.Observe('cell', Out + ' ' + Format(A) + ' rec ' + Format(R.Id));
    end;

    [Test] [HandlerFunctions('LookupHandler')] procedure LookupVar101_T() 
    begin
        Observer.Discard();
        Lookup(101, 0);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 101 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 ] LookupOK rec 101');
        Observer.Verify();
    end;

    [Test] [HandlerFunctions('LookupHandler')] procedure LookupVarEditable45_T() 
    begin
        Observer.Discard();
        Lookup(45, 2);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] LookupOK rec 45');
        Observer.Verify();
    end;

    [Test] [HandlerFunctions('LookupHandler')] procedure StaticModal45_T() 
    begin
        Observer.Discard();
        Lookup(45, 1);
        Observer.Expect('cell', 'open[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ] last=Yes on 45 [20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 ] LookupOK rec 45');
        Observer.Verify();
    end;

    [ModalPageHandler] procedure LookupHandler(var P: TestPage "LAR List")
    begin
        Out := 'open[' + Log.Take() + '] last=' + Format(P.Last()) + ' on ' + P.Id.Value + ' [' + Log.Take() + ']';
        P.OK().Invoke();
    end;
}
