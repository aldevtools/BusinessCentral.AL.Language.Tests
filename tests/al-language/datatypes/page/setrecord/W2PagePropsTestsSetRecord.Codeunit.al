// Probe: Page.SetTableView(Rec) with a filtered, positioned record, SetRecord, Page.RunModal(Id, Rec), a sorted view, and CurrPage.PromptMode set to Prompt, Content and Generate in OnOpenPage.
// Settles: md:283 (SetTableView keeps the view and drops the position; PromptMode modes). The LookupMode / new-row line half is pinned already.

codeunit 57058 "W2 Page Props Tests SetRecord"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerRows: Text;
        HandlerCurrent: Text;

    local procedure Seed()
    var
        Row: Record "W2 Card Row";
    begin
        Row.DeleteAll();
        AddRow('A', 'x');
        AddRow('B', 'y');
        AddRow('C', 'x');
        AddRow('D', 'x');
    end;

    local procedure AddRow(No: Code[10]; Grp: Text[10])
    var
        Row: Record "W2 Card Row";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Insert();
    end;

    [Test]
    [HandlerFunctions('ViewHandler')]
    procedure SetRecordOnly_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W2 Card Row";
        Pg: Page "W2 View List";
    begin
        Seed();
        Row.Get('C');
        Pg.SetRecord(Row);
        Pg.RunModal();
        Observer.Observe('current_at_open', HandlerCurrent);
        Observer.Observe('rows', HandlerRows);
        Observer.Expect('current_at_open', '[C]');
        Observer.Expect('rows', '[A][B][C][D][]');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ViewHandler(var Pg: TestPage "W2 View List")
    var
        Found: Boolean;
    begin
        HandlerRows := '';
        HandlerCurrent := '[' + Pg."No.".Value() + ']';
        Found := Pg.First();
        while Found do begin
            HandlerRows += '[' + Pg."No.".Value() + ']';
            Found := Pg.Next();
        end;
    end;
}
