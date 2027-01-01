// Exports of a table element linked with LinkTable and LinkFields whose triggers change the link ("XTL State").
// Port names: format (V VariableText, X Xml), then N right in its LinkTable, I linked by the key of the head, O and D MaxOccurs = Once,
// T a text element between, U the LinkTable two levels up.
table 61501 "XTL Head"
{
    DataClassification = CustomerContent;
    fields { field(1; Id; Integer) { } field(2; Ref; Integer) { } }
    keys { key(PK; Id) { Clustered = true; }  }
}

table 61502 "XTL Line"
{
    DataClassification = CustomerContent;
    fields { field(1; Id; Integer) { } field(2; Name; Text[10]) { } field(3; Other; Integer) { } field(4; Parent; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } key(K2; Other) { } }
}

table 61503 "XTL Mid"
{
    DataClassification = CustomerContent;
    fields { field(1; Id; Integer) { } field(2; Parent; Integer) { } }
    keys { key(PK; Id) { Clustered = true; }  }
}

xmlport 61683 "XTL VN"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61684 "XTL XN"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61685 "XTL VI"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61686 "XTL XI"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61687 "XTL VO"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MaxOccurs = Once; MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61688 "XTL XO"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MaxOccurs = Once; MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61689 "XTL VD"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MaxOccurs = Once;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61690 "XTL XD"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MaxOccurs = Once;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61691 "XTL VT"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                textelement(Lines)
{
tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
}
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61692 "XTL XT"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                textelement(Lines)
{
tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
}
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61693 "XTL VU"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#'; TextEncoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(M; "XTL Mid")
{
    LinkTable = H;
    LinkFields = Parent = field(Ref);
    MinOccurs = Zero;
    fieldelement(M0; M.Id) { }
tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
}
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}

xmlport 61694 "XTL XU"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTL Head")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(M; "XTL Mid")
{
    LinkTable = H;
    LinkFields = Parent = field(Ref);
    MinOccurs = Zero;
    fieldattribute(M0; M.Id) { }
tableelement(L; "XTL Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Ref);
                    MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(H, L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(H, L) then
                            currXMLport.Quit();
                    end;
                }
}
                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.PrePort(H, L);
    end;

    procedure Held()
    begin
        S.Held(L);
    end;

    var
        S: Codeunit "XTL State";
}
