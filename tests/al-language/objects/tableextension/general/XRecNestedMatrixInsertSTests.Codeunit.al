// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixInsertSObjects.al
// Probe (al-runner issue 6924): Insert of a record, with one act inside it. The full product of RunTrigger,
//   how the variable got its row (GetOther, GetSame, Get then Delete, own Insert then Init with a new key),
//   place (static subscribers and triggers), a write of Rec.Val before the reader or not, and the reader
//   (table procedure on Rec reading xRec, OnValidate through Rec.Validate, Rec.Modify(), Rec.Modify(true)).
// Each log line is a tag, xRec and Rec as K/Val; "after" is Rec and the stored row once the call returned;
//   after "||" stands the error. Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 76995 "LT XN5SI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN5SI Log";
        Setup: Codeunit "LT XN5SI Setup";
    local procedure Prepare(var Row: Record "LT XN5SI Row"; Source: Integer)
    var
        Other: Record "LT XN5SI Row";
    begin
        Setup.Arm(0, 0, false);
        Other.DeleteAll();
        Clear(Row);
        case Source of
            0:
                begin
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
                    Other.K := 'NEW';
                    Other.Val := 'stored';
                    Other.Insert();
                    Row.Get('NEW');
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
            2:
                begin
                    Other.Init();
                    Other.K := 'NEW';
                    Other.Val := 'stored';
                    Other.Insert();
                    Row.Get('NEW');
                    Row.Delete();
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
            3:
                begin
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

    local procedure After(var Row: Record "LT XN5SI Row")
    var
        Chk: Record "LT XN5SI Row";
    begin
        if Chk.Get(Row.K) then;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3/%4', Row.K, Row.Val, Chk.K, Chk.Val));
    end;

    local procedure Cell(Source: Integer; Place: Integer; Writes: Boolean; Reader: Integer; RunTrigger: Boolean; Kind: Integer; Want: Text)
    var
        Row: Record "LT XN5SI Row";
        Got: Text;
    begin
        Prepare(Row, Source);
        Setup.Arm(Place, Reader, Writes);
        case Kind of
            0:
                begin
                    Row.Insert(RunTrigger);
                    After(Row);
                    Got := Log.Dump();
                end;
            1:
                begin
                    asserterror Row.Insert(RunTrigger);
                    Got := GetLastErrorText();
                end;
            2:
                begin
                    asserterror
                    begin
                        Row.Insert(RunTrigger);
                        After(Row);
                        Error('returned');
                    end;
                    Got := Log.Dump() + '|| ' + GetLastErrorText();
                end;
        end;
        if Got <> Want then
            Error('source %1, writes %2: GOT %3', Source, Writes, Got);
    end;

    [Test]
    procedure InsertTrue_SB_Proc()
    begin
        // OnBefore subscriber; static; reader: Proc.
        Cell(0, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 1, true, 1, true, 2, 'PSB X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 1, false, 1, true, 2, 'PSB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SB_Validate()
    begin
        // OnBefore subscriber; static; reader: Validate.
        Cell(0, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 1, true, 2, true, 2, 'VSB X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 1, false, 2, true, 2, 'VSB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SB_Modify()
    begin
        // OnBefore subscriber; static; reader: Modify.
        Cell(0, 1, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, true, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, false, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_SB_ModifyTrue()
    begin
        // OnBefore subscriber; static; reader: ModifyTrue.
        Cell(0, 1, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_EB_Proc()
    begin
        // extension's OnBefore trigger; static; reader: Proc.
        Cell(0, 2, true, 1, true, 0, 'PEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 2, false, 1, true, 0, 'PEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 2, true, 1, true, 2, 'PEB X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 2, false, 1, true, 2, 'PEB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 2, true, 1, true, 0, 'PEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 2, false, 1, true, 0, 'PEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 2, true, 1, true, 0, 'PEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 2, false, 1, true, 0, 'PEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_EB_Validate()
    begin
        // extension's OnBefore trigger; static; reader: Validate.
        Cell(0, 2, true, 2, true, 0, 'VEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 2, false, 2, true, 0, 'VEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 2, true, 2, true, 2, 'VEB X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 2, false, 2, true, 2, 'VEB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 2, true, 2, true, 0, 'VEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 2, false, 2, true, 0, 'VEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 2, true, 2, true, 0, 'VEB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 2, false, 2, true, 0, 'VEB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_EB_Modify()
    begin
        // extension's OnBefore trigger; static; reader: Modify.
        Cell(0, 2, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, true, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, false, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_EB_ModifyTrue()
    begin
        // extension's OnBefore trigger; static; reader: ModifyTrue.
        Cell(0, 2, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_T_Proc()
    begin
        // table's trigger; static; reader: Proc.
        Cell(0, 3, true, 1, true, 0, 'PT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 3, false, 1, true, 0, 'PT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 3, true, 1, true, 2, 'PT X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 3, false, 1, true, 2, 'PT X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 3, true, 1, true, 0, 'PT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 3, false, 1, true, 0, 'PT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 3, true, 1, true, 0, 'PT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 3, false, 1, true, 0, 'PT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_T_Validate()
    begin
        // table's trigger; static; reader: Validate.
        Cell(0, 3, true, 2, true, 0, 'VT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 3, false, 2, true, 0, 'VT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 3, true, 2, true, 2, 'VT X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 3, false, 2, true, 2, 'VT X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 3, true, 2, true, 0, 'VT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 3, false, 2, true, 0, 'VT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 3, true, 2, true, 0, 'VT X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 3, false, 2, true, 0, 'VT X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_T_Modify()
    begin
        // table's trigger; static; reader: Modify.
        Cell(0, 3, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, true, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, false, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_T_ModifyTrue()
    begin
        // table's trigger; static; reader: ModifyTrue.
        Cell(0, 3, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_I_Proc()
    begin
        // integration event subscriber; static; reader: Proc.
        Cell(0, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 4, true, 1, true, 2, 'PI X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 4, false, 1, true, 2, 'PI X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_I_Validate()
    begin
        // integration event subscriber; static; reader: Validate.
        Cell(0, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 4, true, 2, true, 2, 'VI X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 4, false, 2, true, 2, 'VI X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_I_Modify()
    begin
        // integration event subscriber; static; reader: Modify.
        Cell(0, 4, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 4, true, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 4, false, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 4, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 4, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_I_ModifyTrue()
    begin
        // integration event subscriber; static; reader: ModifyTrue.
        Cell(0, 4, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 4, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 4, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 4, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 4, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 4, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 4, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_E_Proc()
    begin
        // extension's On trigger; static; reader: Proc.
        Cell(0, 5, true, 1, true, 0, 'PE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 5, false, 1, true, 0, 'PE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 5, true, 1, true, 2, 'PE X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 5, false, 1, true, 2, 'PE X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 5, true, 1, true, 0, 'PE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 5, false, 1, true, 0, 'PE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 5, true, 1, true, 0, 'PE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 5, false, 1, true, 0, 'PE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_E_Validate()
    begin
        // extension's On trigger; static; reader: Validate.
        Cell(0, 5, true, 2, true, 0, 'VE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 5, false, 2, true, 0, 'VE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 5, true, 2, true, 2, 'VE X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 5, false, 2, true, 2, 'VE X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 5, true, 2, true, 0, 'VE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 5, false, 2, true, 0, 'VE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 5, true, 2, true, 0, 'VE X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 5, false, 2, true, 0, 'VE X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_E_Modify()
    begin
        // extension's On trigger; static; reader: Modify.
        Cell(0, 5, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 5, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 5, true, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 5, false, 3, true, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 5, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 5, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 5, true, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 5, false, 3, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_E_ModifyTrue()
    begin
        // extension's On trigger; static; reader: ModifyTrue.
        Cell(0, 5, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 5, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 5, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 5, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 5, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 5, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 5, true, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 5, false, 4, true, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertTrue_EA_Proc()
    begin
        // extension's OnAfter trigger; static; reader: Proc.
        Cell(0, 6, true, 1, true, 0, 'PEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 6, false, 1, true, 0, 'PEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 6, true, 1, true, 2, 'PEA X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 6, false, 1, true, 2, 'PEA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 6, true, 1, true, 0, 'PEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 6, false, 1, true, 0, 'PEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 6, true, 1, true, 0, 'PEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 6, false, 1, true, 0, 'PEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_EA_Validate()
    begin
        // extension's OnAfter trigger; static; reader: Validate.
        Cell(0, 6, true, 2, true, 0, 'VEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 6, false, 2, true, 0, 'VEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 6, true, 2, true, 2, 'VEA X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 6, false, 2, true, 2, 'VEA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 6, true, 2, true, 0, 'VEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 6, false, 2, true, 0, 'VEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 6, true, 2, true, 0, 'VEA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 6, false, 2, true, 0, 'VEA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_EA_Modify()
    begin
        // extension's OnAfter trigger; static; reader: Modify.
        Cell(0, 6, true, 3, true, 0, 'EA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 6, false, 3, true, 0, 'EA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 6, true, 3, true, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 6, false, 3, true, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 6, true, 3, true, 0, 'EA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 6, false, 3, true, 0, 'EA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 6, true, 3, true, 0, 'EA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 6, false, 3, true, 0, 'EA modified;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_EA_ModifyTrue()
    begin
        // extension's OnAfter trigger; static; reader: ModifyTrue.
        Cell(0, 6, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;EA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 6, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;EA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 6, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 6, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 6, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;EA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 6, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;EA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 6, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;EA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 6, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;EA modified true;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SA_Proc()
    begin
        // OnAfter subscriber; static; reader: Proc.
        Cell(0, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 1, true, 2, 'PSA X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 1, true, 2, 'PSA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SA_Validate()
    begin
        // OnAfter subscriber; static; reader: Validate.
        Cell(0, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 2, true, 2, 'VSA X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 2, true, 2, 'VSA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SA_Modify()
    begin
        // OnAfter subscriber; static; reader: Modify.
        Cell(0, 7, true, 3, true, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 7, false, 3, true, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 3, true, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 3, true, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 3, true, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 7, false, 3, true, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 3, true, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 7, false, 3, true, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertTrue_SA_ModifyTrue()
    begin
        // OnAfter subscriber; static; reader: ModifyTrue.
        Cell(0, 7, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 7, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 7, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 7, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SB_Proc()
    begin
        // OnBefore subscriber; static; reader: Proc.
        Cell(0, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 1, true, 1, false, 2, 'PSB X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 1, false, 1, false, 2, 'PSB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SB_Validate()
    begin
        // OnBefore subscriber; static; reader: Validate.
        Cell(0, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 1, true, 2, false, 2, 'VSB X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 1, false, 2, false, 2, 'VSB X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SB_Modify()
    begin
        // OnBefore subscriber; static; reader: Modify.
        Cell(0, 1, true, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, false, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, true, 3, false, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, false, 3, false, 2, '|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, true, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, false, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, true, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, false, 3, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertFalse_SB_ModifyTrue()
    begin
        // OnBefore subscriber; static; reader: ModifyTrue.
        Cell(0, 1, true, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, false, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, true, 4, false, 2, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, false, 4, false, 2, 'TM X=NEW/buf R=NEW/buf;|| You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, true, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, false, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, true, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, false, 4, false, 1, 'You cannot change the value of the SystemId field.\\Table: LT XN5SI Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure InsertFalse_SA_Proc()
    begin
        // OnAfter subscriber; static; reader: Proc.
        Cell(0, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 1, false, 2, 'PSA X=NEW/buf R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 1, false, 2, 'PSA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SA_Validate()
    begin
        // OnAfter subscriber; static; reader: Validate.
        Cell(0, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(0, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 2, false, 2, 'VSA X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 2, false, 2, 'VSA X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(2, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=NEW/buf;');
        Cell(3, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SA_Modify()
    begin
        // OnAfter subscriber; static; reader: Modify.
        Cell(0, 7, true, 3, false, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 7, false, 3, false, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 3, false, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 3, false, 2, '|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 3, false, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 7, false, 3, false, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 3, false, 0, 'SA modified;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 7, false, 3, false, 0, 'SA modified;after R=NEW/buf DB=NEW/buf;');
    end;

    [Test]
    procedure InsertFalse_SA_ModifyTrue()
    begin
        // OnAfter subscriber; static; reader: ModifyTrue.
        Cell(0, 7, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(0, 7, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(1, 7, true, 4, false, 2, 'TM X=NEW/mod R=NEW/mod;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 4, false, 2, 'TM X=NEW/buf R=NEW/buf;|| The record in table LT XN5SI Row already exists. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(2, 7, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
        Cell(3, 7, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SA modified true;after R=NEW/mod DB=NEW/mod;');
        Cell(3, 7, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SA modified true;after R=NEW/buf DB=NEW/buf;');
    end;
}
