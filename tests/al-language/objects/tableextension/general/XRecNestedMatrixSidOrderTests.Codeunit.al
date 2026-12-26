// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidOrderObjects.al
// Probe (al-runner issue 6924, pull request 11114): the SystemId error of Modify and Rename beside the stale-row error, a trigger that
//   puts the id back or clears it, and what the variable holds after the error. No Insert runs. The answers are the ones of SidMatrix_*.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80681 "LT XN7O Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "LT XN7O State";
        A: Record "LT XN7O Row";
        B: Record "LT XN7O Row";
        Got: Text;

    [Test]
    procedure SidOrder_Fresh_Ok()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Ok_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Ok_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Ok_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Ok_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Ok_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: OK OnBeforeMod OnAfterMod var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'Modi: OK OnBeforeMod OnAfterMod t var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'ModT: OK OnBeforeMod OnModify OnAfterMod var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod OnModify OnAfterMod t var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'Ren: OK OnBeforeRen OnRename OnAfterRen var R2/out rows OTH/oth/ R2/out/mod after R2/out/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_Ok_0()
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Ok_1()
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Ok_2()
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Ok_3()
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Ok_4()
    begin
        asserterror begin
            A.Get('OUT'); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_Sid()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_Sid_7(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'Ren: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_Sid_0()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_1()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_4()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_5()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_6()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_Sid_7()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_back_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: OK OnBeforeMod * OnAfterMod var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'Modi: OK OnBeforeMod * OnAfterMod t var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'ModT: OK OnBeforeMod * OnModify OnAfterMod var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod * OnModify OnAfterMod t var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_back_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_back_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: OK OnBeforeMod OnModify * OnAfterMod var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod OnModify * OnAfterMod t var OUT/out rows OTH/oth/ OUT/out/mod after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_back_OnModify_0()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnModify_1()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_back_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeRen_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeRen_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeRen_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnBeforeRen_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: OK OnBeforeRen * OnRename OnAfterRen var R2/out rows OTH/oth/ R2/out/mod after R2/out/mod; ' +
            'Reni: OK OnBeforeRen * OnRename OnAfterRen t var R2/out rows OTH/oth/ R2/out/mod after R2/out/mod; ' +
            'RenOth: EX=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOthi: EX=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_back_OnBeforeRen_0()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeRen_1()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeRen_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnBeforeRen_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_back_OnRename()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnRename_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnRename_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnRename_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_back_OnRename_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: OK OnBeforeRen OnRename * OnAfterRen var R2/out rows OTH/oth/ R2/out/mod after R2/out/mod; ' +
            'Reni: OK OnBeforeRen OnRename * OnAfterRen t var R2/out rows OTH/oth/ R2/out/mod after R2/out/mod; ' +
            'RenOth: EX=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOthi: EX=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_back_OnRename_0()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnRename_1()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnRename_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_back_OnRename_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_null_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_null_OnBeforeRen_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_null_OnBeforeRen_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'RenOth: EX=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOthi: EX=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_null_OnBeforeRen_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_null_OnBeforeRen_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Fresh_null_OnRename()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_null_OnRename_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Fresh_null_OnRename_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'RenOth: EX=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOthi: EX=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Fresh_null_OnRename_2()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Fresh_null_OnRename_3()
    begin
        asserterror begin
            A.Get('OUT'); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Stale_Sid()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_Sid_7(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'Ren: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Stale_Sid_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_4()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_5()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_6()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_Sid_7()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Stale_back_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: STALE OnBeforeMod *  after OUT/out/mod; ' +
            'Modi: STALE OnBeforeMod *  after OUT/out/mod; ' +
            'ModT: STALE OnBeforeMod * OnModify  after OUT/out/mod; ' +
            'ModTi: STALE OnBeforeMod * OnModify  after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Stale_back_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_back_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_back_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_back_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Stale_back_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_back_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: STALE OnBeforeMod OnModify *  after OUT/out/mod; ' +
            'ModTi: STALE OnBeforeMod OnModify *  after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Stale_back_OnModify_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_back_OnModify_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Stale_null_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: STALE OnBeforeMod *  after OUT/0/mod; ' +
            'Modi: STALE OnBeforeMod *  after OUT/0/mod; ' +
            'ModT: STALE OnBeforeMod * OnModify  after OUT/0/mod; ' +
            'ModTi: STALE OnBeforeMod * OnModify  after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Stale_null_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_null_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_null_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_null_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Stale_null_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Stale_null_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: STALE OnBeforeMod OnModify *  after OUT/0/mod; ' +
            'ModTi: STALE OnBeforeMod OnModify *  after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Stale_null_OnModify_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Stale_null_OnModify_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); Commit(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_StaleOpen_Sid()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); StaleOpen_Sid_7(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'Ren: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure StaleOpen_Sid_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_4()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_5()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_6()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure StaleOpen_Sid_7()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Val := 'q'; B.Modify(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_Sid()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_Sid_7(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'Ren: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_Sid_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_2()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_3()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_4()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_5()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_6()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_Sid_7()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_back_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod *  after OUT/out/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod *  after OUT/out/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod * OnModify  after OUT/out/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod * OnModify  after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_back_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_back_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: SID=''OUT'' OnBeforeMod OnModify *  after OUT/out/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify *  after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_back_OnModify_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnModify_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_back_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeRen_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeRen_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeRen_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnBeforeRen_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: SID=''R2'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen * OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_back_OnBeforeRen_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeRen_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeRen_2()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnBeforeRen_3()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_back_OnRename()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnRename_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnRename_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnRename_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_back_OnRename_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: SID=''R2'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename *  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_back_OnRename_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnRename_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnRename_2()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_back_OnRename_3()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_null_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: STALE OnBeforeMod *  after OUT/0/mod; ' +
            'Modi: STALE OnBeforeMod *  after OUT/0/mod; ' +
            'ModT: STALE OnBeforeMod * OnModify  after OUT/0/mod; ' +
            'ModTi: STALE OnBeforeMod * OnModify  after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_null_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_null_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_null_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_null_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Moved_null_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Moved_null_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: STALE OnBeforeMod OnModify *  after OUT/0/mod; ' +
            'ModTi: STALE OnBeforeMod OnModify *  after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Moved_null_OnModify_0()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Moved_null_OnModify_1()
    begin
        asserterror begin
            A.Get('OTH'); A.K := 'OUT'; A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_Ok()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Ok_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT'' OnBeforeMod  after OUT/out/mod; ' +
            'Modi: OK OnBeforeMod f var OUT/out rows OTH/oth/ after OUT/out/mod; ' +
            'ModT: NE=''OUT'' OnBeforeMod OnModify  after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod OnModify f var OUT/out rows OTH/oth/ after OUT/out/mod; ' +
            'Ren: NE=''OUT'' OnBeforeRen OnRename  after OUT/out/mod; ' +
            'Reni: OK OnBeforeRen OnRename f var OUT/out rows OTH/oth/ after OUT/out/mod; ' +
            'RenOth: NE=''OUT'' OnBeforeRen OnRename  after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_Ok_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_4()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_5()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Ok_6()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_Sid()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_4(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_5(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_6(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_Sid_7(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'Modi: SID=''OUT'' OnBeforeMod  after OUT/n/mod; ' +
            'ModT: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'ModTi: SID=''OUT'' OnBeforeMod OnModify  after OUT/n/mod; ' +
            'Ren: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'Reni: SID=''R2'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOth: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ' +
            'RenOthi: SID=''OTH'' OnBeforeRen OnRename  after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_Sid_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_4()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_5()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_6()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_Sid_7()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_back_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT'' OnBeforeMod *  after OUT/out/mod; ' +
            'Modi: OK OnBeforeMod * f var OUT/out rows OTH/oth/ after OUT/out/mod; ' +
            'ModT: NE=''OUT'' OnBeforeMod * OnModify  after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod * OnModify f var OUT/out rows OTH/oth/ after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_back_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_back_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: NE=''OUT'' OnBeforeMod OnModify *  after OUT/out/mod; ' +
            'ModTi: OK OnBeforeMod OnModify * f var OUT/out rows OTH/oth/ after OUT/out/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_back_OnModify_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnModify_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_back_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeRen_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeRen_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeRen_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnBeforeRen_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: NE=''OUT'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'Reni: OK OnBeforeRen * OnRename f var OUT/n rows OTH/oth/ after OUT/n/mod; ' +
            'RenOth: NE=''OUT'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOthi: OK OnBeforeRen * OnRename f var OUT/n rows OTH/oth/ after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_back_OnBeforeRen_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeRen_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeRen_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnBeforeRen_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnBeforeRen'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_back_OnRename()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnRename_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnRename_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnRename_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_back_OnRename_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: NE=''OUT'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'Reni: OK OnBeforeRen OnRename * f var OUT/n rows OTH/oth/ after OUT/n/mod; ' +
            'RenOth: NE=''OUT'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOthi: OK OnBeforeRen OnRename * f var OUT/n rows OTH/oth/ after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_back_OnRename_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnRename_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnRename_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_back_OnRename_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('back'); State.Arm('OnRename'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_null_OnBeforeMod()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeMod_0(); Got += 'Mod: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeMod_1(); Got += 'Modi: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeMod_2(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeMod_3(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Mod: NE=''OUT'' OnBeforeMod *  after OUT/0/mod; ' +
            'Modi: OK OnBeforeMod * f var OUT/0 rows OTH/oth/ after OUT/0/mod; ' +
            'ModT: NE=''OUT'' OnBeforeMod * OnModify  after OUT/0/mod; ' +
            'ModTi: OK OnBeforeMod * OnModify f var OUT/0 rows OTH/oth/ after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_null_OnBeforeMod_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify();
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeMod_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify() then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeMod_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeMod_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeMod'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_null_OnModify()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnModify_0(); Got += 'ModT: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnModify_1(); Got += 'ModTi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'ModT: NE=''OUT'' OnBeforeMod OnModify *  after OUT/0/mod; ' +
            'ModTi: OK OnBeforeMod OnModify * f var OUT/0 rows OTH/oth/ after OUT/0/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_null_OnModify_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); A.Modify(true);
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnModify_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnModify'); if A.Modify(true) then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_null_OnBeforeRen()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeRen_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeRen_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeRen_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnBeforeRen_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: NE=''OUT'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'Reni: OK OnBeforeRen * OnRename f var OUT/n rows OTH/oth/ after OUT/n/mod; ' +
            'RenOth: NE=''OUT'' OnBeforeRen * OnRename  after OUT/n/mod; ' +
            'RenOthi: OK OnBeforeRen * OnRename f var OUT/n rows OTH/oth/ after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_null_OnBeforeRen_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeRen_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeRen_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnBeforeRen_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnBeforeRen'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    [Test]
    procedure SidOrder_Gone_null_OnRename()
    begin
        Got := '';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnRename_0(); Got += 'Ren: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnRename_1(); Got += 'Reni: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnRename_2(); Got += 'RenOth: ' + State.Answer() + State.State_(A) + '; ';
        State.Seed(); State.Arm(''); Clear(A); Clear(B); Gone_null_OnRename_3(); Got += 'RenOthi: ' + State.Answer() + State.State_(A) + '; ';
        Assert.AreEqual(
            'Ren: NE=''OUT'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'Reni: OK OnBeforeRen OnRename * f var OUT/n rows OTH/oth/ after OUT/n/mod; ' +
            'RenOth: NE=''OUT'' OnBeforeRen OnRename *  after OUT/n/mod; ' +
            'RenOthi: OK OnBeforeRen OnRename * f var OUT/n rows OTH/oth/ after OUT/n/mod; ',
            Got, 'answers');
    end;

    local procedure Gone_null_OnRename_0()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); A.Rename('R2');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnRename_1()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); if A.Rename('R2') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnRename_2()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); A.Rename('OTH');
            State.Dump(A);
            Error('DONE');
        end;
    end;

    local procedure Gone_null_OnRename_3()
    begin
        asserterror begin
            A.Get('OUT'); B.Get('OUT'); B.Delete(); A.SystemId := CreateGuid(); A.Val := 'mod'; State.ClearLog(); State.SetMode('null'); State.Arm('OnRename'); if A.Rename('OTH') then State.Note('t') else State.Note('f');
            State.Dump(A);
            Error('DONE');
        end;
    end;
}
