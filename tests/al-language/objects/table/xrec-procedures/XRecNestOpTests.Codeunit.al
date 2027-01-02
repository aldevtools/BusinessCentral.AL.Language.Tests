// al-runner issue 6924: xRec in a table procedure when a second operation is nested in a running one.
// Each operation logs the field S of the xRec it reads: NEW is the value the variable had before the outer operation,
// MID the value the outer trigger assigned before the nested call, SET the value the nested trigger wrote to its xRec.
// Modes name the code between the outer trigger and the nested Validate: the variable's own procedure, a procedure of
// another variable of the table, a codeunit, a procedure of the table extension.
codeunit 89234 "LT XNO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "LT XNO Log";
    local procedure Ins(var R: Record "LT XNO Row") begin L.Set(''); R.DeleteAll(); R.Id := 1; R.S := 'OLD'; R.Insert(); R.S := 'NEW'; end;
    local procedure Run(M: Text; Op: Text; Expected: Text; Cell: Text) var R: Record "LT XNO Row"; begin
        Ins(R); L.Set(M);
        case Op of
            'V': R.Validate(A, 'v'); 'E': R.Validate(E, 'v'); 'C': R.Validate(C, 'v');
            'I': begin R.Id := 2; R.W := true; R.Insert(true); end;
            'M': begin R.W := true; R.Modify(true); end;
            'D': begin R.W := true; R.Delete(true); end;
        end;
        Assert.AreEqual(Expected, L.Take(), Cell);
    end;
    [Test]
    procedure NV_own()
    begin
        Run('own', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_own');
    end;

    [Test]
    procedure NV_selfvar()
    begin
        Run('selfvar', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_selfvar');
    end;

    [Test]
    procedure NV_selfvarunq()
    begin
        Run('selfvarunq', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_selfvarunq');
    end;

    [Test]
    procedure NV_peer()
    begin
        Run('peer', 'V', 'A=NEW;B=MID;P=MID;C=MID;A after=NEW;PA=NEW;', 'NV_peer');
    end;

    [Test]
    procedure NV_peerown()
    begin
        Run('peerown', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_peerown');
    end;

    [Test]
    procedure NV_cu()
    begin
        Run('cu', 'V', 'A=NEW;B=MID;P=MID;C=MID;A after=NEW;PA=NEW;', 'NV_cu');
    end;

    [Test]
    procedure NV_cuown()
    begin
        Run('cuown', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_cuown');
    end;

    [Test]
    procedure NV_cuext()
    begin
        Run('cuext', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_cuext');
    end;

    [Test]
    procedure NV_cupeer()
    begin
        Run('cupeer', 'V', 'A=NEW;B=MID;P=MID;C=MID;A after=NEW;PA=NEW;', 'NV_cupeer');
    end;

    [Test]
    procedure NV_deeppeer()
    begin
        Run('deeppeer', 'V', 'A=NEW;B=MID;P=MID;C=MID;A after=NEW;PA=NEW;', 'NV_deeppeer');
    end;

    [Test]
    procedure NV_deepown()
    begin
        Run('deepown', 'V', 'A=NEW;B=NEW;P=NEW;C=NEW;A after=SET;PA=SET;', 'NV_deepown');
    end;

    [Test]
    procedure NE_own()
    begin
        Run('own', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_own');
    end;

    [Test]
    procedure NE_selfvar()
    begin
        Run('selfvar', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_selfvar');
    end;

    [Test]
    procedure NE_selfvarunq()
    begin
        Run('selfvarunq', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_selfvarunq');
    end;

    [Test]
    procedure NE_peer()
    begin
        Run('peer', 'E', 'E=NEW;B=MID;P=MID;C=MID;E after=NEW;', 'NE_peer');
    end;

    [Test]
    procedure NE_peerown()
    begin
        Run('peerown', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_peerown');
    end;

    [Test]
    procedure NE_peerext()
    begin
        Run('peerext', 'E', 'E=NEW;B=MID;P=MID;C=MID;E after=NEW;', 'NE_peerext');
    end;

    [Test]
    procedure NE_recext()
    begin
        Run('recext', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_recext');
    end;

    [Test]
    procedure NE_recextvar()
    begin
        Run('recextvar', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_recextvar');
    end;

    [Test]
    procedure NE_cu()
    begin
        Run('cu', 'E', 'E=NEW;B=MID;P=MID;C=MID;E after=NEW;', 'NE_cu');
    end;

    [Test]
    procedure NE_cuown()
    begin
        Run('cuown', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_cuown');
    end;

    [Test]
    procedure NE_cuext()
    begin
        Run('cuext', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_cuext');
    end;

    [Test]
    procedure NE_cupeer()
    begin
        Run('cupeer', 'E', 'E=NEW;B=MID;P=MID;C=MID;E after=NEW;', 'NE_cupeer');
    end;

    [Test]
    procedure NE_deeppeer()
    begin
        Run('deeppeer', 'E', 'E=NEW;B=MID;P=MID;C=MID;E after=NEW;', 'NE_deeppeer');
    end;

    [Test]
    procedure NE_deepown()
    begin
        Run('deepown', 'E', 'E=NEW;B=NEW;P=NEW;C=NEW;E after=SET;', 'NE_deepown');
    end;

    [Test]
    procedure NI_own()
    begin
        Run('own', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_own');
    end;

    [Test]
    procedure NI_selfvar()
    begin
        Run('selfvar', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_selfvar');
    end;

    [Test]
    procedure NI_selfvarunq()
    begin
        Run('selfvarunq', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_selfvarunq');
    end;

    [Test]
    procedure NI_peer()
    begin
        Run('peer', 'I', 'I=NEW;B=MID;P=MID;C=MID;I after=NEW;', 'NI_peer');
    end;

    [Test]
    procedure NI_peerown()
    begin
        Run('peerown', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_peerown');
    end;

    [Test]
    procedure NI_cu()
    begin
        Run('cu', 'I', 'I=NEW;B=MID;P=MID;C=MID;I after=NEW;', 'NI_cu');
    end;

    [Test]
    procedure NI_cuown()
    begin
        Run('cuown', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_cuown');
    end;

    [Test]
    procedure NI_cuext()
    begin
        Run('cuext', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_cuext');
    end;

    [Test]
    procedure NI_cupeer()
    begin
        Run('cupeer', 'I', 'I=NEW;B=MID;P=MID;C=MID;I after=NEW;', 'NI_cupeer');
    end;

    [Test]
    procedure NI_deeppeer()
    begin
        Run('deeppeer', 'I', 'I=NEW;B=MID;P=MID;C=MID;I after=NEW;', 'NI_deeppeer');
    end;

    [Test]
    procedure NI_deepown()
    begin
        Run('deepown', 'I', 'I=NEW;B=NEW;P=NEW;C=NEW;I after=SET;', 'NI_deepown');
    end;

    [Test]
    procedure NM_own()
    begin
        Run('own', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_own');
    end;

    [Test]
    procedure NM_selfvar()
    begin
        Run('selfvar', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_selfvar');
    end;

    [Test]
    procedure NM_selfvarunq()
    begin
        Run('selfvarunq', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_selfvarunq');
    end;

    [Test]
    procedure NM_peer()
    begin
        Run('peer', 'M', 'M=NEW;B=MID;P=MID;C=MID;M after=NEW;', 'NM_peer');
    end;

    [Test]
    procedure NM_peerown()
    begin
        Run('peerown', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_peerown');
    end;

    [Test]
    procedure NM_cu()
    begin
        Run('cu', 'M', 'M=NEW;B=MID;P=MID;C=MID;M after=NEW;', 'NM_cu');
    end;

    [Test]
    procedure NM_cuown()
    begin
        Run('cuown', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_cuown');
    end;

    [Test]
    procedure NM_cuext()
    begin
        Run('cuext', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_cuext');
    end;

    [Test]
    procedure NM_cupeer()
    begin
        Run('cupeer', 'M', 'M=NEW;B=MID;P=MID;C=MID;M after=NEW;', 'NM_cupeer');
    end;

    [Test]
    procedure NM_deeppeer()
    begin
        Run('deeppeer', 'M', 'M=NEW;B=MID;P=MID;C=MID;M after=NEW;', 'NM_deeppeer');
    end;

    [Test]
    procedure NM_deepown()
    begin
        Run('deepown', 'M', 'M=NEW;B=NEW;P=NEW;C=NEW;M after=SET;', 'NM_deepown');
    end;

    [Test]
    procedure ND_own()
    begin
        Run('own', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_own');
    end;

    [Test]
    procedure ND_selfvar()
    begin
        Run('selfvar', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_selfvar');
    end;

    [Test]
    procedure ND_selfvarunq()
    begin
        Run('selfvarunq', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_selfvarunq');
    end;

    [Test]
    procedure ND_peer()
    begin
        Run('peer', 'D', 'D=NEW;B=MID;P=MID;C=MID;D after=NEW;', 'ND_peer');
    end;

    [Test]
    procedure ND_peerown()
    begin
        Run('peerown', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_peerown');
    end;

    [Test]
    procedure ND_cu()
    begin
        Run('cu', 'D', 'D=NEW;B=MID;P=MID;C=MID;D after=NEW;', 'ND_cu');
    end;

    [Test]
    procedure ND_cuown()
    begin
        Run('cuown', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_cuown');
    end;

    [Test]
    procedure ND_cuext()
    begin
        Run('cuext', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_cuext');
    end;

    [Test]
    procedure ND_cupeer()
    begin
        Run('cupeer', 'D', 'D=NEW;B=MID;P=MID;C=MID;D after=NEW;', 'ND_cupeer');
    end;

    [Test]
    procedure ND_deeppeer()
    begin
        Run('deeppeer', 'D', 'D=NEW;B=MID;P=MID;C=MID;D after=NEW;', 'ND_deeppeer');
    end;

    [Test]
    procedure ND_deepown()
    begin
        Run('deepown', 'D', 'D=NEW;B=NEW;P=NEW;C=NEW;D after=SET;', 'ND_deepown');
    end;

    [Test]
    procedure NC_extafter()
    begin
        Run('extafter', 'C', 'C=NEW;PC=NEW;CA=NEW;B=NEW;P=NEW;C=NEW;', 'NC_extafter');
    end;

}
