// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixDeleteFreshObjects.al (a copy of the S objects, so that no SingleInstance state is shared)
// Probe (al-runner issue 6924): Row.Delete(RunTrigger) of a variable whose fields were only assigned, never read
//   from the database. Source 0: the row with that key is stored; source 1: it is not. Flag: the place writes
//   Rec.Val := 'mod' before a table procedure on Rec reads xRec. Each log line is a tag, xRec and Rec as K/Val;
//   after "||" stands the error ("returned" when Delete returned, then "after" has Rec and every stored row).
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 79785 "LT XN5DF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN5DF Log";
        Setup: Codeunit "LT XN5DF Setup";

    local procedure Prepare(var Row: Record "LT XN5DF Row"; Source: Integer)
    var
        Other: Record "LT XN5DF Row";
    begin
        Setup.Arm(0, 0, false);
        Other.DeleteAll();
        Clear(Row);
        case Source of
            0:
                begin
                    Other.Init();
                    Other.K := 'EX';
                    Other.Val := 'ex';
                    Other.Insert();
                    Other.Init();
                    Other.K := 'NEW';
                    Other.Val := 'stored';
                    Other.Insert();
                    Row.K := 'NEW';
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
            1:
                begin
                    Other.Init();
                    Other.K := 'EX';
                    Other.Val := 'ex';
                    Other.Insert();
                    Row.K := 'NEW';
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
        end;
        Log.Reset();
    end;

    local procedure After(var Row: Record "LT XN5DF Row")
    var
        Chk: Record "LT XN5DF Row";
        Rows: Text;
    begin
        if Chk.FindSet() then
            repeat
                Rows += Chk.K + '/' + Chk.Val + ',';
            until Chk.Next() = 0;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3', Row.K, Row.Val, Rows));
    end;

    local procedure Cell(Source: Integer; Place: Integer; RunTrigger: Boolean; Flag: Boolean; Want: Text)
    var
        Row: Record "LT XN5DF Row";
        Got: Text;
    begin
        Prepare(Row, Source);
        Setup.Arm(Place, 1, Flag);
        asserterror
        begin
            Row.Delete(RunTrigger);
            After(Row);
            Error('returned');
        end;
        Got := Log.Dump() + '|| ' + GetLastErrorText();
        if Got <> Want then
            Error('source %1, flag %2: GOT %3', Source, Flag, Got);
    end;

    [Test]
    procedure DeleteTrue_Fresh_SB()
    begin
        // OnBefore subscriber; Row is stored and was never read
        Cell(0, 1, true, true, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 1, true, false, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteTrue_Fresh_T()
    begin
        // table's OnDelete; Row is stored and was never read
        Cell(0, 3, true, true, 'PT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 3, true, false, 'PT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteTrue_Fresh_I()
    begin
        // integration event subscriber; Row is stored and was never read
        Cell(0, 4, true, true, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 4, true, false, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteTrue_Fresh_SA()
    begin
        // OnAfter subscriber; Row is stored and was never read
        Cell(0, 7, true, true, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 7, true, false, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteTrue_FreshMissing_SB()
    begin
        // OnBefore subscriber; Row is not stored and was never read
        Cell(1, 1, true, true, 'PSB X=NEW/buf R=NEW/mod;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 1, true, false, 'PSB X=NEW/buf R=NEW/buf;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteTrue_FreshMissing_T()
    begin
        // table's OnDelete; Row is not stored and was never read
        Cell(1, 3, true, true, 'PT X=NEW/buf R=NEW/mod;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 3, true, false, 'PT X=NEW/buf R=NEW/buf;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteTrue_FreshMissing_I()
    begin
        // integration event subscriber; Row is not stored and was never read
        Cell(1, 4, true, true, 'PI X=NEW/buf R=NEW/mod;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 4, true, false, 'PI X=NEW/buf R=NEW/buf;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteTrue_FreshMissing_SA()
    begin
        // OnAfter subscriber; Row is not stored and was never read
        Cell(1, 7, true, true, '|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, true, false, '|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteFalse_Fresh_SB()
    begin
        // OnBefore subscriber; Row is stored and was never read
        Cell(0, 1, false, true, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 1, false, false, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteFalse_Fresh_SA()
    begin
        // OnAfter subscriber; Row is stored and was never read
        Cell(0, 7, false, true, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=EX/ex,;|| returned');
        Cell(0, 7, false, false, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=EX/ex,;|| returned');
    end;

    [Test]
    procedure DeleteFalse_FreshMissing_SB()
    begin
        // OnBefore subscriber; Row is not stored and was never read
        Cell(1, 1, false, true, 'PSB X=NEW/buf R=NEW/mod;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 1, false, false, 'PSB X=NEW/buf R=NEW/buf;|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteFalse_FreshMissing_SA()
    begin
        // OnAfter subscriber; Row is not stored and was never read
        Cell(1, 7, false, true, '|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, false, '|| The LT XN5DF Row does not exist. Identification fields and values: K=''NEW''');
    end;
}
