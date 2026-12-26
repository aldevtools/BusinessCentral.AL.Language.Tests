// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-copystream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008); System Application "Temp Blob", "Base64 Convert"
// Probe (al-runner issue 10021, round 1 of the runner review): CopyStream from an InStream into an OutStream of the same Blob, for more
// holders, steps and writers than ImageHandlerSelfCopy.al. The Blob holds the 6 bytes 'abcdef' (WriteText) before each test body. Holders
// (kind): temp blob = a Temp Blob codeunit; temp row = Blob field of a temporary record; db row (written) = a record inserted and then
// written in memory without Modify; db row (Get + CalcFields) and db row (Get) = a stored row read back with and without CalcFields;
// db row (Modify) = a record written, inserted, written and Modified in the same variable. Each test reads the Blob back through a new
// InStream (length and bytes as Base64). Steps: a CopyStream with the whole Blob and with 3 bytes; WriteText('X') before the copy;
// CalcFields or Clear of the Blob between CreateInStream and CreateOutStream; a write through an earlier OutStream before the copy (to the
// new or the same OutStream); WriteTo of a JsonArray, JsonValue, JsonToken, JsonObject and XmlDocument before the copy; WriteText through
// a default, MS-DOS, UTF-8, UTF-16 and Windows OutStream with ASCII and non-ASCII text; the copied-from InStream after the copy: EOS, the
// text it reads, its Position, and a copy of it into another Temp Blob.
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three); see the Expect lines for each holder. In short:
//   - Every holder doubles the Blob on a full copy except the stored row read with Get and no CalcFields: its Blob holds no bytes
//     in memory (length 0), the copy writes nothing, and a byte count of 3 raises "An invalid length 3 was specified in stream function.
//     0 was expected.". A WriteText('X') there leaves the Blob at the one byte X.
//   - The InStream that was copied from stands at the end afterwards: EOS Yes, ReadText empty, Position one past the Blob it saw, 13 after
//     a full copy of the 6 bytes (the copy and 6 more), 7 after a count of 3.
//   - After a WriteTo of a JsonArray, JsonValue, JsonToken, JsonObject or XmlDocument, and after a WriteText through a default, MS-DOS, UTF-8,
//     UTF-16 or Windows OutStream, the copy appends the Blob as that write left it (it overwrote the first bytes, it did not truncate).

using System.Utilities;
using System.Text;

codeunit 74952 "LT IH Self Copy Holders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure KindName(Kind: Integer): Text
    begin
        case Kind of
            1:
                exit('temp blob');
            2:
                exit('temp row');
            3:
                exit('db row written');
            4:
                exit('db row Get+CalcFields');
            5:
                exit('db row Get');
            6:
                exit('db row Modify');
        end;
    end;

    local procedure EncOf(Enc: Integer): TextEncoding
    begin
        case Enc of
            1:
                exit(TextEncoding::MSDos);
            2:
                exit(TextEncoding::UTF8);
            3:
                exit(TextEncoding::UTF16);
            4:
                exit(TextEncoding::Windows);
        end;
    end;

    local procedure Seed(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    var
        Stored: Record "ALT Blob";
        OutStr: OutStream;
    begin
        Stored.SetFilter(Code, 'HOLD*');
        Stored.DeleteAll();
        case Kind of
            1:
                begin
                    TempBlob.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                end;
            2:
                begin
                    TempRow.Code := 'HOLD2';
                    TempRow.Insert();
                    TempRow.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                end;
            3:
                begin
                    DbRow.Code := 'HOLD3';
                    DbRow.Insert();
                    DbRow.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                end;
            4, 5:
                begin
                    Stored.Code := 'HOLD' + Format(Kind);
                    Stored.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                    Stored.Insert();
                    DbRow.Get(Stored.Code);
                    if Kind = 4 then
                        DbRow.CalcFields(Data);
                end;
            6:
                begin
                    DbRow.Code := 'HOLD6';
                    DbRow.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                    DbRow.Insert();
                    DbRow.Data.CreateOutStream(OutStr);
                    OutStr.WriteText('abcdef');
                    DbRow.Modify();
                end;
        end;
    end;

    local procedure CreateIn(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var InStr: InStream)
    begin
        case Kind of
            1:
                TempBlob.CreateInStream(InStr);
            2:
                TempRow.Data.CreateInStream(InStr);
            else
                DbRow.Data.CreateInStream(InStr);
        end;
    end;

    local procedure CreateOut(Kind: Integer; Enc: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"; var OutStr: OutStream)
    begin
        if Enc = 0 then
            case Kind of
                1:
                    TempBlob.CreateOutStream(OutStr);
                2:
                    TempRow.Data.CreateOutStream(OutStr);
                else
                    DbRow.Data.CreateOutStream(OutStr);
            end
        else
            case Kind of
                1:
                    TempBlob.CreateOutStream(OutStr, EncOf(Enc));
                2:
                    TempRow.Data.CreateOutStream(OutStr, EncOf(Enc));
                else
                    DbRow.Data.CreateOutStream(OutStr, EncOf(Enc));
            end;
    end;

    local procedure Len(Kind: Integer; var TempBlob: Codeunit "Temp Blob"; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob"): Integer
    begin
        case Kind of
            1:
                exit(TempBlob.Length());
            2:
                exit(TempRow.Data.Length());
            else
                exit(DbRow.Data.Length());
        end;
    end;

    local procedure ClearBlob(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    begin
        if Kind = 2 then
            Clear(TempRow.Data)
        else
            Clear(DbRow.Data);
    end;

    local procedure CalcBlob(Kind: Integer; var TempRow: Record "ALT Blob" temporary; var DbRow: Record "ALT Blob")
    begin
        if Kind = 2 then
            TempRow.CalcFields(Data)
        else
            DbRow.CalcFields(Data);
    end;

    // Shapes: 1 CreateInStream, CreateOutStream, CopyStream. 2 the same with a byte count of 3. 3 WriteText('X') before the copy.
    // 4 CalcFields between CreateInStream and CreateOutStream. 5 Clear of the Blob between them. 6 Clear, then WriteText('XYZ') before the
    // copy. 7 a write ('P') through an earlier OutStream, then a new OutStream is the target. 8 the same earlier OutStream is the target.
    // 9, 10, 11, 19, 20 WriteTo of a JsonArray [1], a JsonValue 7, a JsonToken (the value 1 of an object), a JsonObject {"a":1} and an XmlDocument
    // <a/>, then the copy. 12 WriteText(Text) through an OutStream with the encoding Enc (0 = no encoding argument, 1 MS-DOS, 2 UTF-8,
    // 3 UTF-16, 4 Windows), then the copy. 13 to 18 read the copied-from InStream after the copy: 13 full copy; 14 two characters read
    // first; 15 byte count 3; 16 two characters read first, byte count 3; 17 WriteText('X') before the full copy; 18 full copy, then a
    // copy of the same InStream into another Temp Blob.
    local procedure Run(var Observer: Codeunit "Probe Observer"; Kind: Integer; Shape: Integer; Enc: Integer; W: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        TempRow: Record "ALT Blob" temporary;
        DbRow: Record "ALT Blob";
        Base64: Codeunit "Base64 Convert";
        Other: Codeunit "Temp Blob";
        InStr: InStream;
        Check: InStream;
        OutStr: OutStream;
        Out1: OutStream;
        OtherOut: OutStream;
        Name: Text;
        Part: Text;
        Rest: Text;
        JsonArr: JsonArray;
        JsonVal: JsonValue;
        JsonTok: JsonToken;
        JsonObj: JsonObject;
        Xml: XmlDocument;
    begin
        Name := KindName(Kind);
        Seed(Kind, TempBlob, TempRow, DbRow);
        CreateIn(Kind, TempBlob, TempRow, DbRow, InStr);
        if Shape in [14, 16] then
            InStr.ReadText(Part, 2);
        if Shape = 4 then
            CalcBlob(Kind, TempRow, DbRow);
        if Shape in [5, 6] then
            ClearBlob(Kind, TempRow, DbRow);
        CreateOut(Kind, Enc, TempBlob, TempRow, DbRow, OutStr);
        case Shape of
            1, 4, 5, 13, 14, 18:
                CopyStream(OutStr, InStr);
            2, 15, 16:
                CopyStream(OutStr, InStr, 3);
            21:
                begin
                    asserterror CopyStream(OutStr, InStr, 3);
                    Observer.Observe(Name + ' copy error', GetLastErrorText());
                end;
            3, 17:
                begin
                    OutStr.WriteText('X');
                    CopyStream(OutStr, InStr);
                end;
            6:
                begin
                    OutStr.WriteText('XYZ');
                    CopyStream(OutStr, InStr);
                end;
            7:
                begin
                    OutStr.WriteText('P');
                    CreateOut(Kind, Enc, TempBlob, TempRow, DbRow, Out1);
                    CopyStream(Out1, InStr);
                end;
            8:
                begin
                    OutStr.WriteText('P');
                    CopyStream(OutStr, InStr);
                end;
            9:
                begin
                    JsonArr.Add(1);
                    JsonArr.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            10:
                begin
                    JsonVal.SetValue(7);
                    JsonVal.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            11:
                begin
                    JsonObj.Add('a', 1);
                    JsonObj.Get('a', JsonTok);
                    JsonTok.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            19:
                begin
                    JsonObj.Add('a', 1);
                    JsonObj.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            20:
                begin
                    XmlDocument.ReadFrom('<a/>', Xml);
                    Xml.WriteTo(OutStr);
                    CopyStream(OutStr, InStr);
                end;
            12:
                begin
                    OutStr.WriteText(W);
                    CopyStream(OutStr, InStr);
                end;
        end;
        if Shape = 18 then begin
            Other.CreateOutStream(OtherOut);
            CopyStream(OtherOut, InStr);
            Observer.Observe(Name + ' other length', Format(Other.Length()));
        end;
        if Shape >= 13 then begin
            Observer.Observe(Name + ' in eos', Format(InStr.EOS()));
            Observer.Observe(Name + ' in position', Format(InStr.Position()));
            InStr.ReadText(Rest);
            Observer.Observe(Name + ' in text', Rest);
        end;
        if Shape = 21 then
            exit;
        Observer.Observe(Name + ' length', Format(Len(Kind, TempBlob, TempRow, DbRow)));
        CreateIn(Kind, TempBlob, TempRow, DbRow, Check);
        Observer.Observe(Name + ' bytes', Base64.ToBase64(Check));
    end;


    [Test]
    procedure StoredRows_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 1, 0, '');
        Run(Observer, 5, 1, 0, '');
        Run(Observer, 6, 1, 0, '');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get length', '0');
        Observer.Expect('db row Get bytes', '');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRows_CopyCount3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 2, 0, '');
        Run(Observer, 6, 2, 0, '');
        Observer.Expect('db row Get+CalcFields length', '6');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjYWJj');
        Observer.Expect('db row Modify length', '6');
        Observer.Expect('db row Modify bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRowGet_CopyCount3_Error()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 21, 0, '');
        Observer.Expect('db row Get copy error', 'An invalid length 3 was specified in stream function. 0 was expected.');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '1');
        Observer.Expect('db row Get in text', '');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRows_WriteText_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 3, 0, '');
        Run(Observer, 5, 3, 0, '');
        Run(Observer, 6, 3, 0, '');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'WA==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure CalcFieldsBetween_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 4, 0, '');
        Run(Observer, 3, 4, 0, '');
        Run(Observer, 4, 4, 0, '');
        Run(Observer, 5, 4, 0, '');
        Run(Observer, 6, 4, 0, '');
        Observer.Expect('temp row length', '6');
        Observer.Expect('temp row bytes', 'YWJjZGVm');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get length', '12');
        Observer.Expect('db row Get bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure ClearBetween_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 5, 0, '');
        Run(Observer, 3, 5, 0, '');
        Run(Observer, 4, 5, 0, '');
        Run(Observer, 5, 5, 0, '');
        Run(Observer, 6, 5, 0, '');
        Observer.Expect('temp row length', '0');
        Observer.Expect('temp row bytes', '');
        Observer.Expect('db row written length', '0');
        Observer.Expect('db row written bytes', '');
        Observer.Expect('db row Get+CalcFields length', '0');
        Observer.Expect('db row Get+CalcFields bytes', '');
        Observer.Expect('db row Get length', '0');
        Observer.Expect('db row Get bytes', '');
        Observer.Expect('db row Modify length', '0');
        Observer.Expect('db row Modify bytes', '');
        Observer.Verify();
    end;

    [Test]
    procedure ClearBetween_WriteText_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 6, 0, '');
        Run(Observer, 3, 6, 0, '');
        Run(Observer, 4, 6, 0, '');
        Run(Observer, 5, 6, 0, '');
        Run(Observer, 6, 6, 0, '');
        Observer.Expect('temp row length', '3');
        Observer.Expect('temp row bytes', 'WFla');
        Observer.Expect('db row written length', '3');
        Observer.Expect('db row written bytes', 'WFla');
        Observer.Expect('db row Get+CalcFields length', '3');
        Observer.Expect('db row Get+CalcFields bytes', 'WFla');
        Observer.Expect('db row Get length', '3');
        Observer.Expect('db row Get bytes', 'WFla');
        Observer.Expect('db row Modify length', '3');
        Observer.Expect('db row Modify bytes', 'WFla');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierOutWrite_NewOut_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 7, 0, '');
        Run(Observer, 2, 7, 0, '');
        Run(Observer, 3, 7, 0, '');
        Run(Observer, 4, 7, 0, '');
        Run(Observer, 5, 7, 0, '');
        Run(Observer, 6, 7, 0, '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'UGJjZGVmUGJjZGVm');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'UGJjZGVmUGJjZGVm');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'UGJjZGVmUGJjZGVm');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'UGJjZGVmUGJjZGVm');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', 'UFA=');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'UGJjZGVmUGJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierOutWrite_SameOut_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 8, 0, '');
        Run(Observer, 2, 8, 0, '');
        Run(Observer, 3, 8, 0, '');
        Run(Observer, 4, 8, 0, '');
        Run(Observer, 5, 8, 0, '');
        Run(Observer, 6, 8, 0, '');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'UGJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'UGJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'UGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'UGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'UA==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'UGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArrayWriteTo_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 9, 0, '');
        Run(Observer, 2, 9, 0, '');
        Run(Observer, 3, 9, 0, '');
        Run(Observer, 4, 9, 0, '');
        Run(Observer, 5, 9, 0, '');
        Run(Observer, 6, 9, 0, '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'WzFdZGVmWzFdZGVm');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'WzFdZGVmWzFdZGVm');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'WzFdZGVmWzFdZGVm');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'WzFdZGVmWzFdZGVm');
        Observer.Expect('db row Get length', '6');
        Observer.Expect('db row Get bytes', 'WzFdWzFd');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'WzFdZGVmWzFdZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValueWriteTo_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 0, '');
        Run(Observer, 2, 10, 0, '');
        Run(Observer, 3, 10, 0, '');
        Run(Observer, 4, 10, 0, '');
        Run(Observer, 5, 10, 0, '');
        Run(Observer, 6, 10, 0, '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'N2JjZGVmN2JjZGVm');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'N2JjZGVmN2JjZGVm');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'N2JjZGVmN2JjZGVm');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'N2JjZGVmN2JjZGVm');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', 'Nzc=');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'N2JjZGVmN2JjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure JsonTokenWriteTo_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 11, 0, '');
        Run(Observer, 2, 11, 0, '');
        Run(Observer, 3, 11, 0, '');
        Run(Observer, 4, 11, 0, '');
        Run(Observer, 5, 11, 0, '');
        Run(Observer, 6, 11, 0, '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'MWJjZGVmMWJjZGVm');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'MWJjZGVmMWJjZGVm');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'MWJjZGVmMWJjZGVm');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'MWJjZGVmMWJjZGVm');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', 'MTE=');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'MWJjZGVmMWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRows_JsonObjectWriteTo_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 19, 0, '');
        Run(Observer, 5, 19, 0, '');
        Run(Observer, 6, 19, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '15');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '14');
        Observer.Expect('db row Get+CalcFields bytes', 'eyJhIjoxfXsiYSI6MX0=');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '15');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '14');
        Observer.Expect('db row Get bytes', 'eyJhIjoxfXsiYSI6MX0=');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '15');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '14');
        Observer.Expect('db row Modify bytes', 'eyJhIjoxfXsiYSI6MX0=');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRows_XmlWriteTo_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 20, 0, '');
        Run(Observer, 5, 20, 0, '');
        Run(Observer, 6, 20, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '97');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '96');
        Observer.Expect('db row Get+CalcFields bytes', '77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '97');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '96');
        Observer.Expect('db row Get bytes', '77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '97');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '96');
        Observer.Expect('db row Modify bytes', '77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxhIC8+');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Default_Accent_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 0, 'é');
        Run(Observer, 2, 12, 0, 'é');
        Run(Observer, 3, 12, 0, 'é');
        Run(Observer, 4, 12, 0, 'é');
        Run(Observer, 5, 12, 0, 'é');
        Run(Observer, 6, 12, 0, 'é');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'gg==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_MsDos_Ascii_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 1, 'X');
        Run(Observer, 2, 12, 1, 'X');
        Run(Observer, 3, 12, 1, 'X');
        Run(Observer, 4, 12, 1, 'X');
        Run(Observer, 5, 12, 1, 'X');
        Run(Observer, 6, 12, 1, 'X');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'WA==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_MsDos_Accent_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 1, 'é');
        Run(Observer, 2, 12, 1, 'é');
        Run(Observer, 3, 12, 1, 'é');
        Run(Observer, 4, 12, 1, 'é');
        Run(Observer, 5, 12, 1, 'é');
        Run(Observer, 6, 12, 1, 'é');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'gg==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'gmJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Utf8_Ascii_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 2, 'X');
        Run(Observer, 2, 12, 2, 'X');
        Run(Observer, 3, 12, 2, 'X');
        Run(Observer, 4, 12, 2, 'X');
        Run(Observer, 5, 12, 2, 'X');
        Run(Observer, 6, 12, 2, 'X');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'WA==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Utf8_Accent_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 2, 'é');
        Run(Observer, 2, 12, 2, 'é');
        Run(Observer, 3, 12, 2, 'é');
        Run(Observer, 4, 12, 2, 'é');
        Run(Observer, 5, 12, 2, 'é');
        Run(Observer, 6, 12, 2, 'é');
        Observer.Expect('temp blob length', '10');
        Observer.Expect('temp blob bytes', 'w6ljZGVmY2RlZg==');
        Observer.Expect('temp row length', '10');
        Observer.Expect('temp row bytes', 'w6ljZGVmY2RlZg==');
        Observer.Expect('db row written length', '10');
        Observer.Expect('db row written bytes', 'w6ljZGVmY2RlZg==');
        Observer.Expect('db row Get+CalcFields length', '10');
        Observer.Expect('db row Get+CalcFields bytes', 'w6ljZGVmY2RlZg==');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', 'w6k=');
        Observer.Expect('db row Modify length', '10');
        Observer.Expect('db row Modify bytes', 'w6ljZGVmY2RlZg==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Utf16_Ascii_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 3, 'X');
        Run(Observer, 2, 12, 3, 'X');
        Run(Observer, 3, 12, 3, 'X');
        Run(Observer, 4, 12, 3, 'X');
        Run(Observer, 5, 12, 3, 'X');
        Run(Observer, 6, 12, 3, 'X');
        Observer.Expect('temp blob length', '10');
        Observer.Expect('temp blob bytes', 'WABjZGVmY2RlZg==');
        Observer.Expect('temp row length', '10');
        Observer.Expect('temp row bytes', 'WABjZGVmY2RlZg==');
        Observer.Expect('db row written length', '10');
        Observer.Expect('db row written bytes', 'WABjZGVmY2RlZg==');
        Observer.Expect('db row Get+CalcFields length', '10');
        Observer.Expect('db row Get+CalcFields bytes', 'WABjZGVmY2RlZg==');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', 'WAA=');
        Observer.Expect('db row Modify length', '10');
        Observer.Expect('db row Modify bytes', 'WABjZGVmY2RlZg==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Utf16_Accent_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 3, 'é');
        Run(Observer, 2, 12, 3, 'é');
        Run(Observer, 3, 12, 3, 'é');
        Run(Observer, 4, 12, 3, 'é');
        Run(Observer, 5, 12, 3, 'é');
        Run(Observer, 6, 12, 3, 'é');
        Observer.Expect('temp blob length', '10');
        Observer.Expect('temp blob bytes', '6QBjZGVmY2RlZg==');
        Observer.Expect('temp row length', '10');
        Observer.Expect('temp row bytes', '6QBjZGVmY2RlZg==');
        Observer.Expect('db row written length', '10');
        Observer.Expect('db row written bytes', '6QBjZGVmY2RlZg==');
        Observer.Expect('db row Get+CalcFields length', '10');
        Observer.Expect('db row Get+CalcFields bytes', '6QBjZGVmY2RlZg==');
        Observer.Expect('db row Get length', '2');
        Observer.Expect('db row Get bytes', '6QA=');
        Observer.Expect('db row Modify length', '10');
        Observer.Expect('db row Modify bytes', '6QBjZGVmY2RlZg==');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Windows_Ascii_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 4, 'X');
        Run(Observer, 2, 12, 4, 'X');
        Run(Observer, 3, 12, 4, 'X');
        Run(Observer, 4, 12, 4, 'X');
        Run(Observer, 5, 12, 4, 'X');
        Run(Observer, 6, 12, 4, 'X');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'WA==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure WriteText_Windows_Accent_Copy()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 12, 4, 'é');
        Run(Observer, 2, 12, 4, 'é');
        Run(Observer, 3, 12, 4, 'é');
        Run(Observer, 4, 12, 4, 'é');
        Run(Observer, 5, 12, 4, 'é');
        Run(Observer, 6, 12, 4, 'é');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', '6WJjZGVmYmNkZWY=');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', '6WJjZGVmYmNkZWY=');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', '6WJjZGVmYmNkZWY=');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', '6WJjZGVmYmNkZWY=');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', '6Q==');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', '6WJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_FullCopy_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 13, 0, '');
        Run(Observer, 2, 13, 0, '');
        Run(Observer, 3, 13, 0, '');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '13');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '13');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '13');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_FullCopy_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 13, 0, '');
        Run(Observer, 5, 13, 0, '');
        Run(Observer, 6, 13, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '13');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '1');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '0');
        Observer.Expect('db row Get bytes', '');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '13');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_ReadTwo_FullCopy_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 14, 0, '');
        Run(Observer, 2, 14, 0, '');
        Run(Observer, 3, 14, 0, '');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '13');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '13');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '13');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_ReadTwo_FullCopy_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 14, 0, '');
        Run(Observer, 5, 14, 0, '');
        Run(Observer, 6, 14, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '13');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '1');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '0');
        Observer.Expect('db row Get bytes', '');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '13');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_CopyCount3_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 15, 0, '');
        Run(Observer, 2, 15, 0, '');
        Run(Observer, 3, 15, 0, '');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '7');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '6');
        Observer.Expect('temp blob bytes', 'YWJjYWJj');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '7');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '6');
        Observer.Expect('temp row bytes', 'YWJjYWJj');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '7');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '6');
        Observer.Expect('db row written bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_CopyCount3_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 15, 0, '');
        Run(Observer, 6, 15, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '7');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '6');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjYWJj');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '7');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '6');
        Observer.Expect('db row Modify bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_ReadTwo_CopyCount3_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 16, 0, '');
        Run(Observer, 2, 16, 0, '');
        Run(Observer, 3, 16, 0, '');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '7');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '6');
        Observer.Expect('temp blob bytes', 'YWJjYWJj');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '7');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '6');
        Observer.Expect('temp row bytes', 'YWJjYWJj');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '7');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '6');
        Observer.Expect('db row written bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_ReadTwo_CopyCount3_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 16, 0, '');
        Run(Observer, 6, 16, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '7');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '6');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjYWJj');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '7');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '6');
        Observer.Expect('db row Modify bytes', 'YWJjYWJj');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_WriteText_FullCopy_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 17, 0, '');
        Run(Observer, 2, 17, 0, '');
        Run(Observer, 3, 17, 0, '');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '12');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '11');
        Observer.Expect('temp blob bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '12');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '11');
        Observer.Expect('temp row bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '12');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '11');
        Observer.Expect('db row written bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_WriteText_FullCopy_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 17, 0, '');
        Run(Observer, 5, 17, 0, '');
        Run(Observer, 6, 17, 0, '');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '12');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '11');
        Observer.Expect('db row Get+CalcFields bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '2');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '1');
        Observer.Expect('db row Get bytes', 'WA==');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '12');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '11');
        Observer.Expect('db row Modify bytes', 'WGJjZGVmYmNkZWY=');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_FullCopy_ThenCopyElsewhere_TempHolders()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 18, 0, '');
        Run(Observer, 2, 18, 0, '');
        Run(Observer, 3, 18, 0, '');
        Observer.Expect('temp blob other length', '0');
        Observer.Expect('temp blob in eos', 'Yes');
        Observer.Expect('temp blob in position', '13');
        Observer.Expect('temp blob in text', '');
        Observer.Expect('temp blob length', '12');
        Observer.Expect('temp blob bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('temp row other length', '0');
        Observer.Expect('temp row in eos', 'Yes');
        Observer.Expect('temp row in position', '13');
        Observer.Expect('temp row in text', '');
        Observer.Expect('temp row length', '12');
        Observer.Expect('temp row bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row written other length', '0');
        Observer.Expect('db row written in eos', 'Yes');
        Observer.Expect('db row written in position', '13');
        Observer.Expect('db row written in text', '');
        Observer.Expect('db row written length', '12');
        Observer.Expect('db row written bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;

    [Test]
    procedure InStreamAfter_FullCopy_ThenCopyElsewhere_DbRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 18, 0, '');
        Run(Observer, 5, 18, 0, '');
        Run(Observer, 6, 18, 0, '');
        Observer.Expect('db row Get+CalcFields other length', '0');
        Observer.Expect('db row Get+CalcFields in eos', 'Yes');
        Observer.Expect('db row Get+CalcFields in position', '13');
        Observer.Expect('db row Get+CalcFields in text', '');
        Observer.Expect('db row Get+CalcFields length', '12');
        Observer.Expect('db row Get+CalcFields bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Expect('db row Get other length', '0');
        Observer.Expect('db row Get in eos', 'Yes');
        Observer.Expect('db row Get in position', '1');
        Observer.Expect('db row Get in text', '');
        Observer.Expect('db row Get length', '0');
        Observer.Expect('db row Get bytes', '');
        Observer.Expect('db row Modify other length', '0');
        Observer.Expect('db row Modify in eos', 'Yes');
        Observer.Expect('db row Modify in position', '13');
        Observer.Expect('db row Modify in text', '');
        Observer.Expect('db row Modify length', '12');
        Observer.Expect('db row Modify bytes', 'YWJjZGVmYWJjZGVm');
        Observer.Verify();
    end;
}
