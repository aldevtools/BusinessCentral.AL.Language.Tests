// Query.SaveAsCsv into the OutStream of a File closes the file's stream, while the AL File stays open. A cell is one
// File with empty content (E) or with OLD-CONTENT-OF-THE-FILE opened again (F), and a comma-separated list of steps.
// The result names every step that raised, then File.Close at the end, then the bytes of the file.
// Not asserted: File.Seek, File.Len and File.Pos behind the save raise an exception that asserterror does not catch.
codeunit 98931 "WBI Closed File"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        UnableTok: Label '{StreamIO:StreamAccess|Unable to write data to stream.}', Locked = true;
        WriteModeTok: Label '{StreamAccess|The current setting of the WriteMode property is incompatible with the operation.}', Locked = true;
        NotOpenTok: Label '{FileNotOpened|The file is not open.}', Locked = true;
        NoInitTok: Label '{NotInitialized|Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.}', Locked = true;
        IsOpenTok: Label '{FileAlreadyOpened|The operation cannot be performed while the file is open.}', Locked = true;
        CsvTok: Label 'PK,Txt~0D~0A5,q~0D~0A', Locked = true;
        XmlTok: Label '<?xml version="1.0" encoding="utf-8"?>~0D~0A<r />', Locked = true;
        OldTok: Label 'OLD-CONTENT-OF-THE-FILE', Locked = true;

    [Test]
    procedure File_ClosedBySaveAsCsv_SameStreamWrite_Raises()
    begin
        Check('E', 'C1,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'C1,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'C1,I,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'I,C1,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,G,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'C1,G,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,G,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'I,C1,G,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,G,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'C1,I,G,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,FW', 'FW!{unable} <<{csv}>>');
        Check('F', 'C1,FW', 'FW!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,FW', 'FW!{unable} <<{csv}>>');
        Check('F', 'I,C1,FW', 'FW!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,FW', 'FW!{unable} <<{csv}>>');
        Check('F', 'C1,I,FW', 'FW!{unable} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_CopiedStreamWrite_Raises()
    begin
        // A: an assigned copy. V: by value. VX: by value, the copy made before the save. VC: saved by value.
        Check('E', 'A,C1,WA', 'WA!{unable} <<{csv}>>');
        Check('F', 'A,C1,WA', 'WA!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'A,CA,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'A,CA,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'A,CA,WA', 'WA!{unable} <<{csv}>>');
        Check('F', 'A,CA,WA', 'WA!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'VX', 'VX!{unable} <<{csv}>>');
        Check('F', 'VX', 'VX!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,V', 'V!{unable} <<{csv}>>');
        Check('F', 'C1,V', 'V!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'VC,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'VC,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'VC,V', 'V!{unable} <<{csv}>>');
        Check('F', 'VC,V', 'V!{unable} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_OtherOutStreamWrite_Raises()
    begin
        // O: a second CreateOutStream, before or after the save.
        Check('E', 'C1,O,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'C1,O,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,O,W2', 'W2!{unable} <<{csv}>>');
        Check('F', 'C1,O,W2', 'W2!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C1,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'O,C1,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C1,W2', 'W2!{unable} <<{csv}>>');
        Check('F', 'O,C1,W2', 'W2!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C2,W1', 'W1!{unable} <<{csv}>>');
        Check('F', 'O,C2,W1', 'W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C2,W2', 'W2!{unable} <<{csv}>>');
        Check('F', 'O,C2,W2', 'W2!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C1,W1,W2', 'W1!{unable} W2!{unable} <<{csv}>>');
        Check('F', 'O,C1,W1,W2', 'W1!{unable} W2!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C1,W2,W1', 'W2!{unable} W1!{unable} <<{csv}>>');
        Check('F', 'O,C1,W2,W1', 'W2!{unable} W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C2,W1,W2', 'W1!{unable} W2!{unable} <<{csv}>>');
        Check('F', 'O,C2,W1,W2', 'W1!{unable} W2!{unable} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_SecondSave_RaisesWriteMode()
    begin
        // D1: XmlDocument.WriteTo. C2: the save into the second OutStream.
        Check('E', 'C1,C1', 'C1!{writemode} <<{csv}>>');
        Check('F', 'C1,C1', 'C1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,C1', 'C1!{writemode} <<{csv}>>');
        Check('F', 'I,C1,C1', 'C1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,C1', 'C1!{writemode} <<{csv}>>');
        Check('F', 'C1,I,C1', 'C1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,D1', 'D1!{writemode} <<{csv}>>');
        Check('F', 'C1,D1', 'D1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,D1', 'D1!{writemode} <<{csv}>>');
        Check('F', 'I,C1,D1', 'D1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,D1', 'D1!{writemode} <<{csv}>>');
        Check('F', 'C1,I,D1', 'D1!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'A,C1,CA', 'CA!{writemode} <<{csv}>>');
        Check('F', 'A,C1,CA', 'CA!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'VY', 'VY!{writemode} <<{csv}>>');
        Check('F', 'VY', 'VY!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,VC', 'VC!{writemode} <<{csv}>>');
        Check('F', 'C1,VC', 'VC!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C1,C2', 'C2!{writemode} <<{csv}>>');
        Check('F', 'O,C1,C2', 'C2!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'O,C2,C1', 'C1!{writemode} <<{csv}>>');
        Check('F', 'O,C2,C1', 'C1!{writemode} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_InStreamRead_RaisesWriteMode()
    begin
        Check('E', 'I,C1,R', 'R!{writemode} <<{csv}>>');
        Check('F', 'I,C1,R', 'R!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,R', 'R!{writemode} <<{csv}>>');
        Check('F', 'C1,I,R', 'R!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,W1,R', 'W1!{unable} R!{writemode} <<{csv}>>');
        Check('F', 'I,C1,W1,R', 'W1!{unable} R!{writemode} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,W1,R', 'W1!{unable} R!{writemode} <<{csv}>>');
        Check('F', 'C1,I,W1,R', 'W1!{unable} R!{writemode} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_Close_SucceedsOnce()
    begin
        // X succeeds, the Close at the end of the cell raises.
        Check('E', 'C1,X', 'end-close!{notopen} <<{csv}>>');
        Check('F', 'C1,X', 'end-close!{notopen} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,X', 'end-close!{notopen} <<{csv}>>');
        Check('F', 'I,C1,X', 'end-close!{notopen} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,X', 'end-close!{notopen} <<{csv}>>');
        Check('F', 'C1,I,X', 'end-close!{notopen} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_WriteAfterClose_RaisesNotInitialized()
    begin
        Check('E', 'C1,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}>>');
        Check('F', 'C1,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}F-THE-FILE>>');
        Check('E', 'I,C1,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}>>');
        Check('F', 'I,C1,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,I,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}>>');
        Check('F', 'C1,I,X,W1', 'W1!{noinit} end-close!{notopen} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_CreateOrOpenWithoutClose_Raises()
    begin
        // Y: File.Create. N: File.Open.
        Check('E', 'C1,Y,W1', 'Y!{isopen} W1!{unable} <<{csv}>>');
        Check('F', 'C1,Y,W1', 'Y!{isopen} W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,Y,G,W1', 'Y!{isopen} W1!{unable} <<{csv}>>');
        Check('F', 'C1,Y,G,W1', 'Y!{isopen} W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,N,W1', 'N!{isopen} W1!{unable} <<{csv}>>');
        Check('F', 'C1,N,W1', 'N!{isopen} W1!{unable} <<{csv}F-THE-FILE>>');
        Check('E', 'C1,N,G,W1', 'N!{isopen} W1!{unable} <<{csv}>>');
        Check('F', 'C1,N,G,W1', 'N!{isopen} W1!{unable} <<{csv}F-THE-FILE>>');
    end;

    [Test]
    procedure File_ClosedBySaveAsCsv_CloseThenCreateOrOpen_WritesAgain()
    begin
        // Without G the write goes through the OutStream made before the save.
        Check('E', 'C1,X,Y,W1', '<<ZZ>>');
        Check('F', 'C1,X,Y,W1', '<<ZZ>>');
        Check('E', 'C1,X,Y,G,W1', '<<ZZ>>');
        Check('F', 'C1,X,Y,G,W1', '<<ZZ>>');
        Check('E', 'C1,X,N,W1', '<<ZZ,Txt~0D~0A5,q~0D~0A>>');
        Check('F', 'C1,X,N,W1', '<<ZZ,Txt~0D~0A5,q~0D~0AF-THE-FILE>>');
        Check('E', 'C1,X,N,G,W1', '<<ZZ,Txt~0D~0A5,q~0D~0A>>');
        Check('F', 'C1,X,N,G,W1', '<<ZZ,Txt~0D~0A5,q~0D~0AF-THE-FILE>>');
    end;

    [Test]
    procedure File_WithoutSaveAsCsv_SameSteps_Controls()
    begin
        Check('E', 'W1', '<<ZZ>>');
        Check('F', 'W1', '<<ZZD-CONTENT-OF-THE-FILE>>');
        Check('E', 'D1', '<<~EF~BB~BF{xml}>>');
        Check('F', 'D1', '<<~EF~BB~BF{xml}>>');
        Check('E', 'FW', '<<ZZ~00>>');
        Check('F', 'FW', '<<ZZ~00-CONTENT-OF-THE-FILE>>');
        Check('E', 'L', 'L=0 <<>>');
        Check('F', 'L', 'L=23 <<{old}>>');
        Check('E', 'P', 'P=0 <<>>');
        Check('F', 'P', 'P=0 <<{old}>>');
        Check('E', 'W1,L', 'L=2 <<ZZ>>');
        Check('F', 'W1,L', 'L=23 <<ZZD-CONTENT-OF-THE-FILE>>');
        Check('E', 'W1,P', 'P=2 <<ZZ>>');
        Check('F', 'W1,P', 'P=2 <<ZZD-CONTENT-OF-THE-FILE>>');
        Check('E', 'X,W1', 'W1!{noinit} end-close!{notopen} <<>>');
        Check('F', 'X,W1', 'W1!{noinit} end-close!{notopen} <<{old}>>');
        Check('E', 'I,R', 'R=[] <<>>');
        Check('F', 'I,R', 'R=[{old}] <<{old}>>');
        Check('E', 'O,W1,W2', '<<ZZ>>');
        Check('F', 'O,W1,W2', '<<ZZD-CONTENT-OF-THE-FILE>>');
        Check('E', 'A,W1,WA', '<<ZZZZ>>');
        Check('F', 'A,W1,WA', '<<ZZZZCONTENT-OF-THE-FILE>>');
    end;

    local procedure Check(Prefix: Text; Steps: Text; Expected: Text)
    var
        Cell: Codeunit "WBI Closed File Cell";
        Name: Text;
    begin
        Name := Prefix + ':' + Steps;
        Expected := Expected.Replace('{unable}', UnableTok).Replace('{writemode}', WriteModeTok).Replace('{notopen}', NotOpenTok);
        Expected := Expected.Replace('{noinit}', NoInitTok).Replace('{isopen}', IsOpenTok);
        Expected := Expected.Replace('{csv}', CsvTok).Replace('{xml}', XmlTok).Replace('{old}', OldTok);
        Assert.AreEqual(Name + ' ' + Expected, Cell.Run(Prefix, Steps), 'cell ' + Name);
    end;
}

// One cell = one instance: a File, two OutStreams, one assigned copy and one InStream.
codeunit 98932 "WBI Closed File Cell"
{
    var
        Target: File;
        First: OutStream;
        Second: OutStream;
        Copied: OutStream;
        InS: InStream;
        Path: Text;
        Info: Text;

    procedure Run(Prefix: Text; Steps: Text): Text
    var
        Row: Record "WBI Closed File Rec";
        Step: Text;
        Result: Text;
    begin
        Row.DeleteAll();
        Row.PK := 5;
        Row.Txt := 'q';
        Row.Insert();
        Commit(); // the asserterror around each step rolls back
        Path := TemporaryPath() + 'wbi-closed-' + DelChr(Format(CreateGuid()), '=', '{}-') + '.bin';
        Target.WriteMode(true);
        Target.Create(Path);
        if Prefix = 'F' then begin
            Target.CreateOutStream(First);
            First.WriteText('OLD-CONTENT-OF-THE-FILE');
            Target.Close();
            Target.Open(Path);
        end;
        Target.CreateOutStream(First);
        foreach Step in Steps.Split(',') do begin
            Info := '';
            ClearLastError();
            // asserterror, not a TryFunction: BC lets some .NET exceptions through a TryFunction.
            asserterror begin
                DoStep(Step);
                Error('CFC-OK');
            end;
            if GetLastErrorText() = 'CFC-OK' then begin
                if Info <> '' then
                    Result += ' ' + Step + '=' + Info;
            end else
                Result += ' ' + Step + '!{' + GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 160) + '}';
        end;
        ClearLastError();
        if not CloseTarget() then
            Result += ' end-close!{' + GetLastErrorCode() + '|' + GetLastErrorText() + '}';
        ClearLastError();
        if not ReadContent() then
            Result += ' read!{' + GetLastErrorCode() + '|' + GetLastErrorText() + '}'
        else
            Result += ' <<' + Info + '>>';
        if File.Exists(Path) then
            File.Erase(Path);
        exit(Prefix + ':' + Steps + Result);
    end;

    [TryFunction]
    local procedure CloseTarget()
    begin
        Target.Close();
    end;

    [TryFunction]
    local procedure ReadContent()
    var
        Stored: File;
        StoredStream: InStream;
    begin
        Info := '';
        Stored.Open(Path);
        Stored.CreateInStream(StoredStream);
        Info := Dump(StoredStream);
        Stored.Close();
    end;

    local procedure DoStep(Step: Text)
    var
        Query: Query "WBI Closed File Query";
        Doc: XmlDocument;
        Read: Text;
    begin
        case Step of
            'O':
                Target.CreateOutStream(Second);
            'G':
                Target.CreateOutStream(First);
            'I':
                Target.CreateInStream(InS);
            'A':
                Copied := First;
            'X':
                Target.Close();
            'N':
                Target.Open(Path);
            'Y':
                Target.Create(Path);
            'L':
                Info := Format(Target.Len);
            'P':
                Info := Format(Target.Pos);
            'FW':
                Target.Write('ZZ');
            'R':
                begin
                    InS.ReadText(Read);
                    Info := '[' + Read + ']';
                end;
            'W1':
                First.WriteText('ZZ');
            'W2':
                Second.WriteText('ZZ');
            'WA':
                Copied.WriteText('ZZ');
            'C1':
                Query.SaveAsCsv(First);
            'C2':
                Query.SaveAsCsv(Second);
            'CA':
                Query.SaveAsCsv(Copied);
            'D1':
                begin
                    XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?><r/>', Doc);
                    Doc.WriteTo(First);
                end;
            'V':
                ByValueWrite(First);
            'VC':
                ByValueCsv(First);
            'VX':
                SaveThenWrite(First);
            'VY':
                SaveThenCsv(First);
            else
                Error('unknown step %1', Step);
        end;
    end;

    local procedure ByValueWrite(Param: OutStream)
    begin
        Param.WriteText('ZZ');
    end;

    local procedure ByValueCsv(Param: OutStream)
    var
        Query: Query "WBI Closed File Query";
    begin
        Query.SaveAsCsv(Param);
    end;

    local procedure SaveThenWrite(Param: OutStream)
    var
        Query: Query "WBI Closed File Query";
    begin
        Query.SaveAsCsv(First);
        Param.WriteText('ZZ');
    end;

    local procedure SaveThenCsv(Param: OutStream)
    var
        Query: Query "WBI Closed File Query";
    begin
        Query.SaveAsCsv(First);
        Query.SaveAsCsv(Param);
    end;

    // Every byte: a printable character as it is, any other as ~XX.
    local procedure Dump(var StoredStream: InStream) Result: Text
    var
        Value: Byte;
        Hex: Text;
        Character: Char;
    begin
        Hex := '0123456789ABCDEF';
        while not StoredStream.EOS() do begin
            StoredStream.Read(Value);
            Character := Value;
            if (Value >= 32) and (Value < 127) then
                Result += Format(Character)
            else
                Result += '~' + CopyStr(Hex, (Value div 16) + 1, 1) + CopyStr(Hex, (Value mod 16) + 1, 1);
        end;
    end;
}

query 98931 "WBI Closed File Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "WBI Closed File Rec")
        {
            column(PK; PK) { }
            column(Txt; Txt) { }
        }
    }
}

table 98931 "WBI Closed File Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Txt; Text[10]) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}
