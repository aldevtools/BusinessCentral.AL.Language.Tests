// A File is written, read through an InStream, and written again: the InStream changes nothing about the write. Behind
// Query.SaveAsCsv the File is closed: the next write fails as without an InStream, and reading the InStream raises.
codeunit 98930 "WBI File Behind InStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NotSupportedTok: Label 'The requested operation is not supported.', Locked = true;

    [Test]
    procedure File_WriteText_BehindInStream()
    var
        Target: File;
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Read: Text;
    begin
        foreach Read in 'None,Opened,Partly,All'.Split(',') do begin
            Start(Target, OutS, 'text' + Read);
            OutS.WriteText('ABCDEFGH');
            if Read <> 'None' then
                Target.CreateInStream(InS);
            if Read = 'Partly' then
                InS.ReadText(Part, 3);
            if Read = 'All' then
                Hex(InS);
            OutS.WriteText('xy');
            case Read of
                'Opened':
                    Assert.AreEqual('41424344454647487879', Hex(InS), 'InStream opened only');
                'Partly':
                    Assert.AreEqual('44454647487879', Hex(InS), 'InStream partly read');
                'All':
                    Assert.AreEqual('7879', Hex(InS), 'InStream read to the end');
            end;
            Assert.AreEqual('41424344454647487879', Stored(Target, 'text' + Read), 'content, InStream ' + Read);
        end;
    end;

    [Test]
    procedure File_SaveAsCsv_BehindInStream_ReadRaises()
    var
        Query: Query "WBI File Query";
        Target: File;
        OutS: OutStream;
        InS: InStream;
        Part: Text;
    begin
        Start(Target, OutS, 'csvafter');
        OutS.WriteText('ABCDEFGH');
        Target.CreateInStream(InS);
        Query.SaveAsCsv(OutS);
        asserterror OutS.WriteText('ZZ');
        Assert.ExpectedError('Unable to write data to stream.');
        asserterror InS.ReadText(Part);
        Assert.ExpectedError('The current setting of the WriteMode property is incompatible with the operation.');
    end;

    [Test]
    procedure File_InStreamBehindSaveAsCsv_PartRead_Raises()
    var
        Query: Query "WBI File Query";
        Target: File;
        OutS: OutStream;
        InS: InStream;
        Part: Text;
    begin
        Start(Target, OutS, 'csvpart');
        Query.SaveAsCsv(OutS);
        Target.CreateInStream(InS);
        asserterror InS.ReadText(Part, 3);
        Assert.ExpectedError('The current setting of the WriteMode property is incompatible with the operation.');
    end;

    [Test]
    procedure File_InStreamBehindSaveAsCsv_ReadAll_Raises()
    var
        Query: Query "WBI File Query";
        Target: File;
        OutS: OutStream;
        InS: InStream;
    begin
        Start(Target, OutS, 'csvall');
        Query.SaveAsCsv(OutS);
        Target.CreateInStream(InS);
        asserterror Hex(InS);
        Assert.ExpectedError(NotSupportedTok);
    end;

    local procedure Start(var Target: File; var OutS: OutStream; Name: Text)
    var
        Row: Record "WBI File Rec";
    begin
        Row.DeleteAll();
        Row.PK := 1;
        Row.Insert();
        if File.Exists(TemporaryPath() + 'wbi-' + Name + '.bin') then
            File.Erase(TemporaryPath() + 'wbi-' + Name + '.bin');
        Target.Create(TemporaryPath() + 'wbi-' + Name + '.bin');
        Target.CreateOutStream(OutS);
    end;

    local procedure Stored(var Target: File; Name: Text) Result: Text
    var
        InS: InStream;
    begin
        Target.Close();
        Target.Open(TemporaryPath() + 'wbi-' + Name + '.bin');
        Target.CreateInStream(InS);
        Result := Hex(InS);
        Target.Close();
        File.Erase(TemporaryPath() + 'wbi-' + Name + '.bin');
    end;

    local procedure Hex(var InS: InStream): Text
    var
        Builder: TextBuilder;
        Value: Byte;
        Number: Integer;
        Digits: Text[16];
    begin
        Digits := '0123456789ABCDEF';
        while not InS.EOS() do begin
            InS.Read(Value);
            Number := Value;
            Builder.Append(CopyStr(Digits, Number div 16 + 1, 1));
            Builder.Append(CopyStr(Digits, Number mod 16 + 1, 1));
        end;
        exit(Builder.ToText());
    end;
}

query 98930 "WBI File Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "WBI File Rec")
        {
            column(PK; PK) { }
        }
    }
}

table 98930 "WBI File Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
