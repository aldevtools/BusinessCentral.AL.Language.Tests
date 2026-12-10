// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-fielddelimiter-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 50001 "ALT Shape 01"; Temp Blob (System Application); own xmlports 75700-75710,
//   codeunits 75711-75712.
// local object: the VariableText ports' FieldDelimiter, the text element's value and its MinOccurs / TextType are what is under test.
// Probe: al-runner issue 6924, review of the export of a text element column in a VariableText table element
//   (XpTextTableMixedChildrenAndMinOnce.al pins one port: FieldDelimiter = '<None>', TextType Text, MinOccurs default, value set in
//   OnBeforePassVariable). This file measures what that pin does not:
//   - FieldDelimiter: default, declared as one character, set in OnPreXmlPort; a text value that holds the separator, the delimiter
//     or a line break; the same value in the field element next to it (Name) for comparison;
//   - text element states: never assigned (FieldDelimiter <None> and default), MinOccurs = Zero (empty, and set for some rows),
//     TextType = BigText (set for one row, empty for the other), value set in the table element's OnAfterGetRecord, the text element
//     as first column.
//   Each test records whether Xmlport.Export raised, the error, and the exported text (CR and LF shown as \r and \n).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values):
//   - With the default FieldDelimiter (") every column is wrapped, the text element like the field elements: "1","plain","plain". The
//     delimiter inside a value is not doubled or escaped ("a"b"), the separator inside a value stays as it is, a line break inside a value
//     is written as it is. A declared delimiter (') and one set in OnPreXmlPort give the same text, wrapped in '.
//   - A text element never assigned is an empty cell: 1,,Alpha with <None>, "1","","Alpha" with the default delimiter. MinOccurs = Zero
//     makes no difference to an empty value, and a text element is not cleared between rows (row 2 repeats the value of row 1 when
//     OnBeforePassVariable assigns only for odd ids).
//   - A BigText text element writes its text (big1) and an empty cell when empty. A value set in the table element's OnAfterGetRecord, and
//     a text element as the first column, export like the pinned case.
// BC versions: 27.5, 28.5, 29.0

codeunit 75711 "XP XTD Values"
{
    // local object: the text values of the delimiter ports.
    procedure ValueFor(Id: Integer): Text
    var
        Crlf: Text[2];
    begin
        case Id of
            1:
                exit('plain');
            2:
                exit('a,b');
            3:
                exit('a"b');
            4:
                exit('a''b');
            5:
                exit('a,"b"');
            6:
                begin
                    Crlf[1] := 13;
                    Crlf[2] := 10;
                    exit('a' + Crlf + 'b');
                end;
            7:
                exit(' pad ');
        end;
    end;
}

xmlport 75700 "XP XTD Default Delim"
{
    // local object: default FieldDelimiter, text element between two field elements.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Extra := XTDValues.ValueFor(Row.Id);
                    end;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }

    var
        XTDValues: Codeunit "XP XTD Values";
}

xmlport 75701 "XP XTD Declared Delim"
{
    // local object: FieldDelimiter declared as one character (apostrophe).
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '''';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Extra := XTDValues.ValueFor(Row.Id);
                    end;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }

    var
        XTDValues: Codeunit "XP XTD Values";
}

xmlport 75702 "XP XTD Preset Delim"
{
    // local object: FieldDelimiter set in OnPreXmlPort.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Extra := XTDValues.ValueFor(Row.Id);
                    end;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        currXMLport.FieldDelimiter := '''';
    end;

    var
        XTDValues: Codeunit "XP XTD Values";
}

xmlport 75703 "XP XTD Never Assigned"
{
    // local object: text element without trigger, FieldDelimiter <None>.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75704 "XP XTD Never Assigned Q"
{
    // local object: text element without trigger, default FieldDelimiter.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75705 "XP XTD Zero Empty"
{
    // local object: text element MinOccurs = Zero, never assigned.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    MinOccurs = Zero;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75706 "XP XTD Zero Set"
{
    // local object: text element MinOccurs = Zero, set for odd ids.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    MinOccurs = Zero;
                    trigger OnBeforePassVariable()
                    begin
                        if Row.Id mod 2 = 1 then
                            Extra := 'z' + Format(Row.Id);
                    end;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75707 "XP XTD Big Text"
{
    // local object: text element TextType = BigText.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    TextType = BigText;
                    trigger OnBeforePassVariable()
                    begin
                        Clear(Extra);
                        if Row.Id = 1 then
                            Extra.AddText('big1');
                    end;
                }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75708 "XP XTD After Get Record"
{
    // local object: text element set in the table element OnAfterGetRecord.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                }
                fieldelement(Name; Row.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Extra := 'r' + Format(Row.Id);
                end;
            }
        }
    }
}

xmlport 75709 "XP XTD First Column"
{
    // local object: text element is the first column.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                textelement(Extra)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Extra := 'x' + Format(Row.Id);
                    end;
                }
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

xmlport 75710 "XP XTD Plain Field Only"
{
    // local object: control: no text element, default FieldDelimiter.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }
            }
        }
    }
}

codeunit 75712 "XP XTD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedValues()
    var
        Shape: Record "ALT Shape 01";
        Values: Codeunit "XP XTD Values";
        i: Integer;
    begin
        Shape.DeleteAll();
        for i := 1 to 7 do begin
            Shape.Id := i;
            Shape.Name := CopyStr(Values.ValueFor(i), 1, MaxStrLen(Shape.Name));
            Shape.Insert();
        end;
    end;

    local procedure SeedTwo()
    var
        Shape: Record "ALT Shape 01";
    begin
        Shape.DeleteAll();
        Shape.Id := 1;
        Shape.Name := 'Alpha';
        Shape.Insert();
        Shape.Id := 2;
        Shape.Name := 'Beta';
        Shape.Insert();
    end;

    [TryFunction]
    local procedure TryExport(PortId: Integer; var Data: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(PortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Data);
    end;

    local procedure ObservePort(PortId: Integer)
    var
        Data: Text;
    begin
        Observer.Observe('export', Format(TryExport(PortId, Data)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
    end;

    [Test]
    procedure XTD_Delimiter_Default_SevenValues()
    begin
        SeedValues();
        ObservePort(Xmlport::"XP XTD Default Delim");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '"1","plain","plain"\r\n"2","a,b","a,b"\r\n"3","a"b","a"b"\r\n"4","a''b","a''b"\r\n"5","a,"b"","a,"b""\r\n"6","a\r\nb","a\r\nb"\r\n"7"," pad "," pad "');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_Delimiter_Declared_SevenValues()
    begin
        SeedValues();
        ObservePort(Xmlport::"XP XTD Declared Delim");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '''1'',''plain'',''plain''\r\n''2'',''a,b'',''a,b''\r\n''3'',''a"b'',''a"b''\r\n''4'',''a''b'',''a''b''\r\n''5'',''a,"b"'',''a,"b"''\r\n''6'',''a\r\nb'',''a\r\nb''\r\n''7'','' pad '','' pad ''');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_Delimiter_SetInOnPreXmlPort_SevenValues()
    begin
        SeedValues();
        ObservePort(Xmlport::"XP XTD Preset Delim");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '''1'',''plain'',''plain''\r\n''2'',''a,b'',''a,b''\r\n''3'',''a"b'',''a"b''\r\n''4'',''a''b'',''a''b''\r\n''5'',''a,"b"'',''a,"b"''\r\n''6'',''a\r\nb'',''a\r\nb''\r\n''7'','' pad '','' pad ''');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_Delimiter_Default_NoTextElementControl()
    begin
        SeedValues();
        ObservePort(Xmlport::"XP XTD Plain Field Only");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '"1","plain"\r\n"2","a,b"\r\n"3","a"b"\r\n"4","a''b"\r\n"5","a,"b""\r\n"6","a\r\nb"\r\n"7"," pad "');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_NeverAssigned_NoDelimiter()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD Never Assigned");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,,Alpha\r\n2,,Beta');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_NeverAssigned_DefaultDelimiter()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD Never Assigned Q");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '"1","","Alpha"\r\n"2","","Beta"');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_MinOccursZero_Empty()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD Zero Empty");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,,Alpha\r\n2,,Beta');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_MinOccursZero_SetForOddIds()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD Zero Set");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,z1,Alpha\r\n2,z1,Beta');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_BigText()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD Big Text");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,big1,Alpha\r\n2,,Beta');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_SetInOnAfterGetRecord()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD After Get Record");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,r1,Alpha\r\n2,r2,Beta');
        Observer.Verify();
    end;

    [Test]
    procedure XTD_TextElement_FirstColumn()
    begin
        SeedTwo();
        ObservePort(Xmlport::"XP XTD First Column");
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'x1,1,Alpha\r\nx2,2,Beta');
        Observer.Verify();
    end;
}
