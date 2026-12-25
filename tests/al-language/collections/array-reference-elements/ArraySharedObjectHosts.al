// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none
// BC versions: 27.5+
// local object: a table, a page and a report with a global array of each type are the subject of the ClearAll cells of ArraySharedObject*.al
//   (al-runner issue 10653); no shared fixture has one.
table 83080 "COL ASO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;

    procedure FillTB()
    begin
        GTB[1].Append('a');
    end;

    procedure ReplaceTB(X: TextBuilder)
    begin
        GTB[2] := X;
    end;

    procedure ReadTB(At: Integer): Text
    begin
        exit(GTB[At].ToText());
    end;

    procedure FillNT()
    begin
        GNT[1].Message := 'a';
    end;

    procedure ReplaceNT(X: Notification)
    begin
        GNT[2] := X;
    end;

    procedure ReadNT(At: Integer): Text
    begin
        exit(GNT[At].Message);
    end;

    procedure FillEI()
    begin
        GEI[1].Message := 'a';
    end;

    procedure ReplaceEI(X: ErrorInfo)
    begin
        GEI[2] := X;
    end;

    procedure ReadEI(At: Integer): Text
    begin
        exit(GEI[At].Message);
    end;

    procedure FillXD()
    begin
        GXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceXD(X: XmlDocument)
    begin
        GXD[2] := X;
    end;

    procedure ReadXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in GXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillNM()
    begin
        GNM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceNM(X: XmlNamespaceManager)
    begin
        GNM[2] := X;
    end;

    procedure ReadNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if GNM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

page 83081 "COL ASO Page"
{
    PageType = Card;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;

    procedure FillTB()
    begin
        GTB[1].Append('a');
    end;

    procedure ReplaceTB(X: TextBuilder)
    begin
        GTB[2] := X;
    end;

    procedure ReadTB(At: Integer): Text
    begin
        exit(GTB[At].ToText());
    end;

    procedure FillNT()
    begin
        GNT[1].Message := 'a';
    end;

    procedure ReplaceNT(X: Notification)
    begin
        GNT[2] := X;
    end;

    procedure ReadNT(At: Integer): Text
    begin
        exit(GNT[At].Message);
    end;

    procedure FillEI()
    begin
        GEI[1].Message := 'a';
    end;

    procedure ReplaceEI(X: ErrorInfo)
    begin
        GEI[2] := X;
    end;

    procedure ReadEI(At: Integer): Text
    begin
        exit(GEI[At].Message);
    end;

    procedure FillXD()
    begin
        GXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceXD(X: XmlDocument)
    begin
        GXD[2] := X;
    end;

    procedure ReadXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in GXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillNM()
    begin
        GNM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceNM(X: XmlNamespaceManager)
    begin
        GNM[2] := X;
    end;

    procedure ReadNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if GNM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

report 83082 "COL ASO Report"
{
    ProcessingOnly = true;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;

    procedure FillTB()
    begin
        GTB[1].Append('a');
    end;

    procedure ReplaceTB(X: TextBuilder)
    begin
        GTB[2] := X;
    end;

    procedure ReadTB(At: Integer): Text
    begin
        exit(GTB[At].ToText());
    end;

    procedure FillNT()
    begin
        GNT[1].Message := 'a';
    end;

    procedure ReplaceNT(X: Notification)
    begin
        GNT[2] := X;
    end;

    procedure ReadNT(At: Integer): Text
    begin
        exit(GNT[At].Message);
    end;

    procedure FillEI()
    begin
        GEI[1].Message := 'a';
    end;

    procedure ReplaceEI(X: ErrorInfo)
    begin
        GEI[2] := X;
    end;

    procedure ReadEI(At: Integer): Text
    begin
        exit(GEI[At].Message);
    end;

    procedure FillXD()
    begin
        GXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceXD(X: XmlDocument)
    begin
        GXD[2] := X;
    end;

    procedure ReadXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in GXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillNM()
    begin
        GNM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceNM(X: XmlNamespaceManager)
    begin
        GNM[2] := X;
    end;

    procedure ReadNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if GNM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}
