// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidBufferObjects.al
// Probe (al-runner issue 6924, pull request 11114): Modify and Rename of a variable whose SystemId is not the one of its row, for each way the variable
//   got its row and its id. No Insert runs. The answers are the ones of SidMatrix_*.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80655 "LT XN7B Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "LT XN7B State";
        Got: Text;

    local procedure Port(P: Text; Xml: Text)
    var
        Data: Record "LT XN7B Other" temporary;
        I: InStream;
        O: OutStream;
    begin
        Data.Data.CreateOutStream(O);
        O.WriteText(Xml);
        Data.Data.CreateInStream(I);
        case P of
            'Replace':
                Xmlport.Import(Xmlport::"LT XN7B Replace", I);
            'Update':
                Xmlport.Import(Xmlport::"LT XN7B Update", I);
            'Insert':
                Xmlport.Import(Xmlport::"LT XN7B Insert", I);
            'Sid':
                Xmlport.Import(Xmlport::"LT XN7B Sid", I);
        end;
    end;

    [Test]
    procedure SidBuffer_Tf()
    begin
        Got := '';
        State.Seed(); Tf_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Tf_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OTH/out rows OTH/oth/mod OUT/out/; ' +
            'ModT: OK var OTH/out rows OTH/oth/mod OUT/out/; ',
            Got, 'answers');
    end;

    local procedure Tf_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Tf_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfKey()
    begin
        Got := '';
        State.Seed(); TfKey_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfKey_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure TfKey_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfKey_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfNoPk()
    begin
        Got := '';
        State.Seed(); TfNoPk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfNoPk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfNoPk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfNoPk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfNoPk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfNoPk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfNoPk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfNoPk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfSkip()
    begin
        Got := '';
        State.Seed(); TfSkip_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfSkip_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfSkip_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfSkip_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfSkip_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false, true);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfSkip_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false, true);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfSkip_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false, true);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfSkip_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.TransferFields(B, false, true);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfFreshSrc()
    begin
        Got := '';
        State.Seed(); TfFreshSrc_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrc_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrc_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrc_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfFreshSrc_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; B.Val := 'f'; A.TransferFields(B);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrc_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; B.Val := 'f'; A.TransferFields(B);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrc_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; B.Val := 'f'; A.TransferFields(B);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrc_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; B.Val := 'f'; A.TransferFields(B);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfFreshSrcNoPk()
    begin
        Got := '';
        State.Seed(); TfFreshSrcNoPk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrcNoPk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrcNoPk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshSrcNoPk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfFreshSrcNoPk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.Val := 'f'; A.TransferFields(B, false);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrcNoPk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.Val := 'f'; A.TransferFields(B, false);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrcNoPk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.Val := 'f'; A.TransferFields(B, false);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshSrcNoPk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.Val := 'f'; A.TransferFields(B, false);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfFreshDst()
    begin
        Got := '';
        State.Seed(); TfFreshDst_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshDst_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure TfFreshDst_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OTH'); A.TransferFields(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshDst_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OTH'); A.TransferFields(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfFreshDstOwn()
    begin
        Got := '';
        State.Seed(); TfFreshDstOwn_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfFreshDstOwn_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfFreshDstOwn_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); A.TransferFields(B);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfFreshDstOwn_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); A.TransferFields(B);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfTemp()
    begin
        Got := '';
        State.Seed(); TfTemp_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTemp_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTemp_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTemp_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfTemp_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTemp_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTemp_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTemp_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfTempNoPk()
    begin
        Got := '';
        State.Seed(); TfTempNoPk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTempNoPk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTempNoPk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTempNoPk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfTempNoPk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT, false);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTempNoPk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT, false);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTempNoPk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT, false);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTempNoPk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A.TransferFields(TT, false);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfTab()
    begin
        Got := '';
        State.Seed(); TfTab_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTab_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTab_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTab_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfTab_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTab_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTab_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTab_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfTabNoPk()
    begin
        Got := '';
        State.Seed(); TfTabNoPk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTabNoPk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTabNoPk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTabNoPk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfTabNoPk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OTH'); A.TransferFields(O, false);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTabNoPk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OTH'); A.TransferFields(O, false);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTabNoPk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OTH'); A.TransferFields(O, false);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTabNoPk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); O.Get('OTH'); A.TransferFields(O, false);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TfTabFresh()
    begin
        Got := '';
        State.Seed(); TfTabFresh_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TfTabFresh_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TfTabFresh_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TfTabFresh_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            O.Get('OUT'); A.TransferFields(O);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Asg()
    begin
        Got := '';
        State.Seed(); Asg_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Asg_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure Asg_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A := B; A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Asg_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A := B; A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_AsgSame()
    begin
        Got := '';
        State.Seed(); AsgSame_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSame_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSame_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSame_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure AsgSame_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); B := A; A := B;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSame_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); B := A; A := B;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSame_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); B := A; A := B;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSame_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); B := A; A := B;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Cpy()
    begin
        Got := '';
        State.Seed(); Cpy_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Cpy_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure Cpy_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.Copy(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Cpy_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); A.Copy(B); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_AsgFresh()
    begin
        Got := '';
        State.Seed(); AsgFresh_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgFresh_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure AsgFresh_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; A := B;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgFresh_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); Clear(B); B.K := 'OUT'; A := B;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_AsgSid()
    begin
        Got := '';
        State.Seed(); AsgSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); AsgSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure AsgSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A := B;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A := B;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A := B;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure AsgSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A := B;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_CpySid()
    begin
        Got := '';
        State.Seed(); CpySid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); CpySid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); CpySid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); CpySid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure CpySid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A.Copy(B);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure CpySid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A.Copy(B);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure CpySid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A.Copy(B);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure CpySid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); A.Copy(B);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempBack()
    begin
        Got := '';
        State.Seed(); TempBack_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBack_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBack_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBack_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempBack_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.Val := 't'; TT.Modify(); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBack_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.Val := 't'; TT.Modify(); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBack_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.Val := 't'; TT.Modify(); A := TT;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBack_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.Val := 't'; TT.Modify(); A := TT;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempBackFind()
    begin
        Got := '';
        State.Seed(); TempBackFind_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFind_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFind_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFind_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempBackFind_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); Clear(TT); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFind_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); Clear(TT); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFind_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); Clear(TT); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFind_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); Clear(TT); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempBackFresh()
    begin
        Got := '';
        State.Seed(); TempBackFresh_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFresh_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFresh_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackFresh_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempBackFresh_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); TT := B; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFresh_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); TT := B; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFresh_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); TT := B; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackFresh_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); TT := B; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempBackCopy()
    begin
        Got := '';
        State.Seed(); TempBackCopy_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackCopy_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackCopy_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackCopy_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempBackCopy_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A.Copy(TT);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackCopy_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A.Copy(TT);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackCopy_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A.Copy(TT);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackCopy_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A.Copy(TT);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempBackKeep()
    begin
        Got := '';
        State.Seed(); TempBackKeep_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackKeep_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackKeep_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempBackKeep_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempBackKeep_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(false, true); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackKeep_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(false, true); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackKeep_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(false, true); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempBackKeep_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Insert(false, true); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempHand()
    begin
        Got := '';
        State.Seed(); TempHand_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempHand_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempHand_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempHand_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempHandHeld()
    begin
        Got := '';
        State.Seed(); TempHandHeld_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempHandHeld_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempHandHeld_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempHandHeld_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempHandFind()
    begin
        Got := '';
        State.Seed(); TempHandFind_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempHandFind_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempHandFind_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempHandFind_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_TempNoIns()
    begin
        Got := '';
        State.Seed(); TempNoIns_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempNoIns_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempNoIns_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); TempNoIns_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure TempNoIns_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Val := 't'; A := TT;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempNoIns_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Val := 't'; A := TT;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempNoIns_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Val := 't'; A := TT;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure TempNoIns_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OTH'); TT := A; TT.Val := 't'; A := TT;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Variant()
    begin
        Got := '';
        State.Seed(); Variant_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Variant_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Variant_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Variant_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure Variant_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); V := B; A := V;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Variant_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); V := B; A := V;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Variant_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); V := B; A := V;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Variant_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); B.SystemId := CreateGuid(); V := B; A := V;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_VariantOk()
    begin
        Got := '';
        State.Seed(); VariantOk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); VariantOk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); VariantOk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); VariantOk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure VariantOk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); V := B; A := V;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure VariantOk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); V := B; A := V;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure VariantOk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); V := B; A := V;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure VariantOk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            B.Get('OUT'); V := B; A := V;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Plain()
    begin
        Got := '';
        State.Seed(); Plain_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Plain_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Plain_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Plain_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Plain_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT');
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Plain_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT');
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Plain_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT');
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Plain_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT');
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Sid()
    begin
        Got := '';
        State.Seed(); Sid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Sid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Sid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Sid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure Sid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Sid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Sid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Sid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_SidSame()
    begin
        Got := '';
        State.Seed(); SidSame_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SidSame_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SidSame_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SidSame_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure SidSame_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SidSame_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SidSame_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SidSame_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Ins()
    begin
        Got := '';
        State.Seed(); Ins_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ins_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ins_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ins_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure Ins_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ins_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ins_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ins_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsSid()
    begin
        Got := '';
        State.Seed(); InsSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''N1''; ' +
            'ModT: SID=''N1''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''N1''; ',
            Got, 'answers');
    end;

    local procedure InsSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsTSid()
    begin
        Got := '';
        State.Seed(); InsTSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''N1''; ' +
            'ModT: SID=''N1''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''N1''; ',
            Got, 'answers');
    end;

    local procedure InsTSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(true); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(true); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(true); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(true); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsKeepSid()
    begin
        Got := '';
        State.Seed(); InsKeepSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsKeepSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsKeepSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsKeepSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure InsKeepSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsKeepSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsKeepSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsKeepSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsHeld()
    begin
        Got := '';
        State.Seed(); InsHeld_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeld_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeld_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeld_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure InsHeld_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeld_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeld_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeld_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsHeldSidArg()
    begin
        Got := '';
        State.Seed(); InsHeldSidArg_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSidArg_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSidArg_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSidArg_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure InsHeldSidArg_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSidArg_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSidArg_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSidArg_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert(false, true);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsHeldSid()
    begin
        Got := '';
        State.Seed(); InsHeldSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsHeldSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure InsHeldSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsHeldSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.K := 'N1'; A.SystemId := CreateGuid(); A.Insert();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsTwice()
    begin
        Got := '';
        State.Seed(); InsTwice_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTwice_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTwice_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsTwice_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N2/n rows N1/n/ N2/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N2/n rows N1/n/ N2/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows N1/n/ OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N2/n rows N1/n/ N2/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure InsTwice_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.K := 'N2'; A.Insert();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTwice_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.K := 'N2'; A.Insert();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTwice_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.K := 'N2'; A.Insert();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsTwice_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'N1'; A.Insert(); A.K := 'N2'; A.Insert();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_ModSid()
    begin
        Got := '';
        State.Seed(); ModSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); ModSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); ModSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); ModSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure ModSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'y'; A.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure ModSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'y'; A.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure ModSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'y'; A.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure ModSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'y'; A.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RenSid()
    begin
        Got := '';
        State.Seed(); RenSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RenSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RenSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RenSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''N1''; ' +
            'ModT: SID=''N1''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''N1''; ',
            Got, 'answers');
    end;

    local procedure RenSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RenSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RenSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RenSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Ren()
    begin
        Got := '';
        State.Seed(); Ren_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ren_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ren_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Ren_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/out rows N1/out/mod OTH/oth/; ' +
            'ModT: OK var N1/out rows N1/out/mod OTH/oth/; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var N1/out rows N1/out/mod OTH/oth/; ',
            Got, 'answers');
    end;

    local procedure Ren_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1');
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ren_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1');
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ren_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1');
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Ren_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Rename('N1');
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_SetSid()
    begin
        Got := '';
        State.Seed(); SetSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure SetSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindSet(); A.Next(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindSet(); A.Next(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindSet(); A.Next(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindSet(); A.Next(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_SetEnd()
    begin
        Got := '';
        State.Seed(); SetEnd_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetEnd_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetEnd_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); SetEnd_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure SetEnd_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            if A.FindSet() then repeat until A.Next() = 0;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetEnd_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            if A.FindSet() then repeat until A.Next() = 0;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetEnd_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            if A.FindSet() then repeat until A.Next() = 0;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure SetEnd_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            if A.FindSet() then repeat until A.Next() = 0;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_FirstSid()
    begin
        Got := '';
        State.Seed(); FirstSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FirstSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FirstSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FirstSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OTH''; ' +
            'ModT: SID=''OTH''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OTH''; ',
            Got, 'answers');
    end;

    local procedure FirstSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindFirst(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FirstSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindFirst(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FirstSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindFirst(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FirstSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.FindFirst(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_GetIdSid()
    begin
        Got := '';
        State.Seed(); GetIdSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); GetIdSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); GetIdSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); GetIdSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure GetIdSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.GetBySystemId(State.IdOf('OUT')); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure GetIdSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.GetBySystemId(State.IdOf('OUT')); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure GetIdSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.GetBySystemId(State.IdOf('OUT')); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure GetIdSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.GetBySystemId(State.IdOf('OUT')); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_LoadSid()
    begin
        Got := '';
        State.Seed(); LoadSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); LoadSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); LoadSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); LoadSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure LoadSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.SetLoadFields(Val); A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure LoadSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.SetLoadFields(Val); A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure LoadSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.SetLoadFields(Val); A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure LoadSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.SetLoadFields(Val); A.Get('OUT'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_ClearK()
    begin
        Got := '';
        State.Seed(); ClearK_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); ClearK_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure ClearK_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); Clear(A); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure ClearK_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); Clear(A); A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Reset()
    begin
        Got := '';
        State.Seed(); Reset_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Reset_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Reset_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Reset_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure Reset_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Reset();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Reset_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Reset();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Reset_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Reset();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Reset_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Reset();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_NoGetIns()
    begin
        Got := '';
        State.Seed(); NoGetIns_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure NoGetIns_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.Init(); A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.Init(); A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.Init(); A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.Init(); A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_NoGetIns2()
    begin
        Got := '';
        State.Seed(); NoGetIns2_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns2_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns2_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetIns2_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure NoGetIns2_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns2_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns2_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetIns2_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if not A.Get('N1') then begin A.K := 'N1'; A.Insert(); end;
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_NoGetSid()
    begin
        Got := '';
        State.Seed(); NoGetSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoGetSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure NoGetSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); if A.Get('ZZ') then; A.K := 'OUT';
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); if A.Get('ZZ') then; A.K := 'OUT';
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); if A.Get('ZZ') then; A.K := 'OUT';
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoGetSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); if A.Get('ZZ') then; A.K := 'OUT';
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_NoFindSid()
    begin
        Got := '';
        State.Seed(); NoFindSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoFindSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoFindSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); NoFindSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure NoFindSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.SetRange(K, 'ZZ'); if A.FindFirst() then; A.SetRange(K);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoFindSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.SetRange(K, 'ZZ'); if A.FindFirst() then; A.SetRange(K);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoFindSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.SetRange(K, 'ZZ'); if A.FindFirst() then; A.SetRange(K);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure NoFindSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.SetRange(K, 'ZZ'); if A.FindFirst() then; A.SetRange(K);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_DelIns()
    begin
        Got := '';
        State.Seed(); DelIns_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelIns_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelIns_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelIns_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/mod OTH/oth/; ' +
            'ModT: OK var N1/n rows N1/n/mod OTH/oth/; ' +
            'Ren: OK var R2/n rows OTH/oth/ R2/n/mod; ' +
            'RenSame: OK var N1/n rows N1/n/mod OTH/oth/; ',
            Got, 'answers');
    end;

    local procedure DelIns_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelIns_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelIns_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelIns_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.K := 'N1'; A.Insert();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Del()
    begin
        Got := '';
        State.Seed(); Del_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Del_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Del_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Del_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT''; ' +
            'ModT: NE=''OUT''; ' +
            'Ren: NE=''OUT''; ' +
            'RenSame: NE=''OUT''; ',
            Got, 'answers');
    end;

    local procedure Del_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Del_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Del_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Del_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_DelSid()
    begin
        Got := '';
        State.Seed(); DelSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); DelSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure DelSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure DelSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Delete(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_OtherDel()
    begin
        Got := '';
        State.Seed(); OtherDel_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherDel_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherDel_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherDel_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT''; ' +
            'ModT: NE=''OUT''; ' +
            'Ren: NE=''OUT''; ' +
            'RenSame: NE=''OUT''; ',
            Got, 'answers');
    end;

    local procedure OtherDel_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherDel_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherDel_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherDel_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_OtherRen()
    begin
        Got := '';
        State.Seed(); OtherRen_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRen_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRen_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRen_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT''; ' +
            'ModT: NE=''OUT''; ' +
            'Ren: NE=''OUT''; ' +
            'RenSame: NE=''OUT''; ',
            Got, 'answers');
    end;

    local procedure OtherRen_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1');
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRen_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1');
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRen_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1');
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRen_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1');
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_OtherRenSid()
    begin
        Got := '';
        State.Seed(); OtherRenSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRenSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRenSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherRenSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure OtherRenSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRenSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRenSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherRenSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Rename('N1'); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_OtherModSid()
    begin
        Got := '';
        State.Seed(); OtherModSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherModSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherModSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); OtherModSid_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure OtherModSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherModSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherModSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure OtherModSid_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid();
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNo()
    begin
        Got := '';
        State.Seed(); InsNo_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNo_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure InsNo_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; if A.Insert() then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNo_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; if A.Insert() then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNoHeld()
    begin
        Got := '';
        State.Seed(); InsNoHeld_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNoHeld_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure InsNoHeld_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert() then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNoHeld_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert() then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNoHeldT()
    begin
        Got := '';
        State.Seed(); InsNoHeldT_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNoHeldT_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure InsNoHeldT_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert(true) then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNoHeldT_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert(true) then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNoHeldSame()
    begin
        Got := '';
        State.Seed(); InsNoHeldSame_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNoHeldSame_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure InsNoHeldSame_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if A.Insert() then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNoHeldSame_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); if A.Insert() then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNoHeldKeep()
    begin
        Got := '';
        State.Seed(); InsNoHeldKeep_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNoHeldKeep_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: STALE; ' +
            'ModT: STALE; ',
            Got, 'answers');
    end;

    local procedure InsNoHeldKeep_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert(false, true) then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNoHeldKeep_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; if A.Insert(false, true) then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_InsNoTemp()
    begin
        Got := '';
        State.Seed(); InsNoTemp_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); InsNoTemp_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure InsNoTemp_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT; if A.Insert() then;
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure InsNoTemp_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            TT.K := 'OUT'; TT.Insert(); State.Tmp(TT.SystemId); TT.FindFirst(); A := TT; if A.Insert() then;
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_FreshIdOf()
    begin
        Got := '';
        State.Seed(); FreshIdOf_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FreshIdOf_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FreshIdOf_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); FreshIdOf_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure FreshIdOf_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FreshIdOf_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FreshIdOf_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure FreshIdOf_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.K := 'OUT'; A.SystemId := State.IdOf('OUT');
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefBack()
    begin
        Got := '';
        State.Seed(); RefBack_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBack_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBack_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBack_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ' +
            'RenSame: SID=''OUT''; ',
            Got, 'answers');
    end;

    local procedure RefBack_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid(); R.SetTable(A);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBack_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid(); R.SetTable(A);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBack_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid(); R.SetTable(A);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBack_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid(); R.SetTable(A);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefBackOk()
    begin
        Got := '';
        State.Seed(); RefBackOk_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBackOk_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBackOk_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefBackOk_5(); Got += 'RenSame: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'RenSame: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure RefBackOk_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(2); F.Value := 'r'; R.SetTable(A);
            A.Val := 'mod';
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBackOk_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(2); F.Value := 'r'; R.SetTable(A);
            A.Val := 'mod';
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBackOk_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(2); F.Value := 'r'; R.SetTable(A);
            A.Val := 'mod';
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefBackOk_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(2); F.Value := 'r'; R.SetTable(A);
            A.Val := 'mod';
            A.Rename(A.K);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefPlain()
    begin
        Got := '';
        State.Seed(); RefPlain_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefPlain_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefPlain_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/; ',
            Got, 'answers');
    end;

    local procedure RefPlain_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A);
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefPlain_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A);
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefPlain_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A);
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefSid()
    begin
        Got := '';
        State.Seed(); RefSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.GetTable(A); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefGot()
    begin
        Got := '';
        State.Seed(); RefGot_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefGot_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefGot_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefGot_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); R.GetTable(A);
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefGot_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); R.GetTable(A);
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefGot_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); R.GetTable(A);
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefGetSid()
    begin
        Got := '';
        State.Seed(); RefGetSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefGetSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefGetSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefGetSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.Get(A.RecordId()); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefGetSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.Get(A.RecordId()); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefGetSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); R.Get(A.RecordId()); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefFindSid()
    begin
        Got := '';
        State.Seed(); RefFindSid_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefFindSid_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefFindSid_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OTH''; ' +
            'ModT: SID=''OTH''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefFindSid_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); R.FindFirst(); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefFindSid_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); R.FindFirst(); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefFindSid_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); R.FindFirst(); F := R.Field(R.SystemIdNo()); F.Value := CreateGuid();
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefCopy()
    begin
        Got := '';
        State.Seed(); RefCopy_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefCopy_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefCopy_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefCopy_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q;
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefCopy_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q;
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefCopy_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q;
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefDup()
    begin
        Got := '';
        State.Seed(); RefDup_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefDup_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefDup_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT''; ' +
            'ModT: SID=''OUT''; ' +
            'Ren: SID=''R2''; ',
            Got, 'answers');
    end;

    local procedure RefDup_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q.Duplicate();
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefDup_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q.Duplicate();
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefDup_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); Q.GetTable(A); R := Q.Duplicate();
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefIns()
    begin
        Got := '';
        State.Seed(); RefIns_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefIns_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefIns_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var N1/n rows N1/n/r OTH/oth/ OUT/out/; ' +
            'ModT: OK var N1/n rows N1/n/r OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/n rows OTH/oth/ OUT/out/ R2/n/r; ',
            Got, 'answers');
    end;

    local procedure RefIns_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); F := R.Field(1); F.Value := 'N1'; R.Insert(); F := R.Field(2); F.Value := 'r';
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefIns_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); F := R.Field(1); F.Value := 'N1'; R.Insert(); F := R.Field(2); F.Value := 'r';
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefIns_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            R.Open(Database::"LT XN7B Row"); F := R.Field(1); F.Value := 'N1'; R.Insert(); F := R.Field(2); F.Value := 'r';
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_RefTemp()
    begin
        Got := '';
        State.Seed(); RefTemp_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefTemp_2(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); RefTemp_3(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/; ',
            Got, 'answers');
    end;

    local procedure RefTemp_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); R.GetTable(TT); R.SetTable(A); R.GetTable(A);
            R.Modify();
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefTemp_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); R.GetTable(TT); R.SetTable(A); R.GetTable(A);
            R.Modify(true);
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure RefTemp_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); TT := A; TT.Insert(); State.Tmp(TT.SystemId); R.GetTable(TT); R.SetTable(A); R.GetTable(A);
            R.Rename('R2');
            R.SetTable(A);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnModify()
    begin
        Got := '';
        State.Seed(); In_OnModify_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnModify_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: SID=''OUT'' *; ' +
            'ModIf: SID=''OUT'' *; ' +
            'All: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'AllT: SID=''OTH'' *; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'Twice: SID=''OUT'' *; ',
            Got, 'answers');
    end;

    local procedure In_OnModify_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnModify_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnModify');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); In_OnBeforeMod_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeMod_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' *; ' +
            'ModT: SID=''OUT'' *; ' +
            'ModIf: SID=''OUT'' *; ' +
            'All: SID=''OTH'' *; ' +
            'AllT: SID=''OTH'' *; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'Twice: SID=''OUT'' *; ',
            Got, 'answers');
    end;

    local procedure In_OnBeforeMod_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeMod_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeMod');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnAfterMod()
    begin
        Got := '';
        State.Seed(); In_OnAfterMod_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterMod_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK * var OUT/n rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK * var OUT/n rows OTH/oth/ OUT/out/mod; ' +
            'ModIf: OK * t var OUT/n rows OTH/oth/ OUT/out/mod; ' +
            'All: OK * var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'AllT: OK * var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'Ren: OK var R2/out rows OTH/oth/ R2/out/mod; ' +
            'Twice: SID=''OUT'' *; ',
            Got, 'answers');
    end;

    local procedure In_OnAfterMod_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterMod_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterMod');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnRename()
    begin
        Got := '';
        State.Seed(); In_OnRename_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnRename_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModIf: OK t var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'All: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'AllT: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'Ren: SID=''R2'' *; ' +
            'Twice: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure In_OnRename_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnRename_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnRename');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); In_OnBeforeRen_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnBeforeRen_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModIf: OK t var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'All: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'AllT: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'Ren: SID=''R2'' *; ' +
            'Twice: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure In_OnBeforeRen_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnBeforeRen_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnBeforeRen');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_In_OnAfterRen()
    begin
        Got := '';
        State.Seed(); In_OnAfterRen_0(); Got += 'Mod: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_1(); Got += 'ModT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_2(); Got += 'ModIf: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_3(); Got += 'All: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_4(); Got += 'AllT: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_5(); Got += 'Ren: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); In_OnAfterRen_6(); Got += 'Twice: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Mod: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModT: OK var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'ModIf: OK t var OUT/out rows OTH/oth/ OUT/out/mod; ' +
            'All: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'AllT: OK var OUT/out rows OTH/oth/x OUT/out/x; ' +
            'Ren: OK * var R2/n rows OTH/oth/ R2/out/mod; ' +
            'Twice: OK var OUT/out rows OTH/oth/ OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure In_OnAfterRen_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.ModifyAll(Val, 'x');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_4()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.ModifyAll(Val, 'x', true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_5()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure In_OnAfterRen_6()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.Arm('OnAfterRen');
            A.Modify(true); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Page_None()
    begin
        Got := '';
        State.Seed(); Page_None_0(); Got += 'Close: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Page_None_1(); Got += 'Next: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Close: OK var /0 rows OTH/oth/ OUT/out/pg; ' +
            'Next: OK var /0 rows OTH/oth/ OUT/out/pg; ',
            Got, 'answers');
    end;

    local procedure Page_None_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('None'); C.Val.SetValue('pg'); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Page_None_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('None'); C.Val.SetValue('pg'); C.Previous(); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Page_PgValidate()
    begin
        Got := '';
        State.Seed(); Page_PgValidate_0(); Got += 'Close: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Page_PgValidate_1(); Got += 'Next: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Close: SID=''OUT'' *; ' +
            'Next: OK * var /0 rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure Page_PgValidate_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgValidate'); C.Val.SetValue('pg'); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Page_PgValidate_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgValidate'); C.Val.SetValue('pg'); C.Previous(); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Page_PgAfterGet()
    begin
        Got := '';
        State.Seed(); Page_PgAfterGet_0(); Got += 'Close: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Page_PgAfterGet_1(); Got += 'Next: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Close: OK var /0 rows OTH/oth/ OUT/out/pg; ' +
            'Next: OK * var /0 rows OTH/oth/ OUT/out/pg; ',
            Got, 'answers');
    end;

    local procedure Page_PgAfterGet_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgAfterGet'); C.Val.SetValue('pg'); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Page_PgAfterGet_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgAfterGet'); C.Val.SetValue('pg'); C.Previous(); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Page_PgModify()
    begin
        Got := '';
        State.Seed(); Page_PgModify_0(); Got += 'Close: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Page_PgModify_1(); Got += 'Next: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Close: SID=''OUT'' *; ' +
            'Next: OK * var /0 rows OTH/oth/ OUT/out/; ',
            Got, 'answers');
    end;

    local procedure Page_PgModify_0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgModify'); C.Val.SetValue('pg'); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Page_PgModify_1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
        C: TestPage "LT XN7B Card";
    begin
        asserterror begin
            C.OpenEdit(); C.GoToKey('OUT'); State.Arm('PgModify'); C.Val.SetValue('pg'); C.Previous(); C.Close();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_Report_()
    begin
        Got := '';
        State.Seed(); Report__0(); Got += 'None: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); Report__1(); Got += 'Report: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'None: OK var /0 rows OTH/oth/rep OUT/out/rep; ' +
            'Report: SID=''OTH'' *; ',
            Got, 'answers');
    end;

    local procedure Report__0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            State.Arm('None'); Report.Run(Report::"LT XN7B Rep", false);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Report__1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            State.Arm('Report'); Report.Run(Report::"LT XN7B Rep", false);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidBuffer_XmlPort_()
    begin
        Got := '';
        State.Seed(); XmlPort__0(); Got += 'Replace: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); XmlPort__1(); Got += 'Update: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); XmlPort__2(); Got += 'Insert: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        State.Seed(); XmlPort__3(); Got += 'Sid: ' + DelChr(State.Answer(), '>', ' ') + '; ';
        Assert.AreEqual(
            'Replace: OK var /0 rows N1/n/xp OTH/oth/ OUT/out/xp; ' +
            'Update: OK var /0 rows N1/n/xp OTH/oth/ OUT/out/xp; ' +
            'Insert: EX=''OUT''; ' +
            'Sid: OK var /0 rows N1/n/xp OTH/oth/ OUT/out/xp; ',
            Got, 'answers');
    end;

    local procedure XmlPort__0()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            Port('Replace', '<root><Row><K>OUT</K><Val>xp</Val></Row><Row><K>N1</K><Val>xp</Val></Row></root>');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure XmlPort__1()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            Port('Update', '<root><Row><K>OUT</K><Val>xp</Val></Row><Row><K>N1</K><Val>xp</Val></Row></root>');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure XmlPort__2()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            Port('Insert', '<root><Row><K>OUT</K><Val>xp</Val></Row><Row><K>N1</K><Val>xp</Val></Row></root>');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure XmlPort__3()
    var
        A: Record "LT XN7B Row";
        B: Record "LT XN7B Row";
        TT: Record "LT XN7B Row" temporary;
        O: Record "LT XN7B Other";
        R: RecordRef;
        Q: RecordRef;
        F: FieldRef;
        V: Variant;
    begin
        asserterror begin
            Port('Sid', '<root><Row><K>OUT</K><Val>xp</Val></Row><Row><K>N1</K><Val>xp</Val></Row></root>');
            State.Dump(A);
            Error('DONE');
        end;
    end;
}
