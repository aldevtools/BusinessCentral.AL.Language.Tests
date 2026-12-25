// Text exports whose triggers write the record of the table element they run on: the same ports as VariableText and as FixedText.
xmlport 61671 "XTF Variable One"
{
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61672 "XTF Fixed One"
{
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    Width = 4;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    Width = 1;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61673 "XTF Variable Once"
{
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(H0; H.Id)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61674 "XTF Fixed Once"
{
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                MaxOccurs = Once;
                fieldelement(H0; H.Id)
                {
                    Width = 4;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    Width = 1;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61675 "XTF Variable Two"
{
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
            tableelement(L; "XTF Line")
            {
                MinOccurs = Zero;
                fieldelement(L0; L.Id)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(L, 'L0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(L1; L.Name)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(L, 'L1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(L, 'LG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61676 "XTF Fixed Two"
{
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    Width = 4;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    Width = 1;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
            tableelement(L; "XTF Line")
            {
                MinOccurs = Zero;
                fieldelement(L0; L.Id)
                {
                    Width = 4;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(L, 'L0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(L1; L.Name)
                {
                    Width = 1;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(L, 'L1') then
                            currXMLport.Quit();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(L, 'LG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61677 "XTF Variable Nested"
{
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>'; FieldSeparator = ','; RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id)
                    {
                        trigger OnBeforePassField()
                        begin
                            if S.Field(L, 'L0') then
                                currXMLport.Quit();
                        end;
                    }
                    fieldelement(L1; L.Name)
                    {
                        trigger OnBeforePassField()
                        begin
                            if S.Field(L, 'L1') then
                                currXMLport.Quit();
                        end;
                    }
                    trigger OnAfterGetRecord()
                    begin
                        if S.Get(L, 'LG') then
                            currXMLport.Break();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}

xmlport 61678 "XTF Fixed Nested"
{
    Direction = Export;
    Format = FixedText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    RecordSeparator = '!'; TableSeparator = '#';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "XTF Row")
            {
                MinOccurs = Zero;
                fieldelement(H0; H.Id)
                {
                    Width = 4;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F0') then
                            currXMLport.Quit();
                    end;
                }
                fieldelement(H1; H.Name)
                {
                    Width = 1;
                    trigger OnBeforePassField()
                    begin
                        if S.Field(H, 'F1') then
                            currXMLport.Quit();
                    end;
                }
                tableelement(L; "XTF Line")
                {
                    LinkTable = H;
                    LinkFields = Parent = field(Id);
                    MinOccurs = Zero;
                    fieldelement(L0; L.Id)
                    {
                        Width = 4;
                        trigger OnBeforePassField()
                        begin
                            if S.Field(L, 'L0') then
                                currXMLport.Quit();
                        end;
                    }
                    fieldelement(L1; L.Name)
                    {
                        Width = 1;
                        trigger OnBeforePassField()
                        begin
                            if S.Field(L, 'L1') then
                                currXMLport.Quit();
                        end;
                    }
                    trigger OnAfterGetRecord()
                    begin
                        if S.Get(L, 'LG') then
                            currXMLport.Break();
                    end;
                }
                trigger OnAfterGetRecord()
                begin
                    if S.Get(H, 'AG') then
                        currXMLport.Break();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        S.Post(H);
    end;

    var
        S: Codeunit "XTF State";
}
