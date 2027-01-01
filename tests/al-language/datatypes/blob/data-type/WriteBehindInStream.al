// A Blob is written (WriteText ABCDEFGH), read through an InStream, and written again. BC gives every write the place and
// the bytes it has without that InStream (read state None, the control of each test): opened only, partly read or read
// to the end. The InStream keeps its own position and reads the content as it is at read time.
// Not measured: two InStreams on one content, CopyStream from the InStream, a read between two writes.
table 67430 "WBI Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Txt; Text[10]) { }
        field(3; B; Blob) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

query 67430 "WBI Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "WBI Rec")
        {
            column(PK; PK) { }
            column(Txt; Txt) { }
        }
    }
}

codeunit 67438 "WBI Write Behind InStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        ContentTok: Label '4142434445464748', Locked = true;
        Utf8Tok: Label '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C723EC3A93C2F723E', Locked = true;
        Latin1Tok: Label '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2277696E646F77732D31323532223F3E0D0A3C723EE93C2F723E', Locked = true;
        CsvTok: Label '504B2C5478740D0A312C710D0A', Locked = true;

    [Test]
    procedure WriteText_SameOutStream()
    begin
        Check('W', false, ContentTok + '7879');
    end;

    [Test]
    procedure WriteText_NewOutStream()
    begin
        Check('W', true, '7879434445464748');
    end;

    [Test]
    procedure WriteInteger_SameOutStream()
    begin
        Check('I', false, ContentTok + '44434241');
    end;

    [Test]
    procedure WriteInteger_NewOutStream()
    begin
        Check('I', true, '4443424145464748');
    end;

    [Test]
    procedure XmlUtf8_SameOutStream()
    begin
        Check('D8', false, ContentTok + Utf8Tok);
    end;

    [Test]
    procedure XmlUtf8_NewOutStream()
    begin
        Check('D8', true, 'EFBBBF' + Utf8Tok);
    end;

    [Test]
    procedure XmlWindows1252_SameOutStream()
    begin
        Check('Dw', false, ContentTok + Latin1Tok);
    end;

    [Test]
    procedure XmlWindows1252_NewOutStream()
    begin
        Check('Dw', true, Latin1Tok);
    end;

    [Test]
    procedure QuerySaveAsCsv_SameOutStream()
    begin
        Check('CSV', false, ContentTok + CsvTok);
    end;

    [Test]
    procedure QuerySaveAsCsv_NewOutStream()
    begin
        Check('CSV', true, CsvTok);
    end;

    [Test]
    procedure XmlUtf8First_ThenInStream_ThenZZ()
    begin
        CheckFirst('D8', false, 'EFBBBF' + CopyStr(Utf8Tok, 1, StrLen(Utf8Tok) - 18) + '5A5A3EC3A93C2F723E');
        CheckFirst('D8', true, '5A5ABF' + Utf8Tok);
    end;

    [Test]
    procedure XmlWindows1252First_ThenInStream_ThenZZ()
    begin
        CheckFirst('Dw', false, CopyStr(Latin1Tok, 1, StrLen(Latin1Tok) - 16) + '5A5A3EE93C2F723E');
        CheckFirst('Dw', true, '5A5A' + CopyStr(Latin1Tok, 5));
    end;

    [Test]
    procedure CsvFirst_ThenInStream_ThenZZ()
    begin
        CheckFirst('CSV', false, '5A5A' + CopyStr(CsvTok, 5));
        CheckFirst('CSV', true, '5A5A' + CopyStr(CsvTok, 5));
    end;

    [Test]
    procedure StoredRecord_And_TemporaryRecord()
    var
        Stored: Record "WBI Rec";
        Temporary: Record "WBI Rec" temporary;
        OutS: OutStream;
        InS: InStream;
        Part: Text;
    begin
        Stored.DeleteAll();
        Stored.PK := 1;
        Stored.Insert();
        Stored.B.CreateOutStream(OutS);
        OutS.WriteText('ABCDEFGH');
        Stored.Modify();
        Stored.CalcFields(B);
        Stored.B.CreateInStream(InS);
        InS.ReadText(Part, 3);
        OutS.WriteText('xy');
        Assert.AreEqual(CopyStr(ContentTok, 7) + '7879', Hex(InS), 'stored record, InStream');
        Stored.B.CreateInStream(InS);
        Assert.AreEqual(ContentTok + '7879', Hex(InS), 'stored record');

        Temporary.PK := 1;
        Temporary.Insert();
        Temporary.B.CreateOutStream(OutS);
        OutS.WriteText('ABCDEFGH');
        Temporary.B.CreateInStream(InS);
        InS.ReadText(Part, 3);
        OutS.WriteText('xy');
        Assert.AreEqual(CopyStr(ContentTok, 7) + '7879', Hex(InS), 'temporary record, InStream');
        Temporary.B.CreateInStream(InS);
        Assert.AreEqual(ContentTok + '7879', Hex(InS), 'temporary record');
    end;

    // ABCDEFGH, the InStream in each read state, then the writer.
    local procedure Check(Writer: Text; NewStream: Boolean; Expected: Text)
    var
        Blob: Codeunit "Temp Blob";
        First: OutStream;
        Second: OutStream;
        InS: InStream;
        Result: InStream;
        Read: Text;
        Part: Text;
    begin
        InsertRow();
        foreach Read in 'None,Opened,Partly,All'.Split(',') do begin
            Clear(Blob);
            Blob.CreateOutStream(First);
            First.WriteText('ABCDEFGH');
            if Read <> 'None' then
                Blob.CreateInStream(InS);
            if Read = 'Partly' then
                InS.ReadText(Part, 3);
            if Read = 'All' then
                Hex(InS);
            if NewStream then begin
                Blob.CreateOutStream(Second);
                Write(Writer, Second);
            end else
                Write(Writer, First);
            Blob.CreateInStream(Result);
            Assert.AreEqual(Expected, Hex(Result), 'content, InStream ' + Read);
            case Read of
                'Opened':
                    Assert.AreEqual(Expected, Hex(InS), 'InStream opened only');
                'Partly':
                    Assert.AreEqual(CopyStr(Expected, 7), Hex(InS), 'InStream partly read');
                'All':
                    Assert.AreEqual(CopyStr(Expected, 17), Hex(InS), 'InStream read to the end');
            end;
        end;
    end;

    // One writer, the InStream in each read state, then ZZ.
    local procedure CheckFirst(Writer: Text; NewStream: Boolean; Expected: Text)
    var
        Blob: Codeunit "Temp Blob";
        First: OutStream;
        Second: OutStream;
        InS: InStream;
        Result: InStream;
        Read: Text;
        Part: Text;
    begin
        InsertRow();
        foreach Read in 'None,Opened,Partly,All'.Split(',') do begin
            Clear(Blob);
            Blob.CreateOutStream(First);
            Write(Writer, First);
            if Read <> 'None' then
                Blob.CreateInStream(InS);
            if Read = 'Partly' then
                InS.ReadText(Part, 3);
            if Read = 'All' then
                Hex(InS);
            if NewStream then begin
                Blob.CreateOutStream(Second);
                Second.WriteText('ZZ');
            end else
                First.WriteText('ZZ');
            Blob.CreateInStream(Result);
            Assert.AreEqual(Expected, Hex(Result), 'content, InStream ' + Read);
        end;
    end;

    local procedure InsertRow()
    var
        Rec: Record "WBI Rec";
    begin
        Rec.DeleteAll();
        Rec.PK := 1;
        Rec.Txt := 'q';
        Rec.Insert();
    end;

    local procedure Write(Writer: Text; var Target: OutStream)
    var
        Doc: XmlDocument;
        Query: Query "WBI Query";
        Number: Integer;
        Accent: Char;
        Encoding: Text;
    begin
        case Writer of
            'W':
                Target.WriteText('xy');
            'I':
                begin
                    Number := 1094861636;
                    Target.Write(Number);
                end;
            'D8', 'Dw':
                begin
                    Encoding := 'utf-8';
                    if Writer = 'Dw' then
                        Encoding := 'windows-1252';
                    Accent := 233;
                    XmlDocument.ReadFrom('<?xml version="1.0" encoding="' + Encoding + '"?><r>' + Format(Accent) + '</r>', Doc);
                    Doc.WriteTo(Target);
                end;
            'CSV':
                Query.SaveAsCsv(Target);
        end;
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
