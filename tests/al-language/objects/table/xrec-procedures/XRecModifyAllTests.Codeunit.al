// al-runner issue 6924: the cells of XRecModifyAllObjects.al, as measured on BC.
codeunit 89051 "LT XMA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT XMA Log";
        Assert: Codeunit Assert;

    local procedure Fill(var R: Record "LT XMA Row"; N: Integer)
    var
        I: Integer;
    begin
        L.Reset('');
        R.DeleteAll();
        for I := 1 to N do begin
            R.Init();
            R."No." := 'K' + Format(I);
            R.Name := 'S' + Format(I);
            R.Info := I;
            R.Insert();
        end;
    end;

    local procedure ModAll(M: Text; Expected: Text)
    var
        S: Record "LT XMA Row";
        R: Record "LT XMA Row";
    begin
        Fill(S, 2);
        L.Reset(M);
        R.ModifyAll(Name, 'Z', true);
        Assert.AreEqual(Expected, L.Take(), 'log');
    end;

    local procedure Ins(M: Text; Expected: Text)
    var
        R: Record "LT XMA Row";
    begin
        Fill(R, 0);
        L.Reset(M);
        R."No." := 'N';
        R.Name := 'C';
        R.Info := 3;
        R.Insert(true);
        Assert.AreEqual(Expected, L.Take(), 'log');
    end;

    [Test]
    procedure ModOwn()
    begin
        ModAll('MOWN', 'own x=K1/Z/1 r=K1/Z/1;own x=K2/Z/2 r=K2/Z/2;');
    end;

    [Test]
    procedure ModRec()
    begin
        ModAll('MREC', 'rec x=K1/Z/1 r=K1/Z/1;rec x=K2/Z/2 r=K2/Z/2;');
    end;

    [Test]
    procedure ModCu()
    begin
        ModAll('MCU', 'cu x=K1/Z/1 r=K1/Z/1;cu x=K2/Z/2 r=K2/Z/2;');
    end;

    [Test]
    procedure ModVal()
    begin
        ModAll('MVAL', 'V x=K1/Z/1 r=K1/Z/6;V x=K2/Z/2 r=K2/Z/6;');
    end;

    [Test]
    procedure ModCuVal()
    begin
        ModAll('MCUVAL', 'V x=K1/Z/1 r=K1/Z/5;V x=K2/Z/2 r=K2/Z/5;');
    end;

    [Test]
    procedure ModRecVal()
    begin
        ModAll('MRECVAL', 'V x=K1/Z/1 r=K1/Z/8;V x=K2/Z/2 r=K2/Z/8;');
    end;

    [Test]
    procedure ModSet()
    begin
        ModAll('MSET', 'own x=K1/Z/1 r=K1/T/1;rec x=K1/Z/1 r=K1/T/1;cu x=K1/Z/1 r=K1/T/1;own x=K2/Z/2 r=K2/T/2;rec x=K2/Z/2 r=K2/T/2;cu x=K2/Z/2 r=K2/T/2;');
    end;

    [Test]
    procedure ModSetVal()
    begin
        ModAll('MSETVAL', 'V x=K1/Z/1 r=K1/T/6;rec x=K1/Z/1 r=K1/T/6;cu x=K1/Z/1 r=K1/T/6;V x=K2/Z/2 r=K2/T/6;rec x=K2/Z/2 r=K2/T/6;cu x=K2/Z/2 r=K2/T/6;');
    end;

    [Test]
    procedure ModSetCuVal()
    begin
        ModAll('MSETCUVAL', 'V x=K1/T/1 r=K1/T/5;rec x=K1/Z/1 r=K1/T/5;cu x=K1/Z/1 r=K1/T/5;V x=K2/T/2 r=K2/T/5;rec x=K2/Z/2 r=K2/T/5;cu x=K2/Z/2 r=K2/T/5;');
    end;

    [Test]
    procedure ModSetRecVal()
    begin
        ModAll('MSETRECVAL', 'V x=K1/Z/1 r=K1/T/8;rec x=K1/Z/1 r=K1/T/8;V x=K2/Z/2 r=K2/T/8;rec x=K2/Z/2 r=K2/T/8;');
    end;

    [Test]
    procedure ModSub()
    begin
        ModAll('MSUB', 'sb e=Z/1;sb x=K1/Z/1 r=K1/Z/1;sa e=Z/1;sa x=K1/Z/1 r=K1/Z/1;sb e=Z/2;sb x=K2/Z/2 r=K2/Z/2;sa e=Z/2;sa x=K2/Z/2 r=K2/Z/2;');
    end;

    [Test]
    procedure ModTwice()
    var
        S: Record "LT XMA Row";
        R: Record "LT XMA Row";
    begin
        Fill(S, 2);
        L.Reset('MREC');
        R.ModifyAll(Name, 'Z', true);
        L.Add('second');
        R.ModifyAll(Name, 'Y', true);
        Assert.AreEqual('rec x=K1/Z/1 r=K1/Z/1;rec x=K2/Z/2 r=K2/Z/2;second;rec x=K1/Y/1 r=K1/Y/1;rec x=K2/Y/2 r=K2/Y/2;', L.Take(), 'log');
    end;

    [Test]
    procedure ModThroughHelper()
    var
        S: Record "LT XMA Row";
        R: Record "LT XMA Row";
        H: Codeunit "LT XMA Help";
    begin
        Fill(S, 2);
        L.Reset('MREC');
        H.ModAll(R, 'Z');
        Assert.AreEqual('rec x=K1/Z/1 r=K1/Z/1;rec x=K2/Z/2 r=K2/Z/2;', L.Take(), 'log');
    end;

    [Test]
    procedure ModThroughHelperCu()
    var
        S: Record "LT XMA Row";
        R: Record "LT XMA Row";
        H: Codeunit "LT XMA Help";
    begin
        Fill(S, 2);
        L.Reset('MCU');
        H.ModAll(R, 'Z');
        Assert.AreEqual('cu x=K1/Z/1 r=K1/Z/1;cu x=K2/Z/2 r=K2/Z/2;', L.Take(), 'log');
    end;

    [Test]
    procedure ModTemp()
    var
        R: Record "LT XMA Row" temporary;
    begin
        Fill(R, 2);
        L.Reset('MSET');
        R.Reset();
        R.ModifyAll(Name, 'Z', true);
        Assert.AreEqual('own x=K1/Z/1 r=K1/T/1;rec x=K1/Z/1 r=K1/T/1;cu x=K1/Z/1 r=K1/T/1;own x=K2/Z/2 r=K2/T/2;rec x=K2/Z/2 r=K2/T/2;cu x=K2/Z/2 r=K2/T/2;', L.Take(), 'log');
    end;

    [Test]
    procedure DelWrite()
    var
        S: Record "LT XMA Row";
        R: Record "LT XMA Row";
    begin
        Fill(S, 2);
        L.Reset('DWRITE');
        R.DeleteAll(true);
        Assert.AreEqual('V x=K1/S1/1 r=K1/T/7;rec x=K1/W/1 r=K1/T/7;cu x=K1/W/1 r=K1/T/7;V x=K2/S2/2 r=K2/T/7;rec x=K2/W/2 r=K2/T/7;cu x=K2/W/2 r=K2/T/7;', L.Take(), 'log');
    end;

    [Test]
    procedure ExtCuVal()
    begin
        Ins('ECUVAL', 'V x=N/T/3 r=N/T/5;');
    end;

    [Test]
    procedure ExtCuValSame()
    begin
        Ins('ECUVALSAME', 'V x=N/C/3 r=N/C/5;');
    end;

    [Test]
    procedure ExtVal()
    begin
        Ins('EVAL', 'V x=N/C/3 r=N/T/9;');
    end;
}
