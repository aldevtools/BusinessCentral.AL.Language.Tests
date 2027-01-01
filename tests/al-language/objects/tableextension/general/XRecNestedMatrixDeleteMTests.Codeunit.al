// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixDeleteMObjects.al
// Probe (al-runner issue 6924): Delete of a record, with one act inside it. The full product of RunTrigger,
//   how the variable got its row (GetOther, GetSame, Get then Delete, own Insert then Init with a new key),
//   place (manually bound subscribers), a write of Rec.Val before the reader or not, and the reader
//   (table procedure on Rec reading xRec, OnValidate through Rec.Validate, Rec.Modify(), Rec.Modify(true)).
// Each log line is a tag, xRec and Rec as K/Val; "after" is Rec and the stored row once the call returned;
//   after "||" stands the error. Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 77011 "LT XN5MD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XN5MD Log";
        Setup: Codeunit "LT XN5MD Setup";
    local procedure Prepare(var Row: Record "LT XN5MD Row"; Source: Integer)
    var
        Other: Record "LT XN5MD Row";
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
                    Other.Init();
                    Other.K := 'NEW';
                    Other.Val := 'stored';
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
                    Row.Insert();
                    Row.Val := 'buf';
                    Row.Qty := 5;
                end;
            3:
                begin
                    Other.Init();
                    Other.K := 'NEW';
                    Other.Val := 'stored';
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

    local procedure After(var Row: Record "LT XN5MD Row")
    var
        Chk: Record "LT XN5MD Row";
    begin
        if Chk.Get(Row.K) then;
        Log.Note(StrSubstNo('after R=%1/%2 DB=%3/%4', Row.K, Row.Val, Chk.K, Chk.Val));
    end;

    local procedure Cell(Source: Integer; Place: Integer; Writes: Boolean; Reader: Integer; RunTrigger: Boolean; Kind: Integer; Want: Text)
    var
        Row: Record "LT XN5MD Row";
        Subs: Codeunit "LT XN5MD Subs";
        Got: Text;
    begin
        Prepare(Row, Source);
        BindSubscription(Subs);
        Setup.Arm(Place, Reader, Writes);
        case Kind of
            0:
                begin
                    Row.Delete(RunTrigger);
                    After(Row);
                    Got := Log.Dump();
                end;
            1:
                begin
                    asserterror Row.Delete(RunTrigger);
                    Got := GetLastErrorText();
                end;
            2:
                begin
                    asserterror
                    begin
                        Row.Delete(RunTrigger);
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
    procedure DeleteTrue_SB_Proc()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Proc.
        Cell(0, 1, true, 1, true, 2, 'PSB X=NEW/buf R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 1, false, 1, true, 2, 'PSB X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 1, true, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 1, true, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SB_Validate()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Validate.
        Cell(0, 1, true, 2, true, 2, 'VSB X=NEW/mod R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 1, false, 2, true, 2, 'VSB X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 2, true, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 2, true, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SB_Modify()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Modify.
        Cell(0, 1, true, 3, true, 2, 'SB modified;after R=NEW/mod DB=/;|| returned');
        Cell(0, 1, false, 3, true, 2, 'SB modified;after R=NEW/buf DB=/;|| returned');
        Cell(1, 1, true, 3, true, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 3, true, 0, 'SB modified;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 3, true, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 3, true, 0, 'SB modified;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 3, true, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 3, true, 0, 'SB modified;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SB_ModifyTrue()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: ModifyTrue.
        Cell(0, 1, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;|| returned');
        Cell(0, 1, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;|| returned');
        Cell(1, 1, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_I_Proc()
    begin
        // integration event subscriber; manually bound subscribers; reader: Proc.
        Cell(0, 4, true, 1, true, 2, 'PI X=NEW/buf R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 4, false, 1, true, 2, 'PI X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 4, true, 1, true, 0, 'PI X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 4, false, 1, true, 0, 'PI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_I_Validate()
    begin
        // integration event subscriber; manually bound subscribers; reader: Validate.
        Cell(0, 4, true, 2, true, 2, 'VI X=NEW/mod R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 4, false, 2, true, 2, 'VI X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 4, true, 2, true, 0, 'VI X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 4, false, 2, true, 0, 'VI X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_I_Modify()
    begin
        // integration event subscriber; manually bound subscribers; reader: Modify.
        Cell(0, 4, true, 3, true, 2, 'I modified;after R=NEW/mod DB=/;|| returned');
        Cell(0, 4, false, 3, true, 2, 'I modified;after R=NEW/buf DB=/;|| returned');
        Cell(1, 4, true, 3, true, 0, 'I modified;after R=NEW/mod DB=/;');
        Cell(1, 4, false, 3, true, 0, 'I modified;after R=NEW/buf DB=/;');
        Cell(2, 4, true, 3, true, 0, 'I modified;after R=NEW/mod DB=/;');
        Cell(2, 4, false, 3, true, 0, 'I modified;after R=NEW/buf DB=/;');
        Cell(3, 4, true, 3, true, 0, 'I modified;after R=NEW/mod DB=/;');
        Cell(3, 4, false, 3, true, 0, 'I modified;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_I_ModifyTrue()
    begin
        // integration event subscriber; manually bound subscribers; reader: ModifyTrue.
        Cell(0, 4, true, 4, true, 2, 'TM X=NEW/mod R=NEW/mod;I modified true;after R=NEW/mod DB=/;|| returned');
        Cell(0, 4, false, 4, true, 2, 'TM X=NEW/buf R=NEW/buf;I modified true;after R=NEW/buf DB=/;|| returned');
        Cell(1, 4, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;I modified true;after R=NEW/mod DB=/;');
        Cell(1, 4, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;I modified true;after R=NEW/buf DB=/;');
        Cell(2, 4, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;I modified true;after R=NEW/mod DB=/;');
        Cell(2, 4, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;I modified true;after R=NEW/buf DB=/;');
        Cell(3, 4, true, 4, true, 0, 'TM X=NEW/mod R=NEW/mod;I modified true;after R=NEW/mod DB=/;');
        Cell(3, 4, false, 4, true, 0, 'TM X=NEW/buf R=NEW/buf;I modified true;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SA_Proc()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Proc.
        Cell(0, 7, true, 1, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 1, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 7, true, 1, true, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 7, false, 1, true, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SA_Validate()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Validate.
        Cell(0, 7, true, 2, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 2, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 7, true, 2, true, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 7, false, 2, true, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteTrue_SA_Modify()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Modify.
        Cell(0, 7, true, 3, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 3, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, false, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, true, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, false, 3, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteTrue_SA_ModifyTrue()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: ModifyTrue.
        Cell(0, 7, true, 4, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 4, true, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, false, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, true, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, false, 4, true, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteFalse_SB_Proc()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Proc.
        Cell(0, 1, true, 1, false, 2, 'PSB X=NEW/buf R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 1, false, 1, false, 2, 'PSB X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 1, false, 0, 'PSB X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 1, false, 0, 'PSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SB_Validate()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Validate.
        Cell(0, 1, true, 2, false, 2, 'VSB X=NEW/mod R=NEW/mod;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 1, false, 2, false, 2, 'VSB X=NEW/buf R=NEW/buf;|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 2, false, 0, 'VSB X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 2, false, 0, 'VSB X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SB_Modify()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: Modify.
        Cell(0, 1, true, 3, false, 2, 'SB modified;after R=NEW/mod DB=/;|| returned');
        Cell(0, 1, false, 3, false, 2, 'SB modified;after R=NEW/buf DB=/;|| returned');
        Cell(1, 1, true, 3, false, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 3, false, 0, 'SB modified;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 3, false, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 3, false, 0, 'SB modified;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 3, false, 0, 'SB modified;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 3, false, 0, 'SB modified;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SB_ModifyTrue()
    begin
        // OnBefore subscriber; manually bound subscribers; reader: ModifyTrue.
        Cell(0, 1, true, 4, false, 2, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;|| returned');
        Cell(0, 1, false, 4, false, 2, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;|| returned');
        Cell(1, 1, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(1, 1, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
        Cell(2, 1, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(2, 1, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
        Cell(3, 1, true, 4, false, 0, 'TM X=NEW/mod R=NEW/mod;SB modified true;after R=NEW/mod DB=/;');
        Cell(3, 1, false, 4, false, 0, 'TM X=NEW/buf R=NEW/buf;SB modified true;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SA_Proc()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Proc.
        Cell(0, 7, true, 1, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 1, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 7, true, 1, false, 0, 'PSA X=NEW/buf R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 7, false, 1, false, 0, 'PSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SA_Validate()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Validate.
        Cell(0, 7, true, 2, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 2, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(1, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(2, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(2, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
        Cell(3, 7, true, 2, false, 0, 'VSA X=NEW/mod R=NEW/mod;after R=NEW/mod DB=/;');
        Cell(3, 7, false, 2, false, 0, 'VSA X=NEW/buf R=NEW/buf;after R=NEW/buf DB=/;');
    end;

    [Test]
    procedure DeleteFalse_SA_Modify()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: Modify.
        Cell(0, 7, true, 3, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 3, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, false, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, true, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, false, 3, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
    end;

    [Test]
    procedure DeleteFalse_SA_ModifyTrue()
    begin
        // OnAfter subscriber; manually bound subscribers; reader: ModifyTrue.
        Cell(0, 7, true, 4, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(0, 7, false, 4, false, 2, '|| The changes to the LT XN5MD Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\K=''NEW''');
        Cell(1, 7, true, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(1, 7, false, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, true, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(2, 7, false, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, true, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
        Cell(3, 7, false, 4, false, 1, 'The LT XN5MD Row does not exist. Identification fields and values: K=''NEW''');
    end;
}
