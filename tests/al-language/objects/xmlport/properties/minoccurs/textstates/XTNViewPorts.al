// Exports of a linked nested table element whose triggers change the view of its record ("XTN State").
xmlport 61679 "XTN Variable"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnPreXmlItem()
                begin
                    S.At('HP', L);
                end;

                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H, L);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.At('I', L);
    end;

    var
        S: Codeunit "XTN State";
}

xmlport 61680 "XTN Variable View"
{
    Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8; FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id) { }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    SourceTableView = sorting(Other) order(descending) where(Id = filter(<> 130));
                    fieldelement(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnPreXmlItem()
                begin
                    S.At('HP', L);
                end;

                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H, L);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.At('I', L);
    end;

    var
        S: Codeunit "XTN State";
}

xmlport 61681 "XTN Xml"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnPreXmlItem()
                begin
                    S.At('HP', L);
                end;

                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H, L);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.At('I', L);
    end;

    var
        S: Codeunit "XTN State";
}

xmlport 61682 "XTN Xml View"
{
    Direction = Export; Format = Xml; UseRequestPage = false; Encoding = UTF8;
    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldattribute(H0; H.Id) { }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    SourceTableView = sorting(Other) order(descending) where(Id = filter(<> 130));
                    fieldattribute(L0; L.Id) { }
                    trigger OnPreXmlItem()
                    begin
                        S.PreLine(L);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if S.GetLine(L) then
                            currXMLport.Quit();
                    end;
                }
                trigger OnPreXmlItem()
                begin
                    S.At('HP', L);
                end;

                trigger OnAfterGetRecord()
                begin
                    S.GetRow(H, L);
                end;
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        S.At('I', L);
    end;

    var
        S: Codeunit "XTN State";
}
