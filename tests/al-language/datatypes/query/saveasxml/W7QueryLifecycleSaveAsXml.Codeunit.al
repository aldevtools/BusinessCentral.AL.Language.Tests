// Batch 7 probes: Query Open / SetRange / Read order, writes while a query is open, captions of aggregate columns, SaveAs output. Observe only.
codeunit 56490 "W7 Query Lifecycle SaveAsXml"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedSave()
    var
        Seed: Codeunit "W7 Q Seed";
        Row: Record "W7 Q Row";
        Accent: Text[1];
    begin
        Accent[1] := 233;
        Seed.Clear();
        Seed.Row(1, 10, 'plain', 1.5, 'A');
        Seed.Row(2, 20, 'a,"b"', 2, 'A');
        Seed.Row(3, 30, 'x' + Accent + 'y<&>', 0, 'A');
        Row.Get(1);
        Row.Dt := DMY2Date(5, 3, 2024);
        Row.Modify();
    end;

    [Test]
    procedure SaveAsXml_NonIntegerColumns()
    var
        Observer: Codeunit "Probe Observer";
        Util: Codeunit "W7 Stream Util";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "W7 Q Save";
        OutS: OutStream;
        Ok: Boolean;
    begin
        SeedSave();
        TempBlob.CreateOutStream(OutS);
        Ok := Q.SaveAsXml(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '1317');
        Observer.Expect('bytes', 'EF BB BF 3C 3F 78 6D 6C 20 76 65 72 73 69 6F 6E 3D 22 31 2E ');
        Observer.Ignore('text utf8'); // a dump or environment data: observed, not asserted
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_IntegerColumns()
    var
        Observer: Codeunit "Probe Observer";
        Util: Codeunit "W7 Stream Util";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "W7 Q Save Integers";
        OutS: OutStream;
        Ok: Boolean;
    begin
        SeedSave();
        TempBlob.CreateOutStream(OutS);
        Ok := Q.SaveAsXml(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '1019');
        Observer.Expect('bytes', 'EF BB BF 3C 3F 78 6D 6C 20 76 65 72 73 69 6F 6E 3D 22 31 2E ');
        Observer.Ignore('text utf8'); // a dump or environment data: observed, not asserted
        Observer.Verify();
    end;
}
