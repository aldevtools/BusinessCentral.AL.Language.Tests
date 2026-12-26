// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none
// BC versions: 27.5+
// local object: tables, pages and a report with a global array of each type are the subject of the ClearAll and page cells of ArraySharedObject*.al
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
    ApplicationArea = All;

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

tableextension 83080 "COL ASO Row Ext" extends "COL ASO Row"
{
    var
        ETB: array[3] of TextBuilder;
        ENT: array[3] of Notification;
        EEI: array[3] of ErrorInfo;
        EXD: array[3] of XmlDocument;
        ENM: array[3] of XmlNamespaceManager;

    procedure FillExtTB()
    begin
        ETB[1].Append('a');
    end;

    procedure ReplaceExtTB(X: TextBuilder)
    begin
        ETB[2] := X;
    end;

    procedure ReadExtTB(At: Integer): Text
    begin
        exit(ETB[At].ToText());
    end;

    procedure FillExtNT()
    begin
        ENT[1].Message := 'a';
    end;

    procedure ReplaceExtNT(X: Notification)
    begin
        ENT[2] := X;
    end;

    procedure ReadExtNT(At: Integer): Text
    begin
        exit(ENT[At].Message);
    end;

    procedure FillExtEI()
    begin
        EEI[1].Message := 'a';
    end;

    procedure ReplaceExtEI(X: ErrorInfo)
    begin
        EEI[2] := X;
    end;

    procedure ReadExtEI(At: Integer): Text
    begin
        exit(EEI[At].Message);
    end;

    procedure FillExtXD()
    begin
        EXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceExtXD(X: XmlDocument)
    begin
        EXD[2] := X;
    end;

    procedure ReadExtXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in EXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillExtNM()
    begin
        ENM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceExtNM(X: XmlNamespaceManager)
    begin
        ENM[2] := X;
    end;

    procedure ReadExtNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if ENM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAllExt()
    begin
        ClearAll();
    end;
}

pageextension 83081 "COL ASO Page Ext" extends "COL ASO Page"
{
    var
        ETB: array[3] of TextBuilder;
        ENT: array[3] of Notification;
        EEI: array[3] of ErrorInfo;
        EXD: array[3] of XmlDocument;
        ENM: array[3] of XmlNamespaceManager;

    procedure FillExtTB()
    begin
        ETB[1].Append('a');
    end;

    procedure ReplaceExtTB(X: TextBuilder)
    begin
        ETB[2] := X;
    end;

    procedure ReadExtTB(At: Integer): Text
    begin
        exit(ETB[At].ToText());
    end;

    procedure FillExtNT()
    begin
        ENT[1].Message := 'a';
    end;

    procedure ReplaceExtNT(X: Notification)
    begin
        ENT[2] := X;
    end;

    procedure ReadExtNT(At: Integer): Text
    begin
        exit(ENT[At].Message);
    end;

    procedure FillExtEI()
    begin
        EEI[1].Message := 'a';
    end;

    procedure ReplaceExtEI(X: ErrorInfo)
    begin
        EEI[2] := X;
    end;

    procedure ReadExtEI(At: Integer): Text
    begin
        exit(EEI[At].Message);
    end;

    procedure FillExtXD()
    begin
        EXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceExtXD(X: XmlDocument)
    begin
        EXD[2] := X;
    end;

    procedure ReadExtXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in EXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillExtNM()
    begin
        ENM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceExtNM(X: XmlNamespaceManager)
    begin
        ENM[2] := X;
    end;

    procedure ReadExtNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if ENM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAllExt()
    begin
        ClearAll();
    end;
}

codeunit 83093 "COL ASO Owner"
{
    var
        StoreTB: Codeunit "COL ASO TB Holder";
        StoreNT: Codeunit "COL ASO NT Holder";
        StoreEI: Codeunit "COL ASO EI Holder";
        StoreXD: Codeunit "COL ASO XD Holder";
        StoreNM: Codeunit "COL ASO NM Holder";

    procedure HandTB(var H: Codeunit "COL ASO TB Holder")
    begin
        H := StoreTB;
    end;

    procedure FillTB(X: TextBuilder)
    begin
        StoreTB.Fill();
        StoreTB.Replace(X);
    end;

    procedure ReadTB(I: Integer): Text
    begin
        exit(StoreTB.Read(I));
    end;

    procedure HandNT(var H: Codeunit "COL ASO NT Holder")
    begin
        H := StoreNT;
    end;

    procedure FillNT(X: Notification)
    begin
        StoreNT.Fill();
        StoreNT.Replace(X);
    end;

    procedure ReadNT(I: Integer): Text
    begin
        exit(StoreNT.Read(I));
    end;

    procedure HandEI(var H: Codeunit "COL ASO EI Holder")
    begin
        H := StoreEI;
    end;

    procedure FillEI(X: ErrorInfo)
    begin
        StoreEI.Fill();
        StoreEI.Replace(X);
    end;

    procedure ReadEI(I: Integer): Text
    begin
        exit(StoreEI.Read(I));
    end;

    procedure HandXD(var H: Codeunit "COL ASO XD Holder")
    begin
        H := StoreXD;
    end;

    procedure FillXD(X: XmlDocument)
    begin
        StoreXD.Fill();
        StoreXD.Replace(X);
    end;

    procedure ReadXD(I: Integer): Text
    begin
        exit(StoreXD.Read(I));
    end;

    procedure HandNM(var H: Codeunit "COL ASO NM Holder")
    begin
        H := StoreNM;
    end;

    procedure FillNM(X: XmlNamespaceManager)
    begin
        StoreNM.Fill();
        StoreNM.Replace(X);
    end;

    procedure ReadNM(I: Integer): Text
    begin
        exit(StoreNM.Read(I));
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;
}

table 83081 "COL ASO Paged"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Payload; Integer)
        {
            trigger OnValidate()
            begin
                SeenInValidate := CopyStr(ReadEvery(), 1, MaxStrLen(SeenInValidate));
            end;
        }
        field(3; SeenInValidate; Text[250]) { }
        field(4; SeenInSave; Text[250]) { }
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
        Counter: Integer;

    trigger OnInsert()
    begin
        SeenInSave := CopyStr(ReadEvery(), 1, MaxStrLen(SeenInSave));
    end;

    trigger OnModify()
    begin
        SeenInSave := CopyStr(ReadEvery(), 1, MaxStrLen(SeenInSave));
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

    procedure SetCounter(V: Integer)
    begin
        Counter := V;
    end;

    procedure GetCounter(): Integer
    begin
        exit(Counter);
    end;
}

tableextension 83081 "COL ASO Paged Ext" extends "COL ASO Paged"
{
    var
        ETB: array[3] of TextBuilder;
        ENT: array[3] of Notification;
        EEI: array[3] of ErrorInfo;
        EXD: array[3] of XmlDocument;
        ENM: array[3] of XmlNamespaceManager;

    procedure FillExtTB()
    begin
        ETB[1].Append('a');
    end;

    procedure ReplaceExtTB(X: TextBuilder)
    begin
        ETB[2] := X;
    end;

    procedure ReadExtTB(At: Integer): Text
    begin
        exit(ETB[At].ToText());
    end;

    procedure FillExtNT()
    begin
        ENT[1].Message := 'a';
    end;

    procedure ReplaceExtNT(X: Notification)
    begin
        ENT[2] := X;
    end;

    procedure ReadExtNT(At: Integer): Text
    begin
        exit(ENT[At].Message);
    end;

    procedure FillExtEI()
    begin
        EEI[1].Message := 'a';
    end;

    procedure ReplaceExtEI(X: ErrorInfo)
    begin
        EEI[2] := X;
    end;

    procedure ReadExtEI(At: Integer): Text
    begin
        exit(EEI[At].Message);
    end;

    procedure FillExtXD()
    begin
        EXD[1].Add(XmlComment.Create('a'));
    end;

    procedure ReplaceExtXD(X: XmlDocument)
    begin
        EXD[2] := X;
    end;

    procedure ReadExtXD(At: Integer): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in EXD[At].GetChildNodes() do
            R += N.AsXmlComment().Value();
        exit(R);
    end;

    procedure FillExtNM()
    begin
        ENM[1].AddNamespace('a', 'urn:' + 'a');
    end;

    procedure ReplaceExtNM(X: XmlNamespaceManager)
    begin
        ENM[2] := X;
    end;

    procedure ReadExtNM(At: Integer): Text
    var
        I: Integer;
        R: Text;
    begin
        for I := 1 to 6 do
            if ENM[At].HasNamespace(CopyStr('abcxyz', I, 1)) then
                R += CopyStr('abcxyz', I, 1);
        exit(R);
    end;

    procedure DoClearAllExt()
    begin
        ClearAll();
    end;

    procedure FillExtEvery()
    var
        XTB: TextBuilder;
        XNT: Notification;
        XEI: ErrorInfo;
        XXD: XmlDocument;
        XNM: XmlNamespaceManager;
    begin
        FillExtTB();
        XTB.Append('x');
        ReplaceExtTB(XTB);
        FillExtNT();
        XNT.Message := 'x';
        ReplaceExtNT(XNT);
        FillExtEI();
        XEI.Message := 'x';
        ReplaceExtEI(XEI);
        FillExtXD();
        XXD.Add(XmlComment.Create('x'));
        ReplaceExtXD(XXD);
        FillExtNM();
        XNM.AddNamespace('x', 'urn:' + 'x');
        ReplaceExtNM(XNM);
    end;

    procedure ReadExtEvery(): Text
    begin
        exit('<' + ReadExtTB(1) + '/' + ReadExtTB(2) + '>' + ',' +
            '<' + ReadExtNT(1) + '/' + ReadExtNT(2) + '>' + ',' +
            '<' + ReadExtEI(1) + '/' + ReadExtEI(2) + '>' + ',' +
            '<' + ReadExtXD(1) + '/' + ReadExtXD(2) + '>' + ',' +
            '<' + ReadExtNM(1) + '/' + ReadExtNM(2) + '>');
    end;
}

page 83082 "COL ASO Paged Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "COL ASO Paged";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            field(Payload; Rec.Payload) { }
            field(Shown; Shown) { }
            field(ShownExt; ShownExt) { }
            field(ShownCounter; ShownCounter) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                trigger OnAction()
                begin
                    Rec.FillEvery();
                    Rec.FillExtEvery();
                    Rec.SetCounter(7);
                end;
            }
            action(FillAndSetKey)
            {
                trigger OnAction()
                begin
                    Rec.FillEvery();
                    Rec.Id := 9;
                end;
            }
            action(Show)
            {
                trigger OnAction()
                begin
                    Shown := Rec.ReadEvery();
                    ShownExt := Rec.ReadExtEvery();
                    ShownCounter := Rec.GetCounter();
                end;
            }
        }
    }

    var
        Shown: Text;
        ShownExt: Text;
        ShownCounter: Integer;
}
