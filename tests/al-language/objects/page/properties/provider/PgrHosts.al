// The hosts of codeunit "PGR Provider Tests".
// Provider in Content, linked part in FactBoxes.
page 94082 "PGR Host Find"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.Det.Page.FromHost();
    end;
}

page 94083 "PGR Host Plain"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Plain")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.Det.Page.FromHost();
    end;
}

page 94084 "PGR Host Temp"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Temp")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.Det.Page.FromHost();
    end;
}

page 94085 "PGR Host Card Part"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Card")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

// The Provider part is editable.
page 94086 "PGR Host Edit Lines"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines Edit") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Temp")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

// Both parts in FactBoxes.
page 94087 "PGR Host Both FB"
{
    PageType = Card;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

// Both parts in Content, one const entry beside the field entries.
page 94088 "PGR Host Both Content"
{
    PageType = Card;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key"), Kind = const(0);
            }
        }
    }
}

// No Provider: the host's own fields.
page 94089 "PGR Host Direct"
{
    PageType = Card;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                SubPageLink = "Int Ref" = field("Int Key"), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94090 "PGR Host Direct Temp"
{
    PageType = Card;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Temp")
            {
                ApplicationArea = All;
                SubPageLink = "Int Ref" = field("Int Key"), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}
