// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer"
// local object: the pages under test (their view and triggers are what the cells measure), the tables they show and the log
//   codeunit of this test codeunit. They are in RunPageModeCreateOpenNewObjects.al.
// Probe (al-runner 12791): TestPage.OpenNew on a Document page with a SourceTableView and a lines part, and one action with
//   RunPageMode = Create on a host without a source table (N5). D1: the view filters a key field. D2: the view filters a field
//   outside the key, OnNewRecord sets a key field.
// Log format: new, cur, ins, mod = OnNewRecord, OnAfterGetCurrRecord, OnInsertRecord, OnModifyRecord; [..] the record, gN{..}
//   the filters of filter group N.
// BC versions: 27-29

codeunit 91277 "LT CON Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CON Log";
        Observer: Codeunit "Probe Observer";
        D1: TestPage "LT CON D1";
        D2: TestPage "LT CON D2";
        Host: TestPage "LT CON Host";

    [Test]
    procedure OpenNew_N1_OpenClose()
    begin
        Clear(Observer);
        Seed(false);
        D1.OpenNew();
        Log.Add('OPENED');
        D1.Close();
        Observer.Observe('N1_OpenClose', Compact(Finish()));
        Observer.Expect('N1_OpenClose', Log_N1());
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_N2_SetSell()
    begin
        Clear(Observer);
        Seed(false);
        D1.OpenNew();
        Log.Add('OPENED');
        D1.Sell.SetValue('S1');
        Log.Add('SET');
        D1.Close();
        Observer.Observe('N2_SetSell', Compact(Finish()));
        Observer.Expect('N2_SetSell', Log_N2());
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_N3_BlankKeyLines()
    begin
        Clear(Observer);
        Seed(true);
        D1.OpenNew();
        Log.Add('OPENED');
        Log.Add(StrSubstNo('first %1 txt=%2', D1.Lines.First(), D1.Lines.Txt.Value()));
        D1.Close();
        Observer.Observe('N3_BlankKeyLines', Compact(Finish()));
        Observer.Expect('N3_BlankKeyLines', Log_N3());
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_N4_ViewOutsideKeyAndOnNewRecord()
    begin
        Clear(Observer);
        Seed(false);
        D2.OpenNew();
        Log.Add('OPENED');
        D2.Close();
        Observer.Observe('N4_ViewOutsideKeyAndOnNewRecord', Compact(Finish()));
        Observer.Expect('N4_ViewOutsideKeyAndOnNewRecord', Log_N4());
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_N5_CreateActionWithoutSource()
    begin
        Clear(Observer);
        Seed(false);
        Host.OpenEdit();
        D1.Trap();
        Host.New.Invoke();
        Log.Add('OPENED');
        D1.Close();
        Host.Close();
        Observer.Observe('N5_CreateActionWithoutSource', Compact(Finish()));
        Observer.Expect('N5_CreateActionWithoutSource', Log_N1());
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_N6_ViewOutsideKeySetSell()
    begin
        Clear(Observer);
        Seed(false);
        D2.OpenNew();
        Log.Add('OPENED');
        asserterror D2.Sell.SetValue('S1');
        Observer.Observe('N6_ViewOutsideKeySetSell', GetLastErrorText());
        Observer.Expect('N6_ViewOutsideKeySetSell', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    local procedure Compact(Log: Text): Text
    begin
        Log := Log.Replace('OnAfterGetCurrRecord', 'cur');
        Log := Log.Replace('OnNewRecord', 'new');
        Log := Log.Replace('OnInsertRecord', 'ins');
        Log := Log.Replace('OnModifyRecord', 'mod');
        exit(Log);
    end;

    local procedure Log_N1(): Text
    begin
        exit('OnOpenPage [Quote,,,] g2{Doc Type: Order} | lines:OnOpenPage [Quote,,0,,] | new [Order,,,] g2{Doc Type: Order} | cur [Order,,,] g2{Doc Type: Order} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | OPENED | ');
    end;

    local procedure Log_N2(): Text
    begin
        exit('OnOpenPage [Quote,,,] g2{Doc Type: Order} | lines:OnOpenPage [Quote,,0,,] | new [Order,,,] g2{Doc Type: Order} | cur [Order,,,] g2{Doc Type: Order} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | OPENED | ins [Order,,,] g2{Doc Type: Order} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: ''''} | SET | row [Order,,S1,] | ');
    end;

    local procedure Log_N3(): Text
    begin
        exit('OnOpenPage [Quote,,,] g2{Doc Type: Order} | lines:OnOpenPage [Quote,,0,,] | new [Order,,,] g2{Doc Type: Order} | cur [Order,,,] g2{Doc Type: Order} | lines:OnAfterGetRecord [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | lines:OnAfterGetRecord [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | OPENED | ins [Order,,,] g2{Doc Type: Order} | lines:OnAfterGetRecord [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | lines:OnAfterGetRecord [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | lines:cur [Order,,10000,blank order,] g4{Doc Type: Order, Doc No.: ''''} | first Yes txt=blank order | row [Order,,,] | ');
    end;

    local procedure Log_N4(): Text
    begin
        exit('OnOpenPage [Quote,,,] g2{Ship Code: VIEW} | lines:OnOpenPage [Quote,,0,,] | new [Order,,,] g2{Ship Code: VIEW} | cur [Order,,,] g2{Ship Code: VIEW} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | lines:new [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | lines:cur [Order,,0,,] g4{Doc Type: Order, Doc No.: '''', Ship Code: ''''} | OPENED | ');
    end;

    local procedure Seed(BlankKeyLines: Boolean)
    var
        Doc: Record "LT CON Doc";
        Line: Record "LT CON Line";
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        if BlankKeyLines then begin
            Line."Doc Type" := Line."Doc Type"::Quote;
            Line."Line No." := 10000;
            Line.Txt := 'blank quote';
            Line.Insert();
            Line."Doc Type" := Line."Doc Type"::Order;
            Line.Txt := 'blank order';
            Line.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Finish(): Text
    var
        Doc: Record "LT CON Doc";
    begin
        if Doc.FindSet() then
            repeat
                Log.Doc('row', Doc);
            until Doc.Next() = 0;
        exit(Log.Get());
    end;
}
