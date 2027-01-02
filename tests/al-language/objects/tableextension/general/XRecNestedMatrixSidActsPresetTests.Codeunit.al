// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidActsPresetObjects.al
// Probe (al-runner issue 6924): Row.Insert in which a trigger or subscriber does nothing or reads a row, then
//   calls Rec.Modify() (flag false) or Rec.Modify(true) (flag true).
//   The table has no table extension. This file calls Row.Insert(true, true), so BC keeps the SystemId that
//   Row has before the call; the other two files call Row.Insert(true). Sources 1 and 4 (Free) preset an unused
//   SystemId, sources 2 and 5 (Taken) the SystemId of the stored row EX, sources 0 and 3 (Keep) write none, so Row holds what Get or Init left.
//   The acts read rows with Get and set the key; none of them writes or clears SystemId.
//   Each log line is a tag, xRec and Rec as K/Val; after "||" stands the error ("returned" when Insert
//   returned, then "after" has Rec and every stored row). Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 79720 "LT XN7I Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN7I Log";
        Setup: Codeunit "LT XN7I Setup";

    local procedure Prepare(var Row: Record "LT XN7I Row"; Source: Integer)
    var
        Other: Record "LT XN7I Row";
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
            1:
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
                    Row.SystemId := CreateGuid();
                end;
            2:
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
                    Other.Get('EX');
                    Row.SystemId := Other.SystemId;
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
            4:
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
                    Row.SystemId := CreateGuid();
                end;
            5:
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
                    Other.Get('EX');
                    Row.SystemId := Other.SystemId;
                end;
        end;
        Log.Reset();
    end;

    local procedure After(var Row: Record "LT XN7I Row")
    var
        Chk: Record "LT XN7I Row";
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
        Row: Record "LT XN7I Row";
        Got: Text;
    begin
        Prepare(Row, Source);
        Setup.Arm(Place, Act, Flag);
        asserterror
        begin
            Row.Insert(true, true);
            After(Row);
            Error('returned');
        end;
        Got := Log.Dump() + '|| ' + GetLastErrorText();
        if Got <> Want then
            Error('source %1, place %2, act %3, flag %4: GOT %5', Source, Place, Act, Flag, Got);
    end;

    [Test]
    procedure SidActs_GetKeep_SB_Nothing()
    begin
        Cell(0, 1, 0, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_SB_GetSrc()
    begin
        Cell(0, 1, 1, false, true, 'SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(0, 1, 1, true, true, 'TM X=OUT/mod R=OUT/mod;SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetKeep_SB_GetEx()
    begin
        Cell(0, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetKeep_SB_GetSrcKeyBack()
    begin
        Cell(0, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_SB_GetExKeyBack()
    begin
        Cell(0, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_T_Nothing()
    begin
        Cell(0, 3, 0, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_T_GetSrc()
    begin
        Cell(0, 3, 1, false, true, 'T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(0, 3, 1, true, true, 'TM X=OUT/mod R=OUT/mod;T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetKeep_T_GetEx()
    begin
        Cell(0, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetKeep_T_GetSrcKeyBack()
    begin
        Cell(0, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_T_GetExKeyBack()
    begin
        Cell(0, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_I_Nothing()
    begin
        Cell(0, 4, 0, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_I_GetSrc()
    begin
        Cell(0, 4, 1, false, true, 'I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(0, 4, 1, true, true, 'TM X=OUT/mod R=OUT/mod;I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetKeep_I_GetEx()
    begin
        Cell(0, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetKeep_I_GetSrcKeyBack()
    begin
        Cell(0, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetKeep_I_GetExKeyBack()
    begin
        Cell(0, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_SB_Nothing()
    begin
        Cell(1, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_SB_GetSrc()
    begin
        Cell(1, 1, 1, false, true, 'SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(1, 1, 1, true, true, 'TM X=OUT/mod R=OUT/mod;SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetFree_SB_GetEx()
    begin
        Cell(1, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(1, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetFree_SB_GetSrcKeyBack()
    begin
        Cell(1, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_SB_GetExKeyBack()
    begin
        Cell(1, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_T_Nothing()
    begin
        Cell(1, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_T_GetSrc()
    begin
        Cell(1, 3, 1, false, true, 'T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(1, 3, 1, true, true, 'TM X=OUT/mod R=OUT/mod;T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetFree_T_GetEx()
    begin
        Cell(1, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(1, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetFree_T_GetSrcKeyBack()
    begin
        Cell(1, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_T_GetExKeyBack()
    begin
        Cell(1, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_I_Nothing()
    begin
        Cell(1, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_I_GetSrc()
    begin
        Cell(1, 4, 1, false, true, 'I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(1, 4, 1, true, true, 'TM X=OUT/mod R=OUT/mod;I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetFree_I_GetEx()
    begin
        Cell(1, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(1, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetFree_I_GetSrcKeyBack()
    begin
        Cell(1, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetFree_I_GetExKeyBack()
    begin
        Cell(1, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_SB_Nothing()
    begin
        Cell(2, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_SB_GetSrc()
    begin
        Cell(2, 1, 1, false, true, 'SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(2, 1, 1, true, true, 'TM X=OUT/mod R=OUT/mod;SB modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetTaken_SB_GetEx()
    begin
        Cell(2, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(2, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetTaken_SB_GetSrcKeyBack()
    begin
        Cell(2, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_SB_GetExKeyBack()
    begin
        Cell(2, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_T_Nothing()
    begin
        Cell(2, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_T_GetSrc()
    begin
        Cell(2, 3, 1, false, true, 'T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(2, 3, 1, true, true, 'TM X=OUT/mod R=OUT/mod;T modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetTaken_T_GetEx()
    begin
        Cell(2, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(2, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetTaken_T_GetSrcKeyBack()
    begin
        Cell(2, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_T_GetExKeyBack()
    begin
        Cell(2, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_I_Nothing()
    begin
        Cell(2, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_I_GetSrc()
    begin
        Cell(2, 4, 1, false, true, 'I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
        Cell(2, 4, 1, true, true, 'TM X=OUT/mod R=OUT/mod;I modified OUT;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''OUT''');
    end;

    [Test]
    procedure SidActs_GetTaken_I_GetEx()
    begin
        Cell(2, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(2, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_GetTaken_I_GetSrcKeyBack()
    begin
        Cell(2, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_GetTaken_I_GetExKeyBack()
    begin
        Cell(2, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_SB_Nothing()
    begin
        Cell(3, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_SB_GetSrc()
    begin
        Cell(3, 1, 1, false, true, 'SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(3, 1, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnKeep_SB_GetEx()
    begin
        Cell(3, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnKeep_SB_GetSrcKeyBack()
    begin
        Cell(3, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_SB_GetExKeyBack()
    begin
        Cell(3, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_T_Nothing()
    begin
        Cell(3, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_T_GetSrc()
    begin
        Cell(3, 3, 1, false, true, 'T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(3, 3, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnKeep_T_GetEx()
    begin
        Cell(3, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnKeep_T_GetSrcKeyBack()
    begin
        Cell(3, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_T_GetExKeyBack()
    begin
        Cell(3, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_I_Nothing()
    begin
        Cell(3, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_I_GetSrc()
    begin
        Cell(3, 4, 1, false, true, 'I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(3, 4, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnKeep_I_GetEx()
    begin
        Cell(3, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnKeep_I_GetSrcKeyBack()
    begin
        Cell(3, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnKeep_I_GetExKeyBack()
    begin
        Cell(3, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_SB_Nothing()
    begin
        Cell(4, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_SB_GetSrc()
    begin
        Cell(4, 1, 1, false, true, 'SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(4, 1, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnFree_SB_GetEx()
    begin
        Cell(4, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(4, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnFree_SB_GetSrcKeyBack()
    begin
        Cell(4, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_SB_GetExKeyBack()
    begin
        Cell(4, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_T_Nothing()
    begin
        Cell(4, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_T_GetSrc()
    begin
        Cell(4, 3, 1, false, true, 'T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(4, 3, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnFree_T_GetEx()
    begin
        Cell(4, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(4, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnFree_T_GetSrcKeyBack()
    begin
        Cell(4, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_T_GetExKeyBack()
    begin
        Cell(4, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_I_Nothing()
    begin
        Cell(4, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_I_GetSrc()
    begin
        Cell(4, 4, 1, false, true, 'I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(4, 4, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnFree_I_GetEx()
    begin
        Cell(4, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(4, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnFree_I_GetSrcKeyBack()
    begin
        Cell(4, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnFree_I_GetExKeyBack()
    begin
        Cell(4, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_SB_Nothing()
    begin
        Cell(5, 1, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_SB_GetSrc()
    begin
        Cell(5, 1, 1, false, true, 'SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(5, 1, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;SB modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnTaken_SB_GetEx()
    begin
        Cell(5, 1, 2, false, true, 'SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(5, 1, 2, true, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnTaken_SB_GetSrcKeyBack()
    begin
        Cell(5, 1, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_SB_GetExKeyBack()
    begin
        Cell(5, 1, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 1, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_T_Nothing()
    begin
        Cell(5, 3, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_T_GetSrc()
    begin
        Cell(5, 3, 1, false, true, 'T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(5, 3, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;T modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnTaken_T_GetEx()
    begin
        Cell(5, 3, 2, false, true, 'T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(5, 3, 2, true, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnTaken_T_GetSrcKeyBack()
    begin
        Cell(5, 3, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_T_GetExKeyBack()
    begin
        Cell(5, 3, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 3, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_I_Nothing()
    begin
        Cell(5, 4, 0, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 4, 0, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7I Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_I_GetSrc()
    begin
        Cell(5, 4, 1, false, true, 'I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
        Cell(5, 4, 1, true, true, 'TM X=FIRST/mod R=FIRST/mod;I modified FIRST;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''FIRST''');
    end;

    [Test]
    procedure SidActs_OwnTaken_I_GetEx()
    begin
        Cell(5, 4, 2, false, true, 'I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
        Cell(5, 4, 2, true, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XN7I Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure SidActs_OwnTaken_I_GetSrcKeyBack()
    begin
        Cell(5, 4, 3, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 4, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidActs_OwnTaken_I_GetExKeyBack()
    begin
        Cell(5, 4, 4, false, true, '|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 4, 4, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7I Row does not exist. Identification fields and values: K=''NEW''');
    end;
}
