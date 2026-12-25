// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects of XRecPartKeyLinkObjects.al; Base Application tables Comment Line (rows with Table Name = Nonstock Item only)
//   and Country/Region (rows XPJ and XPK).
// Probe (al-runner issue 6924): what xRec holds in the insert and modify triggers of a table extension when a list part writes the row, and the page fills the
//   link field on the new row. The "A list part as the caller" cells of XRecMsTablesTests.al (corpus pull request 2745) have a link field that stays blank on the new row.
// Area (one test per cell):
//   link: "No.", in the primary key of Comment Line (Key); Code, not in the primary key, with PopulateAllFields = true (All);
//   part: no triggers; DelayedInsert; AutoSplitKey; AutoSplitKey with DelayedInsert; CurrPage.Update(true) and CurrPage.SaveRecord() in the OnValidate of a
//   control; page variables with CurrPage.Update(true) and an OnInsertRecord that sets the line number (the shape of a partner's quick entry part on Sales Line);
//   rows in the part: 0; 2, with New() called on the last one, or on the first one (key link only); 0 after the host showed another country with one row (key link only);
//   typed: one control, two controls, or one control in two new rows after each other; the host opened by the test (OpenEdit, GoToKey) or by
//   Page.RunModal (key link only).
//   The parts Update and Save have the cells that type Comment only: without it they are the part Delayed.
// Observed: the log lines (l1, l2, ...) with a line #new, #line, #comment, #date, #close after each step. IB, I, IA, MB, M, MA are the triggers OnBeforeInsert, OnInsert,
//   OnAfterInsert, OnBeforeModify, OnModify, OnAfterModify; NR and IR are OnNewRecord and OnInsertRecord of the page; r= is Rec, x= is xRec
//   (No.|Line No.|Code|Comment, and |Date when it is filled), p= is xRec in a table extension procedure when it differs. stored: the rows in the table.
// Not measured: a part without SubPageLink, a list, worksheet or document host, a temporary part, Rec.Insert called by code of the part, Rename and Delete from a part.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
// BC versions: 27, 28, 29

codeunit 82778 "TBL XPK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        XpkLog: Codeunit "TBL XPK Log";

    local procedure Initialize(TwoRows: Boolean; OtherHostRow: Boolean; LinkInKey: Boolean)
    var
        Com: Record "Comment Line";
    begin
        Com.SetRange("Table Name", Com."Table Name"::"Nonstock Item");
        Com.DeleteAll(false);
        SeedCountry('XPJ');
        SeedCountry('XPK');
        if TwoRows then begin
            Seed('XPK', 10000, 'ONE', LinkInKey);
            Seed('XPK', 20000, 'TWO', LinkInKey);
        end;
        if OtherHostRow then
            Seed('XPJ', 10000, 'OTHER', LinkInKey);
        XpkLog.Reset();
    end;

    local procedure SeedCountry(CodeValue: Code[10])
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CodeValue) then
            exit;
        Country.Init();
        Country.Code := CodeValue;
        Country.Insert(false);
    end;

    local procedure Seed(CountryCode: Code[10]; LineNo: Integer; CommentText: Text[80]; LinkInKey: Boolean)
    var
        Com: Record "Comment Line";
    begin
        Com.Init();
        Com."Table Name" := Com."Table Name"::"Nonstock Item";
        if LinkInKey then
            Com."No." := CountryCode
        else
            Com.Code := CountryCode;
        Com."Line No." := LineNo;
        Com.Comment := CommentText;
        Com.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Com: Record "Comment Line";
        Stored: Text;
        i: Integer;
    begin
        XpkLog.Step('close');
        for i := 1 to XpkLog.Count() do
            Observer.Observe('l' + Format(i), XpkLog.Line(i));
        Com.SetRange("Table Name", Com."Table Name"::"Nonstock Item");
        if Com.FindSet() then
            repeat
                Stored += XpkLog.Row(Com) + ' ';
            until Com.Next() = 0;
        Observer.Observe('stored', Stored.TrimEnd());
    end;

    local procedure StepsKeyPlain(var Host: TestPage "TBL XPK Key Plain Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunKeyPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Plain Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeyPlain(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeyPlain(var Host: TestPage "TBL XPK Key Plain Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeyPlain(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeyPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Plain Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeyDelayed(var Host: TestPage "TBL XPK Key Delayed Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunKeyDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Delayed Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeyDelayed(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeyDelayed(var Host: TestPage "TBL XPK Key Delayed Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeyDelayed(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeyDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Delayed Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeySplit(var Host: TestPage "TBL XPK Key Split Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunKeySplit(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Split Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeySplit(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeySplit(var Host: TestPage "TBL XPK Key Split Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeySplit(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeySplit(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Split Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeySplitDelayed(var Host: TestPage "TBL XPK Key SplitDelayed Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunKeySplitDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key SplitDelayed Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeySplitDelayed(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeySplitDelayed(var Host: TestPage "TBL XPK Key SplitDelayed Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeySplitDelayed(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeySplitDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key SplitDelayed Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeyUpdate(var Host: TestPage "TBL XPK Key Update Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunKeyUpdate(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Update Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeyUpdate(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeyUpdate(var Host: TestPage "TBL XPK Key Update Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeyUpdate(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeyUpdate(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Update Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeySave(var Host: TestPage "TBL XPK Key Save Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunKeySave(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Save Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeySave(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeySave(var Host: TestPage "TBL XPK Key Save Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeySave(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeySave(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Save Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsKeyVar(var Host: TestPage "TBL XPK Key Var Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunKeyVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK Key Var Host";
    begin
        Initialize(TwoRows, OtherHostRow, true);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsKeyVar(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [ModalPageHandler]
    procedure HandleKeyVar(var Host: TestPage "TBL XPK Key Var Host")
    var
        Com: Record "Comment Line";
    begin
        StepsKeyVar(Host, Com.Get(Com."Table Name"::"Nonstock Item", 'XPK', 10000), false, true, false);
    end;

    local procedure RunModalKeyVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        Initialize(TwoRows, false, true);
        Country.Get('XPK');
        Page.RunModal(Page::"TBL XPK Key Var Host", Country);
        ObserveAll(Observer);
    end;

    local procedure StepsAllPlain(var Host: TestPage "TBL XPK All Plain Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunAllPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Plain Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllPlain(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllDelayed(var Host: TestPage "TBL XPK All Delayed Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunAllDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Delayed Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllDelayed(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllSplit(var Host: TestPage "TBL XPK All Split Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunAllSplit(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Split Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllSplit(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllSplitDelayed(var Host: TestPage "TBL XPK All SplitDelayed Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunAllSplitDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All SplitDelayed Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllSplitDelayed(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllUpdate(var Host: TestPage "TBL XPK All Update Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunAllUpdate(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Update Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllUpdate(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllSave(var Host: TestPage "TBL XPK All Save Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.LineF.SetValue(50000);
        XpkLog.Step('line');
        if SecondControl then begin
            Host.Lines.CommentF.SetValue('PAGE');
            XpkLog.Step('comment');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.LineF.SetValue(60000);
            XpkLog.Step('line');
        end;
    end;

    local procedure RunAllSave(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Save Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllSave(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    local procedure StepsAllVar(var Host: TestPage "TBL XPK All Var Host"; TwoRows: Boolean; AtLast: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        XpkLog.Reset();
        Host.Lines.New();
        XpkLog.Step('new');
        Host.Lines.CommentF.SetValue('PAGE');
        XpkLog.Step('comment');
        if SecondControl then begin
            Host.Lines.DateF.SetValue(20270102D);
            XpkLog.Step('date');
        end;
        if SecondRow then begin
            Host.Lines.New();
            XpkLog.Step('new');
            Host.Lines.CommentF.SetValue('NEXT');
            XpkLog.Step('comment');
        end;
    end;

    local procedure RunAllVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; OtherHostRow: Boolean; SecondControl: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "TBL XPK All Var Host";
    begin
        Initialize(TwoRows, OtherHostRow, false);
        Host.OpenEdit();
        if OtherHostRow then begin
            Host.GoToKey('XPJ');
            Host.Lines.CommentF.AssertEquals('OTHER');
        end;
        Host.GoToKey('XPK');
        StepsAllVar(Host, TwoRows, AtLast, SecondControl, SecondRow);
        Host.Close();
        ObserveAll(Observer);
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_0Rows_LineOnly()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; no row in the part; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_0Rows_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_First_LineOnly()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; New() on the first of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, true, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_First_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_Last_LineOnly()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; New() on the last of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_Last_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_0Rows_TwoNewRows()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; no row in the part; the line number typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Plain_OtherHostRow_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; no row in the part, after the host showed another country with one row; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyPlain(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyPlain')]
    procedure PartXRec_KeyLink_Plain_0Rows_LineAndComment_RunModal()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; no row in the part; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyPlain(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyPlain')]
    procedure PartXRec_KeyLink_Plain_First_LineAndComment_RunModal()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyPlain(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_0Rows_LineOnly()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; no row in the part; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_First_LineOnly()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, true, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_First_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_Last_LineOnly()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; New() on the last of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_0Rows_TwoNewRows()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; no row in the part; the line number typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Delayed_OtherHostRow_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; no row in the part, after the host showed another country with one row; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyDelayed(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyDelayed')]
    procedure PartXRec_KeyLink_Delayed_0Rows_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; no row in the part; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyDelayed(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyDelayed')]
    procedure PartXRec_KeyLink_Delayed_First_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyDelayed(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_0Rows_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_0Rows_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_First_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; New() on the first of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, true, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_First_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_Last_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_Last_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_0Rows_TwoNewRows()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Split_OtherHostRow_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; no row in the part, after the host showed another country with one row; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplit(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySplit')]
    procedure PartXRec_KeyLink_Split_0Rows_CommentAndDate_RunModal()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; no row in the part; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySplit(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySplit')]
    procedure PartXRec_KeyLink_Split_First_CommentAndDate_RunModal()
    // CLAIM: a part with AutoSplitKey = true; the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySplit(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_0Rows_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_0Rows_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_First_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, true, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_First_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_Last_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_Last_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_0Rows_TwoNewRows()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_SplitDelayed_OtherHostRow_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; no row in the part, after the host showed another country with one row; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySplitDelayed(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySplitDelayed')]
    procedure PartXRec_KeyLink_SplitDelayed_0Rows_CommentAndDate_RunModal()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; no row in the part; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySplitDelayed(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySplitDelayed')]
    procedure PartXRec_KeyLink_SplitDelayed_First_CommentAndDate_RunModal()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySplitDelayed(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Update_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyUpdate(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Update_First_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyUpdate(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Update_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyUpdate(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Update_OtherHostRow_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; no row in the part, after the host showed another country with one row; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyUpdate(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyUpdate')]
    procedure PartXRec_KeyLink_Update_0Rows_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; no row in the part; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyUpdate(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyUpdate')]
    procedure PartXRec_KeyLink_Update_First_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyUpdate(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Save_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySave(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Save_First_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySave(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Save_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySave(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Save_OtherHostRow_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; no row in the part, after the host showed another country with one row; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeySave(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySave')]
    procedure PartXRec_KeyLink_Save_0Rows_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; no row in the part; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySave(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeySave')]
    procedure PartXRec_KeyLink_Save_First_LineAndComment_RunModal()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is in the primary key; New() on the first of 2 rows; the line number and Comment typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeySave(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_0Rows_CommentOnly()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_0Rows_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_First_CommentOnly()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; New() on the first of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, true, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_First_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, true, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_Last_CommentOnly()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_Last_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_0Rows_TwoNewRows()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_KeyLink_Var_OtherHostRow_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; no row in the part, after the host showed another country with one row; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunKeyVar(Observer, false, false, true, true, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyVar')]
    procedure PartXRec_KeyLink_Var_0Rows_CommentAndDate_RunModal()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; no row in the part; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyVar(Observer, false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleKeyVar')]
    procedure PartXRec_KeyLink_Var_First_CommentAndDate_RunModal()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is in the primary key; New() on the first of 2 rows; Comment and Date typed; opened by Page.RunModal: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalKeyVar(Observer, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Plain_0Rows_LineOnly()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllPlain(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Plain_0Rows_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllPlain(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Plain_Last_LineOnly()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllPlain(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Plain_Last_LineAndComment()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllPlain(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Plain_0Rows_TwoNewRows()
    // CLAIM: a part without triggers (no DelayedInsert); the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllPlain(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Delayed_0Rows_LineOnly()
    // CLAIM: a part with DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllDelayed(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Delayed_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllDelayed(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Delayed_Last_LineOnly()
    // CLAIM: a part with DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllDelayed(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Delayed_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllDelayed(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Delayed_0Rows_TwoNewRows()
    // CLAIM: a part with DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllDelayed(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Split_0Rows_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplit(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Split_0Rows_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplit(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Split_Last_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplit(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Split_Last_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplit(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Split_0Rows_TwoNewRows()
    // CLAIM: a part with AutoSplitKey = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplit(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_SplitDelayed_0Rows_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplitDelayed(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_SplitDelayed_0Rows_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplitDelayed(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_SplitDelayed_Last_CommentOnly()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplitDelayed(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_SplitDelayed_Last_CommentAndDate()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplitDelayed(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_SplitDelayed_0Rows_TwoNewRows()
    // CLAIM: a part with AutoSplitKey = true and DelayedInsert = true; the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSplitDelayed(Observer, false, false, false, false, true);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Update_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllUpdate(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Update_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.Update(true) in OnValidate; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllUpdate(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Save_0Rows_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is not in the primary key, PopulateAllFields = true; no row in the part; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSave(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Save_Last_LineAndComment()
    // CLAIM: a part with DelayedInsert = true whose Comment control calls CurrPage.SaveRecord() in OnValidate; the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; the line number and Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllSave(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Var_0Rows_CommentOnly()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllVar(Observer, false, false, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Var_0Rows_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllVar(Observer, false, false, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Var_Last_CommentOnly()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllVar(Observer, true, true, false, false, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Var_Last_CommentAndDate()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is not in the primary key, PopulateAllFields = true; New() on the last of 2 rows; Comment and Date typed: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllVar(Observer, true, true, false, true, false);
        Observer.Finish();
    end;

    [Test]
    procedure PartXRec_AllLink_Var_0Rows_TwoNewRows()
    // CLAIM: a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the line number and calls CurrPage.Update(false); the link field is not in the primary key, PopulateAllFields = true; no row in the part; Comment typed in two new rows after each other: the insert and modify triggers log Rec and xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAllVar(Observer, false, false, false, false, true);
        Observer.Finish();
    end;
}
