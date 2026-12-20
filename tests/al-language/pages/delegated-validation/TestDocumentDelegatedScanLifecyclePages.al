// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0
// Fixtures used: local delegated scan header, line tables, ListParts and stored-header lookup helper.
// The pages vary sibling ListParts, a host row trigger, and DelayedInsert.
// local object: page layout and row trigger presence are the subjects of the probe.

page 69826 "PAG Scan Plain Text"
{
    PageType = Document;
    SourceTable = "PAG Delegated Scan Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanText)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ValidateScan();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    var
        ScanText: Text;

    local procedure ValidateScan()
    var
        Store: Codeunit "PAG Delegated Scan Store";
    begin
        ScanText := DelChr(ScanText, '<>', ' ');
        Store.ApplyTextScan(Rec, ScanText, true);
        ScanText := '';
        CurrPage.Update(false);
    end;
}

page 69827 "PAG Scan Twin Lists"
{
    PageType = Document;
    SourceTable = "PAG Delegated Scan Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanText)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ValidateScan();
                        CurrPage.Update(false);
                    end;
                }
            }

            part(FirstLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }

            part(SecondLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    var
        ScanText: Text;

    local procedure ValidateScan()
    var
        Store: Codeunit "PAG Delegated Scan Store";
    begin
        ScanText := DelChr(ScanText, '<>', ' ');
        Store.ApplyTextScan(Rec, ScanText, true);
        ScanText := '';
        CurrPage.Update(false);
    end;
}

page 69828 "PAG Scan Row Hook"
{
    PageType = Document;
    SourceTable = "PAG Delegated Scan Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanText)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ValidateScan();
                        CurrPage.Update(false);
                    end;
                }
            }

            part(FirstLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }

            part(SecondLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        SeenNo := Rec."No.";
    end;

    var
        ScanText: Text;
        SeenNo: Code[20];

    local procedure ValidateScan()
    var
        Store: Codeunit "PAG Delegated Scan Store";
    begin
        ScanText := DelChr(ScanText, '<>', ' ');
        Store.ApplyTextScan(Rec, ScanText, true);
        ScanText := '';
        CurrPage.Update(false);
    end;
}

page 69829 "PAG Scan Delayed Twins"
{
    PageType = Document;
    SourceTable = "PAG Delegated Scan Header";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanText)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ValidateScan();
                        CurrPage.Update(false);
                    end;
                }
            }

            part(FirstLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }

            part(SecondLines; "PAG Delegated Scan Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Header No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        SeenNo := Rec."No.";
    end;

    var
        ScanText: Text;
        SeenNo: Code[20];

    local procedure ValidateScan()
    var
        Store: Codeunit "PAG Delegated Scan Store";
    begin
        ScanText := DelChr(ScanText, '<>', ' ');
        Store.ApplyTextScan(Rec, ScanText, true);
        ScanText := '';
        CurrPage.Update(false);
    end;
}
