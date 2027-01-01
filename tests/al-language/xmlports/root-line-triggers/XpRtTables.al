// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; tables 50300-50302, codeunits 50366 and 50367
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// BC versions: 27, 28, 29

table 50300 "XP RT Head"
{
    // local object: the heads of the root table element.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Version; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 50301 "XP RT Line"
{
    // local object: the lines of the linked table element.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Qty; Integer) { }
        field(4; "Head Version"; Code[10]) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
        key(ByQty; Qty) { }
    }
}

table 50302 "XP RT Mark"
{
    // local object: a row of the caller, inserted before an export.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Integer) { }
    }

    keys
    {
        key(PK; Entry) { Clustered = true; }
    }
}

codeunit 50366 "XP RT Seed"
{
    // local object: seeds heads H01 .. H40 and the lines of H01 .. H05.
    procedure Seed()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        for I := 1 to 40 do begin
            Head."No." := HeadNo(I);
            Head.Name := 'Z' + Format(100 - I);
            Head.Version := 'V1';
            Head.Insert();
        end;
        AddLine('H01', 10, 5, 'V1');
        AddLine('H01', 20, 7, 'V1');
        AddLine('H03', 10, 9, 'V1');
        AddLine('H04', 10, 3, 'V1');
        AddLine('H04', 20, 8, 'V1');
        AddLine('H04', 30, 1, 'V1');
        AddLine('H05', 10, 6, 'V1');
        AddLine('H05', 15, 2, 'V2');
    end;

    procedure HeadNo(I: Integer): Code[10]
    begin
        exit('H' + Format(I, 0, '<Integer,2><Filler Character,0>'));
    end;

    local procedure AddLine(HeadNo: Code[10]; LineNo: Integer; Qty: Integer; HeadVersion: Code[10])
    var
        Line: Record "XP RT Line";
    begin
        Line."Head No." := HeadNo;
        Line."Line No." := LineNo;
        Line.Qty := Qty;
        Line."Head Version" := HeadVersion;
        Line.Insert();
    end;
}

codeunit 50367 "XP RT Export"
{
    // local object: Xmlport.Export as the partner app calls it, the stream read back in its encoding.
    procedure ExportHead(PortId: Integer; var Head: Record "XP RT Head"; Utf16: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(PortId, OutS, Head);
        exit(Result(TempBlob, Ok, Utf16));
    end;

    procedure ExportLine(PortId: Integer; var Line: Record "XP RT Line"; Utf16: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(PortId, OutS, Line);
        exit(Result(TempBlob, Ok, Utf16));
    end;

    procedure ExportInstance(PortId: Integer; var Head: Record "XP RT Head"; SetView: Boolean; Utf16: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT U16 Base";
        Port8: XmlPort "XP RT Utf8 Base";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if Utf16 then begin
            Port.SetDestination(OutS);
            if SetView then
                Port.SetTableView(Head);
            Ok := Port.Export();
        end else begin
            Port8.SetDestination(OutS);
            if SetView then
                Port8.SetTableView(Head);
            Ok := Port8.Export();
        end;
        exit(Result(TempBlob, Ok, Utf16));
    end;

    local procedure Result(var TempBlob: Codeunit "Temp Blob"; Ok: Boolean; Utf16: Boolean): Text
    var
        InS: InStream;
        Part: Text;
        Joined: Text;
    begin
        if not Ok then
            exit('ERROR: ' + GetLastErrorText());
        if Utf16 then
            TempBlob.CreateInStream(InS, TextEncoding::UTF16)
        else
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        exit(Joined);
    end;
}
