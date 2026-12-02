// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56812 "LT StT BigText Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    local procedure Rep(Piece: Text; Times: Integer): Text
    var
        i: Integer;
        R: Text;
    begin
        for i := 1 to Times do
            R += Piece;
        exit(R);
    end;

    [Test]
    procedure WriteToStreamAndRead()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Big2: BigText;
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Big.AddText('big text content');
        Rec.Data.CreateOutStream(Out);
        Big.Write(Out);
        Rec.Modify();
        Rec.CalcFields(Data);
        Observer.Observe('blob-len', Format(Rec.Data.Length()));
        Rec.Data.CreateInStream(Ins);
        Big2.Read(Ins);
        Observer.Observe('read-len', Format(Big2.Length()));
        Big2.GetSubText(T, 1);
        Observer.Observe('read-text', T);
        Observer.Observe('eos', Format(Ins.EOS()));
        Observer.Expect('blob-len', '16');
        Observer.Expect('read-len', '16');
        Observer.Expect('read-text', 'big text content');
        Observer.Expect('eos', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WriteNonAscii()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Big2: BigText;
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        T[1] := 228;
        T[2] := 8364;
        T[3] := 'x';
        Big.AddText(T);
        Rec.Data.CreateOutStream(Out);
        Big.Write(Out);
        Rec.Modify();
        Rec.CalcFields(Data);
        Observer.Observe('blob-len', Format(Rec.Data.Length()));
        Rec.Data.CreateInStream(Ins);
        Big2.Read(Ins);
        Observer.Observe('read-len', Format(Big2.Length()));
        Big2.GetSubText(T, 1);
        Observer.Observe('same', Format(Format(T[2])));
        Observer.Expect('blob-len', '3');
        Observer.Expect('read-len', '3');
        Observer.Expect('same', '€');
        Observer.Verify();
    end;

    [Test]
    procedure WriteReadLargeText()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Big2: BigText;
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
    begin
        Fresh(Rec);
        Big.AddText(Rep('0123456789', 10000));
        Rec.Data.CreateOutStream(Out);
        Big.Write(Out);
        Rec.Modify();
        Rec.CalcFields(Data);
        Observer.Observe('blob-len', Format(Rec.Data.Length()));
        Rec.Data.CreateInStream(Ins);
        Big2.Read(Ins);
        Observer.Observe('read-len', Format(Big2.Length()));
        Observer.Expect('blob-len', '100000');
        Observer.Expect('read-len', '100000');
        Observer.Verify();
    end;
}
