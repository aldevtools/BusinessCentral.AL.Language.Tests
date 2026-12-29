// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issue 12426. Table, helper and pages of R12426UpdateTree.al. No tests here.
// BC versions: 27, 28, 29

table 93923 "RR Tree Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Selected; Boolean) { }
        field(3; Indentation; Integer) { }
        field(4; Note; Text[30]) { }
    }
    keys { key(PK; "Entry No.") { } }
}

codeunit 93923 "RR Tree Do"
{
    procedure Seed(var Row: Record "RR Tree Row")
    begin
        Add(Row, 1, 0);
        Add(Row, 2, 1);
        Row.FindFirst();
    end;

    local procedure Add(var Row: Record "RR Tree Row"; EntryNo: Integer; Indentation: Integer)
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Indentation := Indentation;
        Row.Insert();
    end;

    procedure AtClose(var Row: Record "RR Tree Row")
    var
        Log: Codeunit "RR Update Log";
        Sel: Integer;
        Noted: Integer;
    begin
        Log.Add('Q(' + Format(Row."Entry No.") + ',' + Format(Row.Selected) + ',' + Row.Note + ')');
        Row.SetRange(Selected, true);
        Sel := Row.Count();
        Row.SetRange(Selected);
        Row.SetFilter(Note, '<>%1', '');
        Noted := Row.Count();
        Row.SetRange(Note);
        Log.Add('sel=' + Format(Sel) + ' noted=' + Format(Noted));
    end;
}

page 87774 "RR Tree Temp"
{
    PageType = Worksheet;
    SourceTable = "RR Tree Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Indentation;
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 3 then
                            CurrPage.SaveRecord();
                        if Log.AssistUpd() in [1, 3] then
                            CurrPage.Update(false);
                        if Log.AssistUpd() = 2 then
                            CurrPage.Update(true);
                    end;
                }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 1 then
                            CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "RR Update Log";

    trigger OnOpenPage()
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Entry No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87775 "RR Flat Temp"
{
    PageType = List;
    SourceTable = "RR Tree Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 3 then
                            CurrPage.SaveRecord();
                        if Log.AssistUpd() in [1, 3] then
                            CurrPage.Update(false);
                        if Log.AssistUpd() = 2 then
                            CurrPage.Update(true);
                    end;
                }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 1 then
                            CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "RR Update Log";

    trigger OnOpenPage()
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.Seed(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Entry No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87776 "RR Tree Stored"
{
    PageType = Worksheet;
    SourceTable = "RR Tree Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Indentation;
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 1 then
                            CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RR Update Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Entry No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87777 "RR Flat Stored"
{
    PageType = List;
    SourceTable = "RR Tree Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        if Log.AssistUpd() = 1 then
                            CurrPage.Update(false);
                        if Log.AssistUpd() = 2 then
                            CurrPage.Update(true);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RR Update Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Entry No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87778 "RR Tree Card"
{
    PageType = Card;
    SourceTable = "RR Tree Row";

    layout
    {
        area(Content)
        {
            field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            field(Selected; Rec.Selected)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    if Log.AssistUpd() = 1 then
                        CurrPage.Update(false);
                    if Log.AssistUpd() = 2 then
                        CurrPage.Update(true);
                end;
            }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "RR Update Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Entry No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87779 "RR Tree Bare"
{
    PageType = Worksheet;
    SourceTable = "RR Tree Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Indentation;
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.Seed(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87780 "RR Flat Bare"
{
    PageType = List;
    SourceTable = "RR Tree Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.Seed(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}

page 87781 "RR Tree AsList"
{
    PageType = List;
    SourceTable = "RR Tree Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                ShowAsTree = true;
                IndentationColumn = Rec.Indentation;
                field(Entry; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.Seed(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Hlp: Codeunit "RR Tree Do";
    begin
        Hlp.AtClose(Rec);
        exit(true);
    end;
}
