// Batch 7 probes: Query Open / SetRange / Read order, writes while a query is open, captions of aggregate columns, SaveAs output. Observe only.
codeunit 56489 "W7 Query Lifecycle SaveAsCsv"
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
    procedure SaveAsCsv_NonIntegerColumns()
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
        Ok := Q.SaveAsCsv(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '85');
        Observer.Expect('bytes', '45 6E 74 72 79 2C 54 78 74 2C 44 65 63 46 2C 44 74 0D 0A 31 ');
        Observer.Expect('text utf8', 'Entry,Txt,DecF,Dt|1,plain,1.5,3/5/2024 12:00:00 AM|2,"a,""b""",2,0|3,xéy<&>,0,0|');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsCsv_IntegerColumns()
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
        Ok := Q.SaveAsCsv(OutS);
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Observe('bytes', CopyStr(Util.Hex(TempBlob), 1, 60));
        Observer.Observe('text utf8', Util.Lines(TempBlob, TextEncoding::UTF8));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('length', '30');
        Observer.Expect('bytes', '45 6E 74 72 79 2C 49 6E 74 46 0D 0A 31 2C 31 30 0D 0A 32 2C ');
        Observer.Expect('text utf8', 'Entry,IntF|1,10|2,20|3,30|');
        Observer.Verify();
    end;
}
