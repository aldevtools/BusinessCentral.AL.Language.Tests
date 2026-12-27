// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidActsExtObjects.al
// Probe (al-runner issue 6924): Row.Insert in which a trigger or subscriber writes, clears or keeps
//   Rec.SystemId, or reads a row, then calls Rec.Modify() (flag false) or Rec.Modify(true) (flag true).
//   The table has a table extension with all three insert triggers.
//   Each log line is a tag, xRec and Rec as K/Val; after "||" stands the error ("returned" when Insert
//   returned, then "after" has Rec and every stored row). Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 79715 "LT XN7E Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN7E Log";
        Setup: Codeunit "LT XN7E Setup";

    local procedure Prepare(var Row: Record "LT XN7E Row"; Source: Integer)
    var
        Other: Record "LT XN7E Row";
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
                    Other.K := 'OUT';
                    Other.Val := 'out';
                    Other.Insert();
                    Row.Get('OUT');
                    Row.K := 'NEW';
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
            3:
                begin
                    Other.Init();
                    Other.K := 'EX';
                    Other.Val := 'ex';
                    Other.Insert();
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Row.Init();
                    Row.K := 'NEW';
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
        end;
        Log.Reset();
    end;

    local procedure After(var Row: Record "LT XN7E Row")
    var
        Chk: Record "LT XN7E Row";
        Rows: Text;
    begin
        if Chk.FindSet() then
            repeat
                Rows += Chk.K + '/' + Chk.Val + ',';
            until Chk.Next() = 0;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3', Row.K, Row.Val, Rows));
    end;

    local procedure Cell(Source: Integer; Place: Integer; Act: Integer; Flag: Boolean; RunTrigger: Boolean; Want: Text)
    var
        Row: Record "LT XN7E Row";
        Got: Text;
    begin
        Prepare(Row, Source);
        Setup.Arm(Place, Act, Flag);
        asserterror
        begin
            Row.Insert(RunTrigger);
            After(Row);
            Error('returned');
        end;
        Got := Log.Dump() + '|| ' + GetLastErrorText();
        if Got <> Want then
            Error('source %1, place %2, act %3, flag %4: GOT %5', Source, Place, Act, Flag, Got);
    end;

    [Test]
    procedure SidActs_GetOther_SB_Nothing()
    begin
        Cell(0, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_SidNew()
    begin
        Cell(0, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_SidClear()
    begin
        Cell(0, 1, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_SidBack()
    begin
        Cell(0, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_GetExSidNew()
    begin
        Cell(0, 1, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(0, 1, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_GetExSidClear()
    begin
        Cell(0, 1, 5, false, true, 'SB modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 5, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_SB_InitSidNew()
    begin
        Cell(0, 1, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_T_Nothing()
    begin
        Cell(0, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_T_SidNew()
    begin
        Cell(0, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_T_SidClear()
    begin
        Cell(0, 3, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_T_SidBack()
    begin
        Cell(0, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_T_GetExSidNew()
    begin
        Cell(0, 3, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(0, 3, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_T_GetExSidClear()
    begin
        Cell(0, 3, 5, false, true, 'T modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 5, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_T_InitSidNew()
    begin
        Cell(0, 3, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_I_Nothing()
    begin
        Cell(0, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_I_SidNew()
    begin
        Cell(0, 4, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_I_SidClear()
    begin
        Cell(0, 4, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_I_SidBack()
    begin
        Cell(0, 4, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetOther_I_GetExSidNew()
    begin
        Cell(0, 4, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(0, 4, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_I_GetExSidClear()
    begin
        Cell(0, 4, 5, false, true, 'I modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 5, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetOther_I_InitSidNew()
    begin
        Cell(0, 4, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_Nothing()
    begin
        Cell(3, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_SidNew()
    begin
        Cell(3, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_SidClear()
    begin
        Cell(3, 1, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_SidBack()
    begin
        Cell(3, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_GetExSidNew()
    begin
        Cell(3, 1, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(3, 1, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_GetExSidClear()
    begin
        Cell(3, 1, 5, false, true, 'SB modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 5, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_SB_InitSidNew()
    begin
        Cell(3, 1, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_Nothing()
    begin
        Cell(3, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_SidNew()
    begin
        Cell(3, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_SidClear()
    begin
        Cell(3, 3, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_SidBack()
    begin
        Cell(3, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_GetExSidNew()
    begin
        Cell(3, 3, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(3, 3, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_GetExSidClear()
    begin
        Cell(3, 3, 5, false, true, 'T modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 5, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_T_InitSidNew()
    begin
        Cell(3, 3, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_Nothing()
    begin
        Cell(3, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_SidNew()
    begin
        Cell(3, 4, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_SidClear()
    begin
        Cell(3, 4, 2, false, true, '|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 2, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7E Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_SidBack()
    begin
        Cell(3, 4, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_GetExSidNew()
    begin
        Cell(3, 4, 4, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
        Cell(3, 4, 4, true, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_GetExSidClear()
    begin
        Cell(3, 4, 5, false, true, 'I modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 5, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7E Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnInit_I_InitSidNew()
    begin
        Cell(3, 4, 6, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 6, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7E Row\\Identification fields and values:\K=''NEW''');
    end;
}
