// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copystream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008); System Application "Temp Blob", "Base64 Convert"; Base Application "Image Handler Management" (5080)
// Probe (al-runner issue 10021): CopyStream from an InStream into an OutStream of the same Blob, on a Temp Blob, on a temporary record's
// Blob field and on a database record's Blob field (inserted, not modified). Object id 72997. The Blob holds a 33-byte PNG
// (signature and header, 6 x 3). Each test runs one order of the calls on the three holders and reads the Blob back: its length and its
// bytes as Base64. Shapes: the InStream created before or after the OutStream, an Image Handler Management call on the InStream (it
// constructs the ImageHandler server class) after or before the CreateOutStream, ScaleDown within its limit as the copy, 2 characters
// read from the InStream before the CreateOutStream, one or two writes to the OutStream before the copy, and the byte-count form (3 bytes
// from the start, after a write and after a read, and more bytes than the Blob holds: the copy writes what the Blob holds, then errors).
// After the CreateOutStream: 2 characters read from the InStream, its EOS, a copy of it into another Temp Blob, then the copy; an
// InStream created after a write to the OutStream; a JSON WriteTo into the OutStream before the copy.

using System.Utilities;
using System.Text;

codeunit 72997 "LT IH Self Copy"
{
    Subtype = Test;

    var
        Png: Label 'iVBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms', Locked = true;
        Doubled: Label 'iVBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+msiVBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms', Locked = true;

    local procedure CreateIn(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var InStr: InStream)
    begin
        case Kind of
            1:
                TempBlob.CreateInStream(InStr);
            2:
                TempRow.Data.CreateInStream(InStr);
            3:
                DbRow.Data.CreateInStream(InStr);
        end;
    end;

    local procedure CreateOut(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var OutStr: OutStream)
    begin
        case Kind of
            1:
                TempBlob.CreateOutStream(OutStr);
            2:
                TempRow.Data.CreateOutStream(OutStr);
            3:
                DbRow.Data.CreateOutStream(OutStr);
        end;
    end;

    local procedure Len(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"): Integer
    begin
        case Kind of
            1:
                exit(TempBlob.Length());
            2:
                exit(TempRow.Data.Length());
            3:
                exit(DbRow.Data.Length());
        end;
    end;

    local procedure KindName(Kind: Integer): Text
    begin
        case Kind of
            1:
                exit('temp blob');
            2:
                exit('temp row');
            3:
                exit('db row');
        end;
    end;

    // Shape 1: CreateInStream, CreateOutStream, CopyStream. 2: GetImageSize on the InStream between CreateOutStream and CopyStream.
    // 3: GetImageSize between CreateInStream and CreateOutStream. 4: ScaleDown within its limit as the copy. 5: CreateOutStream before
    // CreateInStream. 6: WriteText('X') on the OutStream before the copy. 7: CopyStream with a byte count of 3. 8: WriteText('X'), then
    // CopyStream with a byte count of 3. 9: WriteText('X') and WriteText('Y') before the copy. 10: CopyStream with a byte count of 40, more
    // than the Blob holds. ReadFirst: 2 characters read from the InStream right after CreateInStream.
    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; Shape: Integer; ReadFirst: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        TempRow: Record "ALT Blob" temporary;
        DbRow: Record "ALT Blob";
        Base64: Codeunit "Base64 Convert";
        Mgt: Codeunit "Image Handler Management";
        InStr: InStream;
        OutStr: OutStream;
        Part: Text;
        W: Integer;
        H: Integer;
        Name: Text;
        Other: Codeunit "Temp Blob";
        OtherOut: OutStream;
        Json: JsonObject;
        Xml: XmlDocument;
    begin
        Name := KindName(Kind);
        TempRow.Code := 'SELF' + Format(Kind);
        TempRow.Insert();
        if DbRow.Get('SELF' + Format(Kind)) then
            DbRow.Delete();
        DbRow.Init();
        DbRow.Code := 'SELF' + Format(Kind);
        DbRow.Insert();
        CreateOut(Kind, TempBlob, TempRow, DbRow, OutStr);
        Base64.FromBase64(Png, OutStr);
        if Shape in [5, 14] then begin
            CreateOut(Kind, TempBlob, TempRow, DbRow, OutStr);
            if Shape = 14 then
                OutStr.WriteText('X');
            CreateIn(Kind, TempBlob, TempRow, DbRow, InStr);
        end else begin
            CreateIn(Kind, TempBlob, TempRow, DbRow, InStr);
            if ReadFirst then
                InStr.ReadText(Part, 2);
            if Shape = 3 then
                Observer.Observe(Name + ' size ok', Format(Mgt.GetImageSize(InStr, W, H)));
            CreateOut(Kind, TempBlob, TempRow, DbRow, OutStr);
        end;
        case Shape of
            1, 3, 5, 14:
                CopyStream(OutStr, InStr);
            2:
                begin
                    Observer.Observe(Name + ' size ok', Format(Mgt.GetImageSize(InStr, W, H)));
                    CopyStream(OutStr, InStr);
                end;
            4:
                Observer.Observe(Name + ' scaledown ok', Format(Mgt.ScaleDown(InStr, OutStr, 100, 100)));
            6:
                begin
                    OutStr.WriteText('X');
                    CopyStream(OutStr, InStr);
                end;
            7:
                CopyStream(OutStr, InStr, 3);
            8:
                begin
                    OutStr.WriteText('X');
                    CopyStream(OutStr, InStr, 3);
                end;
            9:
                begin
                    OutStr.WriteText('X');
                    OutStr.WriteText('Y');
                    CopyStream(OutStr, InStr);
                end;
            10:
                begin
                    asserterror CopyStream(OutStr, InStr, 40);
                    Observer.Observe(Name + ' error', GetLastErrorText());
                end;
            11:
                begin
                    InStr.ReadText(Part, 2);
                    Observer.Observe(Name + ' part', Part);
                    CopyStream(OutStr, InStr);
                end;
            12:
                begin
                    Observer.Observe(Name + ' eos', Format(InStr.EOS()));
                    CopyStream(OutStr, InStr);
                end;
            13:
                begin
                    Other.CreateOutStream(OtherOut);
                    CopyStream(OtherOut, InStr);
                    Observer.Observe(Name + ' other', Format(Other.Length()));
                    CopyStream(OutStr, InStr);
                end;
            15:
                begin
                    Json.Add('a', 1);
                    Json.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            16:
                begin
                    CopyStream(OutStr, InStr);
                    CopyStream(OutStr, InStr);
                end;
            17:
                begin
                    XmlDocument.ReadFrom('<a/>', Xml);
                    Xml.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            18:
                begin
                    OutStr.WriteText('X');
                    asserterror CopyStream(OutStr, InStr, 40);
                    Observer.Observe(Name + ' error', GetLastErrorText());
                end;
        end;
        Observer.Observe(Name + ' length', Format(Len(Kind, TempBlob, TempRow, DbRow)));
        CreateIn(Kind, TempBlob, TempRow, DbRow, InStr);
        Observer.Observe(Name + ' bytes', Base64.ToBase64(InStr));
    end;

    local procedure RunAll(var Observer: Codeunit "Probe Observer"; Shape: Integer; ReadFirst: Boolean)
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            Run(Observer, Kind, Shape, ReadFirst);
    end;

    local procedure ExpectAll(var Observer: Codeunit "Probe Observer"; Extra: Text; ExtraValue: Text; Length: Text; Bytes: Text)
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do begin
            if Extra <> '' then
                Observer.Expect(KindName(Kind) + ' ' + Extra, ExtraValue);
            Observer.Expect(KindName(Kind) + ' length', Length);
            Observer.Expect(KindName(Kind) + ' bytes', Bytes);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure InAtStart_ThenOut_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 1, false);
        ExpectAll(Observer, '', '', '66', Doubled);
    end;

    [Test]
    procedure InAtStart_ThenOut_SizeBetween_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 2, false);
        ExpectAll(Observer, 'size ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure InAtStart_SizeBefore_Out_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 3, false);
        ExpectAll(Observer, 'size ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure InAtStart_ThenOut_ScaleDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 4, false);
        ExpectAll(Observer, 'scaledown ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure InRead_ThenOut_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 1, true);
        ExpectAll(Observer, '', '', '66', Doubled);
    end;

    [Test]
    procedure InRead_ThenOut_SizeBetween_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 2, true);
        ExpectAll(Observer, 'size ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure InRead_SizeBefore_Out_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 3, true);
        ExpectAll(Observer, 'size ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure InRead_ThenOut_ScaleDown()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 4, true);
        ExpectAll(Observer, 'scaledown ok', 'Yes', '66', Doubled);
    end;

    [Test]
    procedure OutFirst_ThenIn_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 5, false);
        ExpectAll(Observer, '', '', '66', Doubled);
    end;

    [Test]
    procedure OutWritten_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 6, false);
        ExpectAll(Observer, '', '', '65', 'WFBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+msUE5HDQoaCgAAAA1JSERSAAAABgAAAAMIAgAAAD9j6aw=');
    end;

    [Test]
    procedure CopyCount3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 7, false);
        ExpectAll(Observer, '', '', '33', 'iVBOiVBOGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms');
    end;

    [Test]
    procedure InRead_CopyCount3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 7, true);
        ExpectAll(Observer, '', '', '33', 'iVBOiVBOGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms');
    end;

    [Test]
    procedure OutWritten_ThenCopyCount3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 8, false);
        ExpectAll(Observer, '', '', '33', 'WFBOR1BORwoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms');
    end;

    [Test]
    procedure OutWrittenTwice_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 9, false);
        ExpectAll(Observer, '', '', '64', 'WFlORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+msTkcNChoKAAAADUlIRFIAAAAGAAAAAwgCAAAAP2PprA==');
    end;

    [Test]
    procedure CopyCount40_MoreThanHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 10, false);
        ExpectAll(Observer, 'error', 'An invalid length 40 was specified in stream function. 33 was expected.', '66', Doubled);
    end;

    [Test]
    procedure OutCreated_InRead_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 11, false);
        ExpectAll(Observer, 'part', 'ëP', '66', Doubled);
    end;

    [Test]
    procedure OutCreated_InEos_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 12, false);
        ExpectAll(Observer, 'eos', 'No', '66', Doubled);
    end;

    [Test]
    procedure OutCreated_InCopiedElsewhere_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 13, false);
        ExpectAll(Observer, 'other', '33', '66', Doubled);
    end;

    [Test]
    procedure OutWritten_ThenInCreated_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 14, false);
        ExpectAll(Observer, '', '', '65', 'WFBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+msUE5HDQoaCgAAAA1JSERSAAAABgAAAAMIAgAAAD9j6aw=');
    end;

    [Test]
    procedure OutJsonWriteTo_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 15, false);
        ExpectAll(Observer, '', '', '66', 'eyJhIjoxfQoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+mseyJhIjoxfQoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+ms');
    end;

    [Test]
    procedure OutCreated_CopyTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 16, false);
        ExpectAll(Observer, '', '', '66', Doubled);
    end;

    [Test]
    procedure OutXmlWriteTo_ThenCopy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 17, false);
        ExpectAll(Observer, '', '', '96', '77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+');
    end;

    [Test]
    procedure OutWritten_CopyCount40_MoreThanHeld()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 18, false);
        ExpectAll(Observer, 'error', 'An invalid length 40 was specified in stream function. 32 was expected.', '65', 'WFBORw0KGgoAAAANSUhEUgAAAAYAAAADCAIAAAA/Y+msUE5HDQoaCgAAAA1JSERSAAAABgAAAAMIAgAAAD9j6aw=');
    end;
}
