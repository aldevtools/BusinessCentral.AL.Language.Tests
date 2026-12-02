// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 82 (TestPage: CurrPage.Update outside SetValue/action schedules no re-read; a list that loses its only row after an action without Update), 83 (the re-read keeps the client's unsaved edits) and 89 (a repeater row keeps the buffer OnAfterGetRecord left; xRec of such a row)
// Facts: trigger logs (AGR / AGCR) of open with and without CurrPage.Update in OnOpenPage, of modify / delete actions with and without Update, of an edited unsaved field followed by Update, of an OnAfterGetRecord buffer edit
// BC versions: 29 (27 and 28 by CI)

codeunit 56878 "LT PnG Refresh Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Rows: Integer)
    var
        Item: Record "LT PnG Item";
        i: Integer;
    begin
        Item.DeleteAll();
        for i := 1 to Rows do begin
            Item.Init();
            Item."No." := 'U' + Format(i);
            Item.Name := 'Upd ' + Format(i);
            Item.Qty := i;
            Item.Insert();
        end;
    end;

    [Test]
    procedure ListLosesOnlyRowDeleteNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(1);
        List.OpenEdit();
        Log.Reset();
        List.DeleteNoUpdate.Invoke();
        Observer.Observe('stored', Format(Item.Count()));
        Observer.Observe('first', Format(List.First()));
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('stored', '0');
        Observer.Expect('first', 'No');
        Observer.Expect('log', 'List.AGR(U1,Upd 1);List.OnNewRecord;List.AGCR(,);List.OnNewRecord;List.AGCR(,);List.OnNewRecord;List.AGCR(,)');
        Observer.Verify();
    end;

    [Test]
    procedure ListLosesOnlyRowDeleteWithUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(1);
        List.OpenEdit();
        Log.Reset();
        List.DeleteWithUpdate.Invoke();
        Observer.Observe('stored', Format(Item.Count()));
        Observer.Observe('first', Format(List.First()));
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('stored', '0');
        Observer.Expect('first', 'No');
        Observer.Expect('log', 'List.AGR(U1,Upd 1);List.OnNewRecord;List.AGCR(,);List.OnNewRecord;List.AGCR(,);List.OnNewRecord;List.AGCR(,)');
        Observer.Verify();
    end;

    local procedure QlTake(): Text
    var
        Log: Codeunit "LT PnG Log";
        Result: Text;
    begin
        Result := Log.Dump();
        Log.Reset();
        exit(Result);
    end;

    local procedure SeedQlJournal(WithOnlyRow: Boolean)
    var
        Line: Record "LT QL Jnl Line";
        Log: Codeunit "LT PnG Log";
    begin
        Line.DeleteAll();
        Line.Template := 'T1';
        Line.Batch := 'B2';
        Line."Line No." := 10000;
        Line.Descr := 'other batch';
        Line.Insert();
        Line.Template := 'T2';
        Line.Batch := 'B1';
        Line."Line No." := 10000;
        Line.Descr := 'other template';
        Line.Insert();
        if WithOnlyRow then begin
            Line.Template := 'T1';
            Line.Batch := 'B1';
            Line."Line No." := 10000;
            Line.Descr := 'only';
            Line.Insert();
        end;
        Log.Reset();
    end;

    local procedure QlJournal(): Text
    var
        Line: Record "LT QL Jnl Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                if Result <> '' then
                    Result += ' ';
                Result += Line.Template + '/' + Line.Batch + '/' + Format(Line."Line No.") + ':' + Line.Descr;
            until Line.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure QL_Jnl_SheetFG2_DeleteNoUpdate_OnlyRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "LT QL Jnl Sheet FG2";
    begin
        SeedQlJournal(true);
        Jnl.OpenEdit();
        Observer.Observe('log-open', QlTake());
        Jnl.DeleteNoUpdate.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Observer.Observe('stored-after-action', QlJournal());
        Jnl.DescrF.SetValue('typed');
        Observer.Observe('log-typed', QlTake());
        Observer.Observe('shown-after-typed', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Jnl.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlJournal());
        Observer.Expect('log-open', 'P.AGR(T1/B1/10000);P.AGR(T1/B1/10000);P.AGCR(T1/B1/10000 x=T1/B1/0)');
        Observer.Expect('log-action', 'P.AGR(T1/B1/10000);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0)');
        Observer.Expect('shown-after-action', 'T1/B1/0:');
        Observer.Expect('stored-after-action', 'T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Expect('log-typed', '');
        Observer.Expect('shown-after-typed', 'T1/B1/0:typed');
        Observer.Expect('log-close', 'P.INSR(T1/B1/10000,typed);T.INS(T1/B1/10000,typed)');
        Observer.Expect('stored-after-close', 'T1/B1/10000:typed T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Verify();
    end;

    [Test]
    procedure QL_Jnl_SheetFG2_DeleteWithUpdate_OnlyRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "LT QL Jnl Sheet FG2";
    begin
        SeedQlJournal(true);
        Jnl.OpenEdit();
        Observer.Observe('log-open', QlTake());
        Jnl.DeleteWithUpdate.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Observer.Observe('stored-after-action', QlJournal());
        Jnl.DescrF.SetValue('typed');
        Observer.Observe('log-typed', QlTake());
        Observer.Observe('shown-after-typed', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Jnl.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlJournal());
        Observer.Expect('log-open', 'P.AGR(T1/B1/10000);P.AGR(T1/B1/10000);P.AGCR(T1/B1/10000 x=T1/B1/0)');
        Observer.Expect('log-action', 'P.AGR(T1/B1/10000);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0)');
        Observer.Expect('shown-after-action', 'T1/B1/0:');
        Observer.Expect('stored-after-action', 'T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Expect('log-typed', '');
        Observer.Expect('shown-after-typed', 'T1/B1/0:typed');
        Observer.Expect('log-close', 'P.INSR(T1/B1/10000,typed);T.INS(T1/B1/10000,typed)');
        Observer.Expect('stored-after-close', 'T1/B1/10000:typed T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Verify();
    end;

    [Test]
    procedure QL_Jnl_ListFG2_DeleteWithUpdate_OnlyRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "LT QL Jnl List FG2";
    begin
        SeedQlJournal(true);
        Jnl.OpenEdit();
        Observer.Observe('log-open', QlTake());
        Jnl.DeleteWithUpdate.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Observer.Observe('stored-after-action', QlJournal());
        Jnl.DescrF.SetValue('typed');
        Observer.Observe('log-typed', QlTake());
        Observer.Observe('shown-after-typed', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Jnl.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlJournal());
        Observer.Expect('log-open', 'P.AGR(T1/B1/10000);P.AGR(T1/B1/10000);P.AGCR(T1/B1/10000 x=T1/B1/0)');
        Observer.Expect('log-action', 'P.AGR(T1/B1/10000);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0)');
        Observer.Expect('shown-after-action', 'T1/B1/0:');
        Observer.Expect('stored-after-action', 'T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Expect('log-typed', '');
        Observer.Expect('shown-after-typed', 'T1/B1/0:typed');
        Observer.Expect('log-close', 'P.INSR(T1/B1/10000,typed);T.INS(T1/B1/10000,typed)');
        Observer.Expect('stored-after-close', 'T1/B1/10000:typed T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Verify();
    end;

    [Test]
    procedure QL_Jnl_SheetFG0_DeleteWithUpdate_OnlyRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "LT QL Jnl Sheet FG0";
    begin
        SeedQlJournal(true);
        Jnl.OpenEdit();
        Observer.Observe('log-open', QlTake());
        Jnl.DeleteWithUpdate.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Observer.Observe('stored-after-action', QlJournal());
        Jnl.DescrF.SetValue('typed');
        Observer.Observe('log-typed', QlTake());
        Observer.Observe('shown-after-typed', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Jnl.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlJournal());
        Observer.Expect('log-open', 'P.AGR(T1/B1/10000);P.AGR(T1/B1/10000);P.AGCR(T1/B1/10000 x=T1/B1/0)');
        Observer.Expect('log-action', 'P.AGR(T1/B1/10000);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=T1/B1/0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0)');
        Observer.Expect('shown-after-action', 'T1/B1/0:');
        Observer.Expect('stored-after-action', 'T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Expect('log-typed', '');
        Observer.Expect('shown-after-typed', 'T1/B1/0:typed');
        Observer.Expect('log-close', 'P.INSR(T1/B1/10000,typed);T.INS(T1/B1/10000,typed)');
        Observer.Expect('stored-after-close', 'T1/B1/10000:typed T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Verify();
    end;
}
