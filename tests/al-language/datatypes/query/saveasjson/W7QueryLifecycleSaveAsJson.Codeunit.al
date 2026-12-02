// Batch 7 probes: Query Open / SetRange / Read order, writes while a query is open, captions of aggregate columns, SaveAs output. Observe only.
codeunit 56491 "W7 Query Lifecycle SaveAsJson"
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
    procedure SaveAsJson_NonIntegerColumns()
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
        Ok := Q.SaveAsJson(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '140');
        Observer.Expect('bytes', '5B 7B 22 45 6E 74 72 79 22 3A 31 2C 22 54 78 74 22 3A 22 70 ');
        Observer.Expect('text utf8', '[{"Entry":1,"Txt":"plain","DecF":1.5,"Dt":"2024-03-05T00:00:00Z"},{"Entry":2,"Txt":"a,\"b\"","DecF":2},{"Entry":3,"Txt":"xéy<&>","DecF":0}]|');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsJson_IntegerColumns()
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
        Ok := Q.SaveAsJson(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '67');
        Observer.Expect('bytes', '5B 7B 22 45 6E 74 72 79 22 3A 31 2C 22 49 6E 74 46 22 3A 31 ');
        Observer.Expect('text utf8', '[{"Entry":1,"IntF":10},{"Entry":2,"IntF":20},{"Entry":3,"IntF":30}]|');
        Observer.Verify();
    end;
}
