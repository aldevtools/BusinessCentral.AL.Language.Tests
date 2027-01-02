// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidActsSourcesObjects.al
// Probe (al-runner issue 6924): where Rec's row version comes from before Row.Insert(true[, true]), and a
//   Rec.Modify() (flag false) or Rec.Modify(true) (flag true) of the table's OnInsert (place 3), of the
//   OnBeforeInsertEvent subscriber (place 1) or of the OnAfterInsertEvent subscriber (place 7).
//   Each log line is a tag, xRec and Rec as K/Val; after "||" stands the error ("returned" when Insert
//   returned). {G} stands for a GUID. Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 80644 "LT XN7S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN7S Log";
        Setup: Codeunit "LT XN7S Setup";

    local procedure Prepare(var Row: Record "LT XN7S Row"; Source: Integer; IdAct: Integer)
    var
        Other: Record "LT XN7S Row";
        Src: Record "LT XN7S Row";
    begin
        Setup.Arm(0, 0, false);
        Other.DeleteAll();
        Clear(Row);
        Other.Init();
        Other.K := 'EX';
        Other.Val := 'ex';
        Other.Insert();
        Other.Init();
        Other.K := 'OUT';
        Other.Val := 'out';
        Other.Insert();
        case Source of
            0:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                end;
            1:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Row.Init();
                end;
            2:
                begin
                    Row.Get('OUT');
                    Row.Modify();
                end;
            3:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Row.Modify();
                end;
            4:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Row.Rename('REN');
                end;
            5:
                begin
                    Row.Get('OUT');
                    Row.Rename('REN');
                end;
            6:
                begin
                    Row.Get('OUT');
                end;
            7:
                begin
                    Row.SetRange(K, 'OUT');
                    Row.FindFirst();
                    Row.Reset();
                end;
            8:
                begin
                    Src.K := 'FIRST';
                    Src.Val := 'first';
                    Src.Insert();
                    Row.Copy(Src);
                end;
            9:
                begin
                    Src.K := 'FIRST';
                    Src.Val := 'first';
                    Src.Insert();
                    Row := Src;
                end;
            10:
                begin
                    Src.Get('OUT');
                    Row.Copy(Src);
                end;
            11:
                begin
                    Src.Get('OUT');
                    Row := Src;
                end;
            12:
                begin
                    Src.K := 'FIRST';
                    Src.Val := 'first';
                    Src.Insert();
                    Row.TransferFields(Src);
                end;
            13:
                begin
                    Src.Get('OUT');
                    Row.TransferFields(Src);
                end;
            14:
                begin
                    Row.Get('OUT');
                    Src.Get('EX');
                    Row.TransferFields(Src, false);
                end;
            15:
                begin
                    Src.Get('OUT');
                    Row.TransferFields(Src, false);
                end;
            16:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Row.Delete();
                end;
            17:
                begin
                    Row.Get('OUT');
                    Row.Delete();
                end;
            18:
                begin
                    Row.Get('OUT');
                    Clear(Row);
                end;
            19:
                begin
                    Row.Get('OUT');
                    Src.Get('EX');
                    Row.TransferFields(Src);
                end;
            20:
                begin
                    Row.K := 'FIRST';
                    Row.Val := 'first';
                    Row.Insert();
                    Src.Get('OUT');
                    Row.TransferFields(Src);
                end;
        end;
        Row.K := 'NEW';
        Row.Val := 'buf';
        Row.Qty := 5;
        case IdAct of
            0:
                begin
                end;
            1:
                begin
                    Clear(Row.SystemId);
                end;
            2:
                begin
                    Row.SystemId := CreateGuid();
                end;
            3:
                begin
                    Other.Get('EX');
                    Row.SystemId := Other.SystemId;
                end;
        end;
        Log.Reset();
    end;

    local procedure After(var Row: Record "LT XN7S Row")
    var
        Chk: Record "LT XN7S Row";
        Rows: Text;
    begin
        if Chk.FindSet() then
            repeat
                Rows += Chk.K + '/' + Chk.Val + ',';
            until Chk.Next() = 0;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3', Row.K, Row.Val, Rows));
    end;

    local procedure Masked(Message: Text): Text
    var
        Start: Integer;
    begin
        Start := StrPos(Message, '{');
        if Start = 0 then
            exit(Message);
        exit(CopyStr(Message, 1, Start - 1) + '{G}' + CopyStr(Message, Start + 38));
    end;

    local procedure Cell(Source: Integer; IdAct: Integer; Place: Integer; Flag: Boolean; WithId: Boolean; Want: Text)
    var
        Row: Record "LT XN7S Row";
        Got: Text;
    begin
        Prepare(Row, Source, IdAct);
        Setup.Arm(Place, 0, Flag);
        asserterror
        begin
            if WithId then
                Row.Insert(true, true)
            else
                Row.Insert(true);
            After(Row);
            Error('returned');
        end;
        Got := Log.Dump() + '|| ' + Masked(GetLastErrorText());
        if Got <> Want then
            Error('source %1, id %2, place %3, flag %4, WithId %5: GOT %6', Source, IdAct, Place, Flag, WithId, Got);
    end;

    [Test]
    procedure SidSources_OwnIns_Keep_T()
    begin
        Cell(0, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Keep_SB()
    begin
        Cell(0, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(0, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Keep_SA()
    begin
        Cell(0, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(0, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(0, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnIns_Clear_T()
    begin
        Cell(0, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Clear_SB()
    begin
        Cell(0, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Clear_SA()
    begin
        Cell(0, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnIns_New_T()
    begin
        Cell(0, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_New_SB()
    begin
        Cell(0, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_New_SA()
    begin
        Cell(0, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnIns_Taken_T()
    begin
        Cell(0, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Taken_SB()
    begin
        Cell(0, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(0, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnIns_Taken_SA()
    begin
        Cell(0, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(0, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(0, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(0, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Keep_T()
    begin
        Cell(1, 0, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Keep_SB()
    begin
        Cell(1, 0, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Keep_SA()
    begin
        Cell(1, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Clear_T()
    begin
        Cell(1, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Clear_SB()
    begin
        Cell(1, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Clear_SA()
    begin
        Cell(1, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsInit_New_T()
    begin
        Cell(1, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_New_SB()
    begin
        Cell(1, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_New_SA()
    begin
        Cell(1, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Taken_T()
    begin
        Cell(1, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Taken_SB()
    begin
        Cell(1, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(1, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsInit_Taken_SA()
    begin
        Cell(1, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(1, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(1, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(1, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Keep_T()
    begin
        Cell(2, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Keep_SB()
    begin
        Cell(2, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Keep_SA()
    begin
        Cell(2, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(2, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(2, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Clear_T()
    begin
        Cell(2, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Clear_SB()
    begin
        Cell(2, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Clear_SA()
    begin
        Cell(2, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetMod_New_T()
    begin
        Cell(2, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_New_SB()
    begin
        Cell(2, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_New_SA()
    begin
        Cell(2, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Taken_T()
    begin
        Cell(2, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Taken_SB()
    begin
        Cell(2, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(2, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetMod_Taken_SA()
    begin
        Cell(2, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(2, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(2, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(2, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Keep_T()
    begin
        Cell(3, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Keep_SB()
    begin
        Cell(3, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Keep_SA()
    begin
        Cell(3, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(3, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(3, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Clear_T()
    begin
        Cell(3, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Clear_SB()
    begin
        Cell(3, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Clear_SA()
    begin
        Cell(3, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsMod_New_T()
    begin
        Cell(3, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_New_SB()
    begin
        Cell(3, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_New_SA()
    begin
        Cell(3, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Taken_T()
    begin
        Cell(3, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Taken_SB()
    begin
        Cell(3, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(3, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsMod_Taken_SA()
    begin
        Cell(3, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(3, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(3, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(3, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Keep_T()
    begin
        Cell(4, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Keep_SB()
    begin
        Cell(4, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(4, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Keep_SA()
    begin
        Cell(4, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(4, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(4, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Clear_T()
    begin
        Cell(4, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Clear_SB()
    begin
        Cell(4, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Clear_SA()
    begin
        Cell(4, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsRen_New_T()
    begin
        Cell(4, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_New_SB()
    begin
        Cell(4, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_New_SA()
    begin
        Cell(4, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Taken_T()
    begin
        Cell(4, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Taken_SB()
    begin
        Cell(4, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(4, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnInsRen_Taken_SA()
    begin
        Cell(4, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(4, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
        Cell(4, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(4, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,REN/first,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Keep_T()
    begin
        Cell(5, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Keep_SB()
    begin
        Cell(5, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(5, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Keep_SA()
    begin
        Cell(5, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(5, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(5, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Clear_T()
    begin
        Cell(5, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Clear_SB()
    begin
        Cell(5, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Clear_SA()
    begin
        Cell(5, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetRen_New_T()
    begin
        Cell(5, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_New_SB()
    begin
        Cell(5, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_New_SA()
    begin
        Cell(5, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Taken_T()
    begin
        Cell(5, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Taken_SB()
    begin
        Cell(5, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(5, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_OwnGetRen_Taken_SA()
    begin
        Cell(5, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(5, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
        Cell(5, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(5, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,REN/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Get_Keep_T()
    begin
        Cell(6, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(6, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(6, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Keep_SB()
    begin
        Cell(6, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(6, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(6, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Keep_SA()
    begin
        Cell(6, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(6, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(6, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Get_Clear_T()
    begin
        Cell(6, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Clear_SB()
    begin
        Cell(6, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Clear_SA()
    begin
        Cell(6, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Get_New_T()
    begin
        Cell(6, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_New_SB()
    begin
        Cell(6, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_New_SA()
    begin
        Cell(6, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Get_Taken_T()
    begin
        Cell(6, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Taken_SB()
    begin
        Cell(6, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(6, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Get_Taken_SA()
    begin
        Cell(6, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(6, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(6, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(6, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Find_Keep_T()
    begin
        Cell(7, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(7, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(7, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Keep_SB()
    begin
        Cell(7, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(7, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(7, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Keep_SA()
    begin
        Cell(7, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(7, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(7, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Find_Clear_T()
    begin
        Cell(7, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Clear_SB()
    begin
        Cell(7, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Clear_SA()
    begin
        Cell(7, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Find_New_T()
    begin
        Cell(7, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_New_SB()
    begin
        Cell(7, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_New_SA()
    begin
        Cell(7, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_Find_Taken_T()
    begin
        Cell(7, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Taken_SB()
    begin
        Cell(7, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(7, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_Find_Taken_SA()
    begin
        Cell(7, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(7, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(7, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(7, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyIns_Keep_T()
    begin
        Cell(8, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(8, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(8, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Keep_SB()
    begin
        Cell(8, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(8, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(8, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Keep_SA()
    begin
        Cell(8, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(8, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(8, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyIns_Clear_T()
    begin
        Cell(8, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Clear_SB()
    begin
        Cell(8, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Clear_SA()
    begin
        Cell(8, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyIns_New_T()
    begin
        Cell(8, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_New_SB()
    begin
        Cell(8, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_New_SA()
    begin
        Cell(8, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyIns_Taken_T()
    begin
        Cell(8, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Taken_SB()
    begin
        Cell(8, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(8, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyIns_Taken_SA()
    begin
        Cell(8, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(8, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(8, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(8, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgIns_Keep_T()
    begin
        Cell(9, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(9, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(9, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Keep_SB()
    begin
        Cell(9, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(9, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(9, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Keep_SA()
    begin
        Cell(9, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(9, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(9, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgIns_Clear_T()
    begin
        Cell(9, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Clear_SB()
    begin
        Cell(9, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Clear_SA()
    begin
        Cell(9, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgIns_New_T()
    begin
        Cell(9, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_New_SB()
    begin
        Cell(9, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_New_SA()
    begin
        Cell(9, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgIns_Taken_T()
    begin
        Cell(9, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Taken_SB()
    begin
        Cell(9, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(9, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgIns_Taken_SA()
    begin
        Cell(9, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(9, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(9, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(9, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyGet_Keep_T()
    begin
        Cell(10, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(10, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(10, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Keep_SB()
    begin
        Cell(10, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(10, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(10, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Keep_SA()
    begin
        Cell(10, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(10, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(10, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyGet_Clear_T()
    begin
        Cell(10, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Clear_SB()
    begin
        Cell(10, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Clear_SA()
    begin
        Cell(10, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyGet_New_T()
    begin
        Cell(10, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_New_SB()
    begin
        Cell(10, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_New_SA()
    begin
        Cell(10, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_CopyGet_Taken_T()
    begin
        Cell(10, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Taken_SB()
    begin
        Cell(10, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(10, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_CopyGet_Taken_SA()
    begin
        Cell(10, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(10, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(10, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(10, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgGet_Keep_T()
    begin
        Cell(11, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(11, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(11, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Keep_SB()
    begin
        Cell(11, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(11, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(11, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Keep_SA()
    begin
        Cell(11, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(11, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(11, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgGet_Clear_T()
    begin
        Cell(11, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Clear_SB()
    begin
        Cell(11, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Clear_SA()
    begin
        Cell(11, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgGet_New_T()
    begin
        Cell(11, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_New_SB()
    begin
        Cell(11, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_New_SA()
    begin
        Cell(11, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_AsgGet_Taken_T()
    begin
        Cell(11, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Taken_SB()
    begin
        Cell(11, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(11, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_AsgGet_Taken_SA()
    begin
        Cell(11, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(11, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(11, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(11, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Keep_T()
    begin
        Cell(12, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Keep_SB()
    begin
        Cell(12, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Keep_SA()
    begin
        Cell(12, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Clear_T()
    begin
        Cell(12, 1, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Clear_SB()
    begin
        Cell(12, 1, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Clear_SA()
    begin
        Cell(12, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyIns_New_T()
    begin
        Cell(12, 2, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_New_SB()
    begin
        Cell(12, 2, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_New_SA()
    begin
        Cell(12, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Taken_T()
    begin
        Cell(12, 3, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Taken_SB()
    begin
        Cell(12, 3, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(12, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyIns_Taken_SA()
    begin
        Cell(12, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(12, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(12, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(12, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Keep_T()
    begin
        Cell(13, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Keep_SB()
    begin
        Cell(13, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Keep_SA()
    begin
        Cell(13, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Clear_T()
    begin
        Cell(13, 1, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Clear_SB()
    begin
        Cell(13, 1, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Clear_SA()
    begin
        Cell(13, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyGet_New_T()
    begin
        Cell(13, 2, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_New_SB()
    begin
        Cell(13, 2, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_New_SA()
    begin
        Cell(13, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Taken_T()
    begin
        Cell(13, 3, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Taken_SB()
    begin
        Cell(13, 3, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(13, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfKeyGet_Taken_SA()
    begin
        Cell(13, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(13, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(13, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(13, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Keep_T()
    begin
        Cell(14, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(14, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(14, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Keep_SB()
    begin
        Cell(14, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(14, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(14, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Keep_SA()
    begin
        Cell(14, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(14, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(14, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Clear_T()
    begin
        Cell(14, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Clear_SB()
    begin
        Cell(14, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Clear_SA()
    begin
        Cell(14, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_New_T()
    begin
        Cell(14, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_New_SB()
    begin
        Cell(14, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_New_SA()
    begin
        Cell(14, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Taken_T()
    begin
        Cell(14, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Taken_SB()
    begin
        Cell(14, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(14, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyOverGet_Taken_SA()
    begin
        Cell(14, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(14, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(14, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(14, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Keep_T()
    begin
        Cell(15, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Keep_SB()
    begin
        Cell(15, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Keep_SA()
    begin
        Cell(15, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Clear_T()
    begin
        Cell(15, 1, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Clear_SB()
    begin
        Cell(15, 1, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Clear_SA()
    begin
        Cell(15, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_New_T()
    begin
        Cell(15, 2, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_New_SB()
    begin
        Cell(15, 2, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_New_SA()
    begin
        Cell(15, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Taken_T()
    begin
        Cell(15, 3, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Taken_SB()
    begin
        Cell(15, 3, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(15, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_TfNoKeyFresh_Taken_SA()
    begin
        Cell(15, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(15, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(15, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(15, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_DelIns_Keep_T()
    begin
        Cell(16, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(16, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(16, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Keep_SB()
    begin
        Cell(16, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(16, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(16, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Keep_SA()
    begin
        Cell(16, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_DelIns_Clear_T()
    begin
        Cell(16, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Clear_SB()
    begin
        Cell(16, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Clear_SA()
    begin
        Cell(16, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_DelIns_New_T()
    begin
        Cell(16, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_New_SB()
    begin
        Cell(16, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_New_SA()
    begin
        Cell(16, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_DelIns_Taken_T()
    begin
        Cell(16, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Taken_SB()
    begin
        Cell(16, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(16, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelIns_Taken_SA()
    begin
        Cell(16, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(16, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(16, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(16, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_DelGet_Keep_T()
    begin
        Cell(17, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(17, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(17, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Keep_SB()
    begin
        Cell(17, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(17, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(17, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Keep_SA()
    begin
        Cell(17, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
    end;

    [Test]
    procedure SidSources_DelGet_Clear_T()
    begin
        Cell(17, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Clear_SB()
    begin
        Cell(17, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Clear_SA()
    begin
        Cell(17, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
    end;

    [Test]
    procedure SidSources_DelGet_New_T()
    begin
        Cell(17, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_New_SB()
    begin
        Cell(17, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_New_SA()
    begin
        Cell(17, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
    end;

    [Test]
    procedure SidSources_DelGet_Taken_T()
    begin
        Cell(17, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Taken_SB()
    begin
        Cell(17, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(17, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_DelGet_Taken_SA()
    begin
        Cell(17, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(17, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
        Cell(17, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(17, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,;|| returned');
    end;

    [Test]
    procedure SidSources_GetClear_Keep_T()
    begin
        Cell(18, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Keep_SB()
    begin
        Cell(18, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Keep_SA()
    begin
        Cell(18, 0, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetClear_Clear_T()
    begin
        Cell(18, 1, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Clear_SB()
    begin
        Cell(18, 1, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Clear_SA()
    begin
        Cell(18, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetClear_New_T()
    begin
        Cell(18, 2, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_New_SB()
    begin
        Cell(18, 2, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_New_SA()
    begin
        Cell(18, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetClear_Taken_T()
    begin
        Cell(18, 3, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 3, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Taken_SB()
    begin
        Cell(18, 3, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 1, false, false, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(18, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetClear_Taken_SA()
    begin
        Cell(18, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(18, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(18, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(18, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetTfKey_Keep_T()
    begin
        Cell(19, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(19, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(19, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Keep_SB()
    begin
        Cell(19, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(19, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(19, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Keep_SA()
    begin
        Cell(19, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(19, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(19, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetTfKey_Clear_T()
    begin
        Cell(19, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Clear_SB()
    begin
        Cell(19, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Clear_SA()
    begin
        Cell(19, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetTfKey_New_T()
    begin
        Cell(19, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_New_SB()
    begin
        Cell(19, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_New_SA()
    begin
        Cell(19, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_GetTfKey_Taken_T()
    begin
        Cell(19, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Taken_SB()
    begin
        Cell(19, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(19, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_GetTfKey_Taken_SA()
    begin
        Cell(19, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(19, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
        Cell(19, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(19, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_InsTfKey_Keep_T()
    begin
        Cell(20, 0, 3, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(20, 0, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 0, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(20, 0, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Keep_SB()
    begin
        Cell(20, 0, 1, false, true, '|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(20, 0, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 0, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| The LT XN7S Row does not exist. Identification fields and values: K=''NEW''');
        Cell(20, 0, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Keep_SA()
    begin
        Cell(20, 0, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(20, 0, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 0, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(20, 0, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_InsTfKey_Clear_T()
    begin
        Cell(20, 1, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Clear_SB()
    begin
        Cell(20, 1, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 1, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Clear_SA()
    begin
        Cell(20, 1, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 1, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 1, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 1, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_InsTfKey_New_T()
    begin
        Cell(20, 2, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_New_SB()
    begin
        Cell(20, 2, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 2, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_New_SA()
    begin
        Cell(20, 2, 7, false, true, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 2, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 2, 7, true, true, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 2, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;

    [Test]
    procedure SidSources_InsTfKey_Taken_T()
    begin
        Cell(20, 3, 3, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 3, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 3, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 3, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Taken_SB()
    begin
        Cell(20, 3, 1, false, true, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 1, false, false, '|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 1, true, true, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
        Cell(20, 3, 1, true, false, 'TM X=NEW/mod R=NEW/mod;|| You cannot change the value of the SystemId field.\\Table: LT XN7S Row\\Identification fields and values:\K=''NEW''');
    end;

    [Test]
    procedure SidSources_InsTfKey_Taken_SA()
    begin
        Cell(20, 3, 7, false, true, '|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(20, 3, 7, false, false, 'SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
        Cell(20, 3, 7, true, true, 'TM X=NEW/mod R=NEW/mod;|| There is already a record in table LT XN7S Row that has the same values in a unique index for the following fields: System ID=''{G}''');
        Cell(20, 3, 7, true, false, 'TM X=NEW/mod R=NEW/mod;SA modified NEW;after R=NEW/mod DB=EX/ex,FIRST/first,NEW/mod,OUT/out,;|| returned');
    end;
}
