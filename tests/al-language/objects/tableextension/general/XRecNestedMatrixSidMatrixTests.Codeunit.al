// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidMatrixObjects.al
// Probe (al-runner issue 6924, pull request 11114): when Modify and Rename raise the SystemId error.
//   SidMatrix_<act before>_<operation>_<source of Rec>: one line per place of the statement (T OnInsert, S OnBeforeInsertEvent, TC and SC a
//   procedure they call, N no Insert at all, ...), "i" when the result is used. Answer: SID the SystemId error, NE the row does not exist, EX it
//   exists already, STALE the stale-row error, EXID the SystemId is taken, OK no error; then what ran, the variable and the stored rows.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80651 "LT XN7M Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "LT XN7M State";
        Got: Text;

    local procedure Cell(Src: Text; Place: Text; First: Text; Op: Text)
    var
        Row: Record "LT XN7M Row";
        Tmp: Record "LT XN7M Row" temporary;
        Seen: Record "LT XN7M Row";
        Rows: Record "LT XN7M Row";
    begin
        State.Seed(Rows);
        ClearLastError();
        State.Arm(Place, First, Op);
        case Src of
            'M':
                begin
                    State.Seed(Tmp);
                    State.Arm(Place, First, Op);
                    asserterror begin
                        Tmp.Get('OUT');
                        Tmp.K := 'NEW';
                        Tmp.Insert(true);
                        Seen := Tmp;
                        State.Dump(Tmp, Seen);
                        Error('DONE');
                    end;
                end;
            'N':
                asserterror begin
                    Row.Get('OUT');
                    Row.K := 'NEW';
                    State.Act_(Row);
                    State.Dump(Rows, Row);
                    Error('DONE');
                end;
            else
                asserterror begin
                    Start(Src, Row);
                    Row.Insert(true);
                    State.Dump(Rows, Row);
                    Error('DONE');
                end;
        end;
        Got += Place;
        if CopyStr(Op, StrLen(Op) - 1) = 'If' then
            Got += 'i';
        Got += ': ' + DelChr(State.Answer(Row), '>', ' ') + '; ';
    end;

    local procedure Start(Src: Text; var Row: Record "LT XN7M Row")
    begin
        case Src of
            'G':
                begin
                    Row.Get('OUT');
        Row.K := 'NEW';
                end;
            'F':
                begin
                    Row.K := 'NEW';
                end;
            'H':
                begin
                    Row.Get('OUT');
                end;
        end;
    end;

    [Test]
    procedure SidMatrix_None_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'RenFree');
        Cell('G', 'T', 'None', 'RenFreeIf');
        Cell('G', 'S', 'None', 'RenFree');
        Cell('G', 'S', 'None', 'RenFreeIf');
        Cell('G', 'TC', 'None', 'RenFree');
        Cell('G', 'TC', 'None', 'RenFreeIf');
        Cell('G', 'SC', 'None', 'RenFree');
        Cell('G', 'SC', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'RenFree');
        Cell('N', 'N', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren R2; ' +
            'Ni: OK ren R2 f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'RenOther');
        Cell('G', 'T', 'None', 'RenOtherIf');
        Cell('G', 'S', 'None', 'RenOther');
        Cell('G', 'S', 'None', 'RenOtherIf');
        Cell('G', 'TC', 'None', 'RenOther');
        Cell('G', 'TC', 'None', 'RenOtherIf');
        Cell('G', 'SC', 'None', 'RenOther');
        Cell('G', 'SC', 'None', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'RenOther');
        Cell('N', 'N', 'None', 'RenOtherIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren OTH; ' +
            'Ni: OK ren OTH f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'RenSame');
        Cell('G', 'T', 'None', 'RenSameIf');
        Cell('G', 'S', 'None', 'RenSame');
        Cell('G', 'S', 'None', 'RenSameIf');
        Cell('G', 'TC', 'None', 'RenSame');
        Cell('G', 'TC', 'None', 'RenSameIf');
        Cell('G', 'SC', 'None', 'RenSame');
        Cell('G', 'SC', 'None', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''NEW'' ren NEW; ' +
            'Ti: SID=''NEW'' ren NEW; ' +
            'S: SID=''NEW'' ren NEW; ' +
            'Si: SID=''NEW'' ren NEW; ' +
            'TC: SID=''NEW'' ren NEW; ' +
            'TCi: SID=''NEW'' ren NEW; ' +
            'SC: SID=''NEW'' ren NEW; ' +
            'SCi: SID=''NEW'' ren NEW; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'RenSame');
        Cell('N', 'N', 'None', 'RenSameIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren NEW; ' +
            'Ni: OK ren NEW f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'Mod');
        Cell('G', 'T', 'None', 'ModIf');
        Cell('G', 'S', 'None', 'Mod');
        Cell('G', 'S', 'None', 'ModIf');
        Cell('G', 'TC', 'None', 'Mod');
        Cell('G', 'TC', 'None', 'ModIf');
        Cell('G', 'SC', 'None', 'Mod');
        Cell('G', 'SC', 'None', 'ModIf');
        Assert.AreEqual(
            'T: SID=''NEW''; ' +
            'Ti: SID=''NEW''; ' +
            'S: SID=''NEW''; ' +
            'Si: SID=''NEW''; ' +
            'TC: SID=''NEW''; ' +
            'TCi: SID=''NEW''; ' +
            'SC: SID=''NEW''; ' +
            'SCi: SID=''NEW''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'Mod');
        Cell('N', 'N', 'None', 'ModIf');
        Assert.AreEqual(
            'N: NE=''NEW''; ' +
            'Ni: OK f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_ModT_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'ModT');
        Cell('G', 'T', 'None', 'ModTIf');
        Cell('G', 'S', 'None', 'ModT');
        Cell('G', 'S', 'None', 'ModTIf');
        Cell('G', 'TC', 'None', 'ModT');
        Cell('G', 'TC', 'None', 'ModTIf');
        Cell('G', 'SC', 'None', 'ModT');
        Cell('G', 'SC', 'None', 'ModTIf');
        Assert.AreEqual(
            'T: SID=''NEW'' mod; ' +
            'Ti: SID=''NEW'' mod; ' +
            'S: SID=''NEW'' mod; ' +
            'Si: SID=''NEW'' mod; ' +
            'TC: SID=''NEW'' mod; ' +
            'TCi: SID=''NEW'' mod; ' +
            'SC: SID=''NEW'' mod; ' +
            'SCi: SID=''NEW'' mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_ModT_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'ModT');
        Cell('N', 'N', 'None', 'ModTIf');
        Assert.AreEqual(
            'N: NE=''NEW'' mod; ' +
            'Ni: OK mod f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'None', 'Del');
        Cell('G', 'T', 'None', 'DelIf');
        Cell('G', 'S', 'None', 'Del');
        Cell('G', 'S', 'None', 'DelIf');
        Cell('G', 'TC', 'None', 'Del');
        Cell('G', 'TC', 'None', 'DelIf');
        Cell('G', 'SC', 'None', 'Del');
        Cell('G', 'SC', 'None', 'DelIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW''; ' +
            'TCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW''; ' +
            'SCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'None', 'Del');
        Cell('N', 'N', 'None', 'DelIf');
        Assert.AreEqual(
            'N: NE=''NEW''; ' +
            'Ni: OK f >NEW/out var NEW/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyHeld', 'RenFree');
        Cell('G', 'T', 'KeyHeld', 'RenFreeIf');
        Cell('G', 'S', 'KeyHeld', 'RenFree');
        Cell('G', 'S', 'KeyHeld', 'RenFreeIf');
        Cell('G', 'TC', 'KeyHeld', 'RenFree');
        Cell('G', 'TC', 'KeyHeld', 'RenFreeIf');
        Cell('G', 'SC', 'KeyHeld', 'RenFree');
        Cell('G', 'SC', 'KeyHeld', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyHeld', 'RenFree');
        Cell('N', 'N', 'KeyHeld', 'RenFreeIf');
        Assert.AreEqual(
            'N: OK ren R2 >R2/out var R2/out rows OTH/oth/ R2/out/mod; ' +
            'Ni: OK ren R2 t >R2/out var R2/out rows OTH/oth/ R2/out/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyHeld', 'RenOther');
        Cell('G', 'T', 'KeyHeld', 'RenOtherIf');
        Cell('G', 'S', 'KeyHeld', 'RenOther');
        Cell('G', 'S', 'KeyHeld', 'RenOtherIf');
        Cell('G', 'TC', 'KeyHeld', 'RenOther');
        Cell('G', 'TC', 'KeyHeld', 'RenOtherIf');
        Cell('G', 'SC', 'KeyHeld', 'RenOther');
        Cell('G', 'SC', 'KeyHeld', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyHeld', 'RenOther');
        Cell('N', 'N', 'KeyHeld', 'RenOtherIf');
        Assert.AreEqual(
            'N: EX=''OTH'' ren OTH; ' +
            'Ni: EX=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyHeld', 'RenSame');
        Cell('G', 'T', 'KeyHeld', 'RenSameIf');
        Cell('G', 'S', 'KeyHeld', 'RenSame');
        Cell('G', 'S', 'KeyHeld', 'RenSameIf');
        Cell('G', 'TC', 'KeyHeld', 'RenSame');
        Cell('G', 'TC', 'KeyHeld', 'RenSameIf');
        Cell('G', 'SC', 'KeyHeld', 'RenSame');
        Cell('G', 'SC', 'KeyHeld', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyHeld', 'RenSame');
        Cell('N', 'N', 'KeyHeld', 'RenSameIf');
        Assert.AreEqual(
            'N: OK ren OUT >OUT/out var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ni: OK ren OUT t >OUT/out var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyHeld', 'Mod');
        Cell('G', 'T', 'KeyHeld', 'ModIf');
        Cell('G', 'S', 'KeyHeld', 'Mod');
        Cell('G', 'S', 'KeyHeld', 'ModIf');
        Cell('G', 'TC', 'KeyHeld', 'Mod');
        Cell('G', 'TC', 'KeyHeld', 'ModIf');
        Cell('G', 'SC', 'KeyHeld', 'Mod');
        Cell('G', 'SC', 'KeyHeld', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OUT''; ' +
            'Ti: SID=''OUT''; ' +
            'S: SID=''OUT''; ' +
            'Si: SID=''OUT''; ' +
            'TC: SID=''OUT''; ' +
            'TCi: SID=''OUT''; ' +
            'SC: SID=''OUT''; ' +
            'SCi: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyHeld', 'Mod');
        Cell('N', 'N', 'KeyHeld', 'ModIf');
        Assert.AreEqual(
            'N: OK >OUT/out var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ni: OK t >OUT/out var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyHeld', 'Del');
        Cell('G', 'T', 'KeyHeld', 'DelIf');
        Cell('G', 'S', 'KeyHeld', 'Del');
        Cell('G', 'S', 'KeyHeld', 'DelIf');
        Cell('G', 'TC', 'KeyHeld', 'Del');
        Cell('G', 'TC', 'KeyHeld', 'DelIf');
        Cell('G', 'SC', 'KeyHeld', 'Del');
        Cell('G', 'SC', 'KeyHeld', 'DelIf');
        Assert.AreEqual(
            'T: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Ti: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'S: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Si: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyHeld', 'Del');
        Cell('N', 'N', 'KeyHeld', 'DelIf');
        Assert.AreEqual(
            'N: OK >OUT/out var OUT/out rows OTH/oth/; ' +
            'Ni: OK t >OUT/out var OUT/out rows OTH/oth/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'RenFree');
        Cell('G', 'T', 'KeyOther', 'RenFreeIf');
        Cell('G', 'S', 'KeyOther', 'RenFree');
        Cell('G', 'S', 'KeyOther', 'RenFreeIf');
        Cell('G', 'TC', 'KeyOther', 'RenFree');
        Cell('G', 'TC', 'KeyOther', 'RenFreeIf');
        Cell('G', 'SC', 'KeyOther', 'RenFree');
        Cell('G', 'SC', 'KeyOther', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'RenOther');
        Cell('G', 'T', 'KeyOther', 'RenOtherIf');
        Cell('G', 'S', 'KeyOther', 'RenOther');
        Cell('G', 'S', 'KeyOther', 'RenOtherIf');
        Cell('G', 'TC', 'KeyOther', 'RenOther');
        Cell('G', 'TC', 'KeyOther', 'RenOtherIf');
        Cell('G', 'SC', 'KeyOther', 'RenOther');
        Cell('G', 'SC', 'KeyOther', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOther', 'RenOther');
        Cell('N', 'N', 'KeyOther', 'RenOtherIf');
        Assert.AreEqual(
            'N: EX=''OUT'' ren OUT; ' +
            'Ni: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'RenSame');
        Cell('G', 'T', 'KeyOther', 'RenSameIf');
        Cell('G', 'S', 'KeyOther', 'RenSame');
        Cell('G', 'S', 'KeyOther', 'RenSameIf');
        Cell('G', 'TC', 'KeyOther', 'RenSame');
        Cell('G', 'TC', 'KeyOther', 'RenSameIf');
        Cell('G', 'SC', 'KeyOther', 'RenSame');
        Cell('G', 'SC', 'KeyOther', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'Mod');
        Cell('G', 'T', 'KeyOther', 'ModIf');
        Cell('G', 'S', 'KeyOther', 'Mod');
        Cell('G', 'S', 'KeyOther', 'ModIf');
        Cell('G', 'TC', 'KeyOther', 'Mod');
        Cell('G', 'TC', 'KeyOther', 'ModIf');
        Cell('G', 'SC', 'KeyOther', 'Mod');
        Cell('G', 'SC', 'KeyOther', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OTH''; ' +
            'Ti: SID=''OTH''; ' +
            'S: SID=''OTH''; ' +
            'Si: SID=''OTH''; ' +
            'TC: SID=''OTH''; ' +
            'TCi: SID=''OTH''; ' +
            'SC: SID=''OTH''; ' +
            'SCi: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_ModT_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'ModT');
        Cell('G', 'T', 'KeyOther', 'ModTIf');
        Cell('G', 'S', 'KeyOther', 'ModT');
        Cell('G', 'S', 'KeyOther', 'ModTIf');
        Cell('G', 'TC', 'KeyOther', 'ModT');
        Cell('G', 'TC', 'KeyOther', 'ModTIf');
        Cell('G', 'SC', 'KeyOther', 'ModT');
        Cell('G', 'SC', 'KeyOther', 'ModTIf');
        Assert.AreEqual(
            'T: SID=''OTH'' mod; ' +
            'Ti: SID=''OTH'' mod; ' +
            'S: SID=''OTH'' mod; ' +
            'Si: SID=''OTH'' mod; ' +
            'TC: SID=''OTH'' mod; ' +
            'TCi: SID=''OTH'' mod; ' +
            'SC: SID=''OTH'' mod; ' +
            'SCi: SID=''OTH'' mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOther', 'Del');
        Cell('G', 'T', 'KeyOther', 'DelIf');
        Cell('G', 'S', 'KeyOther', 'Del');
        Cell('G', 'S', 'KeyOther', 'DelIf');
        Cell('G', 'TC', 'KeyOther', 'Del');
        Cell('G', 'TC', 'KeyOther', 'DelIf');
        Cell('G', 'SC', 'KeyOther', 'Del');
        Cell('G', 'SC', 'KeyOther', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOther', 'Del');
        Cell('N', 'N', 'KeyOther', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/out var OTH/out rows OUT/out/; ' +
            'Ni: OK t >OTH/out var OTH/out rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyFree', 'RenFree');
        Cell('G', 'T', 'KeyFree', 'RenFreeIf');
        Cell('G', 'S', 'KeyFree', 'RenFree');
        Cell('G', 'S', 'KeyFree', 'RenFreeIf');
        Cell('G', 'TC', 'KeyFree', 'RenFree');
        Cell('G', 'TC', 'KeyFree', 'RenFreeIf');
        Cell('G', 'SC', 'KeyFree', 'RenFree');
        Cell('G', 'SC', 'KeyFree', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyFree', 'RenFree');
        Cell('N', 'N', 'KeyFree', 'RenFreeIf');
        Assert.AreEqual(
            'N: NE=''ZZ'' ren R2; ' +
            'Ni: OK ren R2 f >ZZ/out var ZZ/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyFree', 'RenOther');
        Cell('G', 'T', 'KeyFree', 'RenOtherIf');
        Cell('G', 'S', 'KeyFree', 'RenOther');
        Cell('G', 'S', 'KeyFree', 'RenOtherIf');
        Cell('G', 'TC', 'KeyFree', 'RenOther');
        Cell('G', 'TC', 'KeyFree', 'RenOtherIf');
        Cell('G', 'SC', 'KeyFree', 'RenOther');
        Cell('G', 'SC', 'KeyFree', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyFree', 'RenOther');
        Cell('N', 'N', 'KeyFree', 'RenOtherIf');
        Assert.AreEqual(
            'N: NE=''ZZ'' ren OTH; ' +
            'Ni: OK ren OTH f >ZZ/out var ZZ/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyFree', 'RenSame');
        Cell('G', 'T', 'KeyFree', 'RenSameIf');
        Cell('G', 'S', 'KeyFree', 'RenSame');
        Cell('G', 'S', 'KeyFree', 'RenSameIf');
        Cell('G', 'TC', 'KeyFree', 'RenSame');
        Cell('G', 'TC', 'KeyFree', 'RenSameIf');
        Cell('G', 'SC', 'KeyFree', 'RenSame');
        Cell('G', 'SC', 'KeyFree', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''ZZ'' ren ZZ; ' +
            'Ti: SID=''ZZ'' ren ZZ; ' +
            'S: SID=''ZZ'' ren ZZ; ' +
            'Si: SID=''ZZ'' ren ZZ; ' +
            'TC: SID=''ZZ'' ren ZZ; ' +
            'TCi: SID=''ZZ'' ren ZZ; ' +
            'SC: SID=''ZZ'' ren ZZ; ' +
            'SCi: SID=''ZZ'' ren ZZ; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyFree', 'RenSame');
        Cell('N', 'N', 'KeyFree', 'RenSameIf');
        Assert.AreEqual(
            'N: NE=''ZZ'' ren ZZ; ' +
            'Ni: OK ren ZZ f >ZZ/out var ZZ/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyFree', 'Mod');
        Cell('G', 'T', 'KeyFree', 'ModIf');
        Cell('G', 'S', 'KeyFree', 'Mod');
        Cell('G', 'S', 'KeyFree', 'ModIf');
        Cell('G', 'TC', 'KeyFree', 'Mod');
        Cell('G', 'TC', 'KeyFree', 'ModIf');
        Cell('G', 'SC', 'KeyFree', 'Mod');
        Cell('G', 'SC', 'KeyFree', 'ModIf');
        Assert.AreEqual(
            'T: SID=''ZZ''; ' +
            'Ti: SID=''ZZ''; ' +
            'S: SID=''ZZ''; ' +
            'Si: SID=''ZZ''; ' +
            'TC: SID=''ZZ''; ' +
            'TCi: SID=''ZZ''; ' +
            'SC: SID=''ZZ''; ' +
            'SCi: SID=''ZZ''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyFree', 'Mod');
        Cell('N', 'N', 'KeyFree', 'ModIf');
        Assert.AreEqual(
            'N: NE=''ZZ''; ' +
            'Ni: OK f >ZZ/out var ZZ/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyFree', 'Del');
        Cell('G', 'T', 'KeyFree', 'DelIf');
        Cell('G', 'S', 'KeyFree', 'Del');
        Cell('G', 'S', 'KeyFree', 'DelIf');
        Cell('G', 'TC', 'KeyFree', 'Del');
        Cell('G', 'TC', 'KeyFree', 'DelIf');
        Cell('G', 'SC', 'KeyFree', 'Del');
        Cell('G', 'SC', 'KeyFree', 'DelIf');
        Assert.AreEqual(
            'T: NE=''ZZ''; ' +
            'Ti: OK f >ZZ/n var ZZ/n rows OTH/oth/ OUT/out/ ZZ/n/mod; ' +
            'S: NE=''ZZ''; ' +
            'Si: OK f >ZZ/n var ZZ/n rows OTH/oth/ OUT/out/ ZZ/n/mod; ' +
            'TC: NE=''ZZ''; ' +
            'TCi: OK f >ZZ/n var ZZ/n rows OTH/oth/ OUT/out/ ZZ/n/mod; ' +
            'SC: NE=''ZZ''; ' +
            'SCi: OK f >ZZ/n var ZZ/n rows OTH/oth/ OUT/out/ ZZ/n/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyFree_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyFree', 'Del');
        Cell('N', 'N', 'KeyFree', 'DelIf');
        Assert.AreEqual(
            'N: NE=''ZZ''; ' +
            'Ni: OK f >ZZ/out var ZZ/out rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherSid', 'RenFree');
        Cell('G', 'T', 'KeyOtherSid', 'RenFreeIf');
        Cell('G', 'S', 'KeyOtherSid', 'RenFree');
        Cell('G', 'S', 'KeyOtherSid', 'RenFreeIf');
        Cell('G', 'TC', 'KeyOtherSid', 'RenFree');
        Cell('G', 'TC', 'KeyOtherSid', 'RenFreeIf');
        Cell('G', 'SC', 'KeyOtherSid', 'RenFree');
        Cell('G', 'SC', 'KeyOtherSid', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherSid', 'RenFree');
        Cell('N', 'N', 'KeyOtherSid', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherSid', 'RenOther');
        Cell('G', 'T', 'KeyOtherSid', 'RenOtherIf');
        Cell('G', 'S', 'KeyOtherSid', 'RenOther');
        Cell('G', 'S', 'KeyOtherSid', 'RenOtherIf');
        Cell('G', 'TC', 'KeyOtherSid', 'RenOther');
        Cell('G', 'TC', 'KeyOtherSid', 'RenOtherIf');
        Cell('G', 'SC', 'KeyOtherSid', 'RenOther');
        Cell('G', 'SC', 'KeyOtherSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherSid', 'RenOther');
        Cell('N', 'N', 'KeyOtherSid', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OUT'' ren OUT; ' +
            'Ni: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherSid', 'RenSame');
        Cell('G', 'T', 'KeyOtherSid', 'RenSameIf');
        Cell('G', 'S', 'KeyOtherSid', 'RenSame');
        Cell('G', 'S', 'KeyOtherSid', 'RenSameIf');
        Cell('G', 'TC', 'KeyOtherSid', 'RenSame');
        Cell('G', 'TC', 'KeyOtherSid', 'RenSameIf');
        Cell('G', 'SC', 'KeyOtherSid', 'RenSame');
        Cell('G', 'SC', 'KeyOtherSid', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherSid', 'RenSame');
        Cell('N', 'N', 'KeyOtherSid', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherSid', 'Mod');
        Cell('G', 'T', 'KeyOtherSid', 'ModIf');
        Cell('G', 'S', 'KeyOtherSid', 'Mod');
        Cell('G', 'S', 'KeyOtherSid', 'ModIf');
        Cell('G', 'TC', 'KeyOtherSid', 'Mod');
        Cell('G', 'TC', 'KeyOtherSid', 'ModIf');
        Cell('G', 'SC', 'KeyOtherSid', 'Mod');
        Cell('G', 'SC', 'KeyOtherSid', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OTH''; ' +
            'Ti: SID=''OTH''; ' +
            'S: SID=''OTH''; ' +
            'Si: SID=''OTH''; ' +
            'TC: SID=''OTH''; ' +
            'TCi: SID=''OTH''; ' +
            'SC: SID=''OTH''; ' +
            'SCi: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherSid', 'Mod');
        Cell('N', 'N', 'KeyOtherSid', 'ModIf');
        Assert.AreEqual(
            'N: SID=''OTH''; ' +
            'Ni: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherSid', 'Del');
        Cell('G', 'T', 'KeyOtherSid', 'DelIf');
        Cell('G', 'S', 'KeyOtherSid', 'Del');
        Cell('G', 'S', 'KeyOtherSid', 'DelIf');
        Cell('G', 'TC', 'KeyOtherSid', 'Del');
        Cell('G', 'TC', 'KeyOtherSid', 'DelIf');
        Cell('G', 'SC', 'KeyOtherSid', 'Del');
        Cell('G', 'SC', 'KeyOtherSid', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherSid_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherSid', 'Del');
        Cell('N', 'N', 'KeyOtherSid', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/n var OTH/n rows OUT/out/; ' +
            'Ni: OK t >OTH/n var OTH/n rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherHis', 'RenFree');
        Cell('G', 'T', 'KeyOtherHis', 'RenFreeIf');
        Cell('G', 'S', 'KeyOtherHis', 'RenFree');
        Cell('G', 'S', 'KeyOtherHis', 'RenFreeIf');
        Cell('G', 'TC', 'KeyOtherHis', 'RenFree');
        Cell('G', 'TC', 'KeyOtherHis', 'RenFreeIf');
        Cell('G', 'SC', 'KeyOtherHis', 'RenFree');
        Cell('G', 'SC', 'KeyOtherHis', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherHis', 'RenFree');
        Cell('N', 'N', 'KeyOtherHis', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherHis', 'RenOther');
        Cell('G', 'T', 'KeyOtherHis', 'RenOtherIf');
        Cell('G', 'S', 'KeyOtherHis', 'RenOther');
        Cell('G', 'S', 'KeyOtherHis', 'RenOtherIf');
        Cell('G', 'TC', 'KeyOtherHis', 'RenOther');
        Cell('G', 'TC', 'KeyOtherHis', 'RenOtherIf');
        Cell('G', 'SC', 'KeyOtherHis', 'RenOther');
        Cell('G', 'SC', 'KeyOtherHis', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherHis', 'RenOther');
        Cell('N', 'N', 'KeyOtherHis', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OUT'' ren OUT; ' +
            'Ni: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherHis', 'RenSame');
        Cell('G', 'T', 'KeyOtherHis', 'RenSameIf');
        Cell('G', 'S', 'KeyOtherHis', 'RenSame');
        Cell('G', 'S', 'KeyOtherHis', 'RenSameIf');
        Cell('G', 'TC', 'KeyOtherHis', 'RenSame');
        Cell('G', 'TC', 'KeyOtherHis', 'RenSameIf');
        Cell('G', 'SC', 'KeyOtherHis', 'RenSame');
        Cell('G', 'SC', 'KeyOtherHis', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherHis', 'RenSame');
        Cell('N', 'N', 'KeyOtherHis', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherHis', 'Mod');
        Cell('G', 'T', 'KeyOtherHis', 'ModIf');
        Cell('G', 'S', 'KeyOtherHis', 'Mod');
        Cell('G', 'S', 'KeyOtherHis', 'ModIf');
        Cell('G', 'TC', 'KeyOtherHis', 'Mod');
        Cell('G', 'TC', 'KeyOtherHis', 'ModIf');
        Cell('G', 'SC', 'KeyOtherHis', 'Mod');
        Cell('G', 'SC', 'KeyOtherHis', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OTH''; ' +
            'Ti: SID=''OTH''; ' +
            'S: SID=''OTH''; ' +
            'Si: SID=''OTH''; ' +
            'TC: SID=''OTH''; ' +
            'TCi: SID=''OTH''; ' +
            'SC: SID=''OTH''; ' +
            'SCi: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherHis', 'Mod');
        Cell('N', 'N', 'KeyOtherHis', 'ModIf');
        Assert.AreEqual(
            'N: SID=''OTH''; ' +
            'Ni: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'KeyOtherHis', 'Del');
        Cell('G', 'T', 'KeyOtherHis', 'DelIf');
        Cell('G', 'S', 'KeyOtherHis', 'Del');
        Cell('G', 'S', 'KeyOtherHis', 'DelIf');
        Cell('G', 'TC', 'KeyOtherHis', 'Del');
        Cell('G', 'TC', 'KeyOtherHis', 'DelIf');
        Cell('G', 'SC', 'KeyOtherHis', 'Del');
        Cell('G', 'SC', 'KeyOtherHis', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Ti: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'S: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Si: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'TC: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'TCi: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'SC: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'SCi: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOtherHis_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'KeyOtherHis', 'Del');
        Cell('N', 'N', 'KeyOtherHis', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/oth var OTH/oth rows OUT/out/; ' +
            'Ni: OK t >OTH/oth var OTH/oth rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'Get', 'RenFree');
        Cell('G', 'T', 'Get', 'RenFreeIf');
        Cell('G', 'S', 'Get', 'RenFree');
        Cell('G', 'S', 'Get', 'RenFreeIf');
        Cell('G', 'TC', 'Get', 'RenFree');
        Cell('G', 'TC', 'Get', 'RenFreeIf');
        Cell('G', 'SC', 'Get', 'RenFree');
        Cell('G', 'SC', 'Get', 'RenFreeIf');
        Assert.AreEqual(
            'T: EX=''R2'' ren R2 >R2/oth; ' +
            'Ti: EX=''R2'' ren R2 t >R2/oth; ' +
            'S: EX=''R2'' ren R2 >R2/oth; ' +
            'Si: EX=''R2'' ren R2 t >R2/oth; ' +
            'TC: EX=''R2'' ren R2 >R2/oth; ' +
            'TCi: EX=''R2'' ren R2 t >R2/oth; ' +
            'SC: EX=''R2'' ren R2 >R2/oth; ' +
            'SCi: EX=''R2'' ren R2 t >R2/oth; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'Get', 'RenFree');
        Cell('N', 'N', 'Get', 'RenFreeIf');
        Assert.AreEqual(
            'N: OK ren R2 >R2/oth var R2/oth rows OUT/out/ R2/oth/mod; ' +
            'Ni: OK ren R2 t >R2/oth var R2/oth rows OUT/out/ R2/oth/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'Get', 'RenOther');
        Cell('G', 'T', 'Get', 'RenOtherIf');
        Cell('G', 'S', 'Get', 'RenOther');
        Cell('G', 'S', 'Get', 'RenOtherIf');
        Cell('G', 'TC', 'Get', 'RenOther');
        Cell('G', 'TC', 'Get', 'RenOtherIf');
        Cell('G', 'SC', 'Get', 'RenOther');
        Cell('G', 'SC', 'Get', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OUT'' ren OUT; ' +
            'Ti: EX=''OUT'' ren OUT; ' +
            'S: EX=''OUT'' ren OUT; ' +
            'Si: EX=''OUT'' ren OUT; ' +
            'TC: EX=''OUT'' ren OUT; ' +
            'TCi: EX=''OUT'' ren OUT; ' +
            'SC: EX=''OUT'' ren OUT; ' +
            'SCi: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'Get', 'RenOther');
        Cell('N', 'N', 'Get', 'RenOtherIf');
        Assert.AreEqual(
            'N: EX=''OUT'' ren OUT; ' +
            'Ni: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'Get', 'RenSame');
        Cell('G', 'T', 'Get', 'RenSameIf');
        Cell('G', 'S', 'Get', 'RenSame');
        Cell('G', 'S', 'Get', 'RenSameIf');
        Cell('G', 'TC', 'Get', 'RenSame');
        Cell('G', 'TC', 'Get', 'RenSameIf');
        Cell('G', 'SC', 'Get', 'RenSame');
        Cell('G', 'SC', 'Get', 'RenSameIf');
        Assert.AreEqual(
            'T: EX=''OTH'' ren OTH >OTH/oth; ' +
            'Ti: EX=''OTH'' ren OTH t >OTH/oth; ' +
            'S: EX=''OTH'' ren OTH >OTH/oth; ' +
            'Si: EX=''OTH'' ren OTH t >OTH/oth; ' +
            'TC: EX=''OTH'' ren OTH >OTH/oth; ' +
            'TCi: EX=''OTH'' ren OTH t >OTH/oth; ' +
            'SC: EX=''OTH'' ren OTH >OTH/oth; ' +
            'SCi: EX=''OTH'' ren OTH t >OTH/oth; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'Get', 'RenSame');
        Cell('N', 'N', 'Get', 'RenSameIf');
        Assert.AreEqual(
            'N: OK ren OTH >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Ni: OK ren OTH t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'Get', 'Mod');
        Cell('G', 'T', 'Get', 'ModIf');
        Cell('G', 'S', 'Get', 'Mod');
        Cell('G', 'S', 'Get', 'ModIf');
        Cell('G', 'TC', 'Get', 'Mod');
        Cell('G', 'TC', 'Get', 'ModIf');
        Cell('G', 'SC', 'Get', 'Mod');
        Cell('G', 'SC', 'Get', 'ModIf');
        Assert.AreEqual(
            'T: EX=''OTH'' >OTH/oth; ' +
            'Ti: EX=''OTH'' t >OTH/oth; ' +
            'S: EX=''OTH'' >OTH/oth; ' +
            'Si: EX=''OTH'' t >OTH/oth; ' +
            'TC: EX=''OTH'' >OTH/oth; ' +
            'TCi: EX=''OTH'' t >OTH/oth; ' +
            'SC: EX=''OTH'' >OTH/oth; ' +
            'SCi: EX=''OTH'' t >OTH/oth; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'Get', 'Mod');
        Cell('N', 'N', 'Get', 'ModIf');
        Assert.AreEqual(
            'N: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Ni: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'Get', 'Del');
        Cell('G', 'T', 'Get', 'DelIf');
        Cell('G', 'S', 'Get', 'Del');
        Cell('G', 'S', 'Get', 'DelIf');
        Cell('G', 'TC', 'Get', 'Del');
        Cell('G', 'TC', 'Get', 'DelIf');
        Cell('G', 'SC', 'Get', 'Del');
        Cell('G', 'SC', 'Get', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Ti: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'S: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'Si: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'TC: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'TCi: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'SC: OK >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ' +
            'SCi: OK t >OTH/oth var OTH/oth rows OTH/oth/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_Get_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'Get', 'Del');
        Cell('N', 'N', 'Get', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/oth var OTH/oth rows OUT/out/; ' +
            'Ni: OK t >OTH/oth var OTH/oth rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'RenFree');
        Cell('G', 'T', 'GetSid', 'RenFreeIf');
        Cell('G', 'S', 'GetSid', 'RenFree');
        Cell('G', 'S', 'GetSid', 'RenFreeIf');
        Cell('G', 'TC', 'GetSid', 'RenFree');
        Cell('G', 'TC', 'GetSid', 'RenFreeIf');
        Cell('G', 'SC', 'GetSid', 'RenFree');
        Cell('G', 'SC', 'GetSid', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'RenFree');
        Cell('N', 'N', 'GetSid', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'RenOther');
        Cell('G', 'T', 'GetSid', 'RenOtherIf');
        Cell('G', 'S', 'GetSid', 'RenOther');
        Cell('G', 'S', 'GetSid', 'RenOtherIf');
        Cell('G', 'TC', 'GetSid', 'RenOther');
        Cell('G', 'TC', 'GetSid', 'RenOtherIf');
        Cell('G', 'SC', 'GetSid', 'RenOther');
        Cell('G', 'SC', 'GetSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'RenOther');
        Cell('N', 'N', 'GetSid', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OUT'' ren OUT; ' +
            'Ni: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'RenSame');
        Cell('G', 'T', 'GetSid', 'RenSameIf');
        Cell('G', 'S', 'GetSid', 'RenSame');
        Cell('G', 'S', 'GetSid', 'RenSameIf');
        Cell('G', 'TC', 'GetSid', 'RenSame');
        Cell('G', 'TC', 'GetSid', 'RenSameIf');
        Cell('G', 'SC', 'GetSid', 'RenSame');
        Cell('G', 'SC', 'GetSid', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'RenSame');
        Cell('N', 'N', 'GetSid', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'Mod');
        Cell('G', 'T', 'GetSid', 'ModIf');
        Cell('G', 'S', 'GetSid', 'Mod');
        Cell('G', 'S', 'GetSid', 'ModIf');
        Cell('G', 'TC', 'GetSid', 'Mod');
        Cell('G', 'TC', 'GetSid', 'ModIf');
        Cell('G', 'SC', 'GetSid', 'Mod');
        Cell('G', 'SC', 'GetSid', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OTH''; ' +
            'Ti: SID=''OTH''; ' +
            'S: SID=''OTH''; ' +
            'Si: SID=''OTH''; ' +
            'TC: SID=''OTH''; ' +
            'TCi: SID=''OTH''; ' +
            'SC: SID=''OTH''; ' +
            'SCi: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'Mod');
        Cell('N', 'N', 'GetSid', 'ModIf');
        Assert.AreEqual(
            'N: SID=''OTH''; ' +
            'Ni: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_ModT_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'ModT');
        Cell('G', 'T', 'GetSid', 'ModTIf');
        Cell('G', 'S', 'GetSid', 'ModT');
        Cell('G', 'S', 'GetSid', 'ModTIf');
        Cell('G', 'TC', 'GetSid', 'ModT');
        Cell('G', 'TC', 'GetSid', 'ModTIf');
        Cell('G', 'SC', 'GetSid', 'ModT');
        Cell('G', 'SC', 'GetSid', 'ModTIf');
        Assert.AreEqual(
            'T: SID=''OTH'' mod; ' +
            'Ti: SID=''OTH'' mod; ' +
            'S: SID=''OTH'' mod; ' +
            'Si: SID=''OTH'' mod; ' +
            'TC: SID=''OTH'' mod; ' +
            'TCi: SID=''OTH'' mod; ' +
            'SC: SID=''OTH'' mod; ' +
            'SCi: SID=''OTH'' mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_ModT_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'ModT');
        Cell('N', 'N', 'GetSid', 'ModTIf');
        Assert.AreEqual(
            'N: SID=''OTH'' mod; ' +
            'Ni: SID=''OTH'' mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetSid', 'Del');
        Cell('G', 'T', 'GetSid', 'DelIf');
        Cell('G', 'S', 'GetSid', 'Del');
        Cell('G', 'S', 'GetSid', 'DelIf');
        Cell('G', 'TC', 'GetSid', 'Del');
        Cell('G', 'TC', 'GetSid', 'DelIf');
        Cell('G', 'SC', 'GetSid', 'Del');
        Cell('G', 'SC', 'GetSid', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetSid', 'Del');
        Cell('N', 'N', 'GetSid', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/n var OTH/n rows OUT/out/; ' +
            'Ni: OK t >OTH/n var OTH/n rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMove', 'Mod');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMove', 'Mod');
        Assert.AreEqual(
            'N: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMove', 'Del');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMove', 'Del');
        Assert.AreEqual(
            'N: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveSid', 'RenFree');
        Cell('G', 'T', 'GetMoveSid', 'RenFreeIf');
        Cell('G', 'S', 'GetMoveSid', 'RenFree');
        Cell('G', 'S', 'GetMoveSid', 'RenFreeIf');
        Cell('G', 'TC', 'GetMoveSid', 'RenFree');
        Cell('G', 'TC', 'GetMoveSid', 'RenFreeIf');
        Cell('G', 'SC', 'GetMoveSid', 'RenFree');
        Cell('G', 'SC', 'GetMoveSid', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveSid', 'RenFree');
        Cell('N', 'N', 'GetMoveSid', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveSid', 'RenOther');
        Cell('G', 'T', 'GetMoveSid', 'RenOtherIf');
        Cell('G', 'S', 'GetMoveSid', 'RenOther');
        Cell('G', 'S', 'GetMoveSid', 'RenOtherIf');
        Cell('G', 'TC', 'GetMoveSid', 'RenOther');
        Cell('G', 'TC', 'GetMoveSid', 'RenOtherIf');
        Cell('G', 'SC', 'GetMoveSid', 'RenOther');
        Cell('G', 'SC', 'GetMoveSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveSid', 'RenOther');
        Cell('N', 'N', 'GetMoveSid', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveSid', 'RenSame');
        Cell('G', 'T', 'GetMoveSid', 'RenSameIf');
        Cell('G', 'S', 'GetMoveSid', 'RenSame');
        Cell('G', 'S', 'GetMoveSid', 'RenSameIf');
        Cell('G', 'TC', 'GetMoveSid', 'RenSame');
        Cell('G', 'TC', 'GetMoveSid', 'RenSameIf');
        Cell('G', 'SC', 'GetMoveSid', 'RenSame');
        Cell('G', 'SC', 'GetMoveSid', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveSid', 'RenSame');
        Cell('N', 'N', 'GetMoveSid', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''OUT'' ren OUT; ' +
            'Ni: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveSid', 'Mod');
        Cell('G', 'T', 'GetMoveSid', 'ModIf');
        Cell('G', 'S', 'GetMoveSid', 'Mod');
        Cell('G', 'S', 'GetMoveSid', 'ModIf');
        Cell('G', 'TC', 'GetMoveSid', 'Mod');
        Cell('G', 'TC', 'GetMoveSid', 'ModIf');
        Cell('G', 'SC', 'GetMoveSid', 'Mod');
        Cell('G', 'SC', 'GetMoveSid', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OUT''; ' +
            'Ti: SID=''OUT''; ' +
            'S: SID=''OUT''; ' +
            'Si: SID=''OUT''; ' +
            'TC: SID=''OUT''; ' +
            'TCi: SID=''OUT''; ' +
            'SC: SID=''OUT''; ' +
            'SCi: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveSid', 'Mod');
        Cell('N', 'N', 'GetMoveSid', 'ModIf');
        Assert.AreEqual(
            'N: SID=''OUT''; ' +
            'Ni: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveSid', 'Del');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveSid_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveSid', 'Del');
        Assert.AreEqual(
            'N: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveHis', 'RenFree');
        Cell('G', 'T', 'GetMoveHis', 'RenFreeIf');
        Cell('G', 'S', 'GetMoveHis', 'RenFree');
        Cell('G', 'S', 'GetMoveHis', 'RenFreeIf');
        Cell('G', 'TC', 'GetMoveHis', 'RenFree');
        Cell('G', 'TC', 'GetMoveHis', 'RenFreeIf');
        Cell('G', 'SC', 'GetMoveHis', 'RenFree');
        Cell('G', 'SC', 'GetMoveHis', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveHis', 'RenFree');
        Cell('N', 'N', 'GetMoveHis', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveHis', 'RenOther');
        Cell('G', 'T', 'GetMoveHis', 'RenOtherIf');
        Cell('G', 'S', 'GetMoveHis', 'RenOther');
        Cell('G', 'S', 'GetMoveHis', 'RenOtherIf');
        Cell('G', 'TC', 'GetMoveHis', 'RenOther');
        Cell('G', 'TC', 'GetMoveHis', 'RenOtherIf');
        Cell('G', 'SC', 'GetMoveHis', 'RenOther');
        Cell('G', 'SC', 'GetMoveHis', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveHis', 'RenOther');
        Cell('N', 'N', 'GetMoveHis', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveHis', 'RenSame');
        Cell('G', 'T', 'GetMoveHis', 'RenSameIf');
        Cell('G', 'S', 'GetMoveHis', 'RenSame');
        Cell('G', 'S', 'GetMoveHis', 'RenSameIf');
        Cell('G', 'TC', 'GetMoveHis', 'RenSame');
        Cell('G', 'TC', 'GetMoveHis', 'RenSameIf');
        Cell('G', 'SC', 'GetMoveHis', 'RenSame');
        Cell('G', 'SC', 'GetMoveHis', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveHis', 'RenSame');
        Cell('N', 'N', 'GetMoveHis', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''OUT'' ren OUT; ' +
            'Ni: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveHis', 'Mod');
        Cell('G', 'T', 'GetMoveHis', 'ModIf');
        Cell('G', 'S', 'GetMoveHis', 'Mod');
        Cell('G', 'S', 'GetMoveHis', 'ModIf');
        Cell('G', 'TC', 'GetMoveHis', 'Mod');
        Cell('G', 'TC', 'GetMoveHis', 'ModIf');
        Cell('G', 'SC', 'GetMoveHis', 'Mod');
        Cell('G', 'SC', 'GetMoveHis', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OUT''; ' +
            'Ti: SID=''OUT''; ' +
            'S: SID=''OUT''; ' +
            'Si: SID=''OUT''; ' +
            'TC: SID=''OUT''; ' +
            'TCi: SID=''OUT''; ' +
            'SC: SID=''OUT''; ' +
            'SCi: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveHis', 'Mod');
        Cell('N', 'N', 'GetMoveHis', 'ModIf');
        Assert.AreEqual(
            'N: SID=''OUT''; ' +
            'Ni: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetMoveHis', 'Del');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMoveHis_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetMoveHis', 'Del');
        Assert.AreEqual(
            'N: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNew', 'RenFree');
        Cell('G', 'T', 'GetNew', 'RenFreeIf');
        Cell('G', 'S', 'GetNew', 'RenFree');
        Cell('G', 'S', 'GetNew', 'RenFreeIf');
        Cell('G', 'TC', 'GetNew', 'RenFree');
        Assert.AreEqual(
            'T: NE=''NEW'' ren R2; ' +
            'Ti: EXID ren R2 f >NEW/oth; ' +
            'S: NE=''NEW'' ren R2; ' +
            'Si: EXID ren R2 f >NEW/oth; ' +
            'TC: NE=''NEW'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNew', 'RenFree');
        Cell('N', 'N', 'GetNew', 'RenFreeIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren R2; ' +
            'Ni: OK ren R2 f >NEW/oth var NEW/oth rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNew', 'RenOther');
        Cell('G', 'T', 'GetNew', 'RenOtherIf');
        Cell('G', 'S', 'GetNew', 'RenOther');
        Cell('G', 'S', 'GetNew', 'RenOtherIf');
        Cell('G', 'TC', 'GetNew', 'RenOther');
        Assert.AreEqual(
            'T: NE=''NEW'' ren OTH; ' +
            'Ti: EXID ren OTH f >NEW/oth; ' +
            'S: NE=''NEW'' ren OTH; ' +
            'Si: EXID ren OTH f >NEW/oth; ' +
            'TC: NE=''NEW'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNew', 'RenOther');
        Cell('N', 'N', 'GetNew', 'RenOtherIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren OTH; ' +
            'Ni: OK ren OTH f >NEW/oth var NEW/oth rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNew', 'RenSame');
        Cell('G', 'T', 'GetNew', 'RenSameIf');
        Cell('G', 'S', 'GetNew', 'RenSame');
        Cell('G', 'S', 'GetNew', 'RenSameIf');
        Cell('G', 'TC', 'GetNew', 'RenSame');
        Assert.AreEqual(
            'T: NE=''NEW'' ren NEW; ' +
            'Ti: EXID ren NEW f >NEW/oth; ' +
            'S: NE=''NEW'' ren NEW; ' +
            'Si: EXID ren NEW f >NEW/oth; ' +
            'TC: NE=''NEW'' ren NEW; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNew', 'RenSame');
        Cell('N', 'N', 'GetNew', 'RenSameIf');
        Assert.AreEqual(
            'N: NE=''NEW'' ren NEW; ' +
            'Ni: OK ren NEW f >NEW/oth var NEW/oth rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNew', 'Mod');
        Cell('G', 'T', 'GetNew', 'ModIf');
        Cell('G', 'S', 'GetNew', 'Mod');
        Cell('G', 'S', 'GetNew', 'ModIf');
        Cell('G', 'TC', 'GetNew', 'Mod');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: EXID f >NEW/oth; ' +
            'S: NE=''NEW''; ' +
            'Si: EXID f >NEW/oth; ' +
            'TC: NE=''NEW''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNew', 'Mod');
        Cell('N', 'N', 'GetNew', 'ModIf');
        Assert.AreEqual(
            'N: NE=''NEW''; ' +
            'Ni: OK f >NEW/oth var NEW/oth rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNew', 'Del');
        Cell('G', 'T', 'GetNew', 'DelIf');
        Cell('G', 'S', 'GetNew', 'Del');
        Cell('G', 'S', 'GetNew', 'DelIf');
        Cell('G', 'TC', 'GetNew', 'Del');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: EXID f >NEW/oth; ' +
            'S: NE=''NEW''; ' +
            'Si: EXID f >NEW/oth; ' +
            'TC: NE=''NEW''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNew_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNew', 'Del');
        Cell('N', 'N', 'GetNew', 'DelIf');
        Assert.AreEqual(
            'N: NE=''NEW''; ' +
            'Ni: OK f >NEW/oth var NEW/oth rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNewSid', 'RenFree');
        Cell('G', 'T', 'GetNewSid', 'RenFreeIf');
        Cell('G', 'S', 'GetNewSid', 'RenFree');
        Cell('G', 'S', 'GetNewSid', 'RenFreeIf');
        Cell('G', 'TC', 'GetNewSid', 'RenFree');
        Cell('G', 'TC', 'GetNewSid', 'RenFreeIf');
        Cell('G', 'SC', 'GetNewSid', 'RenFree');
        Cell('G', 'SC', 'GetNewSid', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenFree_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNewSid', 'RenFree');
        Cell('N', 'N', 'GetNewSid', 'RenFreeIf');
        Assert.AreEqual(
            'N: SID=''R2'' ren R2; ' +
            'Ni: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNewSid', 'RenOther');
        Cell('G', 'T', 'GetNewSid', 'RenOtherIf');
        Cell('G', 'S', 'GetNewSid', 'RenOther');
        Cell('G', 'S', 'GetNewSid', 'RenOtherIf');
        Cell('G', 'TC', 'GetNewSid', 'RenOther');
        Cell('G', 'TC', 'GetNewSid', 'RenOtherIf');
        Cell('G', 'SC', 'GetNewSid', 'RenOther');
        Cell('G', 'SC', 'GetNewSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNewSid', 'RenOther');
        Cell('N', 'N', 'GetNewSid', 'RenOtherIf');
        Assert.AreEqual(
            'N: SID=''OTH'' ren OTH; ' +
            'Ni: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNewSid', 'RenSame');
        Cell('G', 'T', 'GetNewSid', 'RenSameIf');
        Cell('G', 'S', 'GetNewSid', 'RenSame');
        Cell('G', 'S', 'GetNewSid', 'RenSameIf');
        Cell('G', 'TC', 'GetNewSid', 'RenSame');
        Cell('G', 'TC', 'GetNewSid', 'RenSameIf');
        Cell('G', 'SC', 'GetNewSid', 'RenSame');
        Cell('G', 'SC', 'GetNewSid', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''NEW'' ren NEW; ' +
            'Ti: SID=''NEW'' ren NEW; ' +
            'S: SID=''NEW'' ren NEW; ' +
            'Si: SID=''NEW'' ren NEW; ' +
            'TC: SID=''NEW'' ren NEW; ' +
            'TCi: SID=''NEW'' ren NEW; ' +
            'SC: SID=''NEW'' ren NEW; ' +
            'SCi: SID=''NEW'' ren NEW; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_RenSame_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNewSid', 'RenSame');
        Cell('N', 'N', 'GetNewSid', 'RenSameIf');
        Assert.AreEqual(
            'N: SID=''NEW'' ren NEW; ' +
            'Ni: SID=''NEW'' ren NEW; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_Mod_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNewSid', 'Mod');
        Cell('G', 'T', 'GetNewSid', 'ModIf');
        Cell('G', 'S', 'GetNewSid', 'Mod');
        Cell('G', 'S', 'GetNewSid', 'ModIf');
        Cell('G', 'TC', 'GetNewSid', 'Mod');
        Cell('G', 'TC', 'GetNewSid', 'ModIf');
        Cell('G', 'SC', 'GetNewSid', 'Mod');
        Cell('G', 'SC', 'GetNewSid', 'ModIf');
        Assert.AreEqual(
            'T: SID=''NEW''; ' +
            'Ti: SID=''NEW''; ' +
            'S: SID=''NEW''; ' +
            'Si: SID=''NEW''; ' +
            'TC: SID=''NEW''; ' +
            'TCi: SID=''NEW''; ' +
            'SC: SID=''NEW''; ' +
            'SCi: SID=''NEW''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_Mod_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNewSid', 'Mod');
        Cell('N', 'N', 'GetNewSid', 'ModIf');
        Assert.AreEqual(
            'N: SID=''NEW''; ' +
            'Ni: SID=''NEW''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNewSid', 'Del');
        Cell('G', 'T', 'GetNewSid', 'DelIf');
        Cell('G', 'S', 'GetNewSid', 'Del');
        Cell('G', 'S', 'GetNewSid', 'DelIf');
        Cell('G', 'TC', 'GetNewSid', 'Del');
        Cell('G', 'TC', 'GetNewSid', 'DelIf');
        Cell('G', 'SC', 'GetNewSid', 'Del');
        Cell('G', 'SC', 'GetNewSid', 'DelIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW''; ' +
            'TCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW''; ' +
            'SCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNewSid_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNewSid', 'Del');
        Cell('N', 'N', 'GetNewSid', 'DelIf');
        Assert.AreEqual(
            'N: NE=''NEW''; ' +
            'Ni: OK f >NEW/n var NEW/n rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_RenFree_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNull', 'RenFree');
        Cell('G', 'T', 'GetNull', 'RenFreeIf');
        Cell('G', 'S', 'GetNull', 'RenFree');
        Cell('G', 'S', 'GetNull', 'RenFreeIf');
        Cell('G', 'TC', 'GetNull', 'RenFree');
        Cell('G', 'TC', 'GetNull', 'RenFreeIf');
        Cell('G', 'SC', 'GetNull', 'RenFree');
        Cell('G', 'SC', 'GetNull', 'RenFreeIf');
        Assert.AreEqual(
            'T: EX=''R2'' ren R2 >R2/0; ' +
            'Ti: EX=''R2'' ren R2 t >R2/0; ' +
            'S: EX=''R2'' ren R2 >R2/0; ' +
            'Si: EX=''R2'' ren R2 t >R2/0; ' +
            'TC: EX=''R2'' ren R2 >R2/0; ' +
            'TCi: EX=''R2'' ren R2 t >R2/0; ' +
            'SC: EX=''R2'' ren R2 >R2/0; ' +
            'SCi: EX=''R2'' ren R2 t >R2/0; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_RenOther_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNull', 'RenOther');
        Cell('G', 'T', 'GetNull', 'RenOtherIf');
        Cell('G', 'S', 'GetNull', 'RenOther');
        Cell('G', 'S', 'GetNull', 'RenOtherIf');
        Cell('G', 'TC', 'GetNull', 'RenOther');
        Cell('G', 'TC', 'GetNull', 'RenOtherIf');
        Cell('G', 'SC', 'GetNull', 'RenOther');
        Cell('G', 'SC', 'GetNull', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OUT'' ren OUT; ' +
            'Ti: EX=''OUT'' ren OUT; ' +
            'S: EX=''OUT'' ren OUT; ' +
            'Si: EX=''OUT'' ren OUT; ' +
            'TC: EX=''OUT'' ren OUT; ' +
            'TCi: EX=''OUT'' ren OUT; ' +
            'SC: EX=''OUT'' ren OUT; ' +
            'SCi: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_RenOther_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNull', 'RenOther');
        Cell('N', 'N', 'GetNull', 'RenOtherIf');
        Assert.AreEqual(
            'N: EX=''OUT'' ren OUT; ' +
            'Ni: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_RenSame_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNull', 'RenSame');
        Cell('G', 'T', 'GetNull', 'RenSameIf');
        Cell('G', 'S', 'GetNull', 'RenSame');
        Cell('G', 'S', 'GetNull', 'RenSameIf');
        Cell('G', 'TC', 'GetNull', 'RenSame');
        Cell('G', 'TC', 'GetNull', 'RenSameIf');
        Cell('G', 'SC', 'GetNull', 'RenSame');
        Cell('G', 'SC', 'GetNull', 'RenSameIf');
        Assert.AreEqual(
            'T: EX=''OTH'' ren OTH >OTH/0; ' +
            'Ti: EX=''OTH'' ren OTH t >OTH/0; ' +
            'S: EX=''OTH'' ren OTH >OTH/0; ' +
            'Si: EX=''OTH'' ren OTH t >OTH/0; ' +
            'TC: EX=''OTH'' ren OTH >OTH/0; ' +
            'TCi: EX=''OTH'' ren OTH t >OTH/0; ' +
            'SC: EX=''OTH'' ren OTH >OTH/0; ' +
            'SCi: EX=''OTH'' ren OTH t >OTH/0; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_Del_G()
    begin
        Got := '';
        Cell('G', 'T', 'GetNull', 'Del');
        Cell('G', 'T', 'GetNull', 'DelIf');
        Cell('G', 'S', 'GetNull', 'Del');
        Cell('G', 'S', 'GetNull', 'DelIf');
        Cell('G', 'TC', 'GetNull', 'Del');
        Cell('G', 'TC', 'GetNull', 'DelIf');
        Cell('G', 'SC', 'GetNull', 'Del');
        Cell('G', 'SC', 'GetNull', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/0 var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetNull_Del_N()
    begin
        Got := '';
        Cell('N', 'N', 'GetNull', 'Del');
        Cell('N', 'N', 'GetNull', 'DelIf');
        Assert.AreEqual(
            'N: OK >OTH/0 var OTH/0 rows OUT/out/; ' +
            'Ni: OK t >OTH/0 var OTH/0 rows OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenFree_F()
    begin
        Got := '';
        Cell('F', 'T', 'None', 'RenFree');
        Cell('F', 'T', 'None', 'RenFreeIf');
        Cell('F', 'S', 'None', 'RenFree');
        Cell('F', 'S', 'None', 'RenFreeIf');
        Cell('F', 'TC', 'None', 'RenFree');
        Cell('F', 'TC', 'None', 'RenFreeIf');
        Cell('F', 'SC', 'None', 'RenFree');
        Cell('F', 'SC', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren R2; ' +
            'Ti: OK ren R2 f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW'' ren R2; ' +
            'Si: OK ren R2 f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW'' ren R2; ' +
            'TCi: OK ren R2 f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW'' ren R2; ' +
            'SCi: OK ren R2 f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenOther_F()
    begin
        Got := '';
        Cell('F', 'T', 'None', 'RenOther');
        Cell('F', 'T', 'None', 'RenOtherIf');
        Cell('F', 'S', 'None', 'RenOther');
        Cell('F', 'S', 'None', 'RenOtherIf');
        Cell('F', 'TC', 'None', 'RenOther');
        Cell('F', 'TC', 'None', 'RenOtherIf');
        Cell('F', 'SC', 'None', 'RenOther');
        Cell('F', 'SC', 'None', 'RenOtherIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren OTH; ' +
            'Ti: OK ren OTH f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW'' ren OTH; ' +
            'Si: OK ren OTH f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW'' ren OTH; ' +
            'TCi: OK ren OTH f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW'' ren OTH; ' +
            'SCi: OK ren OTH f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_F()
    begin
        Got := '';
        Cell('F', 'T', 'None', 'RenSame');
        Cell('F', 'T', 'None', 'RenSameIf');
        Cell('F', 'S', 'None', 'RenSame');
        Cell('F', 'S', 'None', 'RenSameIf');
        Cell('F', 'TC', 'None', 'RenSame');
        Cell('F', 'TC', 'None', 'RenSameIf');
        Cell('F', 'SC', 'None', 'RenSame');
        Cell('F', 'SC', 'None', 'RenSameIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren NEW; ' +
            'Ti: OK ren NEW f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW'' ren NEW; ' +
            'Si: OK ren NEW f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW'' ren NEW; ' +
            'TCi: OK ren NEW f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW'' ren NEW; ' +
            'SCi: OK ren NEW f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_F()
    begin
        Got := '';
        Cell('F', 'T', 'None', 'Mod');
        Cell('F', 'T', 'None', 'ModIf');
        Cell('F', 'S', 'None', 'Mod');
        Cell('F', 'S', 'None', 'ModIf');
        Cell('F', 'TC', 'None', 'Mod');
        Cell('F', 'TC', 'None', 'ModIf');
        Cell('F', 'SC', 'None', 'Mod');
        Cell('F', 'SC', 'None', 'ModIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW''; ' +
            'TCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW''; ' +
            'SCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_F()
    begin
        Got := '';
        Cell('F', 'T', 'None', 'Del');
        Cell('F', 'T', 'None', 'DelIf');
        Cell('F', 'S', 'None', 'Del');
        Cell('F', 'S', 'None', 'DelIf');
        Cell('F', 'TC', 'None', 'Del');
        Cell('F', 'TC', 'None', 'DelIf');
        Cell('F', 'SC', 'None', 'Del');
        Cell('F', 'SC', 'None', 'DelIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TC: NE=''NEW''; ' +
            'TCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'SC: NE=''NEW''; ' +
            'SCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenOther_F()
    begin
        Got := '';
        Cell('F', 'T', 'KeyOther', 'RenOther');
        Cell('F', 'T', 'KeyOther', 'RenOtherIf');
        Cell('F', 'S', 'KeyOther', 'RenOther');
        Cell('F', 'S', 'KeyOther', 'RenOtherIf');
        Cell('F', 'TC', 'KeyOther', 'RenOther');
        Cell('F', 'TC', 'KeyOther', 'RenOtherIf');
        Cell('F', 'SC', 'KeyOther', 'RenOther');
        Cell('F', 'SC', 'KeyOther', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OUT'' ren OUT; ' +
            'Ti: EX=''OUT'' ren OUT; ' +
            'S: EX=''OUT'' ren OUT; ' +
            'Si: EX=''OUT'' ren OUT; ' +
            'TC: EX=''OUT'' ren OUT; ' +
            'TCi: EX=''OUT'' ren OUT; ' +
            'SC: EX=''OUT'' ren OUT; ' +
            'SCi: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Del_F()
    begin
        Got := '';
        Cell('F', 'T', 'KeyOther', 'Del');
        Cell('F', 'T', 'KeyOther', 'DelIf');
        Cell('F', 'S', 'KeyOther', 'Del');
        Cell('F', 'S', 'KeyOther', 'DelIf');
        Cell('F', 'TC', 'KeyOther', 'Del');
        Cell('F', 'TC', 'KeyOther', 'DelIf');
        Cell('F', 'SC', 'KeyOther', 'Del');
        Cell('F', 'SC', 'KeyOther', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_RenOther_F()
    begin
        Got := '';
        Cell('F', 'T', 'KeyHeld', 'RenOther');
        Cell('F', 'T', 'KeyHeld', 'RenOtherIf');
        Cell('F', 'S', 'KeyHeld', 'RenOther');
        Cell('F', 'S', 'KeyHeld', 'RenOtherIf');
        Cell('F', 'TC', 'KeyHeld', 'RenOther');
        Cell('F', 'TC', 'KeyHeld', 'RenOtherIf');
        Cell('F', 'SC', 'KeyHeld', 'RenOther');
        Cell('F', 'SC', 'KeyHeld', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OTH'' ren OTH; ' +
            'Ti: EX=''OTH'' ren OTH; ' +
            'S: EX=''OTH'' ren OTH; ' +
            'Si: EX=''OTH'' ren OTH; ' +
            'TC: EX=''OTH'' ren OTH; ' +
            'TCi: EX=''OTH'' ren OTH; ' +
            'SC: EX=''OTH'' ren OTH; ' +
            'SCi: EX=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyHeld_Del_F()
    begin
        Got := '';
        Cell('F', 'T', 'KeyHeld', 'Del');
        Cell('F', 'T', 'KeyHeld', 'DelIf');
        Cell('F', 'S', 'KeyHeld', 'Del');
        Cell('F', 'S', 'KeyHeld', 'DelIf');
        Cell('F', 'TC', 'KeyHeld', 'Del');
        Cell('F', 'TC', 'KeyHeld', 'DelIf');
        Cell('F', 'SC', 'KeyHeld', 'Del');
        Cell('F', 'SC', 'KeyHeld', 'DelIf');
        Assert.AreEqual(
            'T: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Ti: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'S: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Si: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenFree_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetSid', 'RenFree');
        Cell('F', 'T', 'GetSid', 'RenFreeIf');
        Cell('F', 'S', 'GetSid', 'RenFree');
        Cell('F', 'S', 'GetSid', 'RenFreeIf');
        Cell('F', 'TC', 'GetSid', 'RenFree');
        Cell('F', 'TC', 'GetSid', 'RenFreeIf');
        Cell('F', 'SC', 'GetSid', 'RenFree');
        Cell('F', 'SC', 'GetSid', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenOther_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetSid', 'RenOther');
        Cell('F', 'T', 'GetSid', 'RenOtherIf');
        Cell('F', 'S', 'GetSid', 'RenOther');
        Cell('F', 'S', 'GetSid', 'RenOtherIf');
        Cell('F', 'TC', 'GetSid', 'RenOther');
        Cell('F', 'TC', 'GetSid', 'RenOtherIf');
        Cell('F', 'SC', 'GetSid', 'RenOther');
        Cell('F', 'SC', 'GetSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenSame_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetSid', 'RenSame');
        Cell('F', 'T', 'GetSid', 'RenSameIf');
        Cell('F', 'S', 'GetSid', 'RenSame');
        Cell('F', 'S', 'GetSid', 'RenSameIf');
        Cell('F', 'TC', 'GetSid', 'RenSame');
        Cell('F', 'TC', 'GetSid', 'RenSameIf');
        Cell('F', 'SC', 'GetSid', 'RenSame');
        Cell('F', 'SC', 'GetSid', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Mod_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetSid', 'Mod');
        Cell('F', 'T', 'GetSid', 'ModIf');
        Cell('F', 'S', 'GetSid', 'Mod');
        Cell('F', 'S', 'GetSid', 'ModIf');
        Cell('F', 'TC', 'GetSid', 'Mod');
        Cell('F', 'TC', 'GetSid', 'ModIf');
        Cell('F', 'SC', 'GetSid', 'Mod');
        Cell('F', 'SC', 'GetSid', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OTH''; ' +
            'Ti: SID=''OTH''; ' +
            'S: SID=''OTH''; ' +
            'Si: SID=''OTH''; ' +
            'TC: SID=''OTH''; ' +
            'TCi: SID=''OTH''; ' +
            'SC: SID=''OTH''; ' +
            'SCi: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Del_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetSid', 'Del');
        Cell('F', 'T', 'GetSid', 'DelIf');
        Cell('F', 'S', 'GetSid', 'Del');
        Cell('F', 'S', 'GetSid', 'DelIf');
        Cell('F', 'TC', 'GetSid', 'Del');
        Cell('F', 'TC', 'GetSid', 'DelIf');
        Cell('F', 'SC', 'GetSid', 'Del');
        Cell('F', 'SC', 'GetSid', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'SCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Mod_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetMove', 'Mod');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Del_F()
    begin
        Got := '';
        Cell('F', 'T', 'GetMove', 'Del');
        Assert.AreEqual(
            'T: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenFree_H()
    begin
        Got := '';
        Cell('H', 'T', 'None', 'RenFree');
        Cell('H', 'T', 'None', 'RenFreeIf');
        Cell('H', 'S', 'None', 'RenFree');
        Cell('H', 'S', 'None', 'RenFreeIf');
        Cell('H', 'TC', 'None', 'RenFree');
        Cell('H', 'TC', 'None', 'RenFreeIf');
        Cell('H', 'SC', 'None', 'RenFree');
        Cell('H', 'SC', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'T: SID=''R2'' ren R2; ' +
            'Ti: SID=''R2'' ren R2; ' +
            'S: SID=''R2'' ren R2; ' +
            'Si: SID=''R2'' ren R2; ' +
            'TC: SID=''R2'' ren R2; ' +
            'TCi: SID=''R2'' ren R2; ' +
            'SC: SID=''R2'' ren R2; ' +
            'SCi: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenFree_M()
    begin
        Got := '';
        Cell('M', 'T', 'None', 'RenFree');
        Cell('M', 'T', 'None', 'RenFreeIf');
        Cell('M', 'S', 'None', 'RenFree');
        Cell('M', 'S', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren R2; ' +
            'Ti: OK ren R2 f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ' +
            'S: NE=''NEW'' ren R2; ' +
            'Si: OK ren R2 f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenFree_M()
    begin
        Got := '';
        Cell('M', 'T', 'KeyOther', 'RenFree');
        Cell('M', 'T', 'KeyOther', 'RenFreeIf');
        Cell('M', 'S', 'KeyOther', 'RenFree');
        Cell('M', 'S', 'KeyOther', 'RenFreeIf');
        Assert.AreEqual(
            'T: EX=''R2'' ren R2 >R2/0; ' +
            'Ti: EX=''R2'' ren R2 t >R2/0; ' +
            'S: EX=''R2'' ren R2 >R2/0; ' +
            'Si: EX=''R2'' ren R2 t >R2/0; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenOther_H()
    begin
        Got := '';
        Cell('H', 'T', 'None', 'RenOther');
        Cell('H', 'T', 'None', 'RenOtherIf');
        Cell('H', 'S', 'None', 'RenOther');
        Cell('H', 'S', 'None', 'RenOtherIf');
        Cell('H', 'TC', 'None', 'RenOther');
        Cell('H', 'TC', 'None', 'RenOtherIf');
        Cell('H', 'SC', 'None', 'RenOther');
        Cell('H', 'SC', 'None', 'RenOtherIf');
        Assert.AreEqual(
            'T: SID=''OTH'' ren OTH; ' +
            'Ti: SID=''OTH'' ren OTH; ' +
            'S: SID=''OTH'' ren OTH; ' +
            'Si: SID=''OTH'' ren OTH; ' +
            'TC: SID=''OTH'' ren OTH; ' +
            'TCi: SID=''OTH'' ren OTH; ' +
            'SC: SID=''OTH'' ren OTH; ' +
            'SCi: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenOther_M()
    begin
        Got := '';
        Cell('M', 'T', 'None', 'RenOther');
        Cell('M', 'T', 'None', 'RenOtherIf');
        Cell('M', 'S', 'None', 'RenOther');
        Cell('M', 'S', 'None', 'RenOtherIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren OTH; ' +
            'Ti: OK ren OTH f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ' +
            'S: NE=''NEW'' ren OTH; ' +
            'Si: OK ren OTH f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenOther_M()
    begin
        Got := '';
        Cell('M', 'T', 'KeyOther', 'RenOther');
        Cell('M', 'T', 'KeyOther', 'RenOtherIf');
        Cell('M', 'S', 'KeyOther', 'RenOther');
        Cell('M', 'S', 'KeyOther', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OUT'' ren OUT; ' +
            'Ti: EX=''OUT'' ren OUT; ' +
            'S: EX=''OUT'' ren OUT; ' +
            'Si: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenOther_M()
    begin
        Got := '';
        Cell('M', 'T', 'GetSid', 'RenOther');
        Cell('M', 'T', 'GetSid', 'RenOtherIf');
        Cell('M', 'S', 'GetSid', 'RenOther');
        Cell('M', 'S', 'GetSid', 'RenOtherIf');
        Assert.AreEqual(
            'T: EX=''OUT'' ren OUT; ' +
            'Ti: EX=''OUT'' ren OUT; ' +
            'S: EX=''OUT'' ren OUT; ' +
            'Si: EX=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_H()
    begin
        Got := '';
        Cell('H', 'T', 'None', 'RenSame');
        Cell('H', 'T', 'None', 'RenSameIf');
        Cell('H', 'S', 'None', 'RenSame');
        Cell('H', 'S', 'None', 'RenSameIf');
        Cell('H', 'TC', 'None', 'RenSame');
        Cell('H', 'TC', 'None', 'RenSameIf');
        Cell('H', 'SC', 'None', 'RenSame');
        Cell('H', 'SC', 'None', 'RenSameIf');
        Assert.AreEqual(
            'T: SID=''OUT'' ren OUT; ' +
            'Ti: SID=''OUT'' ren OUT; ' +
            'S: SID=''OUT'' ren OUT; ' +
            'Si: SID=''OUT'' ren OUT; ' +
            'TC: SID=''OUT'' ren OUT; ' +
            'TCi: SID=''OUT'' ren OUT; ' +
            'SC: SID=''OUT'' ren OUT; ' +
            'SCi: SID=''OUT'' ren OUT; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_M()
    begin
        Got := '';
        Cell('M', 'T', 'None', 'RenSame');
        Cell('M', 'T', 'None', 'RenSameIf');
        Cell('M', 'S', 'None', 'RenSame');
        Cell('M', 'S', 'None', 'RenSameIf');
        Assert.AreEqual(
            'T: NE=''NEW'' ren NEW; ' +
            'Ti: OK ren NEW f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ' +
            'S: NE=''NEW'' ren NEW; ' +
            'Si: OK ren NEW f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenSame_M()
    begin
        Got := '';
        Cell('M', 'T', 'KeyOther', 'RenSame');
        Cell('M', 'T', 'KeyOther', 'RenSameIf');
        Cell('M', 'S', 'KeyOther', 'RenSame');
        Cell('M', 'S', 'KeyOther', 'RenSameIf');
        Assert.AreEqual(
            'T: EX=''OTH'' ren OTH >OTH/0; ' +
            'Ti: EX=''OTH'' ren OTH t >OTH/0; ' +
            'S: EX=''OTH'' ren OTH >OTH/0; ' +
            'Si: EX=''OTH'' ren OTH t >OTH/0; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_H()
    begin
        Got := '';
        Cell('H', 'T', 'None', 'Mod');
        Cell('H', 'T', 'None', 'ModIf');
        Cell('H', 'S', 'None', 'Mod');
        Cell('H', 'S', 'None', 'ModIf');
        Cell('H', 'TC', 'None', 'Mod');
        Cell('H', 'TC', 'None', 'ModIf');
        Cell('H', 'SC', 'None', 'Mod');
        Cell('H', 'SC', 'None', 'ModIf');
        Assert.AreEqual(
            'T: SID=''OUT''; ' +
            'Ti: SID=''OUT''; ' +
            'S: SID=''OUT''; ' +
            'Si: SID=''OUT''; ' +
            'TC: SID=''OUT''; ' +
            'TCi: SID=''OUT''; ' +
            'SC: SID=''OUT''; ' +
            'SCi: SID=''OUT''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_M()
    begin
        Got := '';
        Cell('M', 'T', 'None', 'Mod');
        Cell('M', 'T', 'None', 'ModIf');
        Cell('M', 'S', 'None', 'Mod');
        Cell('M', 'S', 'None', 'ModIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Mod_M()
    begin
        Got := '';
        Cell('M', 'T', 'KeyOther', 'Mod');
        Cell('M', 'T', 'KeyOther', 'ModIf');
        Cell('M', 'S', 'KeyOther', 'Mod');
        Cell('M', 'S', 'KeyOther', 'ModIf');
        Assert.AreEqual(
            'T: EX=''OTH'' >OTH/0; ' +
            'Ti: EX=''OTH'' t >OTH/0; ' +
            'S: EX=''OTH'' >OTH/0; ' +
            'Si: EX=''OTH'' t >OTH/0; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_H()
    begin
        Got := '';
        Cell('H', 'T', 'None', 'Del');
        Cell('H', 'T', 'None', 'DelIf');
        Cell('H', 'S', 'None', 'Del');
        Cell('H', 'S', 'None', 'DelIf');
        Cell('H', 'TC', 'None', 'Del');
        Cell('H', 'TC', 'None', 'DelIf');
        Cell('H', 'SC', 'None', 'Del');
        Cell('H', 'SC', 'None', 'DelIf');
        Assert.AreEqual(
            'T: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Ti: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'S: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'Si: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'TCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SC: OK >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ' +
            'SCi: OK t >OUT/n var OUT/n rows OTH/oth/ OUT/n/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_M()
    begin
        Got := '';
        Cell('M', 'T', 'None', 'Del');
        Cell('M', 'T', 'None', 'DelIf');
        Cell('M', 'S', 'None', 'Del');
        Cell('M', 'S', 'None', 'DelIf');
        Assert.AreEqual(
            'T: NE=''NEW''; ' +
            'Ti: OK f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ' +
            'S: NE=''NEW''; ' +
            'Si: OK f >NEW/0 var NEW/0 rows NEW/0/mod OTH/0/ OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Del_M()
    begin
        Got := '';
        Cell('M', 'T', 'KeyOther', 'Del');
        Cell('M', 'T', 'KeyOther', 'DelIf');
        Cell('M', 'S', 'KeyOther', 'Del');
        Cell('M', 'S', 'KeyOther', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/0 var OTH/0 rows OTH/0/mod OUT/0/; ' +
            'Ti: OK t >OTH/0 var OTH/0 rows OTH/0/mod OUT/0/; ' +
            'S: OK >OTH/0 var OTH/0 rows OTH/0/mod OUT/0/; ' +
            'Si: OK t >OTH/0 var OTH/0 rows OTH/0/mod OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Del_M()
    begin
        Got := '';
        Cell('M', 'T', 'GetSid', 'Del');
        Cell('M', 'T', 'GetSid', 'DelIf');
        Cell('M', 'S', 'GetSid', 'Del');
        Cell('M', 'S', 'GetSid', 'DelIf');
        Assert.AreEqual(
            'T: OK >OTH/n var OTH/n rows OTH/n/mod OUT/0/; ' +
            'Ti: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/0/; ' +
            'S: OK >OTH/n var OTH/n rows OTH/n/mod OUT/0/; ' +
            'Si: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/0/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenFree_P()
    begin
        Got := '';
        Cell('G', 'CC', 'None', 'RenFree');
        Cell('G', 'CC', 'None', 'RenFreeIf');
        Cell('G', 'TP', 'None', 'RenFree');
        Cell('G', 'TP', 'None', 'RenFreeIf');
        Cell('G', 'TQ', 'None', 'RenFree');
        Cell('G', 'TQ', 'None', 'RenFreeIf');
        Cell('G', 'V', 'None', 'RenFree');
        Cell('G', 'V', 'None', 'RenFreeIf');
        Cell('G', 'E', 'None', 'RenFree');
        Cell('G', 'E', 'None', 'RenFreeIf');
        Cell('G', 'A', 'None', 'RenFree');
        Cell('G', 'A', 'None', 'RenFreeIf');
        Assert.AreEqual(
            'CC: SID=''R2'' ren R2; ' +
            'CCi: SID=''R2'' ren R2; ' +
            'TP: SID=''R2'' ren R2; ' +
            'TPi: SID=''R2'' ren R2; ' +
            'TQ: SID=''R2'' ren R2; ' +
            'TQi: SID=''R2'' ren R2; ' +
            'V: SID=''R2'' ren R2; ' +
            'Vi: SID=''R2'' ren R2; ' +
            'E: SID=''R2'' ren R2; ' +
            'Ei: SID=''R2'' ren R2; ' +
            'A: OK ren R2 >R2/n var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'Ai: OK ren R2 t >R2/n var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_RenSame_P()
    begin
        Got := '';
        Cell('G', 'CC', 'None', 'RenSame');
        Cell('G', 'CC', 'None', 'RenSameIf');
        Cell('G', 'TP', 'None', 'RenSame');
        Cell('G', 'TP', 'None', 'RenSameIf');
        Cell('G', 'TQ', 'None', 'RenSame');
        Cell('G', 'TQ', 'None', 'RenSameIf');
        Cell('G', 'V', 'None', 'RenSame');
        Cell('G', 'V', 'None', 'RenSameIf');
        Cell('G', 'E', 'None', 'RenSame');
        Cell('G', 'E', 'None', 'RenSameIf');
        Cell('G', 'A', 'None', 'RenSame');
        Cell('G', 'A', 'None', 'RenSameIf');
        Assert.AreEqual(
            'CC: SID=''NEW'' ren NEW; ' +
            'CCi: SID=''NEW'' ren NEW; ' +
            'TP: SID=''NEW'' ren NEW; ' +
            'TPi: SID=''NEW'' ren NEW; ' +
            'TQ: SID=''NEW'' ren NEW; ' +
            'TQi: SID=''NEW'' ren NEW; ' +
            'V: SID=''NEW'' ren NEW; ' +
            'Vi: SID=''NEW'' ren NEW; ' +
            'E: SID=''NEW'' ren NEW; ' +
            'Ei: SID=''NEW'' ren NEW; ' +
            'A: OK ren NEW >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'Ai: OK ren NEW t >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Mod_P()
    begin
        Got := '';
        Cell('G', 'CC', 'None', 'Mod');
        Cell('G', 'CC', 'None', 'ModIf');
        Cell('G', 'TP', 'None', 'Mod');
        Cell('G', 'TP', 'None', 'ModIf');
        Cell('G', 'TQ', 'None', 'Mod');
        Cell('G', 'TQ', 'None', 'ModIf');
        Cell('G', 'V', 'None', 'Mod');
        Cell('G', 'V', 'None', 'ModIf');
        Cell('G', 'E', 'None', 'Mod');
        Cell('G', 'E', 'None', 'ModIf');
        Cell('G', 'A', 'None', 'Mod');
        Cell('G', 'A', 'None', 'ModIf');
        Assert.AreEqual(
            'CC: SID=''NEW''; ' +
            'CCi: SID=''NEW''; ' +
            'TP: SID=''NEW''; ' +
            'TPi: SID=''NEW''; ' +
            'TQ: SID=''NEW''; ' +
            'TQi: SID=''NEW''; ' +
            'V: SID=''NEW''; ' +
            'Vi: SID=''NEW''; ' +
            'E: SID=''NEW''; ' +
            'Ei: SID=''NEW''; ' +
            'A: OK >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'Ai: OK t >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_None_Del_P()
    begin
        Got := '';
        Cell('G', 'CC', 'None', 'Del');
        Cell('G', 'CC', 'None', 'DelIf');
        Cell('G', 'TP', 'None', 'Del');
        Cell('G', 'TP', 'None', 'DelIf');
        Cell('G', 'TQ', 'None', 'Del');
        Cell('G', 'TQ', 'None', 'DelIf');
        Cell('G', 'V', 'None', 'Del');
        Cell('G', 'V', 'None', 'DelIf');
        Cell('G', 'E', 'None', 'Del');
        Cell('G', 'E', 'None', 'DelIf');
        Cell('G', 'A', 'None', 'Del');
        Cell('G', 'A', 'None', 'DelIf');
        Assert.AreEqual(
            'CC: NE=''NEW''; ' +
            'CCi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TP: NE=''NEW''; ' +
            'TPi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'TQ: NE=''NEW''; ' +
            'TQi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'V: NE=''NEW''; ' +
            'Vi: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'E: NE=''NEW''; ' +
            'Ei: OK f >NEW/n var NEW/n rows NEW/n/mod OTH/oth/ OUT/out/; ' +
            'A: OK >NEW/n var NEW/n rows OTH/oth/ OUT/out/; ' +
            'Ai: OK t >NEW/n var NEW/n rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenFree_P()
    begin
        Got := '';
        Cell('G', 'CC', 'KeyOther', 'RenFree');
        Cell('G', 'CC', 'KeyOther', 'RenFreeIf');
        Cell('G', 'TP', 'KeyOther', 'RenFree');
        Cell('G', 'TP', 'KeyOther', 'RenFreeIf');
        Cell('G', 'TQ', 'KeyOther', 'RenFree');
        Cell('G', 'TQ', 'KeyOther', 'RenFreeIf');
        Cell('G', 'V', 'KeyOther', 'RenFree');
        Cell('G', 'V', 'KeyOther', 'RenFreeIf');
        Cell('G', 'E', 'KeyOther', 'RenFree');
        Cell('G', 'E', 'KeyOther', 'RenFreeIf');
        Assert.AreEqual(
            'CC: SID=''R2'' ren R2; ' +
            'CCi: SID=''R2'' ren R2; ' +
            'TP: SID=''R2'' ren R2; ' +
            'TPi: SID=''R2'' ren R2; ' +
            'TQ: SID=''R2'' ren R2; ' +
            'TQi: SID=''R2'' ren R2; ' +
            'V: SID=''R2'' ren R2; ' +
            'Vi: SID=''R2'' ren R2; ' +
            'E: SID=''R2'' ren R2; ' +
            'Ei: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_RenSame_P()
    begin
        Got := '';
        Cell('G', 'CC', 'KeyOther', 'RenSame');
        Cell('G', 'CC', 'KeyOther', 'RenSameIf');
        Cell('G', 'TP', 'KeyOther', 'RenSame');
        Cell('G', 'TP', 'KeyOther', 'RenSameIf');
        Cell('G', 'TQ', 'KeyOther', 'RenSame');
        Cell('G', 'TQ', 'KeyOther', 'RenSameIf');
        Cell('G', 'V', 'KeyOther', 'RenSame');
        Cell('G', 'V', 'KeyOther', 'RenSameIf');
        Cell('G', 'E', 'KeyOther', 'RenSame');
        Cell('G', 'E', 'KeyOther', 'RenSameIf');
        Assert.AreEqual(
            'CC: SID=''OTH'' ren OTH; ' +
            'CCi: SID=''OTH'' ren OTH; ' +
            'TP: SID=''OTH'' ren OTH; ' +
            'TPi: SID=''OTH'' ren OTH; ' +
            'TQ: SID=''OTH'' ren OTH; ' +
            'TQi: SID=''OTH'' ren OTH; ' +
            'V: SID=''OTH'' ren OTH; ' +
            'Vi: SID=''OTH'' ren OTH; ' +
            'E: SID=''OTH'' ren OTH; ' +
            'Ei: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Mod_P()
    begin
        Got := '';
        Cell('G', 'CC', 'KeyOther', 'Mod');
        Cell('G', 'CC', 'KeyOther', 'ModIf');
        Cell('G', 'TP', 'KeyOther', 'Mod');
        Cell('G', 'TP', 'KeyOther', 'ModIf');
        Cell('G', 'TQ', 'KeyOther', 'Mod');
        Cell('G', 'TQ', 'KeyOther', 'ModIf');
        Cell('G', 'V', 'KeyOther', 'Mod');
        Cell('G', 'V', 'KeyOther', 'ModIf');
        Cell('G', 'E', 'KeyOther', 'Mod');
        Cell('G', 'E', 'KeyOther', 'ModIf');
        Assert.AreEqual(
            'CC: SID=''OTH''; ' +
            'CCi: SID=''OTH''; ' +
            'TP: SID=''OTH''; ' +
            'TPi: SID=''OTH''; ' +
            'TQ: SID=''OTH''; ' +
            'TQi: SID=''OTH''; ' +
            'V: SID=''OTH''; ' +
            'Vi: SID=''OTH''; ' +
            'E: SID=''OTH''; ' +
            'Ei: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_KeyOther_Del_P()
    begin
        Got := '';
        Cell('G', 'CC', 'KeyOther', 'Del');
        Cell('G', 'CC', 'KeyOther', 'DelIf');
        Cell('G', 'TP', 'KeyOther', 'Del');
        Cell('G', 'TP', 'KeyOther', 'DelIf');
        Cell('G', 'TQ', 'KeyOther', 'Del');
        Cell('G', 'TQ', 'KeyOther', 'DelIf');
        Cell('G', 'V', 'KeyOther', 'Del');
        Cell('G', 'V', 'KeyOther', 'DelIf');
        Cell('G', 'E', 'KeyOther', 'Del');
        Assert.AreEqual(
            'CC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'CCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TP: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TPi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TQ: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TQi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'V: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Vi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'E: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenFree_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetSid', 'RenFree');
        Cell('G', 'CC', 'GetSid', 'RenFreeIf');
        Cell('G', 'TP', 'GetSid', 'RenFree');
        Cell('G', 'TP', 'GetSid', 'RenFreeIf');
        Cell('G', 'TQ', 'GetSid', 'RenFree');
        Cell('G', 'TQ', 'GetSid', 'RenFreeIf');
        Cell('G', 'V', 'GetSid', 'RenFree');
        Cell('G', 'V', 'GetSid', 'RenFreeIf');
        Cell('G', 'E', 'GetSid', 'RenFree');
        Cell('G', 'E', 'GetSid', 'RenFreeIf');
        Cell('G', 'A', 'GetSid', 'RenFree');
        Cell('G', 'A', 'GetSid', 'RenFreeIf');
        Assert.AreEqual(
            'CC: SID=''R2'' ren R2; ' +
            'CCi: SID=''R2'' ren R2; ' +
            'TP: SID=''R2'' ren R2; ' +
            'TPi: SID=''R2'' ren R2; ' +
            'TQ: SID=''R2'' ren R2; ' +
            'TQi: SID=''R2'' ren R2; ' +
            'V: SID=''R2'' ren R2; ' +
            'Vi: SID=''R2'' ren R2; ' +
            'E: SID=''R2'' ren R2; ' +
            'Ei: SID=''R2'' ren R2; ' +
            'A: SID=''R2'' ren R2; ' +
            'Ai: SID=''R2'' ren R2; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_RenSame_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetSid', 'RenSame');
        Cell('G', 'CC', 'GetSid', 'RenSameIf');
        Cell('G', 'TP', 'GetSid', 'RenSame');
        Cell('G', 'TP', 'GetSid', 'RenSameIf');
        Cell('G', 'TQ', 'GetSid', 'RenSame');
        Cell('G', 'TQ', 'GetSid', 'RenSameIf');
        Cell('G', 'V', 'GetSid', 'RenSame');
        Cell('G', 'V', 'GetSid', 'RenSameIf');
        Cell('G', 'E', 'GetSid', 'RenSame');
        Cell('G', 'E', 'GetSid', 'RenSameIf');
        Cell('G', 'A', 'GetSid', 'RenSame');
        Cell('G', 'A', 'GetSid', 'RenSameIf');
        Assert.AreEqual(
            'CC: SID=''OTH'' ren OTH; ' +
            'CCi: SID=''OTH'' ren OTH; ' +
            'TP: SID=''OTH'' ren OTH; ' +
            'TPi: SID=''OTH'' ren OTH; ' +
            'TQ: SID=''OTH'' ren OTH; ' +
            'TQi: SID=''OTH'' ren OTH; ' +
            'V: SID=''OTH'' ren OTH; ' +
            'Vi: SID=''OTH'' ren OTH; ' +
            'E: SID=''OTH'' ren OTH; ' +
            'Ei: SID=''OTH'' ren OTH; ' +
            'A: SID=''OTH'' ren OTH; ' +
            'Ai: SID=''OTH'' ren OTH; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Mod_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetSid', 'Mod');
        Cell('G', 'CC', 'GetSid', 'ModIf');
        Cell('G', 'TP', 'GetSid', 'Mod');
        Cell('G', 'TP', 'GetSid', 'ModIf');
        Cell('G', 'TQ', 'GetSid', 'Mod');
        Cell('G', 'TQ', 'GetSid', 'ModIf');
        Cell('G', 'V', 'GetSid', 'Mod');
        Cell('G', 'V', 'GetSid', 'ModIf');
        Cell('G', 'E', 'GetSid', 'Mod');
        Cell('G', 'E', 'GetSid', 'ModIf');
        Cell('G', 'A', 'GetSid', 'Mod');
        Cell('G', 'A', 'GetSid', 'ModIf');
        Assert.AreEqual(
            'CC: SID=''OTH''; ' +
            'CCi: SID=''OTH''; ' +
            'TP: SID=''OTH''; ' +
            'TPi: SID=''OTH''; ' +
            'TQ: SID=''OTH''; ' +
            'TQi: SID=''OTH''; ' +
            'V: SID=''OTH''; ' +
            'Vi: SID=''OTH''; ' +
            'E: SID=''OTH''; ' +
            'Ei: SID=''OTH''; ' +
            'A: SID=''OTH''; ' +
            'Ai: SID=''OTH''; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetSid_Del_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetSid', 'Del');
        Cell('G', 'CC', 'GetSid', 'DelIf');
        Cell('G', 'TP', 'GetSid', 'Del');
        Cell('G', 'TP', 'GetSid', 'DelIf');
        Cell('G', 'TQ', 'GetSid', 'Del');
        Cell('G', 'TQ', 'GetSid', 'DelIf');
        Cell('G', 'V', 'GetSid', 'Del');
        Cell('G', 'V', 'GetSid', 'DelIf');
        Cell('G', 'E', 'GetSid', 'Del');
        Assert.AreEqual(
            'CC: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'CCi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TP: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TPi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TQ: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'TQi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'V: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'Vi: OK t >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ' +
            'E: OK >OTH/n var OTH/n rows OTH/n/mod OUT/out/; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Mod_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetMove', 'Mod');
        Assert.AreEqual(
            'CC: STALE; ',
            Got, 'answers');
    end;

    [Test]
    procedure SidMatrix_GetMove_Del_P()
    begin
        Got := '';
        Cell('G', 'CC', 'GetMove', 'Del');
        Assert.AreEqual(
            'CC: STALE; ',
            Got, 'answers');
    end;
}
