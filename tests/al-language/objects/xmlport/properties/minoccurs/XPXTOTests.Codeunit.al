// MaxOccurs = Once on the table elements of VariableText and FixedText exports.
// Tables: "ALT Shape 01" and "LT XTM Child" (XPXTMTests.Codeunit.al).
codeunit 98150 "LT XTM Once Tests"
{
    Subtype = Test;

    local procedure Seed(Headers: Integer)
    var
        Shape: Record "ALT Shape 01";
        Child: Record "LT XTM Child";
    begin
        Shape.DeleteAll();
        AddShape(1, 'Alpha');
        AddShape(2, 'Beta');
        if Headers = 3 then
            AddShape(3, 'Gamma');
        Child.DeleteAll();
        AddChild(10, 1, 'one');
        AddChild(11, 1, 'uno');
        AddChild(20, 2, 'two');
    end;

    local procedure AddShape(Id: Integer; Name: Text[30])
    var
        Shape: Record "ALT Shape 01";
    begin
        Shape.Id := Id;
        Shape.Name := Name;
        Shape.Insert();
    end;

    local procedure AddChild(Id: Integer; ParentId: Integer; Note: Text[30])
    var
        Child: Record "LT XTM Child";
    begin
        Child.Id := Id;
        Child.ParentId := ParentId;
        Child.Note := Note;
        Child.Insert();
    end;

    [TryFunction]
    local procedure TryExport(PortId: Integer; var Data: Text; var Log: Text)
    var
        P0: XmlPort "XP XTO OneTable";
        P1: XmlPort "XP XTO LinkedHdrOnce";
        P2: XmlPort "XP XTO LinkedLineOnce";
        P3: XmlPort "XP XTO UnlinkedLineOnce";
        P4: XmlPort "XP XTO NestedHdrOnce";
        P5: XmlPort "XP XTO NestedLineOnce";
        P6: XmlPort "XP XTO HdrSkipped";
        P7: XmlPort "XP XTO FixedOne";
        P8: XmlPort "XP XTO FixedLinked";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        // The branches are the same three lines; only the xmlport variable differs (an XmlPort variable has one fixed type).
        case PortId of
            Xmlport::"XP XTO OneTable":
                begin
                    P0.SetDestination(OutS);
                    P0.Export();
                    Log := P0.GetLog();
                end;
            Xmlport::"XP XTO LinkedHdrOnce":
                begin
                    P1.SetDestination(OutS);
                    P1.Export();
                    Log := P1.GetLog();
                end;
            Xmlport::"XP XTO LinkedLineOnce":
                begin
                    P2.SetDestination(OutS);
                    P2.Export();
                    Log := P2.GetLog();
                end;
            Xmlport::"XP XTO UnlinkedLineOnce":
                begin
                    P3.SetDestination(OutS);
                    P3.Export();
                    Log := P3.GetLog();
                end;
            Xmlport::"XP XTO NestedHdrOnce":
                begin
                    P4.SetDestination(OutS);
                    P4.Export();
                    Log := P4.GetLog();
                end;
            Xmlport::"XP XTO NestedLineOnce":
                begin
                    P5.SetDestination(OutS);
                    P5.Export();
                    Log := P5.GetLog();
                end;
            Xmlport::"XP XTO HdrSkipped":
                begin
                    P6.SetDestination(OutS);
                    P6.Export();
                    Log := P6.GetLog();
                end;
            Xmlport::"XP XTO FixedOne":
                begin
                    P7.SetDestination(OutS);
                    P7.Export();
                    Log := P7.GetLog();
                end;
            Xmlport::"XP XTO FixedLinked":
                begin
                    P8.SetDestination(OutS);
                    P8.Export();
                    Log := P8.GetLog();
                end;
        end;
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Data);
    end;

    [Test]
    procedure XTO_OneTable()
    // CLAIM: a VariableText export of one table element with MaxOccurs = Once over three records writes this, and OnPostXmlPort reads this record.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO OneTable", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha');
        Observer.Expect('export log', 'h1;post2;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_LinkedHdrOnce()
    // CLAIM: a header table element with MaxOccurs = Once and a LinkTable line table element over three headers write these lines.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO LinkedHdrOnce", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha\r\n20,two');
        Observer.Expect('export log', 'h1;c20;post2:20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_LinkedLineOnce()
    // CLAIM: a header table element and a LinkTable line table element with MaxOccurs = Once write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(2);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO LinkedLineOnce", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha\r\n2,Beta\r\n20,two');
        Observer.Expect('export log', 'h1;h2;c20;post2:20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_UnlinkedLineOnce()
    // CLAIM: two table elements without LinkTable, the second with MaxOccurs = Once, write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO UnlinkedLineOnce", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha\r\n2,Beta\r\n3,Gamma\r\n10,one');
        Observer.Expect('export log', 'h1;h2;h3;c10;post3:11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_NestedHdrOnce()
    // CLAIM: a table element with MaxOccurs = Once and a LinkTable table element nested in it write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO NestedHdrOnce", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha,10,one\r\n11,uno\r\n');
        Observer.Expect('export log', 'h1;c10;c11;post2:11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_NestedLineOnce()
    // CLAIM: a LinkTable table element with MaxOccurs = Once nested in a table element writes this for each parent.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(2);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO NestedLineOnce", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha,10,one\r\n\r\n2,Beta,20,two\r\n');
        Observer.Expect('export log', 'h1;c10;h2;c20;post2:20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_HdrSkipped()
    // CLAIM: a header table element with MaxOccurs = Once whose OnAfterGetRecord skips the first record, and a LinkTable line table element, write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO HdrSkipped", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '\r\n20,two');
        Observer.Expect('export log', 'h1;c20;post2:20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_FixedOne()
    // CLAIM: a FixedText export of one table element with MaxOccurs = Once over three records writes this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO FixedOne", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1  Alpha ');
        Observer.Expect('export log', 'h1;post2;');
        Observer.Verify();
    end;

    [Test]
    procedure XTO_FixedLinked()
    // CLAIM: a FixedText export of a header table element with MaxOccurs = Once and a LinkTable line table element writes this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        Seed(3);
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTO FixedLinked", Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1  Alpha \r\n\r\n20  two ');
        Observer.Expect('export log', 'h1;c20;post2:20;');
        Observer.Verify();
    end;
}

xmlport 98100 "XP XTO OneTable"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98101 "XP XTO LinkedHdrOnce"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                fieldelement(CId; C.Id) { }
                fieldelement(Note; C.Note) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98102 "XP XTO LinkedLineOnce"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                MaxOccurs = Once;
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                fieldelement(CId; C.Id) { }
                fieldelement(Note; C.Note) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98103 "XP XTO UnlinkedLineOnce"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                MaxOccurs = Once;
                fieldelement(CId; C.Id) { }
                fieldelement(Note; C.Note) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98104 "XP XTO NestedHdrOnce"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }
                tableelement(C; "LT XTM Child")
                {
                    MinOccurs = Zero;
                    LinkTable = H;
                    LinkFields = ParentId = field(Id);
                    fieldelement(CId; C.Id) { }
                    fieldelement(Note; C.Note) { }

                    trigger OnAfterGetRecord()
                    begin
                        Log += 'c' + Format(C.Id) + ';';
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98105 "XP XTO NestedLineOnce"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }
                tableelement(C; "LT XTM Child")
                {
                    MaxOccurs = Once;
                    MinOccurs = Zero;
                    LinkTable = H;
                    LinkFields = ParentId = field(Id);
                    fieldelement(CId; C.Id) { }
                    fieldelement(Note; C.Note) { }

                    trigger OnAfterGetRecord()
                    begin
                        Log += 'c' + Format(C.Id) + ';';
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98106 "XP XTO HdrSkipped"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                    if H.Id = 1 then
                        currXMLport.Skip();
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                fieldelement(CId; C.Id) { }
                fieldelement(Note; C.Note) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98107 "XP XTO FixedOne"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id)
                {
                    Width = 3;
                }
                fieldelement(Name; H.Name)
                {
                    Width = 6;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 98108 "XP XTO FixedLinked"
{
    // local object: the MaxOccurs and LinkTable of its table elements are what is under test.
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id)
                {
                    Width = 3;
                }
                fieldelement(Name; H.Name)
                {
                    Width = 6;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                fieldelement(CId; C.Id)
                {
                    Width = 4;
                }
                fieldelement(Note; C.Note)
                {
                    Width = 4;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log += 'post' + Format(H.Id) + ':' + Format(C.Id) + ';';
    end;

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}
