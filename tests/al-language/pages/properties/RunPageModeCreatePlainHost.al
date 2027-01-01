// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: codeunit 69160 "Probe Observer"
// local object: the host and target pages under test (their properties and triggers are what the cells measure), the tables they
//   show, the log codeunit of this test codeunit and the codeunit that opens one cell. They are in RunPageModeCreatePlainHostBase.al
//   and -Targets.al.
// Probe (al-runner 12785, 12791): an action with RunPageMode = Create, with and without RunPageLink, and TestPage.OpenNew, onto a
//   Document page; then SetValue on one field, then Close. The host page has no special property.
//   Cell name: C the action alone, L the action with RunPageLink, O OpenNew. D1: SourceTableView on a key field and a lines part.
//   D4: D1 with a FactBox. D5: D4 without SourceTableView. D6: the lines part linked by the view field alone, OnNewRecord sets
//   Sell-to No. Operation: 0 none, U an unlinked field, V the same with OnValidate, S the field the FactBox links, W the same with
//   OnValidate, N the key field, US U then S. rows: lines exist before the page opens.
// Log format: new, cur, ins, mod = OnNewRecord, OnAfterGetCurrRecord, OnInsertRecord, OnModifyRecord; ln and lnT = one
//   OnAfterGetCurrRecord of the lines part with its filter group 4 (see Compact), ln3 and lnT3 = three of them in a row.
// BC versions: 27-29

codeunit 91877 "LT CPH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Check(Name: Text; Opening: Text; Target: Text; Op: Text; Rows: Boolean; Expected: Text)
    var
        Cell: Codeunit "LT CPH Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(Name, Compact(Cell.Run(Opening, Target, Op, Rows)));
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    local procedure CheckError(Name: Text; Opening: Text; Target: Text; Op: Text; Rows: Boolean; Expected: Text)
    var
        Cell: Codeunit "LT CPH Cell";
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Cell.Run(Opening, Target, Op, Rows);
        Observer.Observe(Name, GetLastErrorText());
        Observer.Expect(Name, Expected);
        Observer.Verify();
    end;

    local procedure Compact(Log: Text): Text
    begin
        Log := Log.Replace('OnAfterGetCurrRecord', 'cur');
        Log := Log.Replace('OnNewRecord', 'new');
        Log := Log.Replace('OnInsertRecord', 'ins');
        Log := Log.Replace('OnModifyRecord', 'mod');
        Log := Log.Replace('lines [Order,,0,] g4{Doc Type: Order, Doc No.: ''''} | ', 'ln | ');
        Log := Log.Replace('ln | ln | ln | ', 'ln3 | ');
        Log := Log.Replace('lines [Order,,0,] g4{Doc Type: Order} | ', 'lnT | ');
        Log := Log.Replace('lnT | lnT | lnT | ', 'lnT3 | ');
        exit(Log);
    end;

    local procedure FilterError(): Text
    begin
        exit('Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
    end;

    local procedure Log_C_D1_0(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | OPENED | CLOSING | ');
    end;

    local procedure Log_C_D1_U(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | OPENED | ins [Order,,,] | ln3 | ln3 | SET | CLOSING | mod [Order,,,m] | row [Order,,,m] | ');
    end;

    local procedure Log_C_D1_V(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | OPENED | ins [Order,,,] | ln3 | MemoV:OnValidate [Order,,,m] | ln3 | SET | CLOSING | mod [Order,,,m] | row [Order,,,m] | ');
    end;

    local procedure Log_C_D1_W(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | OPENED | ins [Order,,,] | ln3 | SellV:OnValidate [Order,,H1,] | ln3 | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D1_N(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | OPENED | ln3 | SET | CLOSING | ins [Order,X1,,] | row [Order,X1,,] | ');
    end;

    local procedure Log_C_D4_0(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | CLOSING | ');
    end;

    local procedure Log_C_D4_U(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ins [Order,,,] | ln3 | info [] | ln3 | info [] | SET | CLOSING | mod [Order,,,m] | row [Order,,,m] | ');
    end;

    local procedure Log_C_D4_V(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ins [Order,,,] | ln3 | info [] | MemoV:OnValidate [Order,,,m] | ln3 | info [] | SET | CLOSING | mod [Order,,,m] | row [Order,,,m] | ');
    end;

    local procedure Log_C_D4_S(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ins [Order,,,] | ln3 | info [] | ln3 | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D4_W(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ins [Order,,,] | ln3 | info [] | SellV:OnValidate [Order,,H1,] | ln3 | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D4_N(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ln3 | info [] | SET | CLOSING | ins [Order,X1,,] | row [Order,X1,,] | ');
    end;

    local procedure Log_C_D4_US(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | ln3 | info [] | OPENED | ins [Order,,,] | ln3 | info [] | ln3 | info [] | SET | ln3 | info [H1] | SET | CLOSING | mod [Order,,H1,m] | row [Order,,H1,m] | ');
    end;

    local procedure Log_C_D5_0(): Text
    begin
        exit('new [Quote,,,] | cur [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | OPENED | CLOSING | ');
    end;

    local procedure Log_C_D5_U(): Text
    begin
        exit('new [Quote,,,] | cur [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | OPENED | ins [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | SET | CLOSING | mod [Quote,,,m] | row [Quote,,,m] | ');
    end;

    local procedure Log_C_D5_V(): Text
    begin
        exit('new [Quote,,,] | cur [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | OPENED | ins [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | MemoV:OnValidate [Quote,,,m] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | SET | CLOSING | mod [Quote,,,m] | row [Quote,,,m] | ');
    end;

    local procedure Log_C_D5_W(): Text
    begin
        exit('new [Quote,,,] | cur [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | OPENED | ins [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | SellV:OnValidate [Quote,,H1,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [H1] | SET | CLOSING | mod [Quote,,H1,] | row [Quote,,H1,] | ');
    end;

    local procedure Log_C_D5_N(): Text
    begin
        exit('new [Quote,,,] | cur [Quote,,,] | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | OPENED | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | lines [Quote,,0,] g4{Doc Type: Quote, Doc No.: ''''} | info [] | SET | CLOSING | ins [Quote,X1,,] | row [Quote,X1,,] | ');
    end;

    local procedure Log_C_D1_U_rows(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | OPENED | ins [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | SET | CLOSING | mod [Order,,,m] | row [Order,,,m] | ');
    end;

    local procedure Log_C_D1_W_rows(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | OPENED | ins [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | SellV:OnValidate [Order,,H1,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D1_N_rows(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | OPENED | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | SET | CLOSING | ins [Order,X1,,] | row [Order,X1,,] | ');
    end;

    local procedure Log_C_D4_W_rows(): Text
    begin
        exit('new [Order,,,] | cur [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | info [] | OPENED | ins [Order,,,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | info [] | SellV:OnValidate [Order,,H1,] | lines [Order,,10000,row] g4{Doc Type: Order, Doc No.: ''''} | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D6_0(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | CLOSING | ');
    end;

    local procedure Log_C_D6_U(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | ins [Order,,H2,] | SET | CLOSING | mod [Order,,H2,m] | row [Order,,H2,m] | ');
    end;

    local procedure Log_C_D6_V(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | ins [Order,,H2,] | MemoV:OnValidate [Order,,H2,m] | SET | CLOSING | mod [Order,,H2,m] | row [Order,,H2,m] | ');
    end;

    local procedure Log_C_D6_S(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | ins [Order,,H2,] | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D6_W(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | ins [Order,,H2,] | SellV:OnValidate [Order,,H1,] | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    local procedure Log_C_D6_N(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lnT3 | info [H2] | OPENED | SET | CLOSING | ins [Order,X1,H2,] | row [Order,X1,H2,] | ');
    end;

    local procedure Log_C_D6_W_rows(): Text
    begin
        exit('new [Order,,H2,] | cur [Order,,H2,] | lines [Order,,10000,row] g4{Doc Type: Order} | info [H2] | OPENED | ins [Order,,H2,] | SellV:OnValidate [Order,,H1,] | info [H1] | SET | CLOSING | mod [Order,,H1,] | row [Order,,H1,] | ');
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_0()
    begin
        Check('C_D1_0', 'C', 'D1', '0', false, Log_C_D1_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_U()
    begin
        Check('C_D1_U', 'C', 'D1', 'U', false, Log_C_D1_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_V()
    begin
        Check('C_D1_V', 'C', 'D1', 'V', false, Log_C_D1_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_W()
    begin
        Check('C_D1_W', 'C', 'D1', 'W', false, Log_C_D1_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_N()
    begin
        Check('C_D1_N', 'C', 'D1', 'N', false, Log_C_D1_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_0()
    begin
        Check('C_D4_0', 'C', 'D4', '0', false, Log_C_D4_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_U()
    begin
        Check('C_D4_U', 'C', 'D4', 'U', false, Log_C_D4_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_V()
    begin
        Check('C_D4_V', 'C', 'D4', 'V', false, Log_C_D4_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_S()
    begin
        Check('C_D4_S', 'C', 'D4', 'S', false, Log_C_D4_S());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_W()
    begin
        Check('C_D4_W', 'C', 'D4', 'W', false, Log_C_D4_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_N()
    begin
        Check('C_D4_N', 'C', 'D4', 'N', false, Log_C_D4_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_US()
    begin
        Check('C_D4_US', 'C', 'D4', 'US', false, Log_C_D4_US());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D5_0()
    begin
        Check('C_D5_0', 'C', 'D5', '0', false, Log_C_D5_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D5_U()
    begin
        Check('C_D5_U', 'C', 'D5', 'U', false, Log_C_D5_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D5_V()
    begin
        Check('C_D5_V', 'C', 'D5', 'V', false, Log_C_D5_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D5_W()
    begin
        Check('C_D5_W', 'C', 'D5', 'W', false, Log_C_D5_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D5_N()
    begin
        Check('C_D5_N', 'C', 'D5', 'N', false, Log_C_D5_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_0()
    begin
        Check('L_D1_0', 'L', 'D1', '0', false, Log_C_D1_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_U()
    begin
        CheckError('L_D1_U', 'L', 'D1', 'U', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_V()
    begin
        CheckError('L_D1_V', 'L', 'D1', 'V', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_W()
    begin
        CheckError('L_D1_W', 'L', 'D1', 'W', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_N()
    begin
        Check('L_D1_N', 'L', 'D1', 'N', false, Log_C_D1_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_0()
    begin
        Check('L_D4_0', 'L', 'D4', '0', false, Log_C_D4_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_U()
    begin
        CheckError('L_D4_U', 'L', 'D4', 'U', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_V()
    begin
        CheckError('L_D4_V', 'L', 'D4', 'V', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_S()
    begin
        CheckError('L_D4_S', 'L', 'D4', 'S', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_W()
    begin
        CheckError('L_D4_W', 'L', 'D4', 'W', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_N()
    begin
        Check('L_D4_N', 'L', 'D4', 'N', false, Log_C_D4_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_US()
    begin
        CheckError('L_D4_US', 'L', 'D4', 'US', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D5_0()
    begin
        Check('L_D5_0', 'L', 'D5', '0', false, Log_C_D5_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D5_U()
    begin
        CheckError('L_D5_U', 'L', 'D5', 'U', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D5_V()
    begin
        CheckError('L_D5_V', 'L', 'D5', 'V', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D5_W()
    begin
        CheckError('L_D5_W', 'L', 'D5', 'W', false, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D5_N()
    begin
        Check('L_D5_N', 'L', 'D5', 'N', false, Log_C_D5_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_0()
    begin
        Check('O_D1_0', 'O', 'D1', '0', false, Log_C_D1_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_U()
    begin
        Check('O_D1_U', 'O', 'D1', 'U', false, Log_C_D1_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_V()
    begin
        Check('O_D1_V', 'O', 'D1', 'V', false, Log_C_D1_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_W()
    begin
        Check('O_D1_W', 'O', 'D1', 'W', false, Log_C_D1_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_N()
    begin
        Check('O_D1_N', 'O', 'D1', 'N', false, Log_C_D1_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_0()
    begin
        Check('O_D4_0', 'O', 'D4', '0', false, Log_C_D4_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_U()
    begin
        Check('O_D4_U', 'O', 'D4', 'U', false, Log_C_D4_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_V()
    begin
        Check('O_D4_V', 'O', 'D4', 'V', false, Log_C_D4_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_S()
    begin
        Check('O_D4_S', 'O', 'D4', 'S', false, Log_C_D4_S());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_W()
    begin
        Check('O_D4_W', 'O', 'D4', 'W', false, Log_C_D4_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_N()
    begin
        Check('O_D4_N', 'O', 'D4', 'N', false, Log_C_D4_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_US()
    begin
        Check('O_D4_US', 'O', 'D4', 'US', false, Log_C_D4_US());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D5_0()
    begin
        Check('O_D5_0', 'O', 'D5', '0', false, Log_C_D5_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D5_U()
    begin
        Check('O_D5_U', 'O', 'D5', 'U', false, Log_C_D5_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D5_V()
    begin
        Check('O_D5_V', 'O', 'D5', 'V', false, Log_C_D5_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D5_W()
    begin
        Check('O_D5_W', 'O', 'D5', 'W', false, Log_C_D5_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D5_N()
    begin
        Check('O_D5_N', 'O', 'D5', 'N', false, Log_C_D5_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_U_rows()
    begin
        Check('C_D1_U_rows', 'C', 'D1', 'U', true, Log_C_D1_U_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_W_rows()
    begin
        Check('C_D1_W_rows', 'C', 'D1', 'W', true, Log_C_D1_W_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D1_N_rows()
    begin
        Check('C_D1_N_rows', 'C', 'D1', 'N', true, Log_C_D1_N_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D4_W_rows()
    begin
        Check('C_D4_W_rows', 'C', 'D4', 'W', true, Log_C_D4_W_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_U_rows()
    begin
        CheckError('L_D1_U_rows', 'L', 'D1', 'U', true, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_W_rows()
    begin
        CheckError('L_D1_W_rows', 'L', 'D1', 'W', true, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D1_N_rows()
    begin
        Check('L_D1_N_rows', 'L', 'D1', 'N', true, Log_C_D1_N_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_L_D4_W_rows()
    begin
        CheckError('L_D4_W_rows', 'L', 'D4', 'W', true, FilterError());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_U_rows()
    begin
        Check('O_D1_U_rows', 'O', 'D1', 'U', true, Log_C_D1_U_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_W_rows()
    begin
        Check('O_D1_W_rows', 'O', 'D1', 'W', true, Log_C_D1_W_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D1_N_rows()
    begin
        Check('O_D1_N_rows', 'O', 'D1', 'N', true, Log_C_D1_N_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D4_W_rows()
    begin
        Check('O_D4_W_rows', 'O', 'D4', 'W', true, Log_C_D4_W_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_0()
    begin
        Check('C_D6_0', 'C', 'D6', '0', false, Log_C_D6_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_U()
    begin
        Check('C_D6_U', 'C', 'D6', 'U', false, Log_C_D6_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_V()
    begin
        Check('C_D6_V', 'C', 'D6', 'V', false, Log_C_D6_V());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_S()
    begin
        Check('C_D6_S', 'C', 'D6', 'S', false, Log_C_D6_S());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_W()
    begin
        Check('C_D6_W', 'C', 'D6', 'W', false, Log_C_D6_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_N()
    begin
        Check('C_D6_N', 'C', 'D6', 'N', false, Log_C_D6_N());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_C_D6_W_rows()
    begin
        Check('C_D6_W_rows', 'C', 'D6', 'W', true, Log_C_D6_W_rows());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D6_0()
    begin
        Check('O_D6_0', 'O', 'D6', '0', false, Log_C_D6_0());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D6_U()
    begin
        Check('O_D6_U', 'O', 'D6', 'U', false, Log_C_D6_U());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D6_W()
    begin
        Check('O_D6_W', 'O', 'D6', 'W', false, Log_C_D6_W());
    end;

    [Test]
    procedure RunPageModeCreate_Plain_O_D6_N()
    begin
        Check('O_D6_N', 'O', 'D6', 'N', false, Log_C_D6_N());
    end;
}
