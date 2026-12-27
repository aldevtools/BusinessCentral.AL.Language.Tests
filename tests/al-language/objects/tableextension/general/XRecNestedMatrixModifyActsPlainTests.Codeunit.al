// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixModifyActsPlainObjects.al
// Probe (al-runner issue 6924): Row.Insert(true) in which a trigger or subscriber acts on Rec, then calls
//   Rec.Modify() (Flag false) or Rec.Modify(true) (Flag true). Source 0: Row holds another row it read with
//   Get; source 3: Row inserted its own row, then Init and a new key. EX is a second stored row.
//   The table has no table extension. Each log line is a tag, xRec and Rec as K/Val; after "||"
//   stands the error ("returned" when Insert returned, then "after" has Rec and every stored row).
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 79784 "LT XNAP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XNAP Log";
        Setup: Codeunit "LT XNAP Setup";

    local procedure Prepare(var Row: Record "LT XNAP Row"; Source: Integer)
    var
        Other: Record "LT XNAP Row";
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

    local procedure After(var Row: Record "LT XNAP Row")
    var
        Chk: Record "LT XNAP Row";
        Rows: Text;
    begin
        if Chk.FindSet() then
            repeat
                Rows += Chk.K + '/' + Chk.Val + ',';
            until Chk.Next() = 0;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3', Row.K, Row.Val, Rows));
    end;

    local procedure Cell(Source: Integer; Place: Integer; Act: Integer; Flag: Boolean; Want: Text)
    var
        Row: Record "LT XNAP Row";
        Got: Text;
    begin
        Prepare(Row, Source);
        Setup.Arm(Place, Act, Flag);
        asserterror
        begin
            Row.Insert(true);
            After(Row);
            Error('returned');
        end;
        Got := Log.Dump() + '|| ' + GetLastErrorText();
        if Got <> Want then
            Error('source %1, flag %2: GOT %3', Source, Flag, Got);
    end;

    [Test]
    procedure ModifyActs_SB_GetEx()
    begin
        // OnBefore subscriber; act: GetEx
        Cell(0, 1, 0, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 0, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 0, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 0, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_GetMissing()
    begin
        // OnBefore subscriber; act: GetMissing
        Cell(0, 1, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_SB_FindDash()
    begin
        // OnBefore subscriber; act: FindDash
        Cell(0, 1, 2, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 2, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 2, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 2, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_FindSelf()
    begin
        // OnBefore subscriber; act: FindSelf
        Cell(0, 1, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_SB_Transfer()
    begin
        // OnBefore subscriber; act: Transfer
        Cell(0, 1, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 1, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 1, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 1, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_Init()
    begin
        // OnBefore subscriber; act: Init
        Cell(0, 1, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_SB_InitKey()
    begin
        // OnBefore subscriber; act: InitKey
        Cell(0, 1, 6, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 6, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 6, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 6, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_KeyOnly()
    begin
        // OnBefore subscriber; act: KeyOnly
        Cell(0, 1, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 1, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 1, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 1, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_GetExKeyBack()
    begin
        // OnBefore subscriber; act: GetExKeyBack
        Cell(0, 1, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 1, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 1, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_SB_GetExInit()
    begin
        // OnBefore subscriber; act: GetExInit
        Cell(0, 1, 9, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 9, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 9, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 9, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SB_GetExFailedGet()
    begin
        // OnBefore subscriber; act: GetExFailedGet
        Cell(0, 1, 10, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 1, 10, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 10, false, 'SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 1, 10, true, 'TM X=EX/mod R=EX/mod;SB modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_GetEx()
    begin
        // table's OnInsert; act: GetEx
        Cell(0, 3, 0, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 0, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 0, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 0, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_GetMissing()
    begin
        // table's OnInsert; act: GetMissing
        Cell(0, 3, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_T_FindDash()
    begin
        // table's OnInsert; act: FindDash
        Cell(0, 3, 2, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 2, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 2, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 2, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_FindSelf()
    begin
        // table's OnInsert; act: FindSelf
        Cell(0, 3, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_T_Transfer()
    begin
        // table's OnInsert; act: Transfer
        Cell(0, 3, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 3, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 3, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 3, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_Init()
    begin
        // table's OnInsert; act: Init
        Cell(0, 3, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_T_InitKey()
    begin
        // table's OnInsert; act: InitKey
        Cell(0, 3, 6, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 6, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 6, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 6, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_KeyOnly()
    begin
        // table's OnInsert; act: KeyOnly
        Cell(0, 3, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 3, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 3, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 3, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_GetExKeyBack()
    begin
        // table's OnInsert; act: GetExKeyBack
        Cell(0, 3, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 3, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 3, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_T_GetExInit()
    begin
        // table's OnInsert; act: GetExInit
        Cell(0, 3, 9, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 9, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 9, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 9, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_T_GetExFailedGet()
    begin
        // table's OnInsert; act: GetExFailedGet
        Cell(0, 3, 10, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 3, 10, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 10, false, 'T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 3, 10, true, 'TM X=EX/mod R=EX/mod;T modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_GetEx()
    begin
        // integration event subscriber; act: GetEx
        Cell(0, 4, 0, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 0, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 0, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 0, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_GetMissing()
    begin
        // integration event subscriber; act: GetMissing
        Cell(0, 4, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 1, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_I_FindDash()
    begin
        // integration event subscriber; act: FindDash
        Cell(0, 4, 2, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 2, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 2, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 2, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_FindSelf()
    begin
        // integration event subscriber; act: FindSelf
        Cell(0, 4, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 3, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_I_Transfer()
    begin
        // integration event subscriber; act: Transfer
        Cell(0, 4, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 4, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 4, 4, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 4, 4, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_Init()
    begin
        // integration event subscriber; act: Init
        Cell(0, 4, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 5, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_I_InitKey()
    begin
        // integration event subscriber; act: InitKey
        Cell(0, 4, 6, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 6, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 6, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 6, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_KeyOnly()
    begin
        // integration event subscriber; act: KeyOnly
        Cell(0, 4, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(0, 4, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 4, 7, false, '|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 4, 7, true, 'TM X=EX/mod R=EX/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_GetExKeyBack()
    begin
        // integration event subscriber; act: GetExKeyBack
        Cell(0, 4, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 4, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 8, false, '|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 4, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_I_GetExInit()
    begin
        // integration event subscriber; act: GetExInit
        Cell(0, 4, 9, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 9, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 9, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 9, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_I_GetExFailedGet()
    begin
        // integration event subscriber; act: GetExFailedGet
        Cell(0, 4, 10, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(0, 4, 10, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 10, false, 'I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 4, 10, true, 'TM X=EX/mod R=EX/mod;I modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_SA_GetEx()
    begin
        // OnAfter subscriber; act: GetEx
        Cell(0, 7, 0, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 0, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 0, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 0, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_GetMissing()
    begin
        // OnAfter subscriber; act: GetMissing
        Cell(0, 7, 1, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(0, 7, 1, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(3, 7, 1, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
        Cell(3, 7, 1, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_FindDash()
    begin
        // OnAfter subscriber; act: FindDash
        Cell(0, 7, 2, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 2, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 2, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 2, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_FindSelf()
    begin
        // OnAfter subscriber; act: FindSelf
        Cell(0, 7, 3, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(0, 7, 3, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(3, 7, 3, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
        Cell(3, 7, 3, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_Transfer()
    begin
        // OnAfter subscriber; act: Transfer
        Cell(0, 7, 4, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 4, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 4, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 4, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_Init()
    begin
        // OnAfter subscriber; act: Init
        Cell(0, 7, 5, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(0, 7, 5, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(3, 7, 5, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
        Cell(3, 7, 5, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_InitKey()
    begin
        // OnAfter subscriber; act: InitKey
        Cell(0, 7, 6, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 6, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 6, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 6, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_KeyOnly()
    begin
        // OnAfter subscriber; act: KeyOnly
        Cell(0, 7, 7, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 7, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 7, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 7, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_GetExKeyBack()
    begin
        // OnAfter subscriber; act: GetExKeyBack
        Cell(0, 7, 8, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(0, 7, 8, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(3, 7, 8, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
        Cell(3, 7, 8, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_GetExInit()
    begin
        // OnAfter subscriber; act: GetExInit
        Cell(0, 7, 9, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 9, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 9, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 9, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_SA_GetExFailedGet()
    begin
        // OnAfter subscriber; act: GetExFailedGet
        Cell(0, 7, 10, false, 'SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(0, 7, 10, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,NEW/buf,OUT/out,;|| returned');
        Cell(3, 7, 10, false, 'SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
        Cell(3, 7, 10, true, 'TM X=EX/mod R=EX/mod;SA modified EX;after R=EX/mod DB=EX/mod,FIRST/first,NEW/buf,;|| returned');
    end;

    [Test]
    procedure ModifyActs_TM_GetEx()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: GetEx
        Cell(0, 8, 0, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 8, 0, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_GetMissing()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: GetMissing
        Cell(0, 8, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 8, 1, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_TM_FindDash()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: FindDash
        Cell(0, 8, 2, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 8, 2, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_FindSelf()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: FindSelf
        Cell(0, 8, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 8, 3, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_TM_Transfer()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: Transfer
        Cell(0, 8, 4, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 8, 4, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_Init()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: Init
        Cell(0, 8, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 8, 5, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_TM_InitKey()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: InitKey
        Cell(0, 8, 6, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 8, 6, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_KeyOnly()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: KeyOnly
        Cell(0, 8, 7, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
        Cell(3, 8, 7, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XNAP Row\\Identification fields and values:\K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_GetExKeyBack()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: GetExKeyBack
        Cell(0, 8, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 8, 8, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XNAP Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure ModifyActs_TM_GetExInit()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: GetExInit
        Cell(0, 8, 9, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 8, 9, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;

    [Test]
    procedure ModifyActs_TM_GetExFailedGet()
    begin
        // the table's OnModify of a Modify(true) in OnInsert; act: GetExFailedGet
        Cell(0, 8, 10, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
        Cell(3, 8, 10, true, 'TM X=NEW/mod R=NEW/mod;TM modified EX;|| The record in table LT XNAP Row already exists. Identification fields and values: K=''EX''');
    end;
}
