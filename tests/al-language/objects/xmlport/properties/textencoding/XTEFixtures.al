// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-textencoding-method
// Scope: in-scope
// Fixtures: table and ports of XTEImportTests.Codeunit.al and XTEExportTests.Codeunit.al.
// local object: the TextEncoding property (absent, UTF8, WINDOWS, MSDOS, UTF16), the Format and the triggers that call TextEncoding(...) are
//   what is under test, and no fixture port has them.

table 77306 "XTE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Text[250]) { }
        field(2; B; Text[250]) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

// Format = VariableText, no TextEncoding declared.
xmlport 77307 "XTE Var None"
{
    Format = VariableText;
    FieldSeparator = ';';
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }

                trigger OnAfterInitRecord()
                begin
                    if UseMid then
                        currXMLport.TextEncoding(MidEncoding);
                end;

                trigger OnAfterGetRecord()
                begin
                    if UseMid then
                        currXMLport.TextEncoding(MidEncoding);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        MidEncoding: TextEncoding;
        UsePre: Boolean;
        UseMid: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;

    procedure SetPerRecord(NewEncoding: TextEncoding)
    begin
        MidEncoding := NewEncoding;
        UseMid := true;
    end;
}

xmlport 77308 "XTE Var Utf8"
{
    Format = VariableText;
    FieldSeparator = ';';
    TextEncoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }
            }
        }
    }
}

xmlport 77309 "XTE Var Windows"
{
    Format = VariableText;
    FieldSeparator = ';';
    TextEncoding = WINDOWS;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }

                trigger OnAfterInitRecord()
                begin
                    if UseMid then
                        currXMLport.TextEncoding(MidEncoding);
                end;

                trigger OnAfterGetRecord()
                begin
                    if UseMid then
                        currXMLport.TextEncoding(MidEncoding);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        MidEncoding: TextEncoding;
        UsePre: Boolean;
        UseMid: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;

    procedure SetPerRecord(NewEncoding: TextEncoding)
    begin
        MidEncoding := NewEncoding;
        UseMid := true;
    end;
}

xmlport 77310 "XTE Var MsDos"
{
    Format = VariableText;
    FieldSeparator = ';';
    TextEncoding = MSDOS;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }
            }
        }
    }
}

xmlport 77311 "XTE Var Utf16"
{
    Format = VariableText;
    FieldSeparator = ';';
    TextEncoding = UTF16;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }
            }
        }
    }
}

// Format = VariableText, no TextEncoding declared; OnInitXmlPort sets UTF8.
xmlport 77312 "XTE Var Init"
{
    Format = VariableText;
    FieldSeparator = ';';
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }
            }
        }
    }

    trigger OnInitXmlPort()
    begin
        currXMLport.TextEncoding(TextEncoding::UTF8);
    end;

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        UsePre: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;
}

xmlport 77313 "XTE Fix None"
{
    Format = FixedText;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { Width = 3; }
                fieldelement(B; Row.B) { Width = 4; }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        UsePre: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;
}

xmlport 77314 "XTE Fix Windows"
{
    Format = FixedText;
    TextEncoding = WINDOWS;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { Width = 3; }
                fieldelement(B; Row.B) { Width = 4; }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        UsePre: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;
}

// Format = Xml, no TextEncoding declared.
xmlport 77315 "XTE Xml None"
{
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(root)
        {
            tableelement(Row; "XTE Row")
            {
                fieldelement(A; Row.A) { }
                fieldelement(B; Row.B) { }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        if UsePre then
            currXMLport.TextEncoding(PreEncoding);
    end;

    var
        PreEncoding: TextEncoding;
        UsePre: Boolean;

    procedure SetInTrigger(NewEncoding: TextEncoding)
    begin
        PreEncoding := NewEncoding;
        UsePre := true;
    end;
}
