// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup
// BC versions: 27.5+
// local object: codeunits, a table, a page and a report that hold a codeunit with global arrays are the subject; no shared fixture has them.
// Probe: written against al-runner issue 10653. The elements of an array of TextBuilder, Notification, ErrorInfo, XmlDocument or XmlNamespaceManager
//   share one object. This file measures what a reset does to such arrays when the object that is reset does not declare them but holds them: in a
//   codeunit one, two or three levels down, through an interface, an array of codeunits, a record, a page or a report. The reset is ClearAll in each
//   kind of object, Clear and Reset of a record, and a page that validates a field. A read value lists the five types in this order, elements 1 and
//   2 of each, and then an Integer global of the same object. Element 2 is replaced before the reset, as `before` shows.
interface "COL ASO Every"
{
    procedure Fill();
    procedure Read(): Text;
}

codeunit 83094 "COL ASO Arrays" implements "COL ASO Every"
{
    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;
}

codeunit 83095 "COL ASO Mid" implements "COL ASO Every"
{
    var
        Held: Codeunit "COL ASO Arrays";

    procedure Fill()
    begin
        Held.Fill();
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;
}

codeunit 83096 "COL ASO Top" implements "COL ASO Every"
{
    var
        Held: Codeunit "COL ASO Mid";

    procedure Fill()
    begin
        Held.Fill();
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;
}

codeunit 83097 "COL ASO Mid Interface" implements "COL ASO Every"
{
    var
        Held: Interface "COL ASO Every";

    procedure Fill()
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        Held := NewArrays;
        Held.Fill();
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;
}

codeunit 83098 "COL ASO Mid Items" implements "COL ASO Every"
{
    var
        Held: array[2] of Codeunit "COL ASO Arrays";

    procedure Fill()
    begin
        Held[2].Fill();
    end;

    procedure Read(): Text
    begin
        exit(Held[2].Read());
    end;
}

codeunit 83146 "COL ASO Mid Held Row" implements "COL ASO Every"
{
    var
        Row: Record "COL ASO Row With Codeunit";

    procedure Fill()
    begin
        Row.Fill();
    end;

    procedure Read(): Text
    begin
        exit(Row.Read());
    end;
}

table 83083 "COL ASO Row With Codeunit"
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
        Held: Codeunit "COL ASO Arrays";

    procedure Fill()
    begin
        Held.Fill();
    end;

    procedure Read(): Text
    begin
        exit(Held.Read());
    end;
}

codeunit 83099 "COL ASO Mid Record" implements "COL ASO Every"
{
    var
        Row: Record "COL ASO Paged";

    procedure Fill()
    begin
        Row.FillEvery();
        Row.SetCounter(7);
    end;

    procedure Read(): Text
    begin
        exit(Row.ReadEvery() + ',' + Format(Row.GetCounter()));
    end;
}

codeunit 83155 "COL ASO Loop" implements "COL ASO Every"
{
    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;
        Peer: Codeunit "COL ASO Loop";

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;

    procedure SetPeer(P: Codeunit "COL ASO Loop")
    begin
        Peer := P;
    end;

    procedure HoldSelf()
    begin
        Peer := this;
    end;

    procedure ReadPeer(): Text
    begin
        exit(Peer.Read());
    end;

    procedure DoClearAllLoop()
    begin
        ClearAll();
    end;

    procedure MakeCycle()
    var
        Other: Codeunit "COL ASO Loop";
    begin
        Other.Fill();
        Other.SetPeer(this);
        Peer := Other;
    end;
}

codeunit 83156 "COL ASO Loop Single" implements "COL ASO Every"
{
    SingleInstance = true;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;
        Peer: Codeunit "COL ASO Loop Single";

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;

    procedure SetPeer(P: Codeunit "COL ASO Loop Single")
    begin
        Peer := P;
    end;

    procedure HoldSelf()
    begin
        Peer := this;
    end;

    procedure ReadPeer(): Text
    begin
        exit(Peer.Read());
    end;

    procedure DoClearAllLoop()
    begin
        ClearAll();
    end;
}

codeunit 83142 "COL ASO Single" implements "COL ASO Every"
{
    SingleInstance = true;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;
}

codeunit 83143 "COL ASO Single Owner"
{
    var
        Held: Codeunit "COL ASO Single";

    procedure FillClearAllRead(): Text
    begin
        Held.Fill();
        ClearAll();
        exit(Held.Read());
    end;
}

page 83083 "COL ASO Arrays Page"
{
    PageType = Card;
    ApplicationArea = All;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;
}

report 83083 "COL ASO Arrays Report"
{
    ProcessingOnly = true;

    var
        GTB: array[3] of TextBuilder;
        GNT: array[3] of Notification;
        GEI: array[3] of ErrorInfo;
        GXD: array[3] of XmlDocument;
        GNM: array[3] of XmlNamespaceManager;
        Counter: Integer;

    procedure Fill()
    begin
        FillEvery();
        Counter := 7;
    end;

    procedure Read(): Text
    begin
        exit(ReadEvery() + ',' + Format(Counter));
    end;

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

    procedure FillEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillTB();
        XTB.Append('x');
        ReplaceTB(XTB);
        FillNT();
        XNT.Message := 'x';
        ReplaceNT(XNT);
        FillEI();
        XEI.Message := 'x';
        ReplaceEI(XEI);
        FillXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceXD(XXD);
        FillNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceNM(XNM);
    end;

    procedure ReadEvery(): Text
    begin
        exit('<' + ReadTB(1) + '/' + ReadTB(2) + '>' + ',' +
            '<' + ReadNT(1) + '/' + ReadNT(2) + '>' + ',' +
            '<' + ReadEI(1) + '/' + ReadEI(2) + '>' + ',' +
            '<' + ReadXD(1) + '/' + ReadXD(2) + '>' + ',' +
            '<' + ReadNM(1) + '/' + ReadNM(2) + '>');
    end;
}

codeunit 83144 "COL ASO Held By Codeunit"
{
    var
        Direct: Codeunit "COL ASO Arrays";
        Mid: Codeunit "COL ASO Mid";
        Top: Codeunit "COL ASO Top";
        Items: array[2] of Codeunit "COL ASO Arrays";
        ByInterface: Interface "COL ASO Every";
        MidInterface: Codeunit "COL ASO Mid Interface";
        MidItems: Codeunit "COL ASO Mid Items";
        Row: Record "COL ASO Paged";
        Interfaces: array[2] of Interface "COL ASO Every";
        Rows: array[2] of Record "COL ASO Paged";
        HeldRow: Codeunit "COL ASO Mid Held Row";
        MidRow: Codeunit "COL ASO Mid Record";
        TempRow: Record "COL ASO Paged" temporary;
        Card: Page "COL ASO Arrays Page";
        Rep: Report "COL ASO Arrays Report";

    procedure FillHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Codeunit':
                Direct.Fill();
            'CodeunitTwoDown':
                Mid.Fill();
            'CodeunitThreeDown':
                Top.Fill();
            'ArrayOfCodeunits':
                Items[2].Fill();
            'Interface':
                begin
                    ByInterface := NewArrays;
                    ByInterface.Fill();
                end;
            'InterfaceTwoDown':
                MidInterface.Fill();
            'ArrayTwoDown':
                MidItems.Fill();
            'Record':
                begin
                    Row.FillEvery();
                    Row.SetCounter(7);
                end;
            'ArrayOfInterfaces':
                begin
                    Interfaces[2] := NewArrays;
                    Interfaces[2].Fill();
                end;
            'ArrayOfRecords':
                begin
                    Rows[2].FillEvery();
                    Rows[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRow.Fill();
            'RecordTwoDown':
                MidRow.Fill();
            'TemporaryRecord':
                begin
                    TempRow.FillEvery();
                    TempRow.SetCounter(7);
                end;
            'Page':
                Card.Fill();
            'Report':
                Rep.Fill();
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'CodeunitThreeDown':
                exit(Top.Read());
            'ArrayOfCodeunits':
                exit(Items[2].Read());
            'Interface':
                exit(ByInterface.Read());
            'InterfaceTwoDown':
                exit(MidInterface.Read());
            'ArrayTwoDown':
                exit(MidItems.Read());
            'Record':
                exit(Row.ReadEvery() + ',' + Format(Row.GetCounter()));
            'ArrayOfInterfaces':
                exit(Interfaces[2].Read());
            'ArrayOfRecords':
                exit(Rows[2].ReadEvery() + ',' + Format(Rows[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRow.Read());
            'RecordTwoDown':
                exit(MidRow.Read());
            'TemporaryRecord':
                exit(TempRow.ReadEvery() + ',' + Format(TempRow.GetCounter()));
            'Page':
                exit(Card.Read());
            'Report':
                exit(Rep.Read());
        end;
    end;

    procedure ClearAllHeld()
    begin
        ClearAll();
    end;
}

table 83082 "COL ASO Held Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Direct: Codeunit "COL ASO Arrays";
        Mid: Codeunit "COL ASO Mid";
        Top: Codeunit "COL ASO Top";
        Items: array[2] of Codeunit "COL ASO Arrays";
        ByInterface: Interface "COL ASO Every";
        MidInterface: Codeunit "COL ASO Mid Interface";
        MidItems: Codeunit "COL ASO Mid Items";
        Row: Record "COL ASO Paged";
        Interfaces: array[2] of Interface "COL ASO Every";
        Rows: array[2] of Record "COL ASO Paged";
        HeldRow: Codeunit "COL ASO Mid Held Row";
        MidRow: Codeunit "COL ASO Mid Record";
        Card: Page "COL ASO Arrays Page";
        Rep: Report "COL ASO Arrays Report";

    procedure FillHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Codeunit':
                Direct.Fill();
            'CodeunitTwoDown':
                Mid.Fill();
            'CodeunitThreeDown':
                Top.Fill();
            'ArrayOfCodeunits':
                Items[2].Fill();
            'Interface':
                begin
                    ByInterface := NewArrays;
                    ByInterface.Fill();
                end;
            'InterfaceTwoDown':
                MidInterface.Fill();
            'ArrayTwoDown':
                MidItems.Fill();
            'Record':
                begin
                    Row.FillEvery();
                    Row.SetCounter(7);
                end;
            'ArrayOfInterfaces':
                begin
                    Interfaces[2] := NewArrays;
                    Interfaces[2].Fill();
                end;
            'ArrayOfRecords':
                begin
                    Rows[2].FillEvery();
                    Rows[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRow.Fill();
            'RecordTwoDown':
                MidRow.Fill();
            'Page':
                Card.Fill();
            'Report':
                Rep.Fill();
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'CodeunitThreeDown':
                exit(Top.Read());
            'ArrayOfCodeunits':
                exit(Items[2].Read());
            'Interface':
                exit(ByInterface.Read());
            'InterfaceTwoDown':
                exit(MidInterface.Read());
            'ArrayTwoDown':
                exit(MidItems.Read());
            'Record':
                exit(Row.ReadEvery() + ',' + Format(Row.GetCounter()));
            'ArrayOfInterfaces':
                exit(Interfaces[2].Read());
            'ArrayOfRecords':
                exit(Rows[2].ReadEvery() + ',' + Format(Rows[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRow.Read());
            'RecordTwoDown':
                exit(MidRow.Read());
            'Page':
                exit(Card.Read());
            'Report':
                exit(Rep.Read());
        end;
    end;

    procedure ClearAllHeld()
    begin
        ClearAll();
    end;
}

tableextension 83082 "COL ASO Held Row Ext" extends "COL ASO Held Row"
{
    var
        DirectExt: Codeunit "COL ASO Arrays";
        MidExt: Codeunit "COL ASO Mid";
        TopExt: Codeunit "COL ASO Top";
        ItemsExt: array[2] of Codeunit "COL ASO Arrays";
        ByInterfaceExt: Interface "COL ASO Every";
        MidInterfaceExt: Codeunit "COL ASO Mid Interface";
        MidItemsExt: Codeunit "COL ASO Mid Items";
        RowExt: Record "COL ASO Paged";
        InterfacesExt: array[2] of Interface "COL ASO Every";
        RowsExt: array[2] of Record "COL ASO Paged";
        HeldRowExt: Codeunit "COL ASO Mid Held Row";
        MidRowExt: Codeunit "COL ASO Mid Record";
        CardExt: Page "COL ASO Arrays Page";
        RepExt: Report "COL ASO Arrays Report";

    procedure FillExtHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Codeunit':
                DirectExt.Fill();
            'CodeunitTwoDown':
                MidExt.Fill();
            'CodeunitThreeDown':
                TopExt.Fill();
            'ArrayOfCodeunits':
                ItemsExt[2].Fill();
            'Interface':
                begin
                    ByInterfaceExt := NewArrays;
                    ByInterfaceExt.Fill();
                end;
            'InterfaceTwoDown':
                MidInterfaceExt.Fill();
            'ArrayTwoDown':
                MidItemsExt.Fill();
            'Record':
                begin
                    RowExt.FillEvery();
                    RowExt.SetCounter(7);
                end;
            'ArrayOfInterfaces':
                begin
                    InterfacesExt[2] := NewArrays;
                    InterfacesExt[2].Fill();
                end;
            'ArrayOfRecords':
                begin
                    RowsExt[2].FillEvery();
                    RowsExt[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRowExt.Fill();
            'RecordTwoDown':
                MidRowExt.Fill();
            'Page':
                CardExt.Fill();
            'Report':
                RepExt.Fill();
        end;
    end;

    procedure ReadExtHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(DirectExt.Read());
            'CodeunitTwoDown':
                exit(MidExt.Read());
            'CodeunitThreeDown':
                exit(TopExt.Read());
            'ArrayOfCodeunits':
                exit(ItemsExt[2].Read());
            'Interface':
                exit(ByInterfaceExt.Read());
            'InterfaceTwoDown':
                exit(MidInterfaceExt.Read());
            'ArrayTwoDown':
                exit(MidItemsExt.Read());
            'Record':
                exit(RowExt.ReadEvery() + ',' + Format(RowExt.GetCounter()));
            'ArrayOfInterfaces':
                exit(InterfacesExt[2].Read());
            'ArrayOfRecords':
                exit(RowsExt[2].ReadEvery() + ',' + Format(RowsExt[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRowExt.Read());
            'RecordTwoDown':
                exit(MidRowExt.Read());
            'Page':
                exit(CardExt.Read());
            'Report':
                exit(RepExt.Read());
        end;
    end;

    procedure ClearAllExtHeld()
    begin
        ClearAll();
    end;
}

page 83084 "COL ASO Held Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "COL ASO Held Row";

    layout
    {
        area(Content)
        {
            field(Payload; Rec.Payload) { }
            field(FormName; FormName) { }
            field(Shown; Shown) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(FillRow)
            {
                trigger OnAction()
                begin
                    Rec.FillHeld(FormName);
                end;
            }
            action(ShowRow)
            {
                trigger OnAction()
                begin
                    Shown := Rec.ReadHeld(FormName);
                end;
            }
        }
    }

    var
        FormName: Text;
        Shown: Text;
        Direct: Codeunit "COL ASO Arrays";
        Mid: Codeunit "COL ASO Mid";
        Top: Codeunit "COL ASO Top";
        Items: array[2] of Codeunit "COL ASO Arrays";
        ByInterface: Interface "COL ASO Every";
        MidInterface: Codeunit "COL ASO Mid Interface";
        MidItems: Codeunit "COL ASO Mid Items";
        Row: Record "COL ASO Paged";
        Interfaces: array[2] of Interface "COL ASO Every";
        Rows: array[2] of Record "COL ASO Paged";
        HeldRow: Codeunit "COL ASO Mid Held Row";
        MidRow: Codeunit "COL ASO Mid Record";
        Card: Page "COL ASO Arrays Page";
        Rep: Report "COL ASO Arrays Report";

    procedure FillHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Codeunit':
                Direct.Fill();
            'CodeunitTwoDown':
                Mid.Fill();
            'CodeunitThreeDown':
                Top.Fill();
            'ArrayOfCodeunits':
                Items[2].Fill();
            'Interface':
                begin
                    ByInterface := NewArrays;
                    ByInterface.Fill();
                end;
            'InterfaceTwoDown':
                MidInterface.Fill();
            'ArrayTwoDown':
                MidItems.Fill();
            'Record':
                begin
                    Row.FillEvery();
                    Row.SetCounter(7);
                end;
            'ArrayOfInterfaces':
                begin
                    Interfaces[2] := NewArrays;
                    Interfaces[2].Fill();
                end;
            'ArrayOfRecords':
                begin
                    Rows[2].FillEvery();
                    Rows[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRow.Fill();
            'RecordTwoDown':
                MidRow.Fill();
            'Page':
                Card.Fill();
            'Report':
                Rep.Fill();
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'CodeunitThreeDown':
                exit(Top.Read());
            'ArrayOfCodeunits':
                exit(Items[2].Read());
            'Interface':
                exit(ByInterface.Read());
            'InterfaceTwoDown':
                exit(MidInterface.Read());
            'ArrayTwoDown':
                exit(MidItems.Read());
            'Record':
                exit(Row.ReadEvery() + ',' + Format(Row.GetCounter()));
            'ArrayOfInterfaces':
                exit(Interfaces[2].Read());
            'ArrayOfRecords':
                exit(Rows[2].ReadEvery() + ',' + Format(Rows[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRow.Read());
            'RecordTwoDown':
                exit(MidRow.Read());
            'Page':
                exit(Card.Read());
            'Report':
                exit(Rep.Read());
        end;
    end;

    procedure ClearAllHeld()
    begin
        ClearAll();
    end;
}

pageextension 83082 "COL ASO Held Card Ext" extends "COL ASO Held Card"
{
    var
        DirectExt: Codeunit "COL ASO Arrays";
        MidExt: Codeunit "COL ASO Mid";
        TopExt: Codeunit "COL ASO Top";
        ItemsExt: array[2] of Codeunit "COL ASO Arrays";
        ByInterfaceExt: Interface "COL ASO Every";
        MidInterfaceExt: Codeunit "COL ASO Mid Interface";
        MidItemsExt: Codeunit "COL ASO Mid Items";
        RowExt: Record "COL ASO Paged";
        InterfacesExt: array[2] of Interface "COL ASO Every";
        RowsExt: array[2] of Record "COL ASO Paged";
        HeldRowExt: Codeunit "COL ASO Mid Held Row";
        MidRowExt: Codeunit "COL ASO Mid Record";
        CardExt: Page "COL ASO Arrays Page";
        RepExt: Report "COL ASO Arrays Report";

    procedure FillExtHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Codeunit':
                DirectExt.Fill();
            'CodeunitTwoDown':
                MidExt.Fill();
            'CodeunitThreeDown':
                TopExt.Fill();
            'ArrayOfCodeunits':
                ItemsExt[2].Fill();
            'Interface':
                begin
                    ByInterfaceExt := NewArrays;
                    ByInterfaceExt.Fill();
                end;
            'InterfaceTwoDown':
                MidInterfaceExt.Fill();
            'ArrayTwoDown':
                MidItemsExt.Fill();
            'Record':
                begin
                    RowExt.FillEvery();
                    RowExt.SetCounter(7);
                end;
            'ArrayOfInterfaces':
                begin
                    InterfacesExt[2] := NewArrays;
                    InterfacesExt[2].Fill();
                end;
            'ArrayOfRecords':
                begin
                    RowsExt[2].FillEvery();
                    RowsExt[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRowExt.Fill();
            'RecordTwoDown':
                MidRowExt.Fill();
            'Page':
                CardExt.Fill();
            'Report':
                RepExt.Fill();
        end;
    end;

    procedure ReadExtHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(DirectExt.Read());
            'CodeunitTwoDown':
                exit(MidExt.Read());
            'CodeunitThreeDown':
                exit(TopExt.Read());
            'ArrayOfCodeunits':
                exit(ItemsExt[2].Read());
            'Interface':
                exit(ByInterfaceExt.Read());
            'InterfaceTwoDown':
                exit(MidInterfaceExt.Read());
            'ArrayTwoDown':
                exit(MidItemsExt.Read());
            'Record':
                exit(RowExt.ReadEvery() + ',' + Format(RowExt.GetCounter()));
            'ArrayOfInterfaces':
                exit(InterfacesExt[2].Read());
            'ArrayOfRecords':
                exit(RowsExt[2].ReadEvery() + ',' + Format(RowsExt[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRowExt.Read());
            'RecordTwoDown':
                exit(MidRowExt.Read());
            'Page':
                exit(CardExt.Read());
            'Report':
                exit(RepExt.Read());
        end;
    end;

    procedure ClearAllExtHeld()
    begin
        ClearAll();
    end;
}

report 83084 "COL ASO Held Report"
{
    ProcessingOnly = true;

    var
        Direct: Codeunit "COL ASO Arrays";
        Mid: Codeunit "COL ASO Mid";
        Top: Codeunit "COL ASO Top";
        Items: array[2] of Codeunit "COL ASO Arrays";
        MidInterface: Codeunit "COL ASO Mid Interface";
        MidItems: Codeunit "COL ASO Mid Items";
        Row: Record "COL ASO Paged";
        Rows: array[2] of Record "COL ASO Paged";
        HeldRow: Codeunit "COL ASO Mid Held Row";
        MidRow: Codeunit "COL ASO Mid Record";
        TempRow: Record "COL ASO Paged" temporary;
        Card: Page "COL ASO Arrays Page";
        Rep: Report "COL ASO Arrays Report";

    procedure FillHeld(Form: Text)
    begin
        case Form of
            'Codeunit':
                Direct.Fill();
            'CodeunitTwoDown':
                Mid.Fill();
            'CodeunitThreeDown':
                Top.Fill();
            'ArrayOfCodeunits':
                Items[2].Fill();
            'InterfaceTwoDown':
                MidInterface.Fill();
            'ArrayTwoDown':
                MidItems.Fill();
            'Record':
                begin
                    Row.FillEvery();
                    Row.SetCounter(7);
                end;
            'ArrayOfRecords':
                begin
                    Rows[2].FillEvery();
                    Rows[2].SetCounter(7);
                end;
            'RecordOfHoldingTable':
                HeldRow.Fill();
            'RecordTwoDown':
                MidRow.Fill();
            'TemporaryRecord':
                begin
                    TempRow.FillEvery();
                    TempRow.SetCounter(7);
                end;
            'Page':
                Card.Fill();
            'Report':
                Rep.Fill();
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Codeunit':
                exit(Direct.Read());
            'CodeunitTwoDown':
                exit(Mid.Read());
            'CodeunitThreeDown':
                exit(Top.Read());
            'ArrayOfCodeunits':
                exit(Items[2].Read());
            'InterfaceTwoDown':
                exit(MidInterface.Read());
            'ArrayTwoDown':
                exit(MidItems.Read());
            'Record':
                exit(Row.ReadEvery() + ',' + Format(Row.GetCounter()));
            'ArrayOfRecords':
                exit(Rows[2].ReadEvery() + ',' + Format(Rows[2].GetCounter()));
            'RecordOfHoldingTable':
                exit(HeldRow.Read());
            'RecordTwoDown':
                exit(MidRow.Read());
            'TemporaryRecord':
                exit(TempRow.ReadEvery() + ',' + Format(TempRow.GetCounter()));
            'Page':
                exit(Card.Read());
            'Report':
                exit(Rep.Read());
        end;
    end;

    procedure ClearAllHeld()
    begin
        ClearAll();
    end;
}

report 83085 "COL ASO Held Report Iface"
{
    ProcessingOnly = true;

    var
        ByInterface: Interface "COL ASO Every";
        Interfaces: array[2] of Interface "COL ASO Every";

    procedure FillHeld(Form: Text)
    var
        NewArrays: Codeunit "COL ASO Arrays";
    begin
        case Form of
            'Interface':
                begin
                    ByInterface := NewArrays;
                    ByInterface.Fill();
                end;
            'ArrayOfInterfaces':
                begin
                    Interfaces[2] := NewArrays;
                    Interfaces[2].Fill();
                end;
        end;
    end;

    procedure ReadHeld(Form: Text): Text
    begin
        case Form of
            'Interface':
                exit(ByInterface.Read());
            'ArrayOfInterfaces':
                exit(Interfaces[2].Read());
        end;
    end;

    procedure ClearAllHeld()
    begin
        ClearAll();
    end;
}

codeunit 83145 "COL ASO Holder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsTemporaryRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('TemporaryRecord');
        Observer.Observe('before', H.ReadHeld('TemporaryRecord'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('TemporaryRecord'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInCodeunit_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "COL ASO Held By Codeunit";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Codeunit');
        Observer.Observe('before', H.ReadExtHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Interface');
        Observer.Observe('before', H.ReadExtHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadExtHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadExtHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Record');
        Observer.Observe('before', H.ReadExtHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadExtHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadExtHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Page');
        Observer.Observe('before', H.ReadExtHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTable_ExtensionHoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Report');
        Observer.Observe('before', H.ReadExtHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Codeunit');
        Observer.Observe('before', H.ReadExtHeld('Codeunit'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitThreeDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfCodeunits'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Interface');
        Observer.Observe('before', H.ReadExtHeld('Interface'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadExtHeld('InterfaceTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadExtHeld('ArrayTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Record');
        Observer.Observe('before', H.ReadExtHeld('Record'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfInterfaces'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfRecords'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadExtHeld('RecordOfHoldingTable'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadExtHeld('RecordTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Page');
        Observer.Observe('before', H.ReadExtHeld('Page'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInTableExtension_ExtensionHoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillExtHeld('Report');
        Observer.Observe('before', H.ReadExtHeld('Report'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearRecord_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        Clear(H);
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ResetRecord_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Record "COL ASO Held Row";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.Reset();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Codeunit');
        Observer.Observe('before', H.ReadExtHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Interface');
        Observer.Observe('before', H.ReadExtHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadExtHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadExtHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Record');
        Observer.Observe('before', H.ReadExtHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadExtHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadExtHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Page');
        Observer.Observe('before', H.ReadExtHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPage_ExtensionHoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Report');
        Observer.Observe('before', H.ReadExtHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadExtHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Codeunit');
        Observer.Observe('before', H.ReadExtHeld('Codeunit'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadExtHeld('CodeunitThreeDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfCodeunits'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Interface');
        Observer.Observe('before', H.ReadExtHeld('Interface'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadExtHeld('InterfaceTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadExtHeld('ArrayTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Record');
        Observer.Observe('before', H.ReadExtHeld('Record'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfInterfaces'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadExtHeld('ArrayOfRecords'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadExtHeld('RecordOfHoldingTable'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadExtHeld('RecordTwoDown'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Page');
        Observer.Observe('before', H.ReadExtHeld('Page'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInPageExtension_ExtensionHoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Page "COL ASO Held Card";
    begin
        Initialize();

        H.FillExtHeld('Report');
        Observer.Observe('before', H.ReadExtHeld('Report'));
        H.ClearAllExtHeld();
        Observer.Observe('after', H.ReadExtHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('Codeunit');
        Observer.Observe('before', H.ReadHeld('Codeunit'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Codeunit'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('CodeunitTwoDown');
        Observer.Observe('before', H.ReadHeld('CodeunitTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('CodeunitThreeDown');
        Observer.Observe('before', H.ReadHeld('CodeunitThreeDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('CodeunitThreeDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('ArrayOfCodeunits');
        Observer.Observe('before', H.ReadHeld('ArrayOfCodeunits'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfCodeunits'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report Iface";
    begin
        Initialize();

        H.FillHeld('Interface');
        Observer.Observe('before', H.ReadHeld('Interface'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Interface'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('InterfaceTwoDown');
        Observer.Observe('before', H.ReadHeld('InterfaceTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('InterfaceTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('ArrayTwoDown');
        Observer.Observe('before', H.ReadHeld('ArrayTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('Record');
        Observer.Observe('before', H.ReadHeld('Record'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Record'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report Iface";
    begin
        Initialize();

        H.FillHeld('ArrayOfInterfaces');
        Observer.Observe('before', H.ReadHeld('ArrayOfInterfaces'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfInterfaces'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('ArrayOfRecords');
        Observer.Observe('before', H.ReadHeld('ArrayOfRecords'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('ArrayOfRecords'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('RecordOfHoldingTable');
        Observer.Observe('before', H.ReadHeld('RecordOfHoldingTable'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordOfHoldingTable'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('RecordTwoDown');
        Observer.Observe('before', H.ReadHeld('RecordTwoDown'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('RecordTwoDown'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsTemporaryRecord()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('TemporaryRecord');
        Observer.Observe('before', H.ReadHeld('TemporaryRecord'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('TemporaryRecord'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('Page');
        Observer.Observe('before', H.ReadHeld('Page'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Page'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAllInReport_HoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        H: Report "COL ASO Held Report";
    begin
        Initialize();

        H.FillHeld('Report');
        Observer.Observe('before', H.ReadHeld('Report'));
        H.ClearAllHeld();
        Observer.Observe('after', H.ReadHeld('Report'));
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Codeunit');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunitTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('CodeunitTwoDown');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsCodeunitThreeDown()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('CodeunitThreeDown');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsArrayOfCodeunits()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('ArrayOfCodeunits');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsInterface()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Interface');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsInterfaceTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('InterfaceTwoDown');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsArrayTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('ArrayTwoDown');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsRecord()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Record');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsArrayOfInterfaces()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('ArrayOfInterfaces');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsArrayOfRecords()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('ArrayOfRecords');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsRecordOfHoldingTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('RecordOfHoldingTable');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsRecordTwoDown()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('RecordTwoDown');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsPage()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Page');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure PageSetValue_SourceTableHoldsReport()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "COL ASO Held Row";
        Card: TestPage "COL ASO Held Card";
    begin
        Initialize();

        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Card.OpenEdit();
        Card.GoToKey(1);
        Card.FormName.SetValue('Report');
        Card.FillRow.Invoke();
        Card.ShowRow.Invoke();
        Observer.Observe('before', Card.Shown.Value());
        Card.Payload.SetValue(5);
        Card.ShowRow.Invoke();
        Observer.Observe('after', Card.Shown.Value());
        Card.Close();
        Observer.Expect('before', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Expect('after', '</>,</>,</>,</>,</>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_CodeunitHoldsItself()
    var
        Observer: Codeunit "Probe Observer";
        L: Codeunit "COL ASO Loop";
    begin
        Initialize();

        L.Fill();
        L.HoldSelf();
        L.DoClearAllLoop();
        Observer.Observe('own', L.Read());
        Observer.Observe('peer', L.ReadPeer());
        Observer.Expect('own', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Expect('peer', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TwoCodeunitsHoldEachOther()
    var
        Observer: Codeunit "Probe Observer";
        L: Codeunit "COL ASO Loop";
    begin
        Initialize();

        L.Fill();
        L.MakeCycle();
        L.DoClearAllLoop();
        Observer.Observe('own', L.Read());
        Observer.Observe('peer', L.ReadPeer());
        Observer.Expect('own', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Expect('peer', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SingleInstanceHoldsItself()
    var
        Observer: Codeunit "Probe Observer";
        L: Codeunit "COL ASO Loop Single";
    begin
        Initialize();

        L.Fill();
        L.HoldSelf();
        L.DoClearAllLoop();
        Observer.Observe('own', L.Read());
        Observer.Observe('peer', L.ReadPeer());
        Observer.Expect('own', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Expect('peer', '<a/a>,<x/x>,<a/a>,<a/a>,<a/a>,0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_OwnerHoldsSingleInstance()
    var
        Observer: Codeunit "Probe Observer";
        O: Codeunit "COL ASO Single Owner";
    begin
        Initialize();

        Observer.Observe('after', O.FillClearAllRead());
        Observer.Expect('after', '<a/x>,<x/x>,<a/x>,<a/x>,<a/x>,7');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
