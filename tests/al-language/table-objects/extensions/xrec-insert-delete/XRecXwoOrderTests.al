// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// HEADER

codeunit 56314 "LT XWO Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XWO Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure SeedWide()
    var
        Row: Record "XA XWO Wide";
    begin
        Row."Entry No." := 1;
        Row.Name := 'OLD';
        Row.Insert(false);
    end;

    local procedure SeedPair()
    var
        Row: Record "XA XWO Pair";
    begin
        Row."Entry No." := 1;
        Row.Name := 'OLD';
        Row.Insert(false);
    end;

    [Test]
    procedure Wide_Insert_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Wide_Modify_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'NEW';
        Row.Modify(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Wide_Rename_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'MID';
        Row.Rename(2);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Wide_Delete_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'DEL';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Pair_Insert_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Pair_Modify_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'NEW';
        Row.Modify(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Pair_Rename_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'MID';
        Row.Rename(2);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Pair_Delete_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'DEL';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;
}
